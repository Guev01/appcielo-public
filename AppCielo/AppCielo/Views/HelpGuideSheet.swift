import SwiftUI

public struct HelpGuideSheet: View {
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    guideSection(
                        icon: "safari",
                        color: .cyan,
                        title: "Telemetría en vivo",
                        description: "La barra superior muestra la inclinación del iPhone (Alt), el azimut y punto cardinal (Az), el objeto más cercano al centro de la retícula con su distancia y el origen de ubicación (GPS, última ubicación guardada u Offline)."
                    )

                    guideSection(
                        icon: "sparkles",
                        color: .cyan,
                        title: "Filtros de capas",
                        description: "Activa o apaga al instante Constelaciones, Planetas (Mercurio a Neptuno con distancia en UA), Lluvias de estrellas activas, Luna (con fase, distancia, trayectoria y hora/punto de salida) y Datos de telemetría."
                    )

                    guideSection(
                        icon: "location.north.circle.fill",
                        color: .green,
                        title: "Catálogo con flechas guía",
                        description: "Abre Catálogo para buscar cualquier constelación o planeta, ver su distancia y si está visible sobre el horizonte. Pulsa \"Guiar\" y sigue la flecha hasta que cambie a estado verde \"Enfocada\"."
                    )

                    guideSection(
                        icon: "plus.magnifyingglass",
                        color: .cyan,
                        title: "Zoom sincronizado",
                        description: "Usa el gesto de pellizco sobre la cámara o los botones 1x, 2x, 3x y 5x. Las líneas y nombres se ajustan automáticamente al campo de visión real para no despegarse de las estrellas."
                    )

                    guideSection(
                        icon: "hand.draw.fill",
                        color: Color(red: 1.0, green: 0.72, blue: 0.25),
                        title: "Calibración manual con el dedo",
                        description: "Si la brújula del iPhone tiene desvío magnético, pulsa Calibrar y arrastra con el dedo sobre la pantalla hasta alinear una estrella o la Luna. Puedes restablecer el ajuste en Hora y Calibración."
                    )

                    guideSection(
                        icon: "clock.arrow.circlepath",
                        color: .purple,
                        title: "Control de hora en vivo",
                        description: "En Hora puedes adelantar o atrasar el reloj (-24h a +48h) o pulsar Play para simular el movimiento del cielo en vivo. Mientras esté activo, una barra flotante te permite pausar, saltar -1h/+1h o volver a \"Ahora\"."
                    )

                    guideSection(
                        icon: "airplane",
                        color: .orange,
                        title: "100% sin internet",
                        description: "Todo el catálogo estelar, las efemérides lunares y los radiantes de lluvias de estrellas se calculan dentro del teléfono, listo para usar en el campo o en modo avión."
                    )
                }
                .padding(16)
            }
            .background(Color(red: 0.03, green: 0.05, blue: 0.10).ignoresSafeArea())
            .navigationTitle("Ayuda y Guía de Uso")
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

    private func guideSection(
        icon: String,
        color: Color,
        title: String,
        description: String
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 28, height: 28)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.white)

                Text(description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.82))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Color(red: 0.07, green: 0.10, blue: 0.18), in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }
}
