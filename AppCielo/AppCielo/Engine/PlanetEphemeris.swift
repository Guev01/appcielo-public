import Foundation

public struct PlanetEntry: Identifiable, Sendable, Hashable {
    public let id: String
    public let name: String
    public let spanishName: String
    public let symbol: String
    public let colorRed: Double
    public let colorGreen: Double
    public let colorBlue: Double
    public let hasRings: Bool
    public let baseMagnitude: Double

    public var colorRGB: (Double, Double, Double) {
        (colorRed, colorGreen, colorBlue)
    }

    public init(
        id: String,
        name: String,
        spanishName: String,
        symbol: String,
        colorRed: Double,
        colorGreen: Double,
        colorBlue: Double,
        hasRings: Bool,
        baseMagnitude: Double
    ) {
        self.id = id
        self.name = name
        self.spanishName = spanishName
        self.symbol = symbol
        self.colorRed = colorRed
        self.colorGreen = colorGreen
        self.colorBlue = colorBlue
        self.hasRings = hasRings
        self.baseMagnitude = baseMagnitude
    }
}

public struct PlanetPosition: Identifiable, Sendable {
    public let id: String
    public let planet: PlanetEntry
    public let coord: HorizontalCoord
    public let raHours: Double
    public let decDeg: Double
    public let distanceAU: Double
    public let distanceKm: Double
    public let magnitude: Double

    public init(
        id: String,
        planet: PlanetEntry,
        coord: HorizontalCoord,
        raHours: Double,
        decDeg: Double,
        distanceAU: Double,
        distanceKm: Double,
        magnitude: Double
    ) {
        self.id = id
        self.planet = planet
        self.coord = coord
        self.raHours = raHours
        self.decDeg = decDeg
        self.distanceAU = distanceAU
        self.distanceKm = distanceKm
        self.magnitude = magnitude
    }
}

public enum PlanetEphemeris {
    private static let degToRad = Double.pi / 180.0
    private static let radToDeg = 180.0 / Double.pi
    private static let auToKm = 149_597_870.7

    private struct OrbitalElements {
        let a: Double
        let aDot: Double
        let e: Double
        let eDot: Double
        let i: Double
        let iDot: Double
        let l: Double
        let lDot: Double
        let omegaBar: Double
        let omegaBarDot: Double
        let omega: Double
        let omegaDot: Double
        let b: Double
        let c: Double
        let s: Double
        let f: Double

        init(
            a: Double, aDot: Double,
            e: Double, eDot: Double,
            i: Double, iDot: Double,
            l: Double, lDot: Double,
            omegaBar: Double, omegaBarDot: Double,
            omega: Double, omegaDot: Double,
            b: Double = 0, c: Double = 0, s: Double = 0, f: Double = 0
        ) {
            self.a = a
            self.aDot = aDot
            self.e = e
            self.eDot = eDot
            self.i = i
            self.iDot = iDot
            self.l = l
            self.lDot = lDot
            self.omegaBar = omegaBar
            self.omegaBarDot = omegaBarDot
            self.omega = omega
            self.omegaDot = omegaDot
            self.b = b
            self.c = c
            self.s = s
            self.f = f
        }
    }

    public static let all: [PlanetEntry] = [
        PlanetEntry(
            id: "mercury",
            name: "Mercury",
            spanishName: "Mercurio",
            symbol: "☿",
            colorRed: 0.78,
            colorGreen: 0.76,
            colorBlue: 0.74,
            hasRings: false,
            baseMagnitude: -0.42
        ),
        PlanetEntry(
            id: "venus",
            name: "Venus",
            spanishName: "Venus",
            symbol: "♀",
            colorRed: 1.00,
            colorGreen: 0.94,
            colorBlue: 0.76,
            hasRings: false,
            baseMagnitude: -4.40
        ),
        PlanetEntry(
            id: "mars",
            name: "Mars",
            spanishName: "Marte",
            symbol: "♂",
            colorRed: 0.96,
            colorGreen: 0.45,
            colorBlue: 0.30,
            hasRings: false,
            baseMagnitude: -1.52
        ),
        PlanetEntry(
            id: "jupiter",
            name: "Jupiter",
            spanishName: "Júpiter",
            symbol: "♃",
            colorRed: 0.95,
            colorGreen: 0.82,
            colorBlue: 0.65,
            hasRings: false,
            baseMagnitude: -2.70
        ),
        PlanetEntry(
            id: "saturn",
            name: "Saturn",
            spanishName: "Saturno",
            symbol: "♄",
            colorRed: 0.94,
            colorGreen: 0.85,
            colorBlue: 0.58,
            hasRings: true,
            baseMagnitude: 0.45
        ),
        PlanetEntry(
            id: "uranus",
            name: "Uranus",
            spanishName: "Urano",
            symbol: "♅",
            colorRed: 0.62,
            colorGreen: 0.88,
            colorBlue: 0.94,
            hasRings: false,
            baseMagnitude: 5.70
        ),
        PlanetEntry(
            id: "neptune",
            name: "Neptune",
            spanishName: "Neptuno",
            symbol: "♆",
            colorRed: 0.42,
            colorGreen: 0.62,
            colorBlue: 0.98,
            hasRings: false,
            baseMagnitude: 7.80
        )
    ]

    // JPL Standish J2000 Keplerian elements (valid 1800-2050 AD)
    private static let earthElements = OrbitalElements(
        a: 1.00000261, aDot: 0.00000562,
        e: 0.01671123, eDot: -0.00004392,
        i: -0.00001531, iDot: -0.01294668,
        l: 100.46457166, lDot: 35999.37244981,
        omegaBar: 102.93768193, omegaBarDot: 0.32327364,
        omega: 0.0, omegaDot: 0.0
    )

    private static let planetElements: [String: OrbitalElements] = [
        "mercury": OrbitalElements(
            a: 0.38709927, aDot: 0.00000037,
            e: 0.20563593, eDot: 0.00001906,
            i: 7.00497902, iDot: -0.00594749,
            l: 252.25032350, lDot: 149472.67411175,
            omegaBar: 77.45779628, omegaBarDot: 0.16047689,
            omega: 48.33076593, omegaDot: -0.12534081
        ),
        "venus": OrbitalElements(
            a: 0.72333566, aDot: 0.00000390,
            e: 0.00677672, eDot: -0.00004107,
            i: 3.39467605, iDot: -0.00078890,
            l: 181.97909950, lDot: 58517.81538729,
            omegaBar: 131.60246718, omegaBarDot: 0.00268329,
            omega: 76.67984255, omegaDot: -0.27769418
        ),
        "mars": OrbitalElements(
            a: 1.52371034, aDot: 0.00001847,
            e: 0.09339410, eDot: 0.00007882,
            i: 1.84969142, iDot: -0.00813131,
            l: -4.55343205, lDot: 19140.30268499,
            omegaBar: -23.94362959, omegaBarDot: 0.44441088,
            omega: 49.55953891, omegaDot: -0.29257343
        ),
        "jupiter": OrbitalElements(
            a: 5.20288700, aDot: -0.00011607,
            e: 0.04838624, eDot: -0.00013253,
            i: 1.30439695, iDot: -0.00183714,
            l: 34.39644051, lDot: 3034.74612775,
            omegaBar: 14.72847983, omegaBarDot: 0.21252668,
            omega: 100.47390909, omegaDot: 0.20469106,
            b: -0.00012452, c: 0.06064060, s: -0.35635438, f: 38.35125000
        ),
        "saturn": OrbitalElements(
            a: 9.53667594, aDot: -0.00125060,
            e: 0.05386179, eDot: -0.00050991,
            i: 2.48599187, iDot: 0.00193609,
            l: 49.95424423, lDot: 1222.49362201,
            omegaBar: 92.59887831, omegaBarDot: -0.41897216,
            omega: 113.66242448, omegaDot: -0.28867794,
            b: 0.00025899, c: -0.13434469, s: 0.87320147, f: 38.35125000
        ),
        "uranus": OrbitalElements(
            a: 19.18916464, aDot: -0.00196176,
            e: 0.04725744, eDot: -0.00004397,
            i: 0.77263783, iDot: -0.00242939,
            l: 313.23810451, lDot: 428.48202785,
            omegaBar: 170.95427630, omegaBarDot: 0.40805281,
            omega: 74.01692503, omegaDot: 0.04240589,
            b: 0.00058331, c: -0.97731848, s: 0.17689245, f: 7.67025000
        ),
        "neptune": OrbitalElements(
            a: 30.06992276, aDot: 0.00026291,
            e: 0.00859048, eDot: 0.00005105,
            i: 1.77004347, iDot: 0.00035372,
            l: -55.12002969, lDot: 218.45945325,
            omegaBar: 44.96476227, omegaBarDot: -0.32241464,
            omega: 131.78422574, omegaDot: -0.00508664,
            b: -0.00041348, c: 0.68346318, s: -0.10162547, f: 7.67025000
        )
    ]

    public static func computeAll(
        date: Date,
        latitudeDeg: Double,
        longitudeDeg: Double,
        context: AstronomyMath.HorizontalContext? = nil
    ) -> [PlanetPosition] {
        let jd = AstronomyMath.julianDate(from: date)
        let t = (jd - 2451545.0) / 36525.0
        let earth = heliocentricEcliptic(elements: earthElements, t: t)
        let earthR2 = earth.x * earth.x + earth.y * earth.y + earth.z * earth.z

        // J2000 obliquity of the ecliptic
        let epsRad = 23.43928 * degToRad
        let cosEps = cos(epsRad)
        let sinEps = sin(epsRad)

        let ctx = context ?? AstronomyMath.HorizontalContext(
            date: date,
            latitudeDeg: latitudeDeg,
            longitudeDeg: longitudeDeg
        )

        return all.compactMap { planet in
            guard let elem = planetElements[planet.id] else { return nil }
            let helio = heliocentricEcliptic(elements: elem, t: t)

            let xg = helio.x - earth.x
            let yg = helio.y - earth.y
            let zg = helio.z - earth.z

            let distanceAU = sqrt(xg * xg + yg * yg + zg * zg)
            let distanceKm = distanceAU * auToKm

            let xeq = xg
            let yeq = yg * cosEps - zg * sinEps
            let zeq = yg * sinEps + zg * cosEps

            let raHours = AstronomyMath.normalizeHours((atan2(yeq, xeq) * radToDeg) / 15.0)
            let decDeg = atan2(zeq, sqrt(xeq * xeq + yeq * yeq)) * radToDeg
            let horiz = ctx.transform(raHours: raHours, decDeg: decDeg)

            let r2 = helio.x * helio.x + helio.y * helio.y + helio.z * helio.z
            let r = sqrt(r2)
            let cosPhase = max(-1.0, min(1.0, (r2 + distanceAU * distanceAU - earthR2) / max(1e-9, 2.0 * r * distanceAU)))
            let phaseDeg = acos(cosPhase) * radToDeg
            let magnitude = apparentMagnitude(for: planet, r: r, delta: distanceAU, phaseDeg: phaseDeg)

            return PlanetPosition(
                id: planet.id,
                planet: planet,
                coord: horiz,
                raHours: raHours,
                decDeg: decDeg,
                distanceAU: distanceAU,
                distanceKm: distanceKm,
                magnitude: magnitude
            )
        }
    }

    private static func heliocentricEcliptic(
        elements: OrbitalElements,
        t: Double
    ) -> (x: Double, y: Double, z: Double) {
        let a = elements.a + elements.aDot * t
        let e = elements.e + elements.eDot * t
        let iRad = (elements.i + elements.iDot * t) * degToRad
        let l = elements.l + elements.lDot * t
        let omegaBar = elements.omegaBar + elements.omegaBarDot * t
        let omegaNode = elements.omega + elements.omegaDot * t

        let argPeriRad = (omegaBar - omegaNode) * degToRad
        let omegaNodeRad = omegaNode * degToRad

        var mDeg = l - omegaBar + elements.b * t * t
        if elements.f != 0.0 {
            let fTRad = (elements.f * t) * degToRad
            mDeg += elements.c * cos(fTRad) + elements.s * sin(fTRad)
        }
        mDeg = normalizeSignedDegrees(mDeg)
        let mRad = mDeg * degToRad

        // Solve Kepler's Equation M = E - e * sin(E) via Newton-Raphson
        var eccentricAnomaly = mRad + e * sin(mRad)
        for _ in 0..<8 {
            let delta = (eccentricAnomaly - e * sin(eccentricAnomaly) - mRad) / (1.0 - e * cos(eccentricAnomaly))
            eccentricAnomaly -= delta
            if abs(delta) < 1e-10 { break }
        }

        let xOrb = a * (cos(eccentricAnomaly) - e)
        let yOrb = a * sqrt(max(0.0, 1.0 - e * e)) * sin(eccentricAnomaly)

        let cosW = cos(argPeriRad)
        let sinW = sin(argPeriRad)
        let cosO = cos(omegaNodeRad)
        let sinO = sin(omegaNodeRad)
        let cosI = cos(iRad)
        let sinI = sin(iRad)

        let xEcl = (cosW * cosO - sinW * sinO * cosI) * xOrb + (-sinW * cosO - cosW * sinO * cosI) * yOrb
        let yEcl = (cosW * sinO + sinW * cosO * cosI) * xOrb + (-sinW * sinO + cosW * cosO * cosI) * yOrb
        let zEcl = (sinW * sinI) * xOrb + (cosW * sinI) * yOrb

        return (xEcl, yEcl, zEcl)
    }

    private static func normalizeSignedDegrees(_ degrees: Double) -> Double {
        var mod = degrees.truncatingRemainder(dividingBy: 360.0)
        if mod > 180.0 { mod -= 360.0 }
        if mod < -180.0 { mod += 360.0 }
        return mod
    }

    private static func apparentMagnitude(
        for planet: PlanetEntry,
        r: Double,
        delta: Double,
        phaseDeg: Double
    ) -> Double {
        let distTerm = 5.0 * log10(max(1e-6, r * delta))
        let p = phaseDeg / 100.0
        switch planet.id {
        case "mercury":
            return -0.60 + distTerm + 4.98 * p - 4.88 * p * p + 3.02 * p * p * p
        case "venus":
            return -4.47 + distTerm + 1.03 * p + 0.57 * p * p + 0.13 * p * p * p
        case "mars":
            return -1.52 + distTerm + 1.60 * p
        case "jupiter":
            return -9.40 + distTerm + 0.50 * p
        case "saturn":
            return -8.88 + distTerm + 0.44 * p
        case "uranus":
            return -7.19 + distTerm
        case "neptune":
            return -6.87 + distTerm
        default:
            return planet.baseMagnitude
        }
    }
}
