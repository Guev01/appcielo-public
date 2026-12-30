import Foundation

public struct MeteorShowerEntry: Identifiable, Sendable, Hashable {
    public let id: String
    public let name: String
    public let spanishName: String
    public let radiantRAHours: Double
    public let radiantDecDeg: Double
    public let peakMonth: Int
    public let peakDay: Int
    public let activeStartDayOfYear: Int
    public let activeEndDayOfYear: Int
    public let zhr: Int
    public let velocityKmS: Double
    public let distanceDesc: String

    public init(
        id: String,
        name: String,
        spanishName: String,
        radiantRAHours: Double,
        radiantDecDeg: Double,
        peakMonth: Int,
        peakDay: Int,
        activeStartDayOfYear: Int,
        activeEndDayOfYear: Int,
        zhr: Int,
        velocityKmS: Double,
        distanceDesc: String
    ) {
        self.id = id
        self.name = name
        self.spanishName = spanishName
        self.radiantRAHours = radiantRAHours
        self.radiantDecDeg = radiantDecDeg
        self.peakMonth = peakMonth
        self.peakDay = peakDay
        self.activeStartDayOfYear = activeStartDayOfYear
        self.activeEndDayOfYear = activeEndDayOfYear
        self.zhr = zhr
        self.velocityKmS = velocityKmS
        self.distanceDesc = distanceDesc
    }

    public func isActive(on date: Date) -> Bool {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        let comps = calendar.dateComponents([.month, .day], from: date)
        guard let month = comps.month, let day = comps.day else {
            return false
        }
        let currentMD = month * 100 + day
        let startMD = Self.monthDayKey(fromNonLeapDayOfYear: activeStartDayOfYear, calendar: calendar)
        let endMD = Self.monthDayKey(fromNonLeapDayOfYear: activeEndDayOfYear, calendar: calendar)
        if startMD <= endMD {
            return currentMD >= startMD && currentMD <= endMD
        } else {
            return currentMD >= startMD || currentMD <= endMD
        }
    }

    private static func monthDayKey(fromNonLeapDayOfYear dayOfYear: Int, calendar: Calendar) -> Int {
        let clamped = max(1, min(365, dayOfYear))
        var refComponents = DateComponents()
        refComponents.year = 2025
        refComponents.month = 1
        refComponents.day = 1
        guard let jan1 = calendar.date(from: refComponents),
              let target = calendar.date(byAdding: .day, value: clamped - 1, to: jan1) else {
            return 101
        }
        let md = calendar.dateComponents([.month, .day], from: target)
        return (md.month ?? 1) * 100 + (md.day ?? 1)
    }
}

public enum MeteorShowerCatalog {
    public static let all: [MeteorShowerEntry] = [
        MeteorShowerEntry(
            id: "quadrantids",
            name: "Quadrantids",
            spanishName: "Cuadrántidas",
            radiantRAHours: 15.33,
            radiantDecDeg: 49.0,
            peakMonth: 1,
            peakDay: 3,
            activeStartDayOfYear: 362,
            activeEndDayOfYear: 12,
            zhr: 120,
            velocityKmS: 41.0,
            distanceDesc: "Atmósfera (~100 km)"
        ),
        MeteorShowerEntry(
            id: "lyrids",
            name: "Lyrids",
            spanishName: "Líridas",
            radiantRAHours: 18.07,
            radiantDecDeg: 34.0,
            peakMonth: 4,
            peakDay: 22,
            activeStartDayOfYear: 104,
            activeEndDayOfYear: 120,
            zhr: 18,
            velocityKmS: 49.0,
            distanceDesc: "Atmósfera (~100 km)"
        ),
        MeteorShowerEntry(
            id: "eta_aquariids",
            name: "Eta Aquariids",
            spanishName: "Eta Acuáridas",
            radiantRAHours: 22.53,
            radiantDecDeg: -1.0,
            peakMonth: 5,
            peakDay: 6,
            activeStartDayOfYear: 109,
            activeEndDayOfYear: 148,
            zhr: 50,
            velocityKmS: 66.0,
            distanceDesc: "Atmósfera (~100 km)"
        ),
        MeteorShowerEntry(
            id: "delta_aquariids",
            name: "Southern Delta Aquariids",
            spanishName: "Delta Acuáridas",
            radiantRAHours: 22.67,
            radiantDecDeg: -16.0,
            peakMonth: 7,
            peakDay: 30,
            activeStartDayOfYear: 193,
            activeEndDayOfYear: 235,
            zhr: 25,
            velocityKmS: 41.0,
            distanceDesc: "Atmósfera (~100 km)"
        ),
        MeteorShowerEntry(
            id: "perseids",
            name: "Perseids",
            spanishName: "Perseidas",
            radiantRAHours: 3.20,
            radiantDecDeg: 58.0,
            peakMonth: 8,
            peakDay: 12,
            activeStartDayOfYear: 198,
            activeEndDayOfYear: 236,
            zhr: 100,
            velocityKmS: 59.0,
            distanceDesc: "Atmósfera (~100 km)"
        ),
        MeteorShowerEntry(
            id: "orionids",
            name: "Orionids",
            spanishName: "Oriónidas",
            radiantRAHours: 6.33,
            radiantDecDeg: 16.0,
            peakMonth: 10,
            peakDay: 21,
            activeStartDayOfYear: 275,
            activeEndDayOfYear: 311,
            zhr: 20,
            velocityKmS: 66.0,
            distanceDesc: "Atmósfera (~100 km)"
        ),
        MeteorShowerEntry(
            id: "taurids",
            name: "Taurids",
            spanishName: "Táuridas",
            radiantRAHours: 3.47,
            radiantDecDeg: 14.0,
            peakMonth: 11,
            peakDay: 5,
            activeStartDayOfYear: 283,
            activeEndDayOfYear: 324,
            zhr: 10,
            velocityKmS: 27.0,
            distanceDesc: "Atmósfera (~100 km)"
        ),
        MeteorShowerEntry(
            id: "leonids",
            name: "Leonids",
            spanishName: "Leónidas",
            radiantRAHours: 10.13,
            radiantDecDeg: 22.0,
            peakMonth: 11,
            peakDay: 17,
            activeStartDayOfYear: 310,
            activeEndDayOfYear: 334,
            zhr: 15,
            velocityKmS: 71.0,
            distanceDesc: "Atmósfera (~100 km)"
        ),
        MeteorShowerEntry(
            id: "geminids",
            name: "Geminids",
            spanishName: "Gemínidas",
            radiantRAHours: 7.47,
            radiantDecDeg: 33.0,
            peakMonth: 12,
            peakDay: 14,
            activeStartDayOfYear: 338,
            activeEndDayOfYear: 354,
            zhr: 120,
            velocityKmS: 35.0,
            distanceDesc: "Atmósfera (~100 km)"
        ),
        MeteorShowerEntry(
            id: "ursids",
            name: "Ursids",
            spanishName: "Úrsidas",
            radiantRAHours: 14.47,
            radiantDecDeg: 76.0,
            peakMonth: 12,
            peakDay: 22,
            activeStartDayOfYear: 351,
            activeEndDayOfYear: 360,
            zhr: 10,
            velocityKmS: 33.0,
            distanceDesc: "Atmósfera (~100 km)"
        )
    ]

    public static func activeShowers(on date: Date) -> [MeteorShowerEntry] {
        all.filter { $0.isActive(on: date) }
    }
}
