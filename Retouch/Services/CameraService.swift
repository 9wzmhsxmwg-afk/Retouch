import AVFoundation
import Combine
import UIKit

enum CameraServiceError: LocalizedError {
    case notAuthorized
    case cannotCreateInput
    case captureFailed
    case imageDataMissing

    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            "Camera permission is required."
        case .cannotCreateInput:
            "Unable to start the camera."
        case .captureFailed:
            "Capture failed."
        case .imageDataMissing:
            "Unable to read captured image data."
        }
    }
}

final class CameraService: NSObject, ObservableObject {
    @Published private(set) var authorizationStatus: AVAuthorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
    @Published private(set) var isConfigured = false
    @Published private(set) var isRunning = false
    @Published var flashMode: AVCaptureDevice.FlashMode = .off
    @Published private(set) var useFrontCamera = false
    @Published var errorMessage: String?

    let session = AVCaptureSession()

    private let sessionQueue = DispatchQueue(label: "retouch.camera.session")
    private let photoOutput = AVCapturePhotoOutput()

    private var currentInput: AVCaptureDeviceInput?
    private var photoContinuation: CheckedContinuation<UIImage, Error>?

    func prepareSession() async {
        let granted = await requestAccessIfNeeded()
        await MainActor.run {
            self.authorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
        }

        guard granted else {
            await MainActor.run {
                self.errorMessage = CameraServiceError.notAuthorized.localizedDescription
            }
            return
        }

        configureIfNeeded()
    }

    func startSession() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            if !self.session.isRunning {
                self.session.startRunning()
                DispatchQueue.main.async {
                    self.isRunning = true
                }
            }
        }
    }

    func stopSession() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            if self.session.isRunning {
                self.session.stopRunning()
                DispatchQueue.main.async {
                    self.isRunning = false
                }
            }
        }
    }

    func toggleCamera() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            let nextFront = !self.useFrontCamera
            let position: AVCaptureDevice.Position = nextFront ? .front : .back

            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
                  let newInput = try? AVCaptureDeviceInput(device: device) else {
                DispatchQueue.main.async {
                    self.errorMessage = CameraServiceError.cannotCreateInput.localizedDescription
                }
                return
            }

            self.session.beginConfiguration()
            if let currentInput = self.currentInput {
                self.session.removeInput(currentInput)
            }

            if self.session.canAddInput(newInput) {
                self.session.addInput(newInput)
                self.currentInput = newInput
                self.configureCaptureDevice(newInput.device)
                DispatchQueue.main.async {
                    self.useFrontCamera = nextFront
                }
            } else if let currentInput = self.currentInput, self.session.canAddInput(currentInput) {
                self.session.addInput(currentInput)
            }
            self.session.commitConfiguration()
        }
    }

    func cycleFlashMode() {
        switch flashMode {
        case .off:
            flashMode = .auto
        case .auto:
            flashMode = .on
        case .on:
            flashMode = .off
        @unknown default:
            flashMode = .off
        }
    }

    func focusAndExpose(at normalizedPoint: CGPoint) {
        let clampedPoint = CGPoint(
            x: min(max(normalizedPoint.x, 0.0), 1.0),
            y: min(max(normalizedPoint.y, 0.0), 1.0)
        )

        sessionQueue.async { [weak self] in
            guard let self, let device = self.currentInput?.device else {
                return
            }

            do {
                try device.lockForConfiguration()
                defer { device.unlockForConfiguration() }

                if device.isFocusPointOfInterestSupported {
                    device.focusPointOfInterest = clampedPoint
                    if device.isFocusModeSupported(.autoFocus) {
                        device.focusMode = .autoFocus
                    } else if device.isFocusModeSupported(.continuousAutoFocus) {
                        device.focusMode = .continuousAutoFocus
                    }
                }

                if device.isExposurePointOfInterestSupported {
                    device.exposurePointOfInterest = clampedPoint
                    if device.isExposureModeSupported(.continuousAutoExposure) {
                        device.exposureMode = .continuousAutoExposure
                    } else if device.isExposureModeSupported(.autoExpose) {
                        device.exposureMode = .autoExpose
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }

    func capturePhoto() async throws -> UIImage {
        if AVCaptureDevice.authorizationStatus(for: .video) != .authorized {
            throw CameraServiceError.notAuthorized
        }

        return try await withCheckedThrowingContinuation { continuation in
            sessionQueue.async { [weak self] in
                guard let self else { return }

                guard self.isConfigured else {
                    continuation.resume(throwing: CameraServiceError.cannotCreateInput)
                    return
                }

                let settings = AVCapturePhotoSettings()
                if self.photoOutput.supportedFlashModes.contains(self.flashMode) {
                    settings.flashMode = self.flashMode
                }
                settings.photoQualityPrioritization = .quality
                let dimensions = self.photoOutput.maxPhotoDimensions
                if dimensions.width > 0, dimensions.height > 0 {
                    settings.maxPhotoDimensions = dimensions
                }

                DispatchQueue.main.async {
                    self.photoContinuation = continuation
                    self.photoOutput.capturePhoto(with: settings, delegate: self)
                }
            }
        }
    }

    private func configureIfNeeded() {
        sessionQueue.async { [weak self] in
            guard let self, !self.isConfigured else { return }

            self.session.beginConfiguration()
            self.session.sessionPreset = .photo

            guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let cameraInput = try? AVCaptureDeviceInput(device: camera),
                  self.session.canAddInput(cameraInput) else {
                self.session.commitConfiguration()
                DispatchQueue.main.async {
                    self.errorMessage = CameraServiceError.cannotCreateInput.localizedDescription
                }
                return
            }

            self.session.addInput(cameraInput)
            self.currentInput = cameraInput
            self.configureCaptureDevice(camera)

            if self.session.canAddOutput(self.photoOutput) {
                self.session.addOutput(self.photoOutput)
            }

            self.session.commitConfiguration()

            DispatchQueue.main.async {
                self.isConfigured = true
            }
        }
    }

    private func requestAccessIfNeeded() async -> Bool {
        let current = AVCaptureDevice.authorizationStatus(for: .video)

        switch current {
        case .authorized:
            return true
        case .notDetermined:
            return await withCheckedContinuation { continuation in
                AVCaptureDevice.requestAccess(for: .video) { granted in
                    continuation.resume(returning: granted)
                }
            }
        default:
            return false
        }
    }

    private func configureCaptureDevice(_ device: AVCaptureDevice) {
        do {
            try device.lockForConfiguration()
            defer { device.unlockForConfiguration() }

            if device.isFocusModeSupported(.continuousAutoFocus) {
                device.focusMode = .continuousAutoFocus
            }
            if device.isExposureModeSupported(.continuousAutoExposure) {
                device.exposureMode = .continuousAutoExposure
            }
            if device.isWhiteBalanceModeSupported(.continuousAutoWhiteBalance) {
                device.whiteBalanceMode = .continuousAutoWhiteBalance
            }
            if device.isLowLightBoostSupported {
                device.automaticallyEnablesLowLightBoostWhenAvailable = true
            }
            device.isSubjectAreaChangeMonitoringEnabled = true
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = error.localizedDescription
            }
        }
    }
}

extension CameraService: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error {
            photoContinuation?.resume(throwing: error)
            photoContinuation = nil
            return
        }

        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else {
            photoContinuation?.resume(throwing: CameraServiceError.imageDataMissing)
            photoContinuation = nil
            return
        }

        photoContinuation?.resume(returning: image)
        photoContinuation = nil
    }
}
