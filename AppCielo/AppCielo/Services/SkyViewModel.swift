import Combine
import CoreGraphics
import Foundation

@MainActor
public final class SkyViewModel: ObservableObject {
    public let cameraManager: CameraManager
    public let motionLocationManager: MotionLocationManager

    // MARK: - Capas activables
    @Published public var showConstellations: Bool = true
    @Published public var showPlanets: Bool = true
    @Published public var showMeteorShowers: Bool = true
    @Published public var showMoon: Bool = true
    @Published public var showTelemetry: Bool = true

    // MARK: - Calibración manual
    @Published public var azimuthOffsetDeg: Double = 0.0
    @Published public var altitudeOffsetDeg: Double = 0.0
    @Published public var isCalibrationMode: Bool = false

    // MARK: - Control de hora
    @Published public var timeOffsetHours: Double = 0.0 {
        didSet {
            recalculateSkyPositions()
        }
    }
    @Published public var isTimePlaying: Bool = false {
        didSet {
            updatePlayTimer()
        }
    }

    // MARK: - Catálogo y guía
    @Published public var selectedConstellation: ConstellationEntry?
    @Published public var selectedPlanet: PlanetEntry?
    @Published public var selectedMeteorShower: MeteorShowerEntry?
    @Published public var searchQuery: String = ""

    // MARK: - Telemetría en vivo
    @Published public private(set) var focusedObjectTitle: String = "Cielo abierto"
    @Published public private(set) var focusedObjectDistance: String = "—"

    // MARK: - Caché astronómica recalculada
    @Published public private(set) var moonInfo: MoonInfo?
    @Published public private(set) var planetPositions: [PlanetPosition] = []
    @Published public private(set) var activeMeteorShowers: [MeteorShowerEntry] = []
    @Published public private(set) var constellationPositions: [String: HorizontalCoord] = [:]
    @Published public private(set) var starPositions: [String: HorizontalCoord] = [:]
    @Published public private(set) var showerPositions: [String: HorizontalCoord] = [:]

    private var cancellables = Set<AnyCancellable>()
    nonisolated(unsafe) private var realtimeTimer: Timer?
    nonisolated(unsafe) private var playTimer: Timer?
    private var lastMoonComputeDate: Date?
    private var lastMoonLat: Double?
    private var lastMoonLon: Double?

    private static let integerFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter
    }()

    public init(
        cameraManager: CameraManager? = nil,
        motionLocationManager: MotionLocationManager? = nil
    ) {
        self.cameraManager = cameraManager ?? CameraManager()
        self.motionLocationManager = motionLocationManager ?? MotionLocationManager()

        setupBindings()
        recalculateSkyPositions()
    }

    deinit {
        realtimeTimer?.invalidate()
        playTimer?.invalidate()
    }

    // MARK: - Ciclo de vida

    public func start() {
        cameraManager.start()
        motionLocationManager.start()
        recalculateSkyPositions()

        realtimeTimer?.invalidate()
        realtimeTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, !self.isTimePlaying else { return }
                self.recalculateSkyPositions()
            }
        }
    }

    public func stop() {
        realtimeTimer?.invalidate()
        realtimeTimer = nil
        playTimer?.invalidate()
        playTimer = nil
        isTimePlaying = false
        cameraManager.stop()
        motionLocationManager.stop()
    }

    // MARK: - Propiedades derivadas

    public var simulatedDate: Date {
        Date().addingTimeInterval(timeOffsetHours * 3600.0)
    }

    public var calibratedAzimuthDeg: Double {
        AstronomyMath.normalizeDegrees(motionLocationManager.azimuthDeg + azimuthOffsetDeg)
    }

    public var calibratedAltitudeDeg: Double {
        max(-90.0, min(90.0, motionLocationManager.altitudeDeg + altitudeOffsetDeg))
    }

    public var cardinalDirection: String {
        AstronomyMath.cardinalDirection(for: calibratedAzimuthDeg)
    }

    public var filteredConstellations: [ConstellationEntry] {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return ConstellationCatalog.all
        }
        return ConstellationCatalog.search(trimmed)
    }

    public var filteredPlanets: [PlanetEntry] {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return PlanetEphemeris.all
        }
        let query = trimmed.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
        return PlanetEphemeris.all.filter { planet in
            planet.spanishName.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current).contains(query) ||
            planet.name.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current).contains(query)
        }
    }

    public var filteredActiveMeteorShowers: [MeteorShowerEntry] {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return activeMeteorShowers
        }
        let query = trimmed.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
        return activeMeteorShowers.filter { shower in
            shower.spanishName.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current).contains(query) ||
            shower.name.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current).contains(query)
        }
    }

    public var guidedTargetTitle: String? {
        selectedConstellation?.spanishName ?? selectedPlanet?.spanishName ?? selectedMeteorShower?.spanishName
    }

    public var hasGuidedTarget: Bool {
        selectedConstellation != nil || selectedPlanet != nil || selectedMeteorShower != nil
    }

    public func selectConstellation(_ constellation: ConstellationEntry?) {
        selectedPlanet = nil
        selectedMeteorShower = nil
        selectedConstellation = constellation
    }

    public func selectPlanet(_ planet: PlanetEntry?) {
        selectedConstellation = nil
        selectedMeteorShower = nil
        selectedPlanet = planet
    }

    public func selectMeteorShower(_ shower: MeteorShowerEntry?) {
        selectedConstellation = nil
        selectedPlanet = nil
        selectedMeteorShower = shower
    }

    public func clearGuidedTarget() {
        selectedConstellation = nil
        selectedPlanet = nil
        selectedMeteorShower = nil
    }

    public func guidedTargetCoord() -> HorizontalCoord? {
        if let constellation = selectedConstellation {
            return horizontalCoord(for: constellation)
        }
        if let planet = selectedPlanet {
            return horizontalCoord(for: planet)
        }
        if let shower = selectedMeteorShower {
            return horizontalCoord(for: shower)
        }
        return nil
    }

    public func planetPosition(for planet: PlanetEntry) -> PlanetPosition? {
        planetPositions.first { $0.id == planet.id }
    }

    public func horizontalCoord(for planet: PlanetEntry) -> HorizontalCoord? {
        planetPosition(for: planet)?.coord
    }

    // MARK: - Calibración y tiempo

    public func adjustCalibration(deltaAzimuthDeg: Double, deltaAltitudeDeg: Double) {
        var newAz = (azimuthOffsetDeg + deltaAzimuthDeg).truncatingRemainder(dividingBy: 360.0)
        if newAz > 180.0 { newAz -= 360.0 }
        if newAz < -180.0 { newAz += 360.0 }
        azimuthOffsetDeg = newAz
        altitudeOffsetDeg = max(-45.0, min(45.0, altitudeOffsetDeg + deltaAltitudeDeg))
        updateFocusedObject()
    }

    public func resetCalibration() {
        azimuthOffsetDeg = 0.0
        altitudeOffsetDeg = 0.0
        updateFocusedObject()
    }

    public func resetTime() {
        isTimePlaying = false
        timeOffsetHours = 0.0
    }

    // MARK: - Proyección y coordenadas

    public func project(_ coord: HorizontalCoord, in viewSize: CGSize) -> ProjectedPoint {
        SkyProjector.project(
            coord,
            cameraAzimuthDeg: calibratedAzimuthDeg,
            cameraAltitudeDeg: calibratedAltitudeDeg,
            cameraRollRad: motionLocationManager.rollRad,
            horizontalFOVDeg: cameraManager.horizontalFOVDeg,
            verticalFOVDeg: cameraManager.verticalFOVDeg,
            viewSize: viewSize
        )
    }

    public func horizontalCoord(for constellation: ConstellationEntry) -> HorizontalCoord {
        if let cached = constellationPositions[constellation.id] {
            return cached
        }
        return AstronomyMath.equatorialToHorizontal(
            raHours: constellation.centerRAHours,
            decDeg: constellation.centerDecDeg,
            latitudeDeg: motionLocationManager.latitudeDeg,
            longitudeDeg: motionLocationManager.longitudeDeg,
            date: simulatedDate
        )
    }

    public func horizontalCoord(for star: StarEntry) -> HorizontalCoord {
        if let cached = starPositions[star.id] {
            return cached
        }
        return AstronomyMath.equatorialToHorizontal(
            raHours: star.raHours,
            decDeg: star.decDeg,
            latitudeDeg: motionLocationManager.latitudeDeg,
            longitudeDeg: motionLocationManager.longitudeDeg,
            date: simulatedDate
        )
    }

    public func horizontalCoord(for shower: MeteorShowerEntry) -> HorizontalCoord {
        if let cached = showerPositions[shower.id] {
            return cached
        }
        return AstronomyMath.equatorialToHorizontal(
            raHours: shower.radiantRAHours,
            decDeg: shower.radiantDecDeg,
            latitudeDeg: motionLocationManager.latitudeDeg,
            longitudeDeg: motionLocationManager.longitudeDeg,
            date: simulatedDate
        )
    }

    // MARK: - Privado

    private func setupBindings() {
        motionLocationManager.$orientation
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
                self?.updateFocusedObject()
            }
            .store(in: &cancellables)

        motionLocationManager.$latitudeDeg
            .combineLatest(motionLocationManager.$longitudeDeg)
            .removeDuplicates { lhs, rhs in
                abs(lhs.0 - rhs.0) < 0.001 && abs(lhs.1 - rhs.1) < 0.001
            }
            .receive(on: RunLoop.main)
            .sink { [weak self] _, _ in
                self?.recalculateSkyPositions()
            }
            .store(in: &cancellables)

        cameraManager.$zoomFactor
            .combineLatest(cameraManager.$horizontalFOVDeg, cameraManager.$verticalFOVDeg)
            .receive(on: RunLoop.main)
            .sink { [weak self] _, _, _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }

    private func updatePlayTimer() {
        playTimer?.invalidate()
        playTimer = nil
        guard isTimePlaying else { return }

        // Avanza ~1 hora cada 2 segundos a ~15 fps y se pausa al llegar a +48h
        playTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 15.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.isTimePlaying else { return }
                let next = self.timeOffsetHours + (0.5 / 15.0)
                if next >= 48.0 {
                    self.timeOffsetHours = 48.0
                    self.isTimePlaying = false
                } else {
                    self.timeOffsetHours = next
                }
            }
        }
    }

    private func recalculateSkyPositions() {
        let date = simulatedDate
        let lat = motionLocationManager.latitudeDeg
        let lon = motionLocationManager.longitudeDeg

        let context = AstronomyMath.HorizontalContext(
            date: date,
            latitudeDeg: lat,
            longitudeDeg: lon
        )

        var newConstellations: [String: HorizontalCoord] = [:]
        newConstellations.reserveCapacity(ConstellationCatalog.all.count)
        var newStars: [String: HorizontalCoord] = [:]

        for constellation in ConstellationCatalog.all {
            newConstellations[constellation.id] = context.transform(
                raHours: constellation.centerRAHours,
                decDeg: constellation.centerDecDeg
            )
            for star in constellation.stars where newStars[star.id] == nil {
                newStars[star.id] = context.transform(
                    raHours: star.raHours,
                    decDeg: star.decDeg
                )
            }
        }

        let active = MeteorShowerCatalog.activeShowers(on: date)
        var newShowers: [String: HorizontalCoord] = [:]
        newShowers.reserveCapacity(active.count)
        for shower in active {
            newShowers[shower.id] = context.transform(
                raHours: shower.radiantRAHours,
                decDeg: shower.radiantDecDeg
            )
        }

        let shouldComputeFullMoon: Bool
        if let lastDate = lastMoonComputeDate,
           let lastLat = lastMoonLat,
           let lastLon = lastMoonLon,
           isTimePlaying,
           moonInfo != nil {
            let timeDelta = abs(date.timeIntervalSince(lastDate))
            let locDelta = abs(lat - lastLat) + abs(lon - lastLon)
            shouldComputeFullMoon = timeDelta >= 300.0 || locDelta >= 0.01
        } else {
            shouldComputeFullMoon = true
        }

        if shouldComputeFullMoon {
            moonInfo = MoonEphemeris.compute(date: date, latitudeDeg: lat, longitudeDeg: lon)
            lastMoonComputeDate = date
            lastMoonLat = lat
            lastMoonLon = lon
        } else if let existingMoon = moonInfo {
            let pos = MoonEphemeris.computePosition(date: date, latitudeDeg: lat, longitudeDeg: lon)
            moonInfo = MoonInfo(
                azimuthDeg: pos.azimuthDeg,
                altitudeDeg: pos.altitudeDeg,
                distanceKm: pos.distanceKm,
                illuminationFraction: pos.illuminationFraction,
                phaseName: pos.phaseName,
                moonriseAzimuthDeg: existingMoon.moonriseAzimuthDeg,
                moonriseTime: existingMoon.moonriseTime,
                trajectory: existingMoon.trajectory
            )
        }

        let newPlanets = PlanetEphemeris.computeAll(
            date: date,
            latitudeDeg: lat,
            longitudeDeg: lon,
            context: context
        )

        constellationPositions = newConstellations
        starPositions = newStars
        planetPositions = newPlanets
        activeMeteorShowers = active
        showerPositions = newShowers

        updateFocusedObject()
    }

    private enum FocusedCandidate {
        case none
        case moon(phaseName: String, distanceKm: Double)
        case planet(name: String, distanceAU: Double)
        case shower(name: String, distanceDesc: String)
        case constellation(name: String, distanceLy: Double)
    }

    private func updateFocusedObject() {
        let center = HorizontalCoord(
            azimuthDeg: calibratedAzimuthDeg,
            altitudeDeg: calibratedAltitudeDeg
        )
        let thresholdDeg = 12.0

        var bestCandidate: FocusedCandidate = .none
        var bestSep = thresholdDeg

        if showMoon, let moon = moonInfo {
            let moonCoord = HorizontalCoord(azimuthDeg: moon.azimuthDeg, altitudeDeg: moon.altitudeDeg)
            let sep = AstronomyMath.angularSeparationDeg(center, moonCoord)
            if sep < bestSep {
                bestSep = sep
                bestCandidate = .moon(phaseName: moon.phaseName, distanceKm: moon.distanceKm)
            }
        }

        if showPlanets {
            for position in planetPositions {
                let sep = AstronomyMath.angularSeparationDeg(center, position.coord)
                if sep < bestSep {
                    bestSep = sep
                    bestCandidate = .planet(name: position.planet.spanishName, distanceAU: position.distanceAU)
                }
            }
        }

        if showMeteorShowers {
            for shower in activeMeteorShowers {
                guard let coord = showerPositions[shower.id] else { continue }
                let sep = AstronomyMath.angularSeparationDeg(center, coord)
                if sep < bestSep {
                    bestSep = sep
                    bestCandidate = .shower(name: shower.spanishName, distanceDesc: shower.distanceDesc)
                }
            }
        }

        if showConstellations {
            for constellation in ConstellationCatalog.all {
                guard let coord = constellationPositions[constellation.id] else { continue }
                let sep = AstronomyMath.angularSeparationDeg(center, coord)
                if sep < bestSep {
                    bestSep = sep
                    bestCandidate = .constellation(
                        name: constellation.spanishName,
                        distanceLy: constellation.distanceLightYears
                    )
                }
            }
        }

        let bestTitle: String
        let bestDistance: String
        switch bestCandidate {
        case .none:
            bestTitle = "Cielo abierto"
            bestDistance = "—"
        case let .moon(phaseName, distanceKm):
            let kmText = Self.integerFormatter.string(from: NSNumber(value: Int(distanceKm.rounded()))) ?? "\(Int(distanceKm.rounded()))"
            bestTitle = "Luna (\(phaseName))"
            bestDistance = "\(kmText) km"
        case let .planet(name, distanceAU):
            bestTitle = name
            bestDistance = String(format: "%.2f UA", distanceAU)
        case let .shower(name, distanceDesc):
            bestTitle = "Lluvia: \(name)"
            bestDistance = distanceDesc
        case let .constellation(name, distanceLy):
            let lyText = Self.integerFormatter.string(from: NSNumber(value: Int(distanceLy.rounded()))) ?? "\(Int(distanceLy.rounded()))"
            bestTitle = name
            bestDistance = "\(lyText) años luz"
        }

        if focusedObjectTitle != bestTitle {
            focusedObjectTitle = bestTitle
        }
        if focusedObjectDistance != bestDistance {
            focusedObjectDistance = bestDistance
        }
    }
}
