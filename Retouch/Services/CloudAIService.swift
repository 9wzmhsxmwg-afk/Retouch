import Foundation
import UIKit

enum CloudAIServiceError: LocalizedError {
    case missingBackendURL
    case invalidBackendURL
    case missingAPIKey
    case missingSourceImageData
    case requestFailed(String)
    case jobFailed(String)
    case jobBlocked(String)
    case timeout
    case invalidResponse
    case resultDecodeFailed

    var errorDescription: String? {
        switch self {
        case .missingBackendURL:
            "Cloud AI backend URL is not configured."
        case .invalidBackendURL:
            "Cloud AI backend URL is invalid."
        case .missingAPIKey:
            "Cloud AI API key is missing."
        case .missingSourceImageData:
            "Could not encode source image for upload."
        case let .requestFailed(message):
            "Cloud AI request failed: \(message)"
        case let .jobFailed(message):
            "Cloud AI generation failed: \(message)"
        case let .jobBlocked(message):
            "Cloud AI generation blocked by policy: \(message)"
        case .timeout:
            "Cloud AI job timed out."
        case .invalidResponse:
            "Cloud AI returned an invalid response."
        case .resultDecodeFailed:
            "Could not decode Cloud AI result image."
        }
    }
}

actor CloudAIService {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func runModeJob(
        mode: CloudAIMode,
        sourceImage: UIImage,
        prompt: String?,
        options: CloudAIJobOptions? = nil,
        onStatus: ((String) -> Void)? = nil
    ) async throws -> UIImage {
        let requestOptions = options ?? CloudAIJobOptions.defaults(for: mode)
        let creation = try await createJob(
            mode: mode,
            sourceImage: sourceImage,
            prompt: prompt,
            options: requestOptions
        )

        onStatus?("Queued")

        var attempts = 0
        while attempts < 120 {
            attempts += 1
            try await Task.sleep(nanoseconds: 2_000_000_000)
            let snapshot = try await fetchJob(jobID: creation.jobID, includeImage: true)
            onStatus?(snapshot.progressMessage ?? snapshot.status.capitalized)

            switch snapshot.status {
            case "completed":
                guard let payload = snapshot.resultImageBase64 else {
                    throw CloudAIServiceError.invalidResponse
                }
                return try decodeImage(base64Payload: payload)
            case "failed":
                throw CloudAIServiceError.jobFailed(snapshot.errorMessage ?? "Unknown generation failure")
            case "blocked":
                throw CloudAIServiceError.jobBlocked(snapshot.safetyBlockReason ?? "Moderation policy violation")
            case "canceled":
                throw CloudAIServiceError.jobFailed("Job canceled")
            default:
                continue
            }
        }

        throw CloudAIServiceError.timeout
    }

    func fetchPresets() async throws -> [CloudIDTemplatePreset] {
        let baseURL = try backendBaseURL()
        let apiKey = try backendAPIKey()
        let endpoint = baseURL
            .appendingPathComponent("v1")
            .appendingPathComponent("presets")

        var request = URLRequest(url: endpoint)
        request.httpMethod = "GET"
        request.timeoutInterval = 30
        request.setValue(apiKey, forHTTPHeaderField: "x-retouch-key")

        let (payload, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw CloudAIServiceError.invalidResponse
        }

        guard (200..<300).contains(http.statusCode) else {
            throw CloudAIServiceError.requestFailed(errorMessageFromPayload(payload) ?? "HTTP \(http.statusCode)")
        }

        let decoded = try JSONDecoder().decode(CloudAIPresetsResponse.self, from: payload)
        return decoded.idPhotoTemplates
    }

    private func createJob(
        mode: CloudAIMode,
        sourceImage: UIImage,
        prompt: String?,
        options: CloudAIJobOptions
    ) async throws -> CloudAIJobCreateResponse {
        let baseURL = try backendBaseURL()
        let apiKey = try backendAPIKey()
        let userID = cloudUserID()

        guard let data = encodedImageData(sourceImage) else {
            throw CloudAIServiceError.missingSourceImageData
        }

        let requestPayload = CloudAIJobCreateRequest(
            mode: mode,
            sourceImageBase64: data.base64EncodedString(),
            prompt: normalizedPrompt(prompt),
            options: options
        )

        let endpoint = baseURL
            .appendingPathComponent("v1")
            .appendingPathComponent("jobs")

        var components = URLComponents(url: endpoint, resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "user_id", value: userID)]

        guard let url = components?.url else {
            throw CloudAIServiceError.invalidBackendURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 90
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-retouch-key")
        request.httpBody = try JSONEncoder().encode(requestPayload)

        let (payload, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw CloudAIServiceError.invalidResponse
        }

        guard (200..<300).contains(http.statusCode) else {
            throw CloudAIServiceError.requestFailed(errorMessageFromPayload(payload) ?? "HTTP \(http.statusCode)")
        }

        return try JSONDecoder().decode(CloudAIJobCreateResponse.self, from: payload)
    }

    private func fetchJob(jobID: String, includeImage: Bool) async throws -> CloudAIJobSnapshot {
        let baseURL = try backendBaseURL()
        let apiKey = try backendAPIKey()

        let endpoint = baseURL
            .appendingPathComponent("v1")
            .appendingPathComponent("jobs")
            .appendingPathComponent(jobID)

        var components = URLComponents(url: endpoint, resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "include_image", value: includeImage ? "true" : "false")]
        guard let url = components?.url else {
            throw CloudAIServiceError.invalidBackendURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 45
        request.setValue(apiKey, forHTTPHeaderField: "x-retouch-key")

        let (payload, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw CloudAIServiceError.invalidResponse
        }

        guard (200..<300).contains(http.statusCode) else {
            throw CloudAIServiceError.requestFailed(errorMessageFromPayload(payload) ?? "HTTP \(http.statusCode)")
        }

        return try JSONDecoder().decode(CloudAIJobSnapshot.self, from: payload)
    }

    private func decodeImage(base64Payload: String) throws -> UIImage {
        let rawString: String
        if base64Payload.hasPrefix("data:"), let comma = base64Payload.firstIndex(of: ",") {
            rawString = String(base64Payload[base64Payload.index(after: comma)...])
        } else {
            rawString = base64Payload
        }

        guard let data = Data(base64Encoded: rawString),
              let image = UIImage(data: data) else {
            throw CloudAIServiceError.resultDecodeFailed
        }
        return image
    }

    private func encodedImageData(_ image: UIImage) -> Data? {
        if let jpeg = image.jpegData(compressionQuality: 0.95) {
            return jpeg
        }
        return image.pngData()
    }

    private func normalizedPrompt(_ prompt: String?) -> String? {
        guard let prompt else { return nil }
        let trimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private func backendBaseURL() throws -> URL {
        let raw = UserDefaults.standard.string(forKey: "retouch.ai.backend.url")?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let raw, !raw.isEmpty else {
            throw CloudAIServiceError.missingBackendURL
        }
        guard let url = URL(string: raw) else {
            throw CloudAIServiceError.invalidBackendURL
        }
        return url
    }

    private func backendAPIKey() throws -> String {
        let raw = UserDefaults.standard.string(forKey: "retouch.ai.backend.apiKey")?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let raw, !raw.isEmpty else {
            throw CloudAIServiceError.missingAPIKey
        }
        return raw
    }

    private func cloudUserID() -> String {
        let key = "retouch.ai.userID"
        if let existing = UserDefaults.standard.string(forKey: key), !existing.isEmpty {
            return existing
        }
        let generated = "ios-\(UUID().uuidString.lowercased())"
        UserDefaults.standard.set(generated, forKey: key)
        return generated
    }

    private func errorMessageFromPayload(_ payload: Data) -> String? {
        guard let object = try? JSONSerialization.jsonObject(with: payload, options: []),
              let dict = object as? [String: Any] else {
            return String(data: payload, encoding: .utf8)
        }

        if let detail = dict["detail"] as? String {
            return detail
        }
        if let error = dict["error"] as? [String: Any], let message = error["message"] as? String {
            return message
        }
        return String(data: payload, encoding: .utf8)
    }
}
