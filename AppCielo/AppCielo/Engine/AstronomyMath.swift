import Foundation

public struct EquatorialCoord: Sendable, Hashable {
    public let raHours: Double
    public let decDeg: Double

    public init(raHours: Double, decDeg: Double) {
        self.raHours = raHours
        self.decDeg = decDeg
    }
}

public struct HorizontalCoord: Sendable, Hashable {
    public let azimuthDeg: Double
    public let altitudeDeg: Double

    public init(azimuthDeg: Double, altitudeDeg: Double) {
        self.azimuthDeg = azimuthDeg
        self.altitudeDeg = altitudeDeg
    }
}

public enum AstronomyMath {
    private static let degToRad = Double.pi / 180.0
    private static let radToDeg = 180.0 / Double.pi
    private static let cardinals = ["N", "NE", "E", "SE", "S", "SO", "O", "NO"]

    public struct HorizontalContext: Sendable {
        public let lstHours: Double
        public let sinLat: Double
        public let cosLat: Double

        public init(date: Date, latitudeDeg: Double, longitudeDeg: Double) {
            self.lstHours = AstronomyMath.localSiderealTimeHours(date: date, longitudeDeg: longitudeDeg)
            let latRad = latitudeDeg * AstronomyMath.degToRad
            self.sinLat = sin(latRad)
            self.cosLat = cos(latRad)
        }

        public func transform(raHours: Double, decDeg: Double) -> HorizontalCoord {
            let hourAngleRad = (lstHours - raHours) * 15.0 * AstronomyMath.degToRad
            let decRad = decDeg * AstronomyMath.degToRad
            let sinDec = sin(decRad)
            let cosDec = cos(decRad)
            let cosHA = cos(hourAngleRad)

            let sinAlt = sinDec * sinLat + cosDec * cosLat * cosHA
            let altRad = asin(max(-1.0, min(1.0, sinAlt)))

            let y = -sin(hourAngleRad) * cosDec
            let x = sinDec * cosLat - cosDec * sinLat * cosHA
            let azDeg = AstronomyMath.normalizeDegrees(atan2(y, x) * AstronomyMath.radToDeg)

            return HorizontalCoord(azimuthDeg: azDeg, altitudeDeg: altRad * AstronomyMath.radToDeg)
        }
    }

    public static func normalizeDegrees(_ degrees: Double) -> Double {
        let mod = degrees.truncatingRemainder(dividingBy: 360.0)
        return mod < 0 ? mod + 360.0 : mod
    }

    public static func normalizeHours(_ hours: Double) -> Double {
        let mod = hours.truncatingRemainder(dividingBy: 24.0)
        return mod < 0 ? mod + 24.0 : mod
    }

    public static func julianDate(from date: Date) -> Double {
        date.timeIntervalSince1970 / 86400.0 + 2440587.5
    }

    public static func localSiderealTimeHours(date: Date, longitudeDeg: Double) -> Double {
        let jd = julianDate(from: date)
        let d = jd - 2451545.0
        let t = d / 36525.0
        let gmstDeg = 280.46061837
            + 360.98564736629 * d
            + 0.000387933 * t * t
            - (t * t * t) / 38710000.0
        let lstDeg = normalizeDegrees(gmstDeg + longitudeDeg)
        return lstDeg / 15.0
    }

    public static func equatorialToHorizontal(
        raHours: Double,
        decDeg: Double,
        latitudeDeg: Double,
        longitudeDeg: Double,
        date: Date
    ) -> HorizontalCoord {
        let lstHours = localSiderealTimeHours(date: date, longitudeDeg: longitudeDeg)
        let hourAngleRad = (lstHours - raHours) * 15.0 * degToRad
        let decRad = decDeg * degToRad
        let latRad = latitudeDeg * degToRad

        let sinAlt = sin(decRad) * sin(latRad) + cos(decRad) * cos(latRad) * cos(hourAngleRad)
        let altRad = asin(max(-1.0, min(1.0, sinAlt)))

        let y = -sin(hourAngleRad) * cos(decRad)
        let x = sin(decRad) * cos(latRad) - cos(decRad) * sin(latRad) * cos(hourAngleRad)
        let azDeg = normalizeDegrees(atan2(y, x) * radToDeg)

        return HorizontalCoord(azimuthDeg: azDeg, altitudeDeg: altRad * radToDeg)
    }

    public static func equatorialToHorizontal(
        _ coord: EquatorialCoord,
        latitudeDeg: Double,
        longitudeDeg: Double,
        date: Date
    ) -> HorizontalCoord {
        equatorialToHorizontal(
            raHours: coord.raHours,
            decDeg: coord.decDeg,
            latitudeDeg: latitudeDeg,
            longitudeDeg: longitudeDeg,
            date: date
        )
    }

    public static func angularSeparationDeg(_ a: HorizontalCoord, _ b: HorizontalCoord) -> Double {
        let alt1 = a.altitudeDeg * degToRad
        let az1 = a.azimuthDeg * degToRad
        let alt2 = b.altitudeDeg * degToRad
        let az2 = b.azimuthDeg * degToRad

        let cosSep = sin(alt1) * sin(alt2) + cos(alt1) * cos(alt2) * cos(az1 - az2)
        return acos(max(-1.0, min(1.0, cosSep))) * radToDeg
    }

    public static func cardinalDirection(for azimuthDeg: Double) -> String {
        let normalized = normalizeDegrees(azimuthDeg)
        let index = Int((normalized + 22.5) / 45.0) % 8
        return cardinals[index]
    }
}

public func julianDate(from date: Date) -> Double {
    AstronomyMath.julianDate(from: date)
}

public func localSiderealTimeHours(date: Date, longitudeDeg: Double) -> Double {
    AstronomyMath.localSiderealTimeHours(date: date, longitudeDeg: longitudeDeg)
}

public func equatorialToHorizontal(
    raHours: Double,
    decDeg: Double,
    latitudeDeg: Double,
    longitudeDeg: Double,
    date: Date
) -> HorizontalCoord {
    AstronomyMath.equatorialToHorizontal(
        raHours: raHours,
        decDeg: decDeg,
        latitudeDeg: latitudeDeg,
        longitudeDeg: longitudeDeg,
        date: date
    )
}

public func angularSeparationDeg(_ a: HorizontalCoord, _ b: HorizontalCoord) -> Double {
    AstronomyMath.angularSeparationDeg(a, b)
}

public func cardinalDirection(for azimuthDeg: Double) -> String {
    AstronomyMath.cardinalDirection(for: azimuthDeg)
}
