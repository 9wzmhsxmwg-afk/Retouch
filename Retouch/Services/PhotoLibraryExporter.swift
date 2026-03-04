import Photos
import UIKit

enum PhotoLibraryExporterError: LocalizedError {
    case denied

    var errorDescription: String? {
        switch self {
        case .denied:
            "Photo library access is required."
        }
    }
}

enum PhotoLibraryExporter {
    static func saveImageData(_ data: Data, fileExtension: String) async throws {
        let status = await requestAccessIfNeeded()
        guard status == .authorized || status == .limited else {
            throw PhotoLibraryExporterError.denied
        }

        let temporaryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("retouch-\(UUID().uuidString)")
            .appendingPathExtension(fileExtension)

        try data.write(to: temporaryURL, options: .atomic)

        defer {
            try? FileManager.default.removeItem(at: temporaryURL)
        }

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAssetFromImage(atFileURL: temporaryURL)
            } completionHandler: { success, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if success {
                    continuation.resume(returning: ())
                } else {
                    continuation.resume(throwing: PhotoLibraryExporterError.denied)
                }
            }
        }
    }

    static func saveImage(_ image: UIImage) async throws {
        let status = await requestAccessIfNeeded()
        guard status == .authorized || status == .limited else {
            throw PhotoLibraryExporterError.denied
        }

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            } completionHandler: { success, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if success {
                    continuation.resume(returning: ())
                } else {
                    continuation.resume(throwing: PhotoLibraryExporterError.denied)
                }
            }
        }
    }

    private static func requestAccessIfNeeded() async -> PHAuthorizationStatus {
        let current = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        if current == .notDetermined {
            return await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        }
        return current
    }
}
