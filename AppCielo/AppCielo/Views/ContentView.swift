import SwiftUI

public struct ContentView: View {
    @StateObject private var viewModel = SkyViewModel()
    @Environment(\.scenePhase) private var scenePhase

    @State private var showCatalog = false
    @State private var showTimeCalibration = false
    @State private var showHelpGuide = false

    @State private var baseZoomFactor: CGFloat = 1.0
    @State private var isPinching = false
    @State private var lastDragTranslation: CGSize = .zero

    public init() {}

    public var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.ignoresSafeArea()

                // Visor de cámara + overlay astronómico (los gestos viven aquí para no competir con el HUD)
                ZStack {
                    if viewModel.cameraManager.isCameraAvailable && viewModel.cameraManager.isAuthorized {
                        CameraPreviewView(cameraManager: viewModel.cameraManager)
                            .ignoresSafeArea()
                    } else {
                        cameraFallbackView
                            .ignoresSafeArea()
                    }

                    CameraOverlayView(viewModel: viewModel)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                }
                .contentShape(Rectangle())
                .gesture(
                    MagnificationGesture()
                        .onChanged { scale in
                            if !isPinching {
                                isPinching = true
                                lastDragTranslation = .zero
                                baseZoomFactor = viewModel.cameraManager.zoomFactor
                            }
                            viewModel.cameraManager.setZoom(baseZoomFactor * scale)
                        }
                        .onEnded { _ in
                            isPinching = false
                            lastDragTranslation = .zero
                            baseZoomFactor = viewModel.cameraManager.zoomFactor
                        }
                )
                .simultaneousGesture(
                    DragGesture(minimumDistance: 4)
                        .onChanged { value in
                            guard viewModel.isCalibrationMode, !isPinching else {
                                lastDragTranslation = .zero
                                return
                            }
                            let dx = value.translation.width - lastDragTranslation.width
                            let dy = value.translation.height - lastDragTranslation.height
                            lastDragTranslation = value.translation

                            let width = max(geometry.size.width, 1.0)
                            let height = max(geometry.size.height, 1.0)
                            let degPerPtX = viewModel.cameraManager.horizontalFOVDeg / Double(width)
                            let degPerPtY = viewModel.cameraManager.verticalFOVDeg / Double(height)

                            // Arrastrar hacia la derecha mueve el cielo hacia la derecha (reduce azimut de cámara)
                            let deltaAz = -Double(dx) * degPerPtX
                            let deltaAlt = Double(dy) * degPerPtY
                            viewModel.adjustCalibration(deltaAzimuthDeg: deltaAz, deltaAltitudeDeg: deltaAlt)
                        }
                        .onEnded { _ in
                            lastDragTranslation = .zero
                        }
                )

                // Flechas guía hacia la constelación seleccionada
                GuideArrowView(viewModel: viewModel)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                // HUD nocturno de telemetría, filtros y zoom
                SkyHUDView(
                    viewModel: viewModel,
                    showCatalog: $showCatalog,
                    showTimeCalibration: $showTimeCalibration,
                    showHelp: $showHelpGuide
                )
            }
            .onAppear {
                viewModel.cameraManager.updateViewSize(geometry.size)
                viewModel.start()
            }
            .onDisappear {
                viewModel.stop()
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    viewModel.start()
                }
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showCatalog) {
            ConstellationCatalogView(viewModel: viewModel)
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showTimeCalibration) {
            TimeCalibrationSheet(viewModel: viewModel)
                .presentationDetents([.medium, .large])
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showHelpGuide) {
            HelpGuideSheet()
                .preferredColorScheme(.dark)
        }
    }

    private var cameraFallbackView: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.02, green: 0.04, blue: 0.09),
                    Color(red: 0.05, green: 0.08, blue: 0.16),
                    Color.black
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            if viewModel.cameraManager.permissionDenied {
                VStack(spacing: 10) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.cyan.opacity(0.85))
                    Text("Cámara sin permiso")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("Activa el acceso a la cámara en Ajustes para superponer las constelaciones sobre el cielo real.")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 36)

                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Abrir Ajustes", systemImage: "gearshape.fill")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Color.cyan, in: Capsule())
                    }
                    .padding(.top, 4)
                }
                .padding(.vertical, 18)
                .background(Color.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 24)
            }
        }
    }
}
