import CoreLocation
import CoreMotion
import Foundation
import simd

public struct OrientationState: Equatable, Sendable {
    public let azimuthDeg: Double
    public let altitudeDeg: Double
    public let rollRad: Double

    public init(azimuthDeg: Double, altitudeDeg: Double, rollRad: Double) {
        self.azimuthDeg = azimuthDeg
        self.altitudeDeg = altitudeDeg
        self.rollRad = rollRad
    }
}

@MainActor
public final class MotionLocationManager: NSObject, ObservableObject {
    @Published public private(set) var orientation = OrientationState(
        azimuthDeg: 180.0,
        altitudeDeg: 35.0,
        rollRad: 0.0
    )

    public var azimuthDeg: Double { orientation.azimuthDeg }
    public var altitudeDeg: Double { orientation.altitudeDeg }
    public var rollRad: Double { orientation.rollRad }

    // Fallback offline predeterminado: Ciudad de México
    @Published public private(set) var latitudeDeg: Double = 19.4326
    @Published public private(set) var longitudeDeg: Double = -99.1332
    @Published public private(set) var hasGPSFix: Bool = false
    @Published public private(set) var isUsingFallbackLocation: Bool = true
    @Published public private(set) var locationSourceDescription: String = "Offline (CDMX)"
    @Published public private(set) var isUsingTrueNorth: Bool = false
    @Published public private(set) var isMotionAvailable: Bool = false

    private static let lastLatKey = "appcielo.lastLatitudeDeg"
    private static let lastLonKey = "appcielo.lastLongitudeDeg"

    private let motionManager = CMMotionManager()
    private let motionQueue: OperationQueue = {
        let queue = OperationQueue()
        queue.name = "com.cilindron.appcielo.motion"
        queue.maxConcurrentOperationCount = 1
        queue.qualityOfService = .userInteractive
        return queue
    }()
    private let locationManager = CLLocationManager()

    // Vectores suavizados en marco de referencia (X=Norte, Y=Oeste, Z=Arriba)
    private var smoothedForward = SIMD3<Double>(-1, 0, 0)
    private var smoothedUp = SIMD3<Double>(0, 0, 1)
    private var hasMotionSample = false
    private var lastMotionTimestamp: TimeInterval?
    private let filterTimeConstant = 0.08

    override public init() {
        super.init()
        let defaults = UserDefaults.standard
        if defaults.object(forKey: Self.lastLatKey) != nil,
           defaults.object(forKey: Self.lastLonKey) != nil {
            latitudeDeg = defaults.double(forKey: Self.lastLatKey)
            longitudeDeg = defaults.double(forKey: Self.lastLonKey)
            isUsingFallbackLocation = false
            locationSourceDescription = "Última ubicación"
        }
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
        locationManager.distanceFilter = 500
    }

    public func start() {
        startLocation()
        startMotion()
    }

    public func stop() {
        motionManager.stopDeviceMotionUpdates()
        locationManager.stopUpdatingLocation()
    }

    private func startLocation() {
        let status = locationManager.authorizationStatus
        switch status {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.startUpdatingLocation()
        default:
            hasGPSFix = false
        }
    }

    private func startMotion() {
        guard motionManager.isDeviceMotionAvailable else {
            isMotionAvailable = false
            return
        }
        isMotionAvailable = true
        motionManager.deviceMotionUpdateInterval = 1.0 / 60.0

        let available = CMMotionManager.availableAttitudeReferenceFrames()
        let frame: CMAttitudeReferenceFrame
        if available.contains(.xTrueNorthZVertical) {
            frame = .xTrueNorthZVertical
            isUsingTrueNorth = true
        } else if available.contains(.xMagneticNorthZVertical) {
            frame = .xMagneticNorthZVertical
            isUsingTrueNorth = false
        } else {
            frame = .xArbitraryZVertical
            isUsingTrueNorth = false
        }

        motionManager.startDeviceMotionUpdates(using: frame, to: motionQueue) { [weak self] motion, _ in
            guard let motion else { return }
            let m = motion.attitude.rotationMatrix
            let timestamp = motion.timestamp

            // Eje -Z del dispositivo (cámara trasera) en el marco de referencia
            let rawForward = simd_normalize(SIMD3<Double>(-m.m31, -m.m32, -m.m33))
            // Eje +Y del dispositivo (borde superior en retrato) en el marco de referencia
            let rawUp = simd_normalize(SIMD3<Double>(m.m21, m.m22, m.m23))

            DispatchQueue.main.async { [weak self] in
                self?.processMotionSample(forward: rawForward, deviceUp: rawUp, timestamp: timestamp)
            }
        }
    }

    private func processMotionSample(forward: SIMD3<Double>, deviceUp: SIMD3<Double>, timestamp: TimeInterval) {
        if !hasMotionSample {
            smoothedForward = forward
            smoothedUp = deviceUp
            hasMotionSample = true
            lastMotionTimestamp = timestamp
        } else {
            let dt = max(0.001, min(0.2, timestamp - (lastMotionTimestamp ?? timestamp)))
            lastMotionTimestamp = timestamp
            let alpha = min(1.0, max(0.02, 1.0 - exp(-dt / filterTimeConstant)))

            let mixedForward = smoothedForward * (1.0 - alpha) + forward * alpha
            let mixedUp = smoothedUp * (1.0 - alpha) + deviceUp * alpha
            if simd_length(mixedForward) > 1e-6 {
                smoothedForward = simd_normalize(mixedForward)
            }
            if simd_length(mixedUp) > 1e-6 {
                smoothedUp = simd_normalize(mixedUp)
            }
        }

        // En el marco (X=Norte, Y=Oeste, Z=Arriba):
        // Este = -Y, Norte = +X
        let north = smoothedForward.x
        let east = -smoothedForward.y
        let up = max(-1.0, min(1.0, smoothedForward.z))

        var az = atan2(east, north) * 180.0 / .pi
        if az < 0 { az += 360.0 }
        let alt = asin(up) * 180.0 / .pi

        // Calcular roll respecto a la vertical del mundo, preservando el valor previo cerca del cenit
        let worldUp = SIMD3<Double>(0, 0, 1)
        let rightCross = simd_cross(smoothedForward, worldUp)
        var computedRoll = orientation.rollRad
        if simd_length(rightCross) > 1e-4 {
            let camRightLevel = simd_normalize(rightCross)
            let camUpLevel = simd_normalize(simd_cross(camRightLevel, smoothedForward))
            let xComp = simd_dot(smoothedUp, camRightLevel)
            let yComp = simd_dot(smoothedUp, camUpLevel)
            computedRoll = atan2(-xComp, yComp)
        }

        orientation = OrientationState(azimuthDeg: az, altitudeDeg: alt, rollRad: computedRoll)
    }
}

extension MotionLocationManager: CLLocationManagerDelegate {
    nonisolated public func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor [weak self] in
            guard let self else { return }
            if status == .authorizedWhenInUse || status == .authorizedAlways {
                self.locationManager.startUpdatingLocation()
                if !self.isUsingTrueNorth,
                   CMMotionManager.availableAttitudeReferenceFrames().contains(.xTrueNorthZVertical) {
                    self.motionManager.stopDeviceMotionUpdates()
                    self.startMotion()
                }
            } else {
                self.hasGPSFix = false
            }
        }
    }

    nonisolated public func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latest = locations.last else { return }
        let lat = latest.coordinate.latitude
        let lon = latest.coordinate.longitude
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.latitudeDeg = lat
            self.longitudeDeg = lon
            self.hasGPSFix = true
            self.isUsingFallbackLocation = false
            self.locationSourceDescription = "GPS"
            UserDefaults.standard.set(lat, forKey: Self.lastLatKey)
            UserDefaults.standard.set(lon, forKey: Self.lastLonKey)
        }
    }

    nonisolated public func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Mantiene el último valor o el fallback offline predeterminado
    }
}
