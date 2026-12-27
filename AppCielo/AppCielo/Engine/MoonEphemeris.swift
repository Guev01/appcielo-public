import Foundation

public struct MoonInfo: Sendable {
    public let azimuthDeg: Double
    public let altitudeDeg: Double
    public let distanceKm: Double
    public let illuminationFraction: Double
    public let phaseName: String
    public let moonriseAzimuthDeg: Double?
    public let moonriseTime: Date?
    public let trajectory: [HorizontalCoord]

    public init(
        azimuthDeg: Double,
        altitudeDeg: Double,
        distanceKm: Double,
        illuminationFraction: Double,
        phaseName: String,
        moonriseAzimuthDeg: Double?,
        moonriseTime: Date?,
        trajectory: [HorizontalCoord]
    ) {
        self.azimuthDeg = azimuthDeg
        self.altitudeDeg = altitudeDeg
        self.distanceKm = distanceKm
        self.illuminationFraction = illuminationFraction
        self.phaseName = phaseName
        self.moonriseAzimuthDeg = moonriseAzimuthDeg
        self.moonriseTime = moonriseTime
        self.trajectory = trajectory
    }
}

public enum MoonEphemeris {
    private static let degToRad = Double.pi / 180.0
    private static let radToDeg = 180.0 / Double.pi

    public static func computePosition(
        date: Date,
        latitudeDeg: Double,
        longitudeDeg: Double
    ) -> (azimuthDeg: Double, altitudeDeg: Double, distanceKm: Double, illuminationFraction: Double, phaseName: String) {
        let state = moonState(date: date)
        let current = topocentricHorizontal(
            raHours: state.raHours,
            decDeg: state.decDeg,
            distanceKm: state.distanceKm,
            latitudeDeg: latitudeDeg,
            longitudeDeg: longitudeDeg,
            date: date
        )
        return (
            azimuthDeg: current.azimuthDeg,
            altitudeDeg: current.altitudeDeg,
            distanceKm: state.distanceKm,
            illuminationFraction: state.illuminationFraction,
            phaseName: phaseNameSpanish(forElongationDeg: state.trueElongationDeg)
        )
    }

    public static func compute(
        date: Date,
        latitudeDeg: Double,
        longitudeDeg: Double
    ) -> MoonInfo {
        let state = moonState(date: date)
        let current = topocentricHorizontal(
            raHours: state.raHours,
            decDeg: state.decDeg,
            distanceKm: state.distanceKm,
            latitudeDeg: latitudeDeg,
            longitudeDeg: longitudeDeg,
            date: date
        )

        var trajectory: [HorizontalCoord] = []
        trajectory.reserveCapacity(33)
        for stepMinutes in stride(from: -240, through: 720, by: 30) {
            let sampleDate = date.addingTimeInterval(TimeInterval(stepMinutes * 60))
            let sampleState = moonState(date: sampleDate)
            let sampleHoriz = topocentricHorizontal(
                raHours: sampleState.raHours,
                decDeg: sampleState.decDeg,
                distanceKm: sampleState.distanceKm,
                latitudeDeg: latitudeDeg,
                longitudeDeg: longitudeDeg,
                date: sampleDate
            )
            trajectory.append(sampleHoriz)
        }

        let moonrise = findNextMoonrise(
            from: date,
            latitudeDeg: latitudeDeg,
            longitudeDeg: longitudeDeg
        )

        return MoonInfo(
            azimuthDeg: current.azimuthDeg,
            altitudeDeg: current.altitudeDeg,
            distanceKm: state.distanceKm,
            illuminationFraction: state.illuminationFraction,
            phaseName: phaseNameSpanish(forElongationDeg: state.trueElongationDeg),
            moonriseAzimuthDeg: moonrise?.azimuthDeg,
            moonriseTime: moonrise?.time,
            trajectory: trajectory
        )
    }

    private struct MoonState {
        let raHours: Double
        let decDeg: Double
        let distanceKm: Double
        let illuminationFraction: Double
        let trueElongationDeg: Double
    }

    private static func moonState(date: Date) -> MoonState {
        let jd = AstronomyMath.julianDate(from: date)
        let t = (jd - 2451545.0) / 36525.0
        let t2 = t * t
        let t3 = t2 * t
        let t4 = t3 * t

        // Meeus Ch. 47 fundamental arguments (degrees)
        let lPrime = AstronomyMath.normalizeDegrees(
            218.3164477 + 481267.88123421 * t - 0.0015786 * t2 + t3 / 538841.0 - t4 / 65194000.0
        )
        let d = AstronomyMath.normalizeDegrees(
            297.8501921 + 445267.1114034 * t - 0.0018819 * t2 + t3 / 545868.0 - t4 / 113065000.0
        )
        let mSun = AstronomyMath.normalizeDegrees(
            357.5291092 + 35999.0502909 * t - 0.0001536 * t2 + t3 / 24490000.0
        )
        let mMoon = AstronomyMath.normalizeDegrees(
            134.9633964 + 477198.8675055 * t + 0.0087414 * t2 + t3 / 69699.0 - t4 / 14712000.0
        )
        let f = AstronomyMath.normalizeDegrees(
            93.2720950 + 483202.0175233 * t - 0.0036539 * t2 - t3 / 3526000.0 + t4 / 863310000.0
        )

        let e = 1.0 - 0.002516 * t - 0.0000074 * t2

        let dRad = d * degToRad
        let mSunRad = mSun * degToRad
        let mMoonRad = mMoon * degToRad
        let fRad = f * degToRad

        // Principal periodic terms for longitude (0.000001 deg) and distance (0.001 km)
        let sumL =
            6288774.0 * sin(mMoonRad)
            + 1274027.0 * sin(2.0 * dRad - mMoonRad)
            + 658314.0 * sin(2.0 * dRad)
            + 213618.0 * sin(2.0 * mMoonRad)
            - 185116.0 * e * sin(mSunRad)
            - 114332.0 * sin(2.0 * fRad)
            + 58793.0 * sin(2.0 * dRad - 2.0 * mMoonRad)
            + 57066.0 * e * sin(2.0 * dRad - mSunRad - mMoonRad)
            + 53322.0 * sin(2.0 * dRad + mMoonRad)
            + 45758.0 * e * sin(2.0 * dRad - mSunRad)
            - 40923.0 * e * sin(mSunRad - mMoonRad)
            - 34720.0 * sin(dRad)
            - 30383.0 * e * sin(mSunRad + mMoonRad)
            + 15327.0 * sin(2.0 * dRad - 2.0 * fRad)
            - 12528.0 * sin(mMoonRad + 2.0 * fRad)
            + 10980.0 * sin(mMoonRad - 2.0 * fRad)
            + 10675.0 * sin(4.0 * dRad - mMoonRad)
            + 10034.0 * sin(3.0 * mMoonRad)

        let sumR =
            -20905355.0 * cos(mMoonRad)
            - 3699111.0 * cos(2.0 * dRad - mMoonRad)
            - 2955968.0 * cos(2.0 * dRad)
            - 569925.0 * cos(2.0 * mMoonRad)
            + 48888.0 * e * cos(mSunRad)
            - 3149.0 * cos(2.0 * fRad)
            + 246158.0 * cos(2.0 * dRad - 2.0 * mMoonRad)
            - 152138.0 * e * cos(2.0 * dRad - mSunRad - mMoonRad)
            - 170733.0 * cos(2.0 * dRad + mMoonRad)
            - 204586.0 * e * cos(2.0 * dRad - mSunRad)
            - 129620.0 * e * cos(mSunRad - mMoonRad)
            + 108743.0 * cos(dRad)
            + 104755.0 * e * cos(mSunRad + mMoonRad)

        let sumB =
            5128122.0 * sin(fRad)
            + 280602.0 * sin(mMoonRad + fRad)
            + 277693.0 * sin(mMoonRad - fRad)
            + 173237.0 * sin(2.0 * dRad - fRad)
            + 55413.0 * sin(2.0 * dRad - mMoonRad + fRad)
            + 46271.0 * sin(2.0 * dRad - mMoonRad - fRad)
            + 32573.0 * sin(2.0 * dRad + fRad)
            + 17198.0 * sin(2.0 * mMoonRad + fRad)
            + 9266.0 * sin(2.0 * dRad + mMoonRad - fRad)
            + 8822.0 * sin(2.0 * mMoonRad - fRad)

        let lambdaDeg = AstronomyMath.normalizeDegrees(lPrime + sumL / 1_000_000.0)
        let betaDeg = sumB / 1_000_000.0
        let distanceKm = 385000.56 + sumR / 1_000.0

        let epsilonRad = (23.439291 - 0.0130042 * t) * degToRad
        let lambdaRad = lambdaDeg * degToRad
        let betaRad = betaDeg * degToRad

        let sinDec = sin(betaRad) * cos(epsilonRad) + cos(betaRad) * sin(epsilonRad) * sin(lambdaRad)
        let decRad = asin(max(-1.0, min(1.0, sinDec)))
        let raRad = atan2(
            sin(lambdaRad) * cos(epsilonRad) - tan(betaRad) * sin(epsilonRad),
            cos(lambdaRad)
        )
        let raHours = AstronomyMath.normalizeHours((raRad * radToDeg) / 15.0)

        // Sun apparent ecliptic longitude (Meeus Ch. 25) for accurate illumination
        let l0 = AstronomyMath.normalizeDegrees(280.46646 + 36000.76983 * t + 0.0003032 * t2)
        let sunC = (1.914602 - 0.004817 * t - 0.000014 * t2) * sin(mSunRad)
            + (0.019993 - 0.000101 * t) * sin(2.0 * mSunRad)
            + 0.000289 * sin(3.0 * mSunRad)
        let sunLambdaDeg = AstronomyMath.normalizeDegrees(l0 + sunC)
        let sunLambdaRad = sunLambdaDeg * degToRad
        let sunDistKm = 149_597_870.7 * (1.00014 - 0.01671 * cos(mSunRad) - 0.00014 * cos(2.0 * mSunRad))

        let cosPsi = max(-1.0, min(1.0, cos(betaRad) * cos(lambdaRad - sunLambdaRad)))
        let psi = acos(cosPsi)
        let phaseAngleRad = atan2(sunDistKm * sin(psi), distanceKm - sunDistKm * cos(psi))
        let illumination = max(0.0, min(1.0, (1.0 + cos(phaseAngleRad)) * 0.5))
        let trueElongationDeg = AstronomyMath.normalizeDegrees(lambdaDeg - sunLambdaDeg)

        return MoonState(
            raHours: raHours,
            decDeg: decRad * radToDeg,
            distanceKm: distanceKm,
            illuminationFraction: illumination,
            trueElongationDeg: trueElongationDeg
        )
    }

    private static func topocentricHorizontal(
        raHours: Double,
        decDeg: Double,
        distanceKm: Double,
        latitudeDeg: Double,
        longitudeDeg: Double,
        date: Date
    ) -> HorizontalCoord {
        let geo = AstronomyMath.equatorialToHorizontal(
            raHours: raHours,
            decDeg: decDeg,
            latitudeDeg: latitudeDeg,
            longitudeDeg: longitudeDeg,
            date: date
        )
        // Diurnal parallax correction (~0.95° at horizon)
        let earthRadiusKm = 6378.14
        let parallaxDeg = asin(min(1.0, earthRadiusKm / max(earthRadiusKm, distanceKm))) * radToDeg
        let altCorrected = geo.altitudeDeg - parallaxDeg * cos(geo.altitudeDeg * degToRad)
        return HorizontalCoord(azimuthDeg: geo.azimuthDeg, altitudeDeg: altCorrected)
    }

    private static func phaseNameSpanish(forElongationDeg elongationDeg: Double) -> String {
        let angle = AstronomyMath.normalizeDegrees(elongationDeg)
        switch angle {
        case 0..<22.5, 337.5...360.0:
            return "Luna Nueva"
        case 22.5..<67.5:
            return "Luna Creciente"
        case 67.5..<112.5:
            return "Cuarto Creciente"
        case 112.5..<157.5:
            return "Gibosa Creciente"
        case 157.5..<202.5:
            return "Luna Llena"
        case 202.5..<247.5:
            return "Gibosa Menguante"
        case 247.5..<292.5:
            return "Cuarto Menguante"
        default:
            return "Luna Menguante"
        }
    }

    private static func findNextMoonrise(
        from startDate: Date,
        latitudeDeg: Double,
        longitudeDeg: Double
    ) -> (time: Date, azimuthDeg: Double)? {
        let stepSeconds: TimeInterval = 600 // 10 min
        let totalSteps = 168 // 28 hours

        var prevDate = startDate
        let prevState = moonState(date: prevDate)
        var prevAlt = topocentricHorizontal(
            raHours: prevState.raHours,
            decDeg: prevState.decDeg,
            distanceKm: prevState.distanceKm,
            latitudeDeg: latitudeDeg,
            longitudeDeg: longitudeDeg,
            date: prevDate
        ).altitudeDeg

        // Standard atmospheric refraction (-34') + lunar semidiameter (-16') = -0.833°
        let horizonThresholdDeg = -0.833
        for step in 1...totalSteps {
            let currDate = startDate.addingTimeInterval(Double(step) * stepSeconds)
            let currState = moonState(date: currDate)
            let currHoriz = topocentricHorizontal(
                raHours: currState.raHours,
                decDeg: currState.decDeg,
                distanceKm: currState.distanceKm,
                latitudeDeg: latitudeDeg,
                longitudeDeg: longitudeDeg,
                date: currDate
            )
            if prevAlt <= horizonThresholdDeg && currHoriz.altitudeDeg > horizonThresholdDeg {
                var low = prevDate
                var high = currDate
                for _ in 0..<10 {
                    let mid = Date(timeIntervalSince1970: (low.timeIntervalSince1970 + high.timeIntervalSince1970) * 0.5)
                    let midState = moonState(date: mid)
                    let midHoriz = topocentricHorizontal(
                        raHours: midState.raHours,
                        decDeg: midState.decDeg,
                        distanceKm: midState.distanceKm,
                        latitudeDeg: latitudeDeg,
                        longitudeDeg: longitudeDeg,
                        date: mid
                    )
                    if midHoriz.altitudeDeg > horizonThresholdDeg {
                        high = mid
                    } else {
                        low = mid
                    }
                }
                let finalState = moonState(date: high)
                let finalHoriz = topocentricHorizontal(
                    raHours: finalState.raHours,
                    decDeg: finalState.decDeg,
                    distanceKm: finalState.distanceKm,
                    latitudeDeg: latitudeDeg,
                    longitudeDeg: longitudeDeg,
                    date: high
                )
                return (high, finalHoriz.azimuthDeg)
            }
            prevDate = currDate
            prevAlt = currHoriz.altitudeDeg
        }
        return nil
    }
}
