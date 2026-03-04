import Foundation

nonisolated enum CloudAIMode: String, CaseIterable, Identifiable, Codable {
    case headshot = "headshot"
    case style = "style"
    case product = "product"
    case idPhoto = "id_photo"
    case cleanup = "cleanup"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .headshot:
            "Headshot"
        case .style:
            "Style"
        case .product:
            "Product"
        case .idPhoto:
            "ID Photo"
        case .cleanup:
            "Cleanup"
        }
    }

    var subtitle: String {
        switch self {
        case .headshot:
            "Professional profile portrait"
        case .style:
            "Creative social look"
        case .product:
            "Clean catalog / listing image"
        case .idPhoto:
            "Passport and ID style output"
        case .cleanup:
            "Remove distracting objects naturally"
        }
    }

    var defaultPrompt: String {
        switch self {
        case .headshot:
            "Professional headshot with realistic skin texture and neutral background."
        case .style:
            "Apply a modern cinematic style with natural skin details."
        case .product:
            "Clean product photo with white studio background and subtle natural shadow."
        case .idPhoto:
            "Compliant ID portrait, plain background, identity preserved, natural detail."
        case .cleanup:
            "Remove distractions or unwanted objects while preserving original scene realism."
        }
    }

    var defaultSize: String {
        switch self {
        case .headshot:
            "1024x1536"
        case .style:
            "1024x1024"
        case .product:
            "1536x1024"
        case .idPhoto:
            "1024x1024"
        case .cleanup:
            "1536x1024"
        }
    }

    var defaultQuality: String {
        switch self {
        case .product, .cleanup:
            "high"
        case .headshot, .style, .idPhoto:
            "medium"
        }
    }

    var defaultBackground: String {
        switch self {
        case .product:
            "opaque"
        case .headshot, .style, .idPhoto, .cleanup:
            "opaque"
        }
    }
}

nonisolated struct CloudAIJobOptions: Codable {
    var size: String
    var quality: String
    var background: String
    var countryCode: String?
    var idTemplate: String?
    var stylePreset: String?
    var productBackgroundStyle: String?
    var preserveIdentity: Bool

    private enum CodingKeys: String, CodingKey {
        case size
        case quality
        case background
        case countryCode = "country_code"
        case idTemplate = "id_template"
        case stylePreset = "style_preset"
        case productBackgroundStyle = "product_background_style"
        case preserveIdentity = "preserve_identity"
    }

    static func defaults(for mode: CloudAIMode) -> CloudAIJobOptions {
        CloudAIJobOptions(
            size: mode.defaultSize,
            quality: mode.defaultQuality,
            background: mode.defaultBackground,
            countryCode: mode == .idPhoto ? "US" : nil,
            idTemplate: mode == .idPhoto ? "US_PASSPORT_2x2" : nil,
            stylePreset: mode == .style ? "cinematic" : nil,
            productBackgroundStyle: mode == .product ? "white" : nil,
            preserveIdentity: true
        )
    }
}

nonisolated struct CloudAIJobCreateRequest: Codable {
    var mode: CloudAIMode
    var sourceImageBase64: String
    var prompt: String?
    var options: CloudAIJobOptions

    private enum CodingKeys: String, CodingKey {
        case mode
        case sourceImageBase64 = "source_image_base64"
        case prompt
        case options
    }
}

nonisolated struct CloudAIJobCreateResponse: Codable {
    var jobID: String
    var status: String
    var estimatedInputTokens: Int
    var estimatedOutputTokens: Int
    var estimatedCostUSD: Double

    private enum CodingKeys: String, CodingKey {
        case jobID = "job_id"
        case status
        case estimatedInputTokens = "estimated_input_tokens"
        case estimatedOutputTokens = "estimated_output_tokens"
        case estimatedCostUSD = "estimated_cost_usd"
    }
}

nonisolated struct CloudAIJobSnapshot: Codable {
    var jobID: String
    var mode: CloudAIMode
    var status: String
    var progressMessage: String?
    var errorMessage: String?
    var safetyBlockReason: String?
    var resultImageBase64: String?

    private enum CodingKeys: String, CodingKey {
        case jobID = "job_id"
        case mode
        case status
        case progressMessage = "progress_message"
        case errorMessage = "error_message"
        case safetyBlockReason = "safety_block_reason"
        case resultImageBase64 = "result_image_base64"
    }

    var isTerminal: Bool {
        switch status {
        case "completed", "failed", "blocked", "canceled":
            true
        default:
            false
        }
    }
}

nonisolated struct CloudIDTemplatePreset: Codable, Identifiable, Hashable {
    var id: String
    var title: String
    var widthPx: Int
    var heightPx: Int
    var background: String

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case widthPx = "width_px"
        case heightPx = "height_px"
        case background
    }
}

nonisolated struct CloudAIPresetsResponse: Codable {
    var idPhotoTemplates: [CloudIDTemplatePreset]

    private enum CodingKeys: String, CodingKey {
        case idPhotoTemplates = "id_photo_templates"
    }
}
