import SwiftUI

public struct TimeCalibrationSheet: View {
    @ObservedObject var viewModel: SkyViewModel
    @Environment(\.dismiss) private var dismiss

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_MX")
        formatter.dateFormat = "dd MMM yyyy • HH:mm"
        return formatter
    }()

    public init(viewModel: SkyViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(Self.dateFormatter.string(from: viewModel.simulatedDate))
                                .font(.headline.monospacedDigit())
                                .foregroundColor(.white)
                            Spacer()
                            Text(offsetBadgeText)
                                .font(.caption.monospacedDigit().weight(.bold))
                                .foregroundColor(abs(viewModel.timeOffsetHours) < 0.05 ? .green : .cyan)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.white.opacity(0.08), in: Capsule())
                        }

                        Slider(value: $viewModel.timeOffsetHours, in: -24.0...48.0, step: 0.25) {
                            Text("Desfase horario")
                        } onEditingChanged: { editing in
                            if editing {
                                viewModel.isTimePlaying = false
                            }
                        }
                        .tint(.cyan)

                        HStack(spacing: 10) {
                            Button("-1h") {
                                viewModel.timeOffsetHours = max(-24.0, viewModel.timeOffsetHours - 1.0)
                            }
                            .buttonStyle(.bordered)
                            .tint(.cyan)
                            .disabled(viewModel.timeOffsetHours <= -24.0)

                            Button("+1h") {
                                viewModel.timeOffsetHours = min(48.0, viewModel.timeOffsetHours + 1.0)
                            }
                            .buttonStyle(.bordered)
                            .tint(.cyan)
                            .disabled(viewModel.timeOffsetHours >= 48.0)

                            Button {
                                if viewModel.isTimePlaying {
                                    viewModel.isTimePlaying = false
                                } else {
                                    viewModel.isTimePlaying = true
                                    dismiss()
                                }
                            } label: {
                                Label(
                                    viewModel.isTimePlaying ? "Pausar" : "Play",
                                    systemImage: viewModel.isTimePlaying ? "pause.fill" : "play.fill"
                                )
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(viewModel.isTimePlaying ? .orange : .cyan)
                            .foregroundColor(.black)

                            Spacer()

                            Button("Ahora") {
                                viewModel.resetTime()
                            }
                            .buttonStyle(.bordered)
                            .tint(.white)
                            .disabled(abs(viewModel.timeOffsetHours) < 0.05 && !viewModel.isTimePlaying)
                        }
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Control de hora")
                } footer: {
                    Text("Adelanta o atrasa el reloj (-24h a +48h) para simular el movimiento del cielo y la salida de la Luna.")
                }
                .listRowBackground(Color(red: 0.07, green: 0.10, blue: 0.18))

                Section {
                    HStack {
                        Text("Desfase de azimut (brújula)")
                        Spacer()
                        Text(String(format: "%+.1f°", viewModel.azimuthOffsetDeg))
                            .font(.body.monospacedDigit().weight(.semibold))
                            .foregroundColor(.cyan)
                    }

                    HStack {
                        Text("Desfase de altitud (inclinación)")
                        Spacer()
                        Text(String(format: "%+.1f°", viewModel.altitudeOffsetDeg))
                            .font(.body.monospacedDigit().weight(.semibold))
                            .foregroundColor(.cyan)
                    }

                    Button {
                        viewModel.isCalibrationMode = true
                        dismiss()
                    } label: {
                        Label("Ajustar con el dedo en pantalla", systemImage: "hand.draw.fill")
                            .foregroundColor(.cyan)
                    }

                    Button(role: .destructive) {
                        viewModel.resetCalibration()
                    } label: {
                        Label("Restablecer calibración", systemImage: "arrow.counterclockwise")
                    }
                } header: {
                    Text("Calibración manual")
                } footer: {
                    Text("Si la brújula del iPhone presenta desviación magnética, alinea una estrella conocida con el dedo.")
                }
                .listRowBackground(Color(red: 0.07, green: 0.10, blue: 0.18))
            }
            .scrollContentBackground(.hidden)
            .background(Color(red: 0.03, green: 0.05, blue: 0.10).ignoresSafeArea())
            .navigationTitle("Hora y Calibración")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                    .foregroundColor(.cyan)
                }
            }
        }
    }

    private var offsetBadgeText: String {
        if abs(viewModel.timeOffsetHours) < 0.05 {
            return "En vivo"
        }
        return String(format: "%+.2f h", viewModel.timeOffsetHours)
    }
}
