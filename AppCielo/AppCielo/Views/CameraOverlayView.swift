import SwiftUI

public struct CameraOverlayView: View {
    @ObservedObject var viewModel: SkyViewModel

    private static let horizonCardinals: [(label: String, azimuth: Double)] = [
        ("N", 0), ("NE", 45), ("E", 90), ("SE", 135),
        ("S", 180), ("SO", 225), ("O", 270), ("NO", 315)
    ]

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_MX")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    private static let kmFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "es_MX")
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter
    }()

    public init(viewModel: SkyViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        let shouldAnimate = viewModel.showMeteorShowers && !viewModel.activeMeteorShowers.isEmpty
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !shouldAnimate)) { timeline in
            let pulsePhase = shouldAnimate
                ? timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 2.4) / 2.4
                : 0.0

            Canvas { context, size in
                guard size.width > 1, size.height > 1 else { return }

                drawHorizon(in: &context, size: size)

                if viewModel.showConstellations {
                    drawConstellations(in: &context, size: size)
                }

                if viewModel.showPlanets {
                    drawPlanets(in: &context, size: size)
                }

                if viewModel.showMoon, let moon = viewModel.moonInfo {
                    drawMoon(moon, in: &context, size: size)
                }

                if viewModel.showMeteorShowers {
                    drawMeteorShowers(in: &context, size: size, pulsePhase: pulsePhase)
                }

                drawReticle(in: &context, size: size)
            }
        }
    }

    // MARK: - Retícula central

    private func drawReticle(in context: inout GraphicsContext, size: CGSize) {
        let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
        let radius: CGFloat = 18
        let gap: CGFloat = 7
        let tick: CGFloat = 7
        let color = Color.white.opacity(0.45)

        let circleRect = CGRect(
            x: center.x - radius,
            y: center.y - radius,
            width: radius * 2,
            height: radius * 2
        )
        context.stroke(Path(ellipseIn: circleRect), with: .color(color), lineWidth: 1)

        var cross = Path()
        cross.move(to: CGPoint(x: center.x - gap - tick, y: center.y))
        cross.addLine(to: CGPoint(x: center.x - gap, y: center.y))
        cross.move(to: CGPoint(x: center.x + gap, y: center.y))
        cross.addLine(to: CGPoint(x: center.x + gap + tick, y: center.y))
        cross.move(to: CGPoint(x: center.x, y: center.y - gap - tick))
        cross.addLine(to: CGPoint(x: center.x, y: center.y - gap))
        cross.move(to: CGPoint(x: center.x, y: center.y + gap))
        cross.addLine(to: CGPoint(x: center.x, y: center.y + gap + tick))
        context.stroke(cross, with: .color(color), lineWidth: 1)

        let dotRect = CGRect(x: center.x - 1.5, y: center.y - 1.5, width: 3, height: 3)
        context.fill(Path(ellipseIn: dotRect), with: .color(Color.cyan.opacity(0.75)))
    }

    // MARK: - Línea de horizonte y puntos cardinales

    private func drawHorizon(in context: inout GraphicsContext, size: CGSize) {
        let stepDeg = 5.0
        var path = Path()
        var previousPoint: ProjectedPoint?

        for az in stride(from: 0.0, through: 360.0, by: stepDeg) {
            let projected = viewModel.project(HorizontalCoord(azimuthDeg: az, altitudeDeg: 0.0), in: size)
            if let prev = previousPoint, prev.isInFront, projected.isInFront {
                let dist = hypot(projected.point.x - prev.point.x, projected.point.y - prev.point.y)
                if dist < max(size.width, size.height) * 0.9 {
                    path.move(to: prev.point)
                    path.addLine(to: projected.point)
                }
            }
            previousPoint = projected
        }

        context.stroke(
            path,
            with: .color(Color.cyan.opacity(0.35)),
            style: StrokeStyle(lineWidth: 1, dash: [6, 5])
        )

        for cardinal in Self.horizonCardinals {
            let projected = viewModel.project(
                HorizontalCoord(azimuthDeg: cardinal.azimuth, altitudeDeg: 0.0),
                in: size
            )
            guard projected.isInFront, isNearScreen(projected.point, size: size, margin: 40) else { continue }

            let tickRect = CGRect(x: projected.point.x - 2, y: projected.point.y - 2, width: 4, height: 4)
            context.fill(Path(ellipseIn: tickRect), with: .color(Color.cyan.opacity(0.8)))

            let text = Text(cardinal.label)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(cardinal.label == "N" ? Color(red: 1.0, green: 0.45, blue: 0.35) : Color.cyan.opacity(0.9))

            drawShadowedText(
                text,
                at: CGPoint(x: projected.point.x, y: projected.point.y + 14),
                in: &context
            )
        }
    }

    // MARK: - Capa Constelaciones

    private func drawConstellations(in context: inout GraphicsContext, size: CGSize) {
        let selectedId = viewModel.selectedConstellation?.id

        for constellation in ConstellationCatalog.all {
            let isSelected = (constellation.id == selectedId)
            var starById: [String: (star: StarEntry, coord: HorizontalCoord, projected: ProjectedPoint)] = [:]
            var anyStarVisible = false

            for star in constellation.stars {
                let coord = viewModel.horizontalCoord(for: star)
                let projected = viewModel.project(coord, in: size)
                starById[star.id] = (star, coord, projected)
                if projected.isInFront && isNearScreen(projected.point, size: size, margin: 120) {
                    anyStarVisible = true
                }
            }

            guard anyStarVisible else { continue }

            // Líneas entre estrellas con clipping de plano cercano
            var linesPath = Path()
            for segment in constellation.segments {
                guard let from = starById[segment.fromId],
                      let to = starById[segment.toId] else {
                    continue
                }
                if let (p1, p2) = SkyProjector.projectSegment(
                    from: from.coord,
                    to: to.coord,
                    cameraAzimuthDeg: viewModel.calibratedAzimuthDeg,
                    cameraAltitudeDeg: viewModel.calibratedAltitudeDeg,
                    cameraRollRad: viewModel.motionLocationManager.rollRad,
                    horizontalFOVDeg: viewModel.cameraManager.horizontalFOVDeg,
                    verticalFOVDeg: viewModel.cameraManager.verticalFOVDeg,
                    viewSize: size
                ) {
                    linesPath.move(to: p1)
                    linesPath.addLine(to: p2)
                }
            }

            let lineColor = isSelected
                ? Color(red: 0.35, green: 0.95, blue: 0.78).opacity(0.95)
                : Color(red: 0.45, green: 0.78, blue: 1.0).opacity(0.55)
            let lineWidth: CGFloat = isSelected ? 2.2 : 1.15
            context.stroke(linesPath, with: .color(lineColor), lineWidth: lineWidth)

            // Puntos de estrellas (tamaño según magnitud)
            for (_, item) in starById {
                let projected = item.projected
                guard projected.isInFront, isNearScreen(projected.point, size: size, margin: 60) else { continue }

                let mag = item.star.magnitude
                let baseRadius = CGFloat(max(1.5, min(5.5, 4.8 - mag * 0.78)))
                let radius = isSelected ? baseRadius * 1.25 : baseRadius

                if mag < 1.5 || isSelected {
                    let glowRadius = radius * 2.2
                    let glowRect = CGRect(
                        x: projected.point.x - glowRadius,
                        y: projected.point.y - glowRadius,
                        width: glowRadius * 2,
                        height: glowRadius * 2
                    )
                    let glowColor = isSelected
                        ? Color(red: 0.35, green: 0.95, blue: 0.78).opacity(0.28)
                        : Color.white.opacity(0.20)
                    context.fill(Path(ellipseIn: glowRect), with: .color(glowColor))
                }

                let starRect = CGRect(
                    x: projected.point.x - radius,
                    y: projected.point.y - radius,
                    width: radius * 2,
                    height: radius * 2
                )
                context.fill(Path(ellipseIn: starRect), with: .color(.white))
            }

            // Nombre centrado en español
            let centerCoord = viewModel.horizontalCoord(for: constellation)
            let centerProj = viewModel.project(centerCoord, in: size)
            if centerProj.isInFront && isNearScreen(centerProj.point, size: size, margin: 90) {
                let label = Text(constellation.spanishName)
                    .font(.system(size: isSelected ? 14 : 12, weight: isSelected ? .bold : .semibold, design: .rounded))
                    .foregroundColor(isSelected ? Color(red: 0.45, green: 1.0, blue: 0.82) : Color.white.opacity(0.92))

                drawShadowedText(label, at: centerProj.point, in: &context)
            }
        }
    }

    // MARK: - Capa Planetas

    private func drawPlanets(in context: inout GraphicsContext, size: CGSize) {
        let selectedId = viewModel.selectedPlanet?.id

        for planetPos in viewModel.planetPositions {
            let proj = viewModel.project(planetPos.coord, in: size)
            guard proj.isInFront, isNearScreen(proj.point, size: size, margin: 90) else { continue }

            let planet = planetPos.planet
            let isSelected = (planet.id == selectedId)
            let planetColor = Color(red: planet.colorRed, green: planet.colorGreen, blue: planet.colorBlue)
            let baseRadius = CGFloat(max(4.5, min(9.0, 7.5 - planetPos.magnitude * 0.45)))
            let radius = isSelected ? baseRadius * 1.25 : baseRadius

            if isSelected {
                let haloRadius = radius * 2.4
                let haloRect = CGRect(
                    x: proj.point.x - haloRadius,
                    y: proj.point.y - haloRadius,
                    width: haloRadius * 2,
                    height: haloRadius * 2
                )
                context.stroke(
                    Path(ellipseIn: haloRect),
                    with: .color(Color.green.opacity(0.9)),
                    lineWidth: 2.0
                )
            }

            if planet.hasRings {
                let ringWidth = radius * 3.2
                let ringHeight = radius * 1.15
                let ringPath = Path(ellipseIn: CGRect(
                    x: -ringWidth * 0.5,
                    y: -ringHeight * 0.5,
                    width: ringWidth,
                    height: ringHeight
                ))
                var ringTransform = CGAffineTransform(translationX: proj.point.x, y: proj.point.y)
                ringTransform = ringTransform.rotated(by: -0.35)
                context.stroke(
                    ringPath.applying(ringTransform),
                    with: .color(planetColor.opacity(0.85)),
                    lineWidth: 1.5
                )
            }

            let discRect = CGRect(
                x: proj.point.x - radius,
                y: proj.point.y - radius,
                width: radius * 2,
                height: radius * 2
            )
            context.fill(Path(ellipseIn: discRect), with: .color(planetColor))
            context.stroke(Path(ellipseIn: discRect), with: .color(Color.white.opacity(0.65)), lineWidth: 0.8)

            let label = Text("\(planet.spanishName) • \(String(format: "%.1f UA", planetPos.distanceAU))")
                .font(.system(size: isSelected ? 12 : 11, weight: .bold, design: .rounded))
                .foregroundColor(isSelected ? Color(red: 0.45, green: 1.0, blue: 0.82) : planetColor.opacity(0.95))

            drawShadowedText(
                label,
                at: CGPoint(x: proj.point.x, y: proj.point.y + radius + 12),
                in: &context
            )
        }
    }

    // MARK: - Capa Luna

    private func drawMoon(_ moon: MoonInfo, in context: inout GraphicsContext, size: CGSize) {
        // Arco de trayectoria lunar (-4h a +12h)
        var trajectoryPath = Path()
        var previousProj: ProjectedPoint?

        for coord in moon.trajectory {
            let proj = viewModel.project(coord, in: size)
            if let prev = previousProj, prev.isInFront, proj.isInFront {
                let dist = hypot(proj.point.x - prev.point.x, proj.point.y - prev.point.y)
                if dist < max(size.width, size.height) * 0.9 {
                    trajectoryPath.move(to: prev.point)
                    trajectoryPath.addLine(to: proj.point)
                }
            }
            previousProj = proj
        }

        context.stroke(
            trajectoryPath,
            with: .color(Color(red: 1.0, green: 0.88, blue: 0.55).opacity(0.45)),
            style: StrokeStyle(lineWidth: 1.4, dash: [5, 5])
        )

        // Marcador de salida de la Luna en el horizonte
        if let riseAz = moon.moonriseAzimuthDeg {
            let riseProj = viewModel.project(HorizontalCoord(azimuthDeg: riseAz, altitudeDeg: 0.0), in: size)
            if riseProj.isInFront && isNearScreen(riseProj.point, size: size, margin: 80) {
                let markerRect = CGRect(x: riseProj.point.x - 5, y: riseProj.point.y - 5, width: 10, height: 10)
                context.stroke(
                    Path(ellipseIn: markerRect),
                    with: .color(Color(red: 1.0, green: 0.82, blue: 0.35)),
                    lineWidth: 1.6
                )

                let timeString = moon.moonriseTime.map { Self.timeFormatter.string(from: $0) } ?? "--:--"
                let riseLabel = Text("Salida Luna • \(timeString)")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(red: 1.0, green: 0.86, blue: 0.45))

                drawShadowedText(
                    riseLabel,
                    at: CGPoint(x: riseProj.point.x, y: riseProj.point.y - 16),
                    in: &context
                )
            }
        }

        // Disco lunar y etiqueta
        let moonCoord = HorizontalCoord(azimuthDeg: moon.azimuthDeg, altitudeDeg: moon.altitudeDeg)
        let moonProj = viewModel.project(moonCoord, in: size)
        guard moonProj.isInFront, isNearScreen(moonProj.point, size: size, margin: 90) else { return }

        let discRadius: CGFloat = 13
        let haloRadius: CGFloat = 22
        let haloRect = CGRect(
            x: moonProj.point.x - haloRadius,
            y: moonProj.point.y - haloRadius,
            width: haloRadius * 2,
            height: haloRadius * 2
        )
        context.fill(
            Path(ellipseIn: haloRect),
            with: .color(Color(red: 1.0, green: 0.92, blue: 0.65).opacity(0.18))
        )

        let discRect = CGRect(
            x: moonProj.point.x - discRadius,
            y: moonProj.point.y - discRadius,
            width: discRadius * 2,
            height: discRadius * 2
        )
        context.fill(Path(ellipseIn: discRect), with: .color(Color(red: 0.16, green: 0.18, blue: 0.24)))

        // Fase aproximada (porción iluminada)
        let illumination = max(0.0, min(1.0, moon.illuminationFraction))
        let litWidth = discRadius * 2 * CGFloat(illumination)
        let litRect = CGRect(
            x: moonProj.point.x + discRadius - litWidth,
            y: moonProj.point.y - discRadius,
            width: max(2, litWidth),
            height: discRadius * 2
        )
        var clippedContext = context
        clippedContext.clip(to: Path(ellipseIn: discRect))
        clippedContext.fill(
            Path(ellipseIn: litRect),
            with: .color(Color(red: 1.0, green: 0.95, blue: 0.78))
        )

        context.stroke(
            Path(ellipseIn: discRect),
            with: .color(Color(red: 1.0, green: 0.92, blue: 0.68).opacity(0.85)),
            lineWidth: 1.2
        )

        let pct = Int(round(illumination * 100.0))
        let kmInt = Int(round(moon.distanceKm))
        let kmFormatted = Self.kmFormatter.string(from: NSNumber(value: kmInt)) ?? "\(kmInt)"
        let label = Text("Luna • \(pct)% • \(kmFormatted) km")
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .foregroundColor(Color(red: 1.0, green: 0.94, blue: 0.75))

        drawShadowedText(
            label,
            at: CGPoint(x: moonProj.point.x, y: moonProj.point.y + discRadius + 14),
            in: &context
        )
    }

    // MARK: - Capa Lluvias de estrellas

    private func drawMeteorShowers(
        in context: inout GraphicsContext,
        size: CGSize,
        pulsePhase: Double
    ) {
        let pulseColor = Color(red: 0.72, green: 0.58, blue: 1.0)
        let selectedId = viewModel.selectedMeteorShower?.id

        for shower in viewModel.activeMeteorShowers {
            let coord = viewModel.horizontalCoord(for: shower)
            let proj = viewModel.project(coord, in: size)
            guard proj.isInFront, isNearScreen(proj.point, size: size, margin: 90) else { continue }
            let isSelected = (shower.id == selectedId)

            if isSelected {
                let haloRect = CGRect(
                    x: proj.point.x - 18,
                    y: proj.point.y - 18,
                    width: 36,
                    height: 36
                )
                context.stroke(Path(ellipseIn: haloRect), with: .color(.green.opacity(0.95)), lineWidth: 2)
            }

            // Círculo pulsante del radiante
            let ringRadius = CGFloat(10.0 + pulsePhase * 16.0)
            let ringAlpha = max(0.05, 0.75 * (1.0 - pulsePhase))
            let ringRect = CGRect(
                x: proj.point.x - ringRadius,
                y: proj.point.y - ringRadius,
                width: ringRadius * 2,
                height: ringRadius * 2
            )
            context.stroke(
                Path(ellipseIn: ringRect),
                with: .color((isSelected ? Color.green : pulseColor).opacity(ringAlpha)),
                lineWidth: isSelected ? 2.0 : 1.5
            )

            // Icono estelar del radiante (8 puntas)
            var burst = Path()
            for i in 0..<8 {
                let angle = Double(i) * (.pi / 4.0)
                let inner: CGFloat = 2.5
                let outer: CGFloat = (i % 2 == 0) ? 9.0 : 6.0
                burst.move(to: CGPoint(
                    x: proj.point.x + CGFloat(cos(angle)) * inner,
                    y: proj.point.y + CGFloat(sin(angle)) * inner
                ))
                burst.addLine(to: CGPoint(
                    x: proj.point.x + CGFloat(cos(angle)) * outer,
                    y: proj.point.y + CGFloat(sin(angle)) * outer
                ))
            }
            context.stroke(burst, with: .color(Color.white.opacity(0.95)), lineWidth: 1.3)

            let label = Text("\(shower.spanishName) • ZHR \(shower.zhr)")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundColor(isSelected ? .green : Color(red: 0.86, green: 0.78, blue: 1.0))

            drawShadowedText(
                label,
                at: CGPoint(x: proj.point.x, y: proj.point.y + 18),
                in: &context
            )
        }
    }

    private func drawShadowedText(_ text: Text, at point: CGPoint, in context: inout GraphicsContext) {
        context.drawLayer { layer in
            layer.addFilter(.shadow(color: .black.opacity(0.92), radius: 2.5, x: 0, y: 1))
            layer.draw(text, at: point, anchor: .center)
        }
    }

    private func isNearScreen(_ point: CGPoint, size: CGSize, margin: CGFloat) -> Bool {
        point.x >= -margin &&
        point.x <= size.width + margin &&
        point.y >= -margin &&
        point.y <= size.height + margin
    }
}
