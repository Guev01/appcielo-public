import Foundation

public struct StarEntry: Identifiable, Sendable, Hashable {
    public let id: String
    public let name: String
    public let spanishName: String
    public let raHours: Double
    public let decDeg: Double
    public let magnitude: Double
    public let distanceLightYears: Double

    public init(
        id: String,
        name: String,
        spanishName: String,
        raHours: Double,
        decDeg: Double,
        magnitude: Double,
        distanceLightYears: Double
    ) {
        self.id = id
        self.name = name
        self.spanishName = spanishName
        self.raHours = raHours
        self.decDeg = decDeg
        self.magnitude = magnitude
        self.distanceLightYears = distanceLightYears
    }
}

public enum StarCatalog {
    public static let allStars: [StarEntry] = {
        var seen = Set<String>()
        var result: [StarEntry] = []
        for constellation in ConstellationCatalog.all {
            for star in constellation.stars where seen.insert(star.id).inserted {
                result.append(star)
            }
        }
        return result
    }()

    public static func star(withId id: String) -> StarEntry? {
        for constellation in ConstellationCatalog.all {
            if let found = constellation.stars.first(where: { $0.id == id }) {
                return found
            }
        }
        return nil
    }
}
