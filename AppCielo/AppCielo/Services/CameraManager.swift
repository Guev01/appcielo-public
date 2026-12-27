@preconcurrency import AVFoundation
import CoreMedia
import SwiftUI
import UIKit

@MainActor
public final class CameraManager: ObservableObject {
    @Published public private(set) var isAuthorized: Bool = false
    @Published public private(set) var isCameraAvailable: Bool = false
    @Published public private(set) var permissionDenied: Bool = false
    @Published public private(set) var zoomFactor: CGFloat = 1.0
    @Published public private(set) var maxZoomFactor: CGFloat = 6.0
    @Published public private(set) var horizontalFOVDeg: Double = 52.0
    @Published public private(set) var verticalFOVDeg: Double = 74.0

    public let session = AVCaptureSession()

    private let sessionQueue = DispatchQueue(label: "com.cilindron.appcielo.camera")
    private var videoDevice: AVCaptureDevice?
    private var isConfigured = false
    private var baseSensorFOVDeg: Double = 68.0
    private var sensorAspectRatio: Double = 16.0 / 9.0
    private var currentViewSize: CGSize = CGSize(width: 393, height: 852)

    private final class ZoomCoalescer: @unchecked Sendable {
        private let lock = NSLock()
        private var pendingZoom: CGFloat?
        private var isScheduled = false

        func enqueue(_ zoom: CGFloat) -> Bool {
            lock.lock()
            defer { lock.unlock() }
            pendingZoom = zoom
            if isScheduled {
                return false
            }
            isScheduled = true
            return true
        }

        func dequeue() -> CGFloat? {
            lock.lock()
            defer { lock.unlock() }
            let value = pendingZoom
            pendingZoom = nil
            if value == nil {
                isScheduled = false
            }
            return value
        }

        func finish() {
            lock.lock()
            defer { lock.unlock() }
            isScheduled = false
        }
    }

    private let zoomCoalescer = ZoomCoalescer()

    public init() {
        recalculateFOV()
    }

    public func start() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            isAuthorized = true
            permissionDenied = false
            configureAndStartSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    self.isAuthorized = granted
                    self.permissionDenied = !granted
                    if granted {
                        self.configureAndStartSession()
                    }
                }
            }
        case .denied, .restricted:
            isAuthorized = false
            permissionDenied = true
            isCameraAvailable = false
        @unknown default:
            isAuthorized = false
            isCameraAvailable = false
        }
    }

    public func stop() {
        let captureSession = session
        sessionQueue.async {
            if captureSession.isRunning {
                captureSession.stopRunning()
            }
        }
    }

    public func updateViewSize(_ size: CGSize) {
        guard size.width > 1, size.height > 1 else { return }
        if abs(currentViewSize.width - size.width) > 0.5 || abs(currentViewSize.height - size.height) > 0.5 {
            currentViewSize = size
            recalculateFOV()
        }
    }

    public func setZoom(_ factor: CGFloat) {
        let clamped = min(max(factor, 1.0), maxZoomFactor)
        zoomFactor = clamped
        recalculateFOV()

        guard let device = videoDevice else { return }
        guard zoomCoalescer.enqueue(clamped) else { return }

        let coalescer = zoomCoalescer
        sessionQueue.async { [weak self] in
            while let targetZoom = coalescer.dequeue() {
                do {
                    try device.lockForConfiguration()
                    let deviceMax = min(device.activeFormat.videoMaxZoomFactor, 6.0)
                    let appliedZoom = min(max(targetZoom, 1.0), deviceMax)
                    device.videoZoomFactor = appliedZoom
                    device.unlockForConfiguration()
                } catch {
                    let currentDeviceZoom = device.videoZoomFactor
                    DispatchQueue.main.async { [weak self] in
                        guard let self else { return }
                        self.zoomFactor = currentDeviceZoom
                        self.recalculateFOV()
                    }
                }
            }
            coalescer.finish()
        }
    }

    private func configureAndStartSession() {
        if isConfigured {
            let captureSession = session
            sessionQueue.async {
                if !captureSession.isRunning {
                    captureSession.startRunning()
                }
            }
            return
        }

        let captureSession = session
        sessionQueue.async { [weak self] in
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
                ?? AVCaptureDevice.default(for: .video) else {
                Task { @MainActor [weak self] in
                    self?.isCameraAvailable = false
                }
                return
            }

            do {
                let input = try AVCaptureDeviceInput(device: device)
                captureSession.beginConfiguration()
                if captureSession.canSetSessionPreset(.high) {
                    captureSession.sessionPreset = .high
                }
                if captureSession.canAddInput(input) {
                    captureSession.addInput(input)
                }
                captureSession.commitConfiguration()

                let format = device.activeFormat
                let rawFOV = Double(format.videoFieldOfView)
                let dims = CMVideoFormatDescriptionGetDimensions(format.formatDescription)
                let aspect = dims.height > 0 ? Double(dims.width) / Double(dims.height) : (16.0 / 9.0)
                let deviceMaxZoom = min(device.activeFormat.videoMaxZoomFactor, 6.0)

                Task { @MainActor [weak self] in
                    guard let self else { return }
                    self.videoDevice = device
                    self.isConfigured = true
                    self.isCameraAvailable = true
                    if rawFOV > 10, rawFOV < 150 {
                        self.baseSensorFOVDeg = rawFOV
                    }
                    self.sensorAspectRatio = max(aspect, 1.0)
                    self.maxZoomFactor = max(1.0, deviceMaxZoom)
                    self.recalculateFOV()
                }

                if !captureSession.isRunning {
                    captureSession.startRunning()
                }
            } catch {
                Task { @MainActor [weak self] in
                    self?.isCameraAvailable = false
                }
            }
        }
    }

    private func recalculateFOV() {
        // En retrato, el eje largo del sensor (baseSensorFOVDeg) corresponde al eje vertical
        // y el eje corto corresponde al eje horizontal sin recorte.
        let fovLongRad = baseSensorFOVDeg * .pi / 180.0
        let tanHalfLong = tan(fovLongRad / 2.0)
        let tanHalfShort = tanHalfLong / max(sensorAspectRatio, 1.0)

        let frameAspect = 1.0 / max(sensorAspectRatio, 1.0)
        let viewAspect = Double(currentViewSize.width / max(currentViewSize.height, 1.0))

        var unzoomedTanHalfH = tanHalfShort
        var unzoomedTanHalfV = tanHalfLong

        // AVCaptureVideoPreviewLayer usa .resizeAspectFill
        if viewAspect < frameAspect {
            unzoomedTanHalfH = tanHalfShort * (viewAspect / frameAspect)
        } else if viewAspect > frameAspect {
            unzoomedTanHalfV = tanHalfLong * (frameAspect / viewAspect)
        }

        let z = Double(max(zoomFactor, 1.0))
        horizontalFOVDeg = 2.0 * atan(unzoomedTanHalfH / z) * 180.0 / .pi
        verticalFOVDeg = 2.0 * atan(unzoomedTanHalfV / z) * 180.0 / .pi
    }
}

public struct CameraPreviewView: UIViewRepresentable {
    @ObservedObject var cameraManager: CameraManager

    public init(cameraManager: CameraManager) {
        self.cameraManager = cameraManager
    }

    public func makeUIView(context: Context) -> PreviewUIView {
        let view = PreviewUIView()
        view.backgroundColor = .black
        view.previewLayer.session = cameraManager.session
        view.previewLayer.videoGravity = .resizeAspectFill
        if let connection = view.previewLayer.connection, connection.isVideoRotationAngleSupported(90) {
            connection.videoRotationAngle = 90
        }
        view.onLayout = { size in
            Task { @MainActor in
                cameraManager.updateViewSize(size)
            }
        }
        return view
    }

    public func updateUIView(_ uiView: PreviewUIView, context: Context) {
        if uiView.previewLayer.session !== cameraManager.session {
            uiView.previewLayer.session = cameraManager.session
        }
        if let connection = uiView.previewLayer.connection, connection.isVideoRotationAngleSupported(90) {
            connection.videoRotationAngle = 90
        }
        let size = uiView.bounds.size
        DispatchQueue.main.async {
            cameraManager.updateViewSize(size)
        }
    }

    public final class PreviewUIView: UIView {
        override public class var layerClass: AnyClass {
            AVCaptureVideoPreviewLayer.self
        }

        var previewLayer: AVCaptureVideoPreviewLayer {
            // swiftlint:disable:next force_cast
            layer as! AVCaptureVideoPreviewLayer
        }

        var onLayout: ((CGSize) -> Void)?

        override public func layoutSubviews() {
            super.layoutSubviews()
            previewLayer.frame = bounds
            onLayout?(bounds.size)
        }
    }
}
