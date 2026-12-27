import CoreGraphics
import Foundation
import simd

public struct ProjectedPoint: Sendable {
    public let point: CGPoint
    public let isInFront: Bool
    public let isOnScreen: Bool
    public let angularDistanceDeg: Double
    public let screenAngleRad: Double

    public init(
        point: CGPoint,
        isInFront: Bool,
        isOnScreen: Bool,
        angularDistanceDeg: Double,
        screenAngleRad: Double
    ) {
        self.point = point
        self.isInFront = isInFront
        self.isOnScreen = isOnScreen
        self.angularDistanceDeg = angularDistanceDeg
        self.screenAngleRad = screenAngleRad
    }
}

public enum SkyProjector {
    private static let degToRad = Double.pi / 180.0
    private static let radToDeg = 180.0 / Double.pi

    public static func project(
        azimuthDeg: Double,
        altitudeDeg: Double,
        cameraAzimuthDeg: Double,
        cameraAltitudeDeg: Double,
        cameraRollRad: Double = 0.0,
        horizontalFOVDeg: Double,
        verticalFOVDeg: Double,
        viewSize: CGSize
    ) -> ProjectedPoint {
        let az = azimuthDeg * degToRad
        let alt = altitudeDeg * degToRad
        let targetDir = SIMD3<Double>(
            cos(alt) * sin(az),
            cos(alt) * cos(az),
            sin(alt)
        )

        let camAz = cameraAzimuthDeg * degToRad
        let camAlt = cameraAltitudeDeg * degToRad
        let forward = SIMD3<Double>(
            cos(camAlt) * sin(camAz),
            cos(camAlt) * cos(camAz),
            sin(camAlt)
        )

        // Exact horizontal right vector without zenith gimbal singularity.
        let baseRight = SIMD3<Double>(cos(camAz), -sin(camAz), 0.0)
        let baseUp = simd_cross(baseRight, forward)

        let cosRoll = cos(cameraRollRad)
        let sinRoll = sin(cameraRollRad)
        let right = baseRight * cosRoll + baseUp * sinRoll
        let up = -baseRight * sinRoll + baseUp * cosRoll

        let cx = simd_dot(targetDir, right)
        let cy = simd_dot(targetDir, up)
        let cz = simd_dot(targetDir, forward)

        let angularDistanceDeg = acos(max(-1.0, min(1.0, cz))) * radToDeg
        let screenAngleRad: Double
        if abs(cx) < 1e-9 && abs(cy) < 1e-9 {
            screenAngleRad = 0.0
        } else {
            screenAngleRad = atan2(-cy, cx)
        }

        let safeHFOV = max(1.0, min(175.0, horizontalFOVDeg))
        let safeVFOV = max(1.0, min(175.0, verticalFOVDeg))
        let tanHalfH = tan((safeHFOV * degToRad) * 0.5)
        let tanHalfV = tan((safeVFOV * degToRad) * 0.5)

        guard cz > 0.001 else {
            let farRadius = max(viewSize.width, viewSize.height) * 2.0
            let fallbackPoint = CGPoint(
                x: viewSize.width * 0.5 + cos(screenAngleRad) * farRadius,
                y: viewSize.height * 0.5 + sin(screenAngleRad) * farRadius
            )
            return ProjectedPoint(
                point: fallbackPoint,
                isInFront: false,
                isOnScreen: false,
                angularDistanceDeg: angularDistanceDeg,
                screenAngleRad: screenAngleRad
            )
        }

        let ndcX = (cx / cz) / tanHalfH
        let ndcY = (-cy / cz) / tanHalfV
        let screenX = (ndcX * 0.5 + 0.5) * viewSize.width
        let screenY = (ndcY * 0.5 + 0.5) * viewSize.height
        let isOnScreen = abs(ndcX) <= 1.0 && abs(ndcY) <= 1.0

        return ProjectedPoint(
            point: CGPoint(x: screenX, y: screenY),
            isInFront: true,
            isOnScreen: isOnScreen,
            angularDistanceDeg: angularDistanceDeg,
            screenAngleRad: screenAngleRad
        )
    }

    public static func projectSegment(
        from start: HorizontalCoord,
        to end: HorizontalCoord,
        cameraAzimuthDeg: Double,
        cameraAltitudeDeg: Double,
        cameraRollRad: Double = 0.0,
        horizontalFOVDeg: Double,
        verticalFOVDeg: Double,
        viewSize: CGSize
    ) -> (CGPoint, CGPoint)? {
        let camAz = cameraAzimuthDeg * degToRad
        let camAlt = cameraAltitudeDeg * degToRad
        let forward = SIMD3<Double>(
            cos(camAlt) * sin(camAz),
            cos(camAlt) * cos(camAz),
            sin(camAlt)
        )

        let baseRight = SIMD3<Double>(cos(camAz), -sin(camAz), 0.0)
        let baseUp = simd_cross(baseRight, forward)

        let cosRoll = cos(cameraRollRad)
        let sinRoll = sin(cameraRollRad)
        let right = baseRight * cosRoll + baseUp * sinRoll
        let up = -baseRight * sinRoll + baseUp * cosRoll

        func toCamSpace(_ coord: HorizontalCoord) -> SIMD3<Double> {
            let az = coord.azimuthDeg * degToRad
            let alt = coord.altitudeDeg * degToRad
            let dir = SIMD3<Double>(
                cos(alt) * sin(az),
                cos(alt) * cos(az),
                sin(alt)
            )
            return SIMD3<Double>(
                simd_dot(dir, right),
                simd_dot(dir, up),
                simd_dot(dir, forward)
            )
        }

        var c1 = toCamSpace(start)
        var c2 = toCamSpace(end)
        let nearZ = 0.01

        if c1.z <= nearZ && c2.z <= nearZ {
            return nil
        }

        if c1.z < nearZ {
            let t = (nearZ - c1.z) / (c2.z - c1.z)
            c1 = c1 + (c2 - c1) * t
            c1.z = nearZ
        } else if c2.z < nearZ {
            let t = (nearZ - c2.z) / (c1.z - c2.z)
            c2 = c2 + (c1 - c2) * t
            c2.z = nearZ
        }

        let safeHFOV = max(1.0, min(175.0, horizontalFOVDeg))
        let safeVFOV = max(1.0, min(175.0, verticalFOVDeg))
        let tanHalfH = tan((safeHFOV * degToRad) * 0.5)
        let tanHalfV = tan((safeVFOV * degToRad) * 0.5)

        func toScreen(_ c: SIMD3<Double>) -> CGPoint {
            let ndcX = (c.x / c.z) / tanHalfH
            let ndcY = (-c.y / c.z) / tanHalfV
            return CGPoint(
                x: (ndcX * 0.5 + 0.5) * viewSize.width,
                y: (ndcY * 0.5 + 0.5) * viewSize.height
            )
        }

        return (toScreen(c1), toScreen(c2))
    }

    public static func project(
        _ coord: HorizontalCoord,
        cameraAzimuthDeg: Double,
        cameraAltitudeDeg: Double,
        cameraRollRad: Double = 0.0,
        horizontalFOVDeg: Double,
        verticalFOVDeg: Double,
        viewSize: CGSize
    ) -> ProjectedPoint {
        project(
            azimuthDeg: coord.azimuthDeg,
            altitudeDeg: coord.altitudeDeg,
            cameraAzimuthDeg: cameraAzimuthDeg,
            cameraAltitudeDeg: cameraAltitudeDeg,
            cameraRollRad: cameraRollRad,
            horizontalFOVDeg: horizontalFOVDeg,
            verticalFOVDeg: verticalFOVDeg,
            viewSize: viewSize
        )
    }
}
