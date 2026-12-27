import SwiftUI

public struct SkyHUDView: View {
    @ObservedObject var viewModel: SkyViewModel
    @Binding var showCatalog: Bool
    @Binding var showTimeCalibration: Bool
    @Binding var showHelp: Bool

    private let zoomPresets: [CGFloat] = [1.0, 2.0, 3.0, 5.0]

    private static let simulatedDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_MX")
        formatter.dateFormat = "dd MMM • HH:mm"
        return formatter
    }()

    public init(
        viewModel: SkyViewModel,
        showCatalog: Binding<Bool>,
        showTimeCalibration: Binding<Bool>,
        showHelp: Binding<Bool>
    ) {
        self.viewModel = viewModel
        self._showCatalog = showCatalog
        self._showTimeCalibration = showTimeCalibration
        self._showHelp = showHelp
    }

    public var body: some View {
        VStack(spacing: 8) {
            // Bloque superior adaptable (sin paddings fijos)
            VStack(spacing: 8) {
                if viewModel.showTelemetry {
                    telemetryBar
                } else {
                    HStack(spacing: 8) {
                        Spacer()
                        offlineStatusPill
                        helpButton
                    }
                }

                if viewModel.isCalibrationMode {
                    calibrationBanner
                }

                if abs(viewModel.timeOffsetHours) >= 0.05 || viewModel.isTimePlaying {
                    simulatedTimeBanner
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)

            Spacer(minLength: 8)

            // Bloque inferior adaptable
            VStack(spacing: 10) {
                if let targetTitle = viewModel.guidedTargetTitle,
                   let coord = viewModel.guidedTargetCoord() {
                    guideStatusCard(title: targetTitle, coord: coord)
                }

                zoomControlsRow
                filterPillsRow
                actionButtonsRow
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
        }
    }

    // MARK: - Barra superior de telemetría

    private var telemetryBar: some View {
        VStack(spacing: 6) {
            HStack(spacing: 10) {
                telemetryChip(
                    icon: "angle",
                    text: String(format: "Alt: %+.1f°", viewModel.calibratedAltitudeDeg)
                )

                telemetryChip(
                    icon: "safari",
                    text: String(format: "Az: %.0f° %@", viewModel.calibratedAzimuthDeg, viewModel.cardinalDirection)
                )

                Spacer(minLength: 4)

                offlineStatusPill
                helpButton
            }

            HStack(spacing: 8) {
                Image(systemName: "scope")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.cyan)

                Text(viewModel.focusedObjectTitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)

                Spacer(minLength: 6)

                Text(viewModel.focusedObjectDistance)
                    .font(.caption.monospacedDigit())
                    .foregroundColor(.cyan.opacity(0.95))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color(red: 0.04, green: 0.07, blue: 0.13).opacity(0.82), in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
    }

    private func telemetryChip(icon: String, text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.caption2.weight(.semibold))
                .foregroundColor(.cyan)
            Text(text)
                .font(.caption.monospacedDigit().weight(.semibold))
                .foregroundColor(.white)
        }
    }

    private var offlineStatusPill: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(viewModel.motionLocationManager.hasGPSFix ? Color.green : Color.orange)
                .frame(width: 6, height: 6)
            Text(viewModel.motionLocationManager.locationSourceDescription)
                .font(.caption2.weight(.semibold))
                .foregroundColor(.white.opacity(0.9))
                .lineLimit(1)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.black.opacity(0.55), in: Capsule())
    }

    private var helpButton: some View {
        Button {
            showHelp = true
        } label: {
            Image(systemName: "questionmark.circle.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.cyan.opacity(0.95))
                .padding(4)
                .background(Color.black.opacity(0.45), in: Circle())
        }
        .accessibilityLabel("Ayuda y guía de uso")
    }

    // MARK: - Banners adaptables (Calibración y Hora simulada)

    private var calibrationBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "hand.draw.fill")
                .foregroundColor(Color(red: 1.0, green: 0.72, blue: 0.25))
            VStack(alignment: .leading, spacing: 2) {
                Text("Calibración manual")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.white)
                Text(String(format: "Arrastra el cielo (Az %+.1f°, Alt %+.1f°)", viewModel.azimuthOffsetDeg, viewModel.altitudeOffsetDeg))
                    .font(.caption2.monospacedDigit())
                    .foregroundColor(.white.opacity(0.8))
            }
            Spacer(minLength: 6)
            Button("Listo") {
                viewModel.isCalibrationMode = false
            }
            .font(.caption.weight(.bold))
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(red: 1.0, green: 0.72, blue: 0.25).opacity(0.28), in: Capsule())
            .overlay(
                Capsule()
                    .stroke(Color(red: 1.0, green: 0.72, blue: 0.25).opacity(0.85), lineWidth: 1)
            )
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(Color(red: 0.06, green: 0.09, blue: 0.16).opacity(0.90), in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(red: 1.0, green: 0.72, blue: 0.25).opacity(0.55), lineWidth: 1)
        )
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    private var simulatedTimeBanner: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: viewModel.isTimePlaying ? "play.circle.fill" : "clock.arrow.circlepath")
                    .foregroundColor(.cyan)

                Text(Self.simulatedDateFormatter.string(from: viewModel.simulatedDate))
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundColor(.white)

                Text(String(format: "%+.1fh", viewModel.timeOffsetHours))
                    .font(.caption2.monospacedDigit().weight(.bold))
                    .foregroundColor(.cyan)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Color.cyan.opacity(0.16), in: Capsule())

                Spacer(minLength: 4)

                Button("Ahora") {
                    viewModel.resetTime()
                }
                .font(.caption.weight(.semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.white.opacity(0.12), in: Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.28), lineWidth: 1))
            }

            HStack(spacing: 8) {
                Button {
                    viewModel.timeOffsetHours = max(-24.0, viewModel.timeOffsetHours - 1.0)
                } label: {
                    Text("-1h")
                        .font(.caption.monospacedDigit().weight(.bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.10), in: Capsule())
                        .overlay(Capsule().stroke(Color.white.opacity(0.20), lineWidth: 1))
                }
                .disabled(viewModel.timeOffsetHours <= -24.0)

                Button {
                    viewModel.timeOffsetHours = min(48.0, viewModel.timeOffsetHours + 1.0)
                } label: {
                    Text("+1h")
                        .font(.caption.monospacedDigit().weight(.bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.10), in: Capsule())
                        .overlay(Capsule().stroke(Color.white.opacity(0.20), lineWidth: 1))
                }
                .disabled(viewModel.timeOffsetHours >= 48.0)

                Spacer(minLength: 4)

                Button {
                    viewModel.isTimePlaying.toggle()
                } label: {
                    Label(
                        viewModel.isTimePlaying ? "Pausar" : "Reproducir",
                        systemImage: viewModel.isTimePlaying ? "pause.fill" : "play.fill"
                    )
                    .font(.caption.weight(.bold))
                    .foregroundColor(viewModel.isTimePlaying ? Color(red: 1.0, green: 0.72, blue: 0.25) : .cyan)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(
                        (viewModel.isTimePlaying ? Color(red: 1.0, green: 0.72, blue: 0.25) : Color.cyan).opacity(0.20),
                        in: Capsule()
                    )
                    .overlay(
                        Capsule().stroke(
                            (viewModel.isTimePlaying ? Color(red: 1.0, green: 0.72, blue: 0.25) : Color.cyan).opacity(0.85),
                            lineWidth: 1
                        )
                    )
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(Color(red: 0.05, green: 0.08, blue: 0.15).opacity(0.90), in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.cyan.opacity(0.45), lineWidth: 1)
        )
    }

    // MARK: - Tarjeta de guía de constelación

    private func guideStatusCard(title: String, coord: HorizontalCoord) -> some View {
        let angularDistance = AstronomyMath.angularSeparationDeg(
            HorizontalCoord(azimuthDeg: viewModel.calibratedAzimuthDeg, altitudeDeg: viewModel.calibratedAltitudeDeg),
            coord
        )
        let isFocused = angularDistance <= 6.0

        return HStack(spacing: 10) {
            Image(systemName: isFocused ? "checkmark.seal.fill" : "location.north.circle.fill")
                .font(.title3)
                .foregroundColor(isFocused ? .green : .cyan)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.white)

                if isFocused {
                    Text("Enfocada")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.green)
                } else if coord.altitudeDeg < 0 {
                    Text(String(format: "%.1f° • Bajo el horizonte (Alt %.0f°)", angularDistance, coord.altitudeDeg))
                        .font(.caption.monospacedDigit())
                        .foregroundColor(.orange)
                } else {
                    Text(String(format: "A %.1f° • Sigue la flecha", angularDistance))
                        .font(.caption.monospacedDigit())
                        .foregroundColor(.white.opacity(0.82))
                }
            }

            Spacer(minLength: 8)

            Button {
                viewModel.clearGuidedTarget()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.75))
            }
            .accessibilityLabel("Limpiar objetivo")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            Color(red: 0.04, green: 0.07, blue: 0.13).opacity(0.88),
            in: RoundedRectangle(cornerRadius: 14)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isFocused ? Color.green.opacity(0.85) : Color.cyan.opacity(0.5), lineWidth: 1.2)
        )
    }

    // MARK: - Controles rápidos de zoom (visión nocturna)

    private var zoomControlsRow: some View {
        HStack(spacing: 8) {
            ForEach(zoomPresets, id: \.self) { preset in
                let isSelected = abs(viewModel.cameraManager.zoomFactor - preset) < 0.25
                Button {
                    viewModel.cameraManager.setZoom(preset)
                } label: {
                    Text("\(Int(preset))x")
                        .font(.caption.monospacedDigit().weight(.bold))
                        .foregroundColor(isSelected ? .cyan : .white.opacity(0.88))
                        .frame(width: 38, height: 30)
                        .background(
                            isSelected
                                ? Color.cyan.opacity(0.20)
                                : Color(red: 0.05, green: 0.08, blue: 0.14).opacity(0.82),
                            in: Capsule()
                        )
                        .overlay(
                            Capsule()
                                .stroke(isSelected ? Color.cyan.opacity(0.85) : Color.white.opacity(0.16), lineWidth: 1)
                        )
                }
            }

            Spacer()

            Text(String(format: "%.1fx", viewModel.cameraManager.zoomFactor))
                .font(.caption.monospacedDigit().weight(.semibold))
                .foregroundColor(.white.opacity(0.8))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color(red: 0.05, green: 0.08, blue: 0.14).opacity(0.75), in: Capsule())
        }
    }

    // MARK: - Filtros rápidos activables al instante (visión nocturna)

    private var filterPillsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterButton(
                    title: "Constelaciones",
                    icon: "sparkles",
                    isActive: viewModel.showConstellations
                ) {
                    viewModel.showConstellations.toggle()
                }

                filterButton(
                    title: "Planetas",
                    icon: "globe.americas.fill",
                    isActive: viewModel.showPlanets
                ) {
                    viewModel.showPlanets.toggle()
                }

                filterButton(
                    title: "Lluvias",
                    icon: "star.leadinghalf.filled",
                    isActive: viewModel.showMeteorShowers
                ) {
                    viewModel.showMeteorShowers.toggle()
                }

                filterButton(
                    title: "Luna",
                    icon: "moon.stars.fill",
                    isActive: viewModel.showMoon
                ) {
                    viewModel.showMoon.toggle()
                }

                filterButton(
                    title: "Datos",
                    icon: "gauge.with.needle",
                    isActive: viewModel.showTelemetry
                ) {
                    viewModel.showTelemetry.toggle()
                }
            }
        }
    }

    private func filterButton(
        title: String,
        icon: String,
        isActive: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption.weight(.semibold))
                Text(title)
                    .font(.caption.weight(.semibold))
            }
            .foregroundColor(isActive ? .cyan : .white.opacity(0.82))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                isActive
                    ? Color.cyan.opacity(0.18)
                    : Color(red: 0.05, green: 0.08, blue: 0.14).opacity(0.82),
                in: Capsule()
            )
            .overlay(
                Capsule()
                    .stroke(isActive ? Color.cyan.opacity(0.85) : Color.white.opacity(0.16), lineWidth: 1)
            )
        }
    }

    // MARK: - Botones inferiores: Catálogo, Calibrar, Hora

    private var actionButtonsRow: some View {
        HStack(spacing: 10) {
            Button {
                showCatalog = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "list.star")
                    Text("Catálogo")
                    if viewModel.hasGuidedTarget {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 7, height: 7)
                    }
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(Color(red: 0.07, green: 0.11, blue: 0.20).opacity(0.88), in: RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.cyan.opacity(0.35), lineWidth: 1)
                )
            }

            let hasManualOffset = abs(viewModel.azimuthOffsetDeg) > 0.1 || abs(viewModel.altitudeOffsetDeg) > 0.1
            Button {
                viewModel.isCalibrationMode.toggle()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "hand.draw")
                    Text("Calibrar")
                    if hasManualOffset {
                        Circle()
                            .fill(Color.orange)
                            .frame(width: 7, height: 7)
                    }
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(viewModel.isCalibrationMode ? Color(red: 1.0, green: 0.72, blue: 0.25) : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(
                    viewModel.isCalibrationMode
                        ? Color(red: 1.0, green: 0.72, blue: 0.25).opacity(0.20)
                        : Color(red: 0.07, green: 0.11, blue: 0.20).opacity(0.88),
                    in: RoundedRectangle(cornerRadius: 14)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(
                            viewModel.isCalibrationMode
                                ? Color(red: 1.0, green: 0.72, blue: 0.25).opacity(0.85)
                                : Color.white.opacity(0.16),
                            lineWidth: 1
                        )
                )
            }

            Button {
                showTimeCalibration = true
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: viewModel.isTimePlaying ? "play.circle.fill" : "clock.arrow.circlepath")
                    Text(timeButtonTitle)
                        .lineLimit(1)
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(Color(red: 0.07, green: 0.11, blue: 0.20).opacity(0.88), in: RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(abs(viewModel.timeOffsetHours) > 0.05 ? Color.purple.opacity(0.7) : Color.white.opacity(0.16), lineWidth: 1)
                )
            }
        }
    }

    private var timeButtonTitle: String {
        if abs(viewModel.timeOffsetHours) < 0.05 {
            return "Hora"
        }
        return String(format: "%+.1fh", viewModel.timeOffsetHours)
    }
}
