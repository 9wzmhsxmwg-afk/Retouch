import Combine
import SwiftUI
import UIKit
import Vision

@MainActor
final class EditorViewModel: ObservableObject {
    @Published var selectedTab: BottomEditorTab = .auto
    @Published var settings = EditorAdjustments()

    @Published var sourceImage: UIImage?
    @Published var previewImage: UIImage?

    @Published var selectedDrawTool: DrawTool = .brush
    @Published var drawColor: Color = .white
    @Published var drawWidth: Double = 8.0

    @Published var strokes: [Stroke] = []
    @Published var textElements: [TextElement] = []
    @Published var shapeElements: [ShapeElement] = []

    @Published var recentProjects: [RetouchProjectSummary] = []

    @Published var activeProjectTitle = "Untitled"
    @Published var isRendering = false
    @Published var isWorking = false

    @Published var noticeMessage: String?
    @Published var errorMessage: String?
    @Published var smartRecommendation: SmartRecommendation?
    @Published var shareItems: [Any] = []
    @Published private(set) var filterPreviewImages: [String: UIImage] = [:]
    @Published private(set) var canPasteLook = false
    @Published private(set) var lookRecipes: [LookRecipe] = []
    @Published private(set) var favoriteFilterIDs: Set<String> = []
    @Published private(set) var qualityInsight: EditQualityInsight = .neutral
    @Published private(set) var styleVariants: [StyleVariantSuggestion] = []
    @Published private(set) var styleVariantPreviewImages: [String: UIImage] = [:]
    @Published private(set) var batchProgressText: String?
    @Published var selectedCloudAIMode: CloudAIMode = .headshot
    @Published var cloudAIPromptDraft: String = ""
    @Published var cloudStylePreset = "cinematic"
    @Published var cloudProductBackgroundStyle = "white"
    @Published var cloudQualitySetting = "medium"
    @Published var cloudPreserveIdentity = true
    @Published var cloudIDCountryCode = "US"
    @Published var cloudIDTemplateID = "US_PASSPORT_2x2"
    @Published private(set) var cloudIDTemplatePresets: [CloudIDTemplatePreset] = [
        CloudIDTemplatePreset(id: "US_PASSPORT_2x2", title: "US Passport 2x2", widthPx: 1200, heightPx: 1200, background: "white"),
        CloudIDTemplatePreset(id: "KR_ID_35x45", title: "Korea ID 35x45", widthPx: 1050, heightPx: 1350, background: "white"),
        CloudIDTemplatePreset(id: "EU_PASSPORT_35x45", title: "EU Passport 35x45", widthPx: 1050, heightPx: 1350, background: "white"),
        CloudIDTemplatePreset(id: "JP_ID_30x40", title: "Japan ID 30x40", widthPx: 900, heightPx: 1200, background: "white"),
        CloudIDTemplatePreset(id: "IN_PASSPORT_35x45", title: "India Passport 35x45", widthPx: 1050, heightPx: 1350, background: "white"),
        CloudIDTemplatePreset(id: "BR_PASSPORT_50x70", title: "Brazil Passport 50x70", widthPx: 1500, heightPx: 2100, background: "white")
    ]
    @Published private(set) var cloudAIStatusText: String?
    @Published private(set) var cloudAIIsRunning = false
    @Published private(set) var cloudAIJobStartedAt: Date?
    @Published private(set) var detectedFaceCount = 0
    @Published private(set) var detectedTextRegionCount = 0

    @Published private(set) var canUndo = false
    @Published private(set) var canRedo = false

    private(set) var activeProjectID: UUID?

    let quickFilters = QuickFilter.default
    var portraitQuickFilters: [QuickFilter] {
        quickFilters.filter { $0.group == .portrait }
    }
    var sceneQuickFilters: [QuickFilter] {
        quickFilters.filter { $0.group == .scene }
    }
    var favoriteQuickFilters: [QuickFilter] {
        quickFilters.filter { favoriteFilterIDs.contains($0.id) }
    }

    private let renderer = ImageRenderService()
    private let store = ProjectStore()
    private let lookRecipeStore = LookRecipeStore()
    private let cloudAIService = CloudAIService()
    private let renderQueue = DispatchQueue(label: "retouch.render.queue", qos: .userInitiated)
    private let maxHistoryDepth = 60
    private let favoriteFilterKey = "retouch.favorite.filter.ids"

    private var renderToken = UUID()
    private var recommendationToken = UUID()
    private var filterPreviewToken = UUID()
    private var styleVariantPreviewToken = UUID()
    private var faceAnalysisToken = UUID()
    private var exportCache: UIImage?
    private var temporaryShareURL: URL?
    private var copiedSettingsBuffer: EditorAdjustments?
    private var historyBaseline: EditorHistoryState?
    private var isApplyingHistoryState = false
    private var faceAnalysis = FaceAnalysis.none
    private var detectedFaceBoxes: [CGRect] = []
    private var detectedTextBoxes: [CGRect] = []
    private let cloudCountryTemplateMap: [String: String] = [
        "US": "US_PASSPORT_2x2",
        "KR": "KR_ID_35x45",
        "JP": "JP_ID_30x40",
        "EU": "EU_PASSPORT_35x45",
        "DE": "EU_PASSPORT_35x45",
        "FR": "EU_PASSPORT_35x45",
        "ES": "EU_PASSPORT_35x45",
        "IT": "EU_PASSPORT_35x45",
        "IN": "IN_PASSPORT_35x45",
        "BR": "BR_PASSPORT_50x70"
    ]

    private struct PreparedExportPayload {
        var data: Data
        var fileURL: URL
    }

    private struct EditorHistoryState: Equatable {
        var settings: EditorAdjustments
        var strokes: [Stroke]
        var textElements: [TextElement]
        var shapeElements: [ShapeElement]
    }

    private struct FaceAnalysis: Equatable {
        var faceCount: Int
        var largestFaceAreaRatio: Double

        static let none = FaceAnalysis(faceCount: 0, largestFaceAreaRatio: 0)
    }

    private var undoStack: [EditorHistoryState] = []
    private var redoStack: [EditorHistoryState] = []

    init() {
        loadFavoriteFilters()
        selectCloudAIMode(.headshot)
        Task {
            await refreshRecentProjects()
            await refreshLookRecipes()
            await refreshCloudAIPresets()
            loadFilterPreviewImagesIfNeeded()
        }
    }

    func loadFilterPreviewImagesIfNeeded() {
        guard filterPreviewImages.count != quickFilters.count else {
            return
        }

        guard let baseImage = UIImage(named: "FilterPreviewModel")?.normalizedImage() else {
            return
        }

        let token = UUID()
        filterPreviewToken = token
        let filters = quickFilters

        renderQueue.async { [weak self] in
            guard let self else { return }

            var thumbnails: [String: UIImage] = [:]
            for filter in filters {
                if let preview = self.renderer.renderFilterThumbnail(
                    baseImage: baseImage,
                    filterID: filter.id,
                    intensity: min(1.0, max(0.55, filter.intensity + 0.40))
                ) {
                    thumbnails[filter.id] = preview
                }
            }

            DispatchQueue.main.async {
                guard self.filterPreviewToken == token else {
                    return
                }
                self.filterPreviewImages = thumbnails
            }
        }
    }

    func startNewProject(with image: UIImage, title: String = "Untitled") {
        sourceImage = image.normalizedImage()
        previewImage = sourceImage
        isRendering = false
        activeProjectID = nil
        activeProjectTitle = title

        settings = EditorAdjustments()
        selectedTab = .auto

        strokes = []
        textElements = []
        shapeElements = []
        resetHistoryTracking()

        exportCache = nil
        smartRecommendation = nil
        clearShareItems()
        analyzeSensitiveRegionsIfNeeded(for: image)
        updateDifferentiatorSignals()
        refreshSmartRecommendation()
    }

    func scheduleRender(recordHistory: Bool = true) {
        guard let sourceImage else {
            return
        }

        if recordHistory {
            captureHistoryIfNeeded()
        } else if historyBaseline == nil {
            historyBaseline = makeHistoryState()
            updateUndoRedoAvailability()
        }
        updateDifferentiatorSignals()

        let token = UUID()
        renderToken = token
        isRendering = true

        let settingsSnapshot = settings
        let drawingSnapshot = DrawingSnapshot(
            strokes: strokes,
            texts: textElements,
            shapes: shapeElements
        )
        let faceBoxesSnapshot = detectedFaceBoxes
        let textBoxesSnapshot = detectedTextBoxes

        renderQueue.async { [weak self] in
            guard let self else { return }

            let rendered = self.renderer.renderPreview(
                baseImage: sourceImage,
                settings: settingsSnapshot,
                drawing: drawingSnapshot,
                faceBoxes: faceBoxesSnapshot,
                textBoxes: textBoxesSnapshot
            )

            DispatchQueue.main.async {
                guard self.renderToken == token else {
                    return
                }

                self.previewImage = rendered ?? sourceImage
                self.exportCache = nil
                self.isRendering = false
            }
        }
    }

    func toggleFavoriteFilter(_ id: String) {
        if favoriteFilterIDs.contains(id) {
            favoriteFilterIDs.remove(id)
            noticeMessage = "Removed from favorite filters."
        } else {
            favoriteFilterIDs.insert(id)
            noticeMessage = "Added to favorite filters."
        }
        saveFavoriteFilters()
    }

    func applyFilter(id: String) {
        settings.selectedFilterID = id
        if let filter = quickFilters.first(where: { $0.id == id }) {
            settings.filterStrength = min(1.0, max(0.45, filter.intensity + 0.42))
        }
        scheduleRender()
    }

    func setFilterStrength(_ value: Double) {
        settings.filterStrength = min(1.0, max(0.4, value))
        scheduleRender()
    }

    func filterStrengthValue() -> Double {
        settings.filterStrength
    }

    func commitStroke(points: [StrokePoint]) {
        guard selectedDrawTool.isStrokeTool else {
            return
        }

        let stroke = Stroke(
            tool: selectedDrawTool,
            colorHex: drawColor.hexRGBA,
            lineWidth: drawWidth,
            points: points
        )

        strokes.append(stroke)
        scheduleRender()
    }

    func addQuickText() {
        let item = TextElement(
            text: "RETRO",
            colorHex: drawColor.hexRGBA,
            fontSize: 28,
            x: 0.35,
            y: 0.45
        )

        textElements.append(item)
        scheduleRender()
    }

    func addQuickShape() {
        let shape = ShapeElement(
            kind: .rectangle,
            strokeHex: drawColor.hexRGBA,
            lineWidth: max(2, drawWidth * 0.35),
            x: 0.2,
            y: 0.2,
            width: 0.45,
            height: 0.35
        )

        shapeElements.append(shape)
        scheduleRender()
    }

    func undo() {
        guard let previousState = undoStack.popLast() else {
            return
        }

        let currentState = makeHistoryState()
        redoStack.append(currentState)
        if redoStack.count > maxHistoryDepth {
            redoStack.removeFirst(redoStack.count - maxHistoryDepth)
        }
        applyHistoryState(previousState)
        historyBaseline = previousState
        updateUndoRedoAvailability()
        scheduleRender(recordHistory: false)
    }

    func redo() {
        guard let nextState = redoStack.popLast() else {
            return
        }

        let currentState = makeHistoryState()
        undoStack.append(currentState)
        if undoStack.count > maxHistoryDepth {
            undoStack.removeFirst(undoStack.count - maxHistoryDepth)
        }
        applyHistoryState(nextState)
        historyBaseline = nextState
        updateUndoRedoAvailability()
        scheduleRender(recordHistory: false)
    }

    func runRemoveAI() {
        settings.removeStrength = min(1.0, settings.removeStrength + 0.2)
        noticeMessage = "AI blemish cleanup applied."
        scheduleRender()
    }

    func runSubjectFocusAI() {
        if settings.subjectFocusStrength < 0.1 {
            settings.subjectFocusStrength = 0.65
        } else {
            settings.subjectFocusStrength = 0.0
        }
        noticeMessage = settings.subjectFocusStrength > 0 ? "AI subject focus turned on." : "AI subject focus turned off."
        scheduleRender()
    }

    func runBeautyAI() {
        settings.beautyStrength = min(0.8, settings.beautyStrength + 0.1)
        settings.skinTexture = min(0.65, settings.skinTexture + 0.06)
        noticeMessage = "AI beauty retouch applied."
        scheduleRender()
    }

    func runRelightAI() {
        settings.brightness = clamp(settings.brightness + 0.05, in: FineTuneKey.brightness.range)
        settings.shadows = clamp(settings.shadows + 0.10, in: FineTuneKey.shadows.range)
        settings.highlights = clamp(settings.highlights - 0.06, in: FineTuneKey.highlights.range)
        settings.filterStrength = max(settings.filterStrength, 0.80)
        noticeMessage = "AI relight applied."
        scheduleRender()
    }

    func runToneBalanceAI() {
        settings.selectedFilterID = settings.selectedFilterID == "mono" ? "clean" : settings.selectedFilterID
        settings.warmth = clamp(settings.warmth * 0.45, in: FineTuneKey.warmth.range)
        settings.contrast = clamp((settings.contrast * 0.5) + 0.08, in: FineTuneKey.contrast.range)
        settings.saturation = clamp((settings.saturation * 0.5) + 0.08, in: FineTuneKey.saturation.range)
        settings.highlights = clamp(settings.highlights - 0.04, in: FineTuneKey.highlights.range)
        settings.shadows = clamp(settings.shadows + 0.04, in: FineTuneKey.shadows.range)
        noticeMessage = "AI tone balance applied."
        scheduleRender()
    }

    func runBackgroundCleanAI() {
        settings.removeStrength = min(0.65, settings.removeStrength + 0.14)
        settings.subjectFocusStrength = min(0.80, max(0.34, settings.subjectFocusStrength + 0.16))
        settings.vignette = min(0.30, settings.vignette + 0.05)
        settings.filterStrength = max(settings.filterStrength, 0.78)
        noticeMessage = "AI background cleanup applied."
        scheduleRender()
    }

    func runPortraitDetailAI() {
        settings.sharpness = min(0.75, settings.sharpness + 0.12)
        settings.skinTexture = min(0.50, settings.skinTexture + 0.07)
        settings.subjectFocusStrength = min(0.72, settings.subjectFocusStrength + 0.12)
        settings.contrast = clamp(settings.contrast + 0.05, in: FineTuneKey.contrast.range)
        noticeMessage = "AI detail enhancement applied."
        scheduleRender()
    }

    func runColorPopAI() {
        if settings.selectedFilterID == "mono" {
            settings.selectedFilterID = "daily"
        }

        settings.saturation = clamp(settings.saturation + 0.10, in: FineTuneKey.saturation.range)
        settings.contrast = clamp(settings.contrast + 0.07, in: FineTuneKey.contrast.range)
        settings.warmth = clamp(settings.warmth + 0.02, in: FineTuneKey.warmth.range)
        settings.filterStrength = max(settings.filterStrength, 0.84)
        noticeMessage = "AI color pop applied."
        scheduleRender()
    }

    func toggleFacePrivacyBlur() {
        if settings.privacyFaceBlurStrength > 0.01 {
            settings.privacyFaceBlurStrength = 0.0
            noticeMessage = "Face privacy blur disabled."
        } else {
            settings.privacyFaceBlurStrength = 0.84
            noticeMessage = "Face privacy blur enabled."
        }
        scheduleRender()
    }

    func toggleTextPrivacyBlur() {
        if settings.privacyTextBlurStrength > 0.01 {
            settings.privacyTextBlurStrength = 0.0
            noticeMessage = "Text privacy blur disabled."
        } else {
            settings.privacyTextBlurStrength = 0.90
            noticeMessage = "Text privacy blur enabled."
        }
        scheduleRender()
    }

    func applySafeSharePrivacyPreset() {
        settings.privacyFaceBlurStrength = max(settings.privacyFaceBlurStrength, 0.84)
        settings.privacyTextBlurStrength = max(settings.privacyTextBlurStrength, 0.90)
        settings.privacyKeepPrimaryFace = false
        noticeMessage = "Safe Share privacy preset applied."
        scheduleRender()
    }

    func clearPrivacyRedaction() {
        settings.privacyFaceBlurStrength = 0.0
        settings.privacyTextBlurStrength = 0.0
        settings.privacyKeepPrimaryFace = false
        noticeMessage = "Privacy redaction reset."
        scheduleRender()
    }

    func selectCloudAIMode(_ mode: CloudAIMode) {
        selectedCloudAIMode = mode
        let defaults = CloudAIJobOptions.defaults(for: mode)
        cloudQualitySetting = defaults.quality
        cloudPreserveIdentity = defaults.preserveIdentity

        if mode == .style {
            cloudStylePreset = defaults.stylePreset ?? "cinematic"
        }
        if mode == .product {
            cloudProductBackgroundStyle = defaults.productBackgroundStyle ?? "white"
        }
        if mode == .idPhoto {
            cloudIDCountryCode = defaults.countryCode ?? "US"
            cloudIDTemplateID = defaults.idTemplate ?? cloudTemplateID(forCountryCode: cloudIDCountryCode)
        }
        if cloudAIPromptDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            cloudAIPromptDraft = mode.defaultPrompt
        }
    }

    func setCloudIDCountry(_ code: String) {
        let normalized = code.uppercased()
        cloudIDCountryCode = normalized
        let templateID = cloudTemplateID(forCountryCode: normalized)
        if cloudIDTemplatePresets.contains(where: { $0.id == templateID }) {
            cloudIDTemplateID = templateID
        } else if let first = cloudIDTemplatePresets.first {
            cloudIDTemplateID = first.id
        }
    }

    func refreshCloudAIPresets() async {
        do {
            let presets = try await cloudAIService.fetchPresets()
            guard !presets.isEmpty else {
                return
            }
            cloudIDTemplatePresets = presets
            if !presets.contains(where: { $0.id == cloudIDTemplateID }) {
                cloudIDTemplateID = presets.first?.id ?? cloudIDTemplateID
            }
        } catch {
            // Keep local fallback presets for offline/local development runs.
        }
    }

    func runCloudAIPipeline(mode: CloudAIMode? = nil) {
        guard let sourceImage else {
            errorMessage = "Import or capture a photo first."
            return
        }
        guard !cloudAIIsRunning else {
            return
        }

        let targetMode = mode ?? selectedCloudAIMode
        selectedCloudAIMode = targetMode

        let normalizedPrompt = cloudAIPromptDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        let prompt = normalizedPrompt.isEmpty ? targetMode.defaultPrompt : normalizedPrompt
        let options = cloudOptions(for: targetMode)

        cloudAIIsRunning = true
        cloudAIStatusText = "Uploading"
        cloudAIJobStartedAt = Date()
        noticeMessage = nil
        errorMessage = nil

        Task {
            do {
                let generated = try await cloudAIService.runModeJob(
                    mode: targetMode,
                    sourceImage: sourceImage,
                    prompt: prompt,
                    options: options,
                    onStatus: { status in
                        Task { @MainActor in
                            self.cloudAIStatusText = status
                        }
                    }
                )

                self.sourceImage = generated
                self.previewImage = generated
                self.activeProjectID = nil
                self.activeProjectTitle = "\(targetMode.title) AI Result"

                self.settings = EditorAdjustments()
                self.selectedTab = .auto

                self.strokes = []
                self.textElements = []
                self.shapeElements = []
                self.resetHistoryTracking()

                self.exportCache = nil
                self.clearShareItems()
                self.analyzeSensitiveRegionsIfNeeded(for: generated)
                self.updateDifferentiatorSignals()
                self.refreshSmartRecommendation()

                self.noticeMessage = "\(targetMode.title) cloud AI result generated."
                self.cloudAIStatusText = "Completed"
            } catch {
                self.errorMessage = error.localizedDescription
                self.cloudAIStatusText = "Failed"
            }

            self.cloudAIIsRunning = false
        }
    }

    func applyNaturalGuard() {
        settings.beautyStrength = min(settings.beautyStrength, 0.34)
        settings.skinTexture = min(settings.skinTexture, 0.38)
        settings.removeStrength = min(settings.removeStrength, 0.30)
        settings.clarity = min(settings.clarity, 0.44)
        settings.sharpness = min(settings.sharpness, 0.58)
        settings.saturation = clamp(settings.saturation, in: -0.12...0.28)
        settings.vibrance = clamp(settings.vibrance, in: -0.10...0.34)
        settings.highlights = clamp(settings.highlights, in: -0.24...0.24)
        settings.shadows = clamp(settings.shadows, in: -0.24...0.28)
        settings.halation = min(settings.halation, 0.20)
        settings.bloom = min(settings.bloom, 0.24)
        noticeMessage = "Natural Guard reduced over-editing risk."
        scheduleRender()
    }

    func applyStyleVariant(_ variant: StyleVariantSuggestion) {
        settings = variant.settings
        noticeMessage = "Applied variant: \(variant.title)."
        scheduleRender()
    }

    func applyPopularPortraitAction(_ id: String) {
        switch id {
        case "quick":
            applyOneTapPreset("selfie")

        case "skin":
            applyBeautyPreset("natural")

        case "clear":
            settings.selectedFilterID = settings.selectedFilterID == "mono" ? "clean" : settings.selectedFilterID
            settings.filterStrength = max(settings.filterStrength, 0.76)
            settings.skinTexture = max(settings.skinTexture, 0.32)
            settings.beautyStrength = max(settings.beautyStrength, 0.28)
            settings.removeStrength = max(settings.removeStrength, 0.26)
            settings.highlights = min(-0.04, settings.highlights)
            noticeMessage = "Blemish cleanup applied."
            scheduleRender()

        case "focus":
            settings.selectedFilterID = settings.selectedFilterID == "mono" ? "clean" : settings.selectedFilterID
            settings.filterStrength = max(settings.filterStrength, 0.72)
            settings.contrast = max(settings.contrast, 0.16)
            settings.sharpness = max(settings.sharpness, 0.40)
            settings.subjectFocusStrength = max(settings.subjectFocusStrength, 0.42)
            noticeMessage = "Portrait clarity adjustment applied."
            scheduleRender()

        case "night":
            applyOneTapPreset("night")

        default:
            break
        }
    }

    func applyOneTapPreset(_ id: String) {
        switch id {
        case "daily":
            settings.selectedFilterID = "daily"
            settings.filterStrength = 0.82
            settings.autoFixEnabled = true
            settings.brightness = 0.03
            settings.contrast = 0.09
            settings.saturation = 0.10
            settings.warmth = 0.04
            settings.highlights = -0.06
            settings.shadows = 0.08
            settings.sharpness = 0.28
            settings.skinTexture = 0.28
            settings.beautyStrength = 0.20
            settings.grain = 0.08
            settings.vignette = 0.02
            settings.fade = 0.02
            settings.removeStrength = 0.15
            settings.subjectFocusStrength = 0.20
            noticeMessage = "Daily preset applied."

        case "selfie":
            settings.selectedFilterID = "selfie"
            settings.filterStrength = 0.88
            settings.autoFixEnabled = true
            settings.brightness = 0.04
            settings.contrast = 0.08
            settings.saturation = 0.14
            settings.warmth = 0.05
            settings.highlights = -0.10
            settings.shadows = 0.12
            settings.sharpness = 0.33
            settings.skinTexture = 0.33
            settings.beautyStrength = 0.30
            settings.grain = 0.06
            settings.vignette = 0.04
            settings.fade = 0.01
            settings.removeStrength = 0.24
            settings.subjectFocusStrength = 0.22
            noticeMessage = "Selfie preset applied."

        case "mood":
            settings.selectedFilterID = "film_soft"
            settings.filterStrength = 0.90
            settings.autoFixEnabled = true
            settings.brightness = 0.01
            settings.contrast = 0.15
            settings.saturation = 0.05
            settings.warmth = 0.08
            settings.highlights = -0.12
            settings.shadows = 0.06
            settings.sharpness = 0.24
            settings.skinTexture = 0.20
            settings.beautyStrength = 0.16
            settings.grain = 0.24
            settings.vignette = 0.18
            settings.fade = 0.14
            settings.removeStrength = 0.08
            settings.subjectFocusStrength = 0.30
            noticeMessage = "Mood preset applied."

        case "kbeauty":
            settings.selectedFilterID = "kbeauty"
            settings.filterStrength = 0.92
            settings.autoFixEnabled = true
            settings.brightness = 0.05
            settings.contrast = 0.07
            settings.saturation = 0.10
            settings.warmth = 0.06
            settings.highlights = -0.12
            settings.shadows = 0.14
            settings.sharpness = 0.30
            settings.skinTexture = 0.36
            settings.beautyStrength = 0.34
            settings.grain = 0.04
            settings.vignette = 0.03
            settings.fade = 0.01
            settings.removeStrength = 0.24
            settings.subjectFocusStrength = 0.20
            noticeMessage = "K-Beauty preset applied."

        case "travel":
            settings.selectedFilterID = "travel_boost"
            settings.filterStrength = 0.90
            settings.autoFixEnabled = true
            settings.brightness = 0.05
            settings.contrast = 0.14
            settings.saturation = 0.16
            settings.warmth = 0.08
            settings.highlights = -0.08
            settings.shadows = 0.10
            settings.sharpness = 0.34
            settings.skinTexture = 0.24
            settings.beautyStrength = 0.18
            settings.grain = 0.09
            settings.vignette = 0.11
            settings.fade = 0.02
            settings.removeStrength = 0.08
            settings.subjectFocusStrength = 0.22
            noticeMessage = "Travel Boost preset applied."

        case "city":
            settings.selectedFilterID = "city_pop"
            settings.filterStrength = 0.88
            settings.autoFixEnabled = true
            settings.brightness = 0.02
            settings.contrast = 0.18
            settings.saturation = 0.12
            settings.warmth = -0.05
            settings.highlights = -0.08
            settings.shadows = 0.10
            settings.sharpness = 0.42
            settings.skinTexture = 0.20
            settings.beautyStrength = 0.14
            settings.grain = 0.10
            settings.vignette = 0.12
            settings.fade = 0.05
            settings.removeStrength = 0.10
            settings.subjectFocusStrength = 0.24
            noticeMessage = "City Pop preset applied."

        case "sunset":
            settings.selectedFilterID = "sunset_film"
            settings.filterStrength = 0.92
            settings.autoFixEnabled = true
            settings.brightness = 0.03
            settings.contrast = 0.12
            settings.saturation = 0.08
            settings.warmth = 0.20
            settings.highlights = -0.12
            settings.shadows = 0.08
            settings.sharpness = 0.26
            settings.skinTexture = 0.22
            settings.beautyStrength = 0.16
            settings.grain = 0.18
            settings.vignette = 0.16
            settings.fade = 0.14
            settings.removeStrength = 0.08
            settings.subjectFocusStrength = 0.20
            noticeMessage = "Sunset Film preset applied."

        case "rainy":
            settings.selectedFilterID = "rainy_mood"
            settings.filterStrength = 0.88
            settings.autoFixEnabled = true
            settings.brightness = 0.04
            settings.contrast = 0.10
            settings.saturation = -0.04
            settings.warmth = -0.14
            settings.highlights = -0.06
            settings.shadows = 0.12
            settings.sharpness = 0.22
            settings.skinTexture = 0.22
            settings.beautyStrength = 0.14
            settings.grain = 0.16
            settings.vignette = 0.10
            settings.fade = 0.17
            settings.removeStrength = 0.12
            settings.subjectFocusStrength = 0.26
            noticeMessage = "Rainy Mood preset applied."

        case "night":
            settings.selectedFilterID = "night"
            settings.filterStrength = 0.92
            settings.autoFixEnabled = true
            settings.brightness = 0.18
            settings.contrast = 0.18
            settings.saturation = 0.08
            settings.warmth = 0.01
            settings.highlights = -0.20
            settings.shadows = 0.22
            settings.sharpness = 0.30
            settings.skinTexture = 0.24
            settings.beautyStrength = 0.18
            settings.grain = 0.12
            settings.vignette = 0.14
            settings.fade = 0.05
            settings.removeStrength = 0.12
            settings.subjectFocusStrength = 0.42
            noticeMessage = "Night preset applied."

        default:
            break
        }

        scheduleRender()
    }

    func applyBeautyPreset(_ id: String) {
        switch id {
        case "natural":
            settings.selectedFilterID = "glass"
            settings.filterStrength = max(settings.filterStrength, 0.78)
            settings.skinTexture = 0.22
            settings.beautyStrength = 0.18
            settings.removeStrength = 0.10
            settings.sharpness = max(settings.sharpness, 0.24)
            settings.brightness = max(settings.brightness, 0.01)
            noticeMessage = "Natural skin retouch applied."

        case "glow":
            settings.selectedFilterID = "blossom"
            settings.filterStrength = max(settings.filterStrength, 0.84)
            settings.skinTexture = 0.30
            settings.beautyStrength = 0.32
            settings.removeStrength = 0.20
            settings.highlights = min(0.2, settings.highlights + 0.05)
            settings.brightness = max(settings.brightness, 0.03)
            settings.saturation = max(settings.saturation, 0.08)
            noticeMessage = "Glow adjustment applied."

        case "clear":
            settings.selectedFilterID = "clean"
            settings.filterStrength = 0.70
            settings.skinTexture = 0.36
            settings.beautyStrength = 0.38
            settings.removeStrength = 0.30
            settings.sharpness = max(settings.sharpness, 0.38)
            settings.subjectFocusStrength = max(settings.subjectFocusStrength, 0.20)
            noticeMessage = "Clear adjustment applied."

        default:
            break
        }

        scheduleRender()
    }

    func applyRetouchPreset(_ id: String) {
        switch id {
        case "natural_skin":
            settings.selectedFilterID = "glass"
            settings.filterStrength = max(settings.filterStrength, 0.80)
            settings.beautyStrength = max(settings.beautyStrength, 0.24)
            settings.skinTexture = max(settings.skinTexture, 0.28)
            settings.removeStrength = max(settings.removeStrength, 0.12)
            settings.highlights = min(settings.highlights, -0.06)
            settings.shadows = max(settings.shadows, 0.10)
            noticeMessage = "Natural Skin retouch applied."

        case "portrait_depth":
            settings.selectedFilterID = "contour"
            settings.filterStrength = max(settings.filterStrength, 0.84)
            settings.clarity = max(settings.clarity, 0.38)
            settings.sharpness = max(settings.sharpness, 0.34)
            settings.subjectFocusStrength = max(settings.subjectFocusStrength, 0.45)
            settings.dehaze = max(settings.dehaze, 0.18)
            noticeMessage = "Portrait Depth retouch applied."

        case "soft_glam":
            settings.selectedFilterID = "blossom"
            settings.filterStrength = max(settings.filterStrength, 0.88)
            settings.skinTexture = max(settings.skinTexture, 0.34)
            settings.beautyStrength = max(settings.beautyStrength, 0.36)
            settings.bloom = max(settings.bloom, 0.18)
            settings.halation = max(settings.halation, 0.12)
            settings.vibrance = max(settings.vibrance, 0.12)
            noticeMessage = "Soft Glam retouch applied."

        case "studio_face":
            settings.selectedFilterID = "studio_pop"
            settings.filterStrength = max(settings.filterStrength, 0.88)
            settings.clarity = max(settings.clarity, 0.44)
            settings.sharpness = max(settings.sharpness, 0.42)
            settings.blackPoint = max(settings.blackPoint, 0.08)
            settings.dehaze = max(settings.dehaze, 0.22)
            settings.subjectFocusStrength = max(settings.subjectFocusStrength, 0.36)
            noticeMessage = "Studio Face retouch applied."

        case "clean_beauty":
            settings.selectedFilterID = "clean"
            settings.filterStrength = max(settings.filterStrength, 0.78)
            settings.beautyStrength = max(settings.beautyStrength, 0.30)
            settings.removeStrength = max(settings.removeStrength, 0.26)
            settings.skinTexture = max(settings.skinTexture, 0.32)
            settings.vibrance = max(settings.vibrance, 0.10)
            settings.tint = clamp(settings.tint + 0.05, in: FineTuneKey.tint.range)
            noticeMessage = "Clean Beauty retouch applied."

        default:
            break
        }

        scheduleRender()
    }

    func applyTonePreset(_ id: String) {
        switch id {
        case "bright_soft":
            settings.brightness = 0.18
            settings.contrast = 0.03
            settings.saturation = 0.08
            settings.vibrance = 0.12
            settings.warmth = 0.02
            settings.highlights = -0.05
            settings.shadows = 0.15
            settings.bloom = 0.06
            noticeMessage = "Adjusted brighter and softer."

        case "contrast_clean":
            settings.brightness = 0.03
            settings.contrast = 0.20
            settings.saturation = 0.08
            settings.vibrance = 0.10
            settings.warmth = 0.00
            settings.clarity = 0.36
            settings.dehaze = 0.18
            settings.sharpness = 0.42
            noticeMessage = "Crisp tone applied."

        case "warm_skin":
            settings.brightness = 0.05
            settings.contrast = 0.08
            settings.saturation = 0.08
            settings.vibrance = 0.14
            settings.warmth = 0.20
            settings.tint = 0.06
            settings.highlights = -0.05
            settings.shadows = 0.08
            noticeMessage = "Adjusted to a warm skin tone."

        case "cool_clear":
            settings.brightness = 0.03
            settings.contrast = 0.10
            settings.saturation = 0.04
            settings.vibrance = 0.08
            settings.warmth = -0.20
            settings.tint = -0.06
            settings.dehaze = 0.16
            settings.sharpness = max(0.28, settings.sharpness)
            noticeMessage = "Adjusted to clear cool tone."

        case "film_mood":
            settings.selectedFilterID = "film_matte"
            settings.filterStrength = 0.90
            settings.brightness = 0.01
            settings.contrast = 0.14
            settings.saturation = -0.02
            settings.warmth = 0.07
            settings.highlights = -0.10
            settings.shadows = 0.05
            settings.blackPoint = 0.14
            settings.halation = 0.16
            settings.grain = 0.28
            settings.vignette = 0.20
            settings.fade = 0.18
            noticeMessage = "Film mood applied."

        case "reset":
            let keepFilter = settings.selectedFilterID
            let keepStrength = settings.filterStrength
            let keepAuto = settings.autoFixEnabled
            settings = EditorAdjustments()
            settings.selectedFilterID = keepFilter
            settings.filterStrength = keepStrength
            settings.autoFixEnabled = keepAuto
            noticeMessage = "Tone adjustments reset to defaults."

        default:
            break
        }

        scheduleRender()
    }

    func fineTuneValue(_ key: FineTuneKey) -> Double {
        switch key {
        case .brightness:
            settings.brightness
        case .contrast:
            settings.contrast
        case .saturation:
            settings.saturation
        case .vibrance:
            settings.vibrance
        case .warmth:
            settings.warmth
        case .tint:
            settings.tint
        case .highlights:
            settings.highlights
        case .shadows:
            settings.shadows
        case .blackPoint:
            settings.blackPoint
        case .clarity:
            settings.clarity
        case .dehaze:
            settings.dehaze
        case .sharpness:
            settings.sharpness
        case .skinTexture:
            settings.skinTexture
        case .bloom:
            settings.bloom
        case .halation:
            settings.halation
        case .grain:
            settings.grain
        case .vignette:
            settings.vignette
        case .fade:
            settings.fade
        }
    }

    func stepFineTune(_ key: FineTuneKey, direction: Int) {
        let delta = key.step * Double(direction >= 0 ? 1 : -1)

        switch key {
        case .brightness:
            settings.brightness = clamp(settings.brightness + delta, in: key.range)
        case .contrast:
            settings.contrast = clamp(settings.contrast + delta, in: key.range)
        case .saturation:
            settings.saturation = clamp(settings.saturation + delta, in: key.range)
        case .vibrance:
            settings.vibrance = clamp(settings.vibrance + delta, in: key.range)
        case .warmth:
            settings.warmth = clamp(settings.warmth + delta, in: key.range)
        case .tint:
            settings.tint = clamp(settings.tint + delta, in: key.range)
        case .highlights:
            settings.highlights = clamp(settings.highlights + delta, in: key.range)
        case .shadows:
            settings.shadows = clamp(settings.shadows + delta, in: key.range)
        case .blackPoint:
            settings.blackPoint = clamp(settings.blackPoint + delta, in: key.range)
        case .clarity:
            settings.clarity = clamp(settings.clarity + delta, in: key.range)
        case .dehaze:
            settings.dehaze = clamp(settings.dehaze + delta, in: key.range)
        case .sharpness:
            settings.sharpness = clamp(settings.sharpness + delta, in: key.range)
        case .skinTexture:
            settings.skinTexture = clamp(settings.skinTexture + delta, in: key.range)
        case .bloom:
            settings.bloom = clamp(settings.bloom + delta, in: key.range)
        case .halation:
            settings.halation = clamp(settings.halation + delta, in: key.range)
        case .grain:
            settings.grain = clamp(settings.grain + delta, in: key.range)
        case .vignette:
            settings.vignette = clamp(settings.vignette + delta, in: key.range)
        case .fade:
            settings.fade = clamp(settings.fade + delta, in: key.range)
        }

        scheduleRender()
    }

    func curveValue(_ component: CurveComponent) -> Double {
        switch component {
        case .shadows:
            settings.curves.shadows
        case .midtones:
            settings.curves.midtones
        case .highlights:
            settings.curves.highlights
        }
    }

    func stepCurve(_ component: CurveComponent, direction: Int) {
        let delta = component.step * Double(direction >= 0 ? 1 : -1)

        switch component {
        case .shadows:
            settings.curves.shadows = clamp(settings.curves.shadows + delta, in: component.range)
        case .midtones:
            settings.curves.midtones = clamp(settings.curves.midtones + delta, in: component.range)
        case .highlights:
            settings.curves.highlights = clamp(settings.curves.highlights + delta, in: component.range)
        }

        scheduleRender()
    }

    func applyCurvePreset(_ id: String) {
        switch id {
        case "soft_contrast":
            settings.curves.shadows = -0.12
            settings.curves.midtones = 0.08
            settings.curves.highlights = 0.12
            noticeMessage = "Soft Contrast curve applied."
        case "matte_film":
            settings.curves.shadows = 0.26
            settings.curves.midtones = -0.08
            settings.curves.highlights = -0.10
            settings.fade = max(settings.fade, 0.16)
            noticeMessage = "Matte Film curve applied."
        case "clean_pop":
            settings.curves.shadows = -0.20
            settings.curves.midtones = 0.10
            settings.curves.highlights = 0.18
            settings.clarity = max(settings.clarity, 0.30)
            noticeMessage = "Clean Pop curve applied."
        case "reset":
            settings.curves = CurveSettings()
            noticeMessage = "Curve values reset."
        default:
            return
        }

        scheduleRender()
    }

    func hslValue(_ channel: HSLColorChannel, component: HSLComponent) -> Double {
        let values = settings.hsl.settings(for: channel)
        switch component {
        case .hue:
            return values.hue
        case .saturation:
            return values.saturation
        case .luminance:
            return values.luminance
        }
    }

    func stepHSL(_ channel: HSLColorChannel, component: HSLComponent, direction: Int) {
        var channelSettings = settings.hsl.settings(for: channel)
        let delta = component.step * Double(direction >= 0 ? 1 : -1)

        switch component {
        case .hue:
            channelSettings.hue = clamp(channelSettings.hue + delta, in: component.range)
        case .saturation:
            channelSettings.saturation = clamp(channelSettings.saturation + delta, in: component.range)
        case .luminance:
            channelSettings.luminance = clamp(channelSettings.luminance + delta, in: component.range)
        }

        settings.hsl.set(channelSettings, for: channel)
        scheduleRender()
    }

    func resetHSL() {
        settings.hsl = HSLSettings()
        noticeMessage = "HSL mixer reset."
        scheduleRender()
    }

    func refreshSmartRecommendation() {
        guard let sourceImage else {
            smartRecommendation = nil
            return
        }

        let token = UUID()
        recommendationToken = token

        renderQueue.async { [weak self] in
            guard let self else { return }

            let recommendation = self.renderer.makeSmartRecommendation(for: sourceImage)

            DispatchQueue.main.async {
                guard self.recommendationToken == token else {
                    return
                }

                self.smartRecommendation = recommendation
            }
        }
    }

    func applySmartRecommendation() {
        guard let recommendation = smartRecommendation else {
            return
        }

        settings = recommendation.settings
        noticeMessage = "Applied recommended values for \(recommendation.title)."
        scheduleRender()
    }

    func refreshRecentProjects() async {
        do {
            let projects = try await store.fetchRecentProjects(limit: 50)
            recentProjects = projects
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func openProject(_ summary: RetouchProjectSummary) async {
        isWorking = true
        defer { isWorking = false }

        do {
            let loaded = try await store.loadProject(id: summary.id)
            guard let originalImage = UIImage(data: loaded.originalImageData) else {
                throw ProjectStoreError.invalidImageData
            }

            sourceImage = originalImage.normalizedImage()
            previewImage = loaded.previewImageData.flatMap(UIImage.init(data:)) ?? sourceImage

            settings = loaded.manifest.settings
            strokes = loaded.drawing.strokes
            textElements = loaded.manifest.textElements
            shapeElements = loaded.manifest.shapeElements

            activeProjectID = loaded.manifest.id
            activeProjectTitle = loaded.manifest.title

            resetHistoryTracking()

            exportCache = nil
            clearShareItems()
            selectedTab = .auto
            analyzeSensitiveRegionsIfNeeded(for: originalImage)
            updateDifferentiatorSignals()
            scheduleRender(recordHistory: false)
            refreshSmartRecommendation()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func saveCurrentProject() async {
        guard let sourceImage else {
            errorMessage = "No image to save."
            return
        }

        isWorking = true
        defer { isWorking = false }

        do {
            let preview = await makeExportImage() ?? previewImage ?? sourceImage
            let projectID = try await store.saveProject(
                id: activeProjectID,
                title: activeProjectTitle,
                originalImage: sourceImage,
                previewImage: preview,
                settings: settings,
                strokes: strokes,
                textElements: textElements,
                shapeElements: shapeElements
            )

            activeProjectID = projectID
            noticeMessage = "Project saved."
            await refreshRecentProjects()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func makeExportImage() async -> UIImage? {
        if let exportCache {
            return exportCache
        }

        guard let sourceImage else {
            return nil
        }

        let settingsSnapshot = settings
        let drawingSnapshot = DrawingSnapshot(
            strokes: strokes,
            texts: textElements,
            shapes: shapeElements
        )
        let faceBoxesSnapshot = detectedFaceBoxes
        let textBoxesSnapshot = detectedTextBoxes

        return await withCheckedContinuation { continuation in
            renderQueue.async { [weak self] in
                guard let self else {
                    continuation.resume(returning: nil)
                    return
                }

                let rendered = self.renderer.renderExport(
                    baseImage: sourceImage,
                    settings: settingsSnapshot,
                    drawing: drawingSnapshot,
                    faceBoxes: faceBoxesSnapshot,
                    textBoxes: textBoxesSnapshot
                )

                DispatchQueue.main.async {
                    self.exportCache = rendered
                    continuation.resume(returning: rendered)
                }
            }
        }
    }

    func saveExportToPhotos(format: ExportFormat, cropRatio: CropRatioPreset) async {
        guard let payload = await prepareExportPayload(for: format, cropRatio: cropRatio) else {
            errorMessage = "Could not generate export image."
            return
        }

        isWorking = true
        defer { isWorking = false }

        do {
            try await PhotoLibraryExporter.saveImageData(payload.data, fileExtension: format.fileExtension)
            noticeMessage = "Saved to Photos as \(format.label) / \(cropRatio.label)."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func prepareShare(format: ExportFormat, cropRatio: CropRatioPreset) async {
        guard let payload = await prepareExportPayload(for: format, cropRatio: cropRatio) else {
            errorMessage = "Could not prepare an image to share."
            return
        }

        replaceTemporaryShareURL(with: payload.fileURL)
        shareItems = [payload.fileURL]
    }

    func clearMessages() {
        noticeMessage = nil
        errorMessage = nil
    }

    func clearShareItems() {
        shareItems = []
        removeTemporaryShareFile()
    }

    func copyCurrentLook() {
        copiedSettingsBuffer = settings
        canPasteLook = true
        noticeMessage = "Current adjustments copied."
    }

    func pasteCopiedLook() {
        guard let copiedSettingsBuffer else {
            noticeMessage = "No copied adjustments found."
            canPasteLook = false
            return
        }

        settings = copiedSettingsBuffer
        canPasteLook = true
        noticeMessage = "Copied adjustments applied."
        scheduleRender()
    }

    func refreshLookRecipes() async {
        do {
            lookRecipes = try await lookRecipeStore.fetchRecipes(limit: 80)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func saveCurrentLookRecipe(named name: String) async {
        isWorking = true
        defer { isWorking = false }

        do {
            lookRecipes = try await lookRecipeStore.saveRecipe(name: name, settings: settings)
            noticeMessage = "Look saved."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func applyLookRecipe(_ recipe: LookRecipe) {
        settings = recipe.settings
        noticeMessage = "Applied look: \(recipe.name)."
        scheduleRender()
    }

    func deleteLookRecipe(_ recipe: LookRecipe) async {
        isWorking = true
        defer { isWorking = false }

        do {
            lookRecipes = try await lookRecipeStore.deleteRecipe(id: recipe.id)
            noticeMessage = "Deleted look: \(recipe.name)."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func batchApplyLookToPhotos(images: [UIImage], settings: EditorAdjustments, lookName: String) async {
        let preparedImages = images.map { $0.normalizedImage() }
        guard !preparedImages.isEmpty else {
            noticeMessage = "No photos selected for batch."
            return
        }

        isWorking = true
        batchProgressText = "Starting batch..."
        defer {
            isWorking = false
            batchProgressText = nil
        }

        let drawing = DrawingSnapshot(strokes: [], texts: [], shapes: [])
        var successCount = 0
        var failedCount = 0

        for (index, image) in preparedImages.enumerated() {
            batchProgressText = "Processing \(index + 1) / \(preparedImages.count)"

            let rendered: UIImage? = await withCheckedContinuation { continuation in
                renderQueue.async { [weak self] in
                    guard let self else {
                        continuation.resume(returning: nil)
                        return
                    }

                    let output = self.renderer.renderExport(
                        baseImage: image,
                        settings: settings,
                        drawing: drawing
                    )
                    continuation.resume(returning: output)
                }
            }

            guard let rendered else {
                failedCount += 1
                continue
            }

            do {
                try await PhotoLibraryExporter.saveImage(rendered)
                successCount += 1
            } catch {
                failedCount += 1
            }
        }

        if failedCount > 0 {
            noticeMessage = "Batch '\(lookName)' completed: \(successCount) saved, \(failedCount) failed."
        } else {
            noticeMessage = "Batch '\(lookName)' completed: \(successCount) saved."
        }
    }

    private func updateUndoRedoAvailability() {
        canUndo = !undoStack.isEmpty
        canRedo = !redoStack.isEmpty
    }

    private func prepareExportPayload(for format: ExportFormat, cropRatio: CropRatioPreset) async -> PreparedExportPayload? {
        guard let exportImage = await makeExportImage() else {
            return nil
        }

        let cropped = cropIfNeeded(exportImage, cropRatio: cropRatio)
        let resized = resizeIfNeeded(cropped, maxDimension: format.maxDimension)
        guard let encoded = encode(resized, as: format) else {
            return nil
        }

        do {
            let temporaryURL = try writeTemporaryExport(data: encoded, format: format)
            return PreparedExportPayload(data: encoded, fileURL: temporaryURL)
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    private func cropIfNeeded(_ image: UIImage, cropRatio: CropRatioPreset) -> UIImage {
        guard let targetAspectRatio = cropRatio.aspectRatio else {
            return image
        }

        let width = image.size.width
        let height = image.size.height
        guard width > 1, height > 1 else {
            return image
        }

        let currentAspect = width / height
        if abs(currentAspect - targetAspectRatio) < 0.0001 {
            return image
        }

        let cropRect: CGRect
        if currentAspect > targetAspectRatio {
            let newWidth = height * targetAspectRatio
            cropRect = CGRect(
                x: (width - newWidth) * 0.5,
                y: 0,
                width: newWidth,
                height: height
            )
        } else {
            let newHeight = width / targetAspectRatio
            cropRect = CGRect(
                x: 0,
                y: (height - newHeight) * 0.5,
                width: width,
                height: newHeight
            )
        }

        guard let cgImage = image.cgImage else {
            return image
        }

        let scale = image.scale
        let scaledRect = CGRect(
            x: cropRect.origin.x * scale,
            y: cropRect.origin.y * scale,
            width: cropRect.size.width * scale,
            height: cropRect.size.height * scale
        ).integral

        guard let croppedCG = cgImage.cropping(to: scaledRect) else {
            return image
        }

        return UIImage(cgImage: croppedCG, scale: scale, orientation: .up)
    }

    private func resizeIfNeeded(_ image: UIImage, maxDimension: CGFloat?) -> UIImage {
        guard let maxDimension else {
            return image
        }

        let width = image.size.width
        let height = image.size.height
        let largest = max(width, height)

        guard largest > maxDimension else {
            return image
        }

        let scale = maxDimension / largest
        let targetSize = CGSize(
            width: max(1, floor(width * scale)),
            height: max(1, floor(height * scale))
        )

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }

    private func encode(_ image: UIImage, as format: ExportFormat) -> Data? {
        if format.usesPNG {
            return image.pngData()
        }

        return image.jpegData(compressionQuality: format.jpegQuality)
    }

    private func writeTemporaryExport(data: Data, format: ExportFormat) throws -> URL {
        let temporaryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("retouch-export-\(UUID().uuidString)")
            .appendingPathExtension(format.fileExtension)

        try data.write(to: temporaryURL, options: .atomic)
        return temporaryURL
    }

    private func replaceTemporaryShareURL(with url: URL) {
        removeTemporaryShareFile()
        temporaryShareURL = url
    }

    private func removeTemporaryShareFile() {
        guard let temporaryShareURL else {
            return
        }

        try? FileManager.default.removeItem(at: temporaryShareURL)
        self.temporaryShareURL = nil
    }

    private func resetHistoryTracking() {
        undoStack = []
        redoStack = []
        historyBaseline = makeHistoryState()
        updateUndoRedoAvailability()
    }

    private func makeHistoryState() -> EditorHistoryState {
        EditorHistoryState(
            settings: settings,
            strokes: strokes,
            textElements: textElements,
            shapeElements: shapeElements
        )
    }

    private func applyHistoryState(_ state: EditorHistoryState) {
        isApplyingHistoryState = true
        settings = state.settings
        strokes = state.strokes
        textElements = state.textElements
        shapeElements = state.shapeElements
        isApplyingHistoryState = false
    }

    private func captureHistoryIfNeeded() {
        guard !isApplyingHistoryState else {
            return
        }

        let current = makeHistoryState()

        guard let baseline = historyBaseline else {
            historyBaseline = current
            updateUndoRedoAvailability()
            return
        }

        guard current != baseline else {
            return
        }

        undoStack.append(baseline)
        if undoStack.count > maxHistoryDepth {
            undoStack.removeFirst(undoStack.count - maxHistoryDepth)
        }
        redoStack.removeAll()
        historyBaseline = current
        updateUndoRedoAvailability()
    }

    private func loadFavoriteFilters() {
        let rawIDs = UserDefaults.standard.stringArray(forKey: favoriteFilterKey) ?? []
        favoriteFilterIDs = Set(rawIDs)
    }

    private func saveFavoriteFilters() {
        let sorted = favoriteFilterIDs.sorted()
        UserDefaults.standard.set(sorted, forKey: favoriteFilterKey)
    }

    private func updateDifferentiatorSignals() {
        qualityInsight = evaluateQualityInsight(for: settings)
        styleVariants = buildStyleVariants(from: settings)
        refreshStyleVariantPreviews()
    }

    private func evaluateQualityInsight(for settings: EditorAdjustments) -> EditQualityInsight {
        var score = 100
        var notes: [String] = []
        let hasFace = faceAnalysis.faceCount > 0
        let skinWarningThreshold = hasFace ? 0.78 : 0.95
        let skinDangerThreshold = hasFace ? 1.05 : 1.28
        let colorWarningThreshold = hasFace ? 1.05 : 1.22
        let colorDangerThreshold = hasFace ? 1.55 : 1.78

        let skinStack = settings.beautyStrength + settings.skinTexture + (settings.removeStrength * 0.8)
        if skinStack > skinDangerThreshold {
            score -= 22
            notes.append(hasFace ? "Portrait smoothing is too strong. Keep skin texture natural." : "Smoothing is strong. Check texture detail.")
        } else if skinStack > skinWarningThreshold {
            score -= 10
            notes.append(hasFace ? "Skin detail may look soft in close-up portraits." : "Texture may look softer than original.")
        }

        let detailStack = settings.clarity + settings.sharpness + (settings.dehaze * 0.8)
        if detailStack > 1.55 {
            score -= 18
            notes.append("Detail stack is high. Edges can look harsh.")
        } else if detailStack > 1.20 {
            score -= 8
            notes.append("Detail is boosted. Check pores and hairline at x2.")
        }

        let colorStack = abs(settings.saturation) + abs(settings.vibrance) + abs(settings.tint * 0.9)
        if colorStack > colorDangerThreshold {
            score -= 16
            notes.append(hasFace ? "Color edits are aggressive. Portrait hue shift risk detected." : "Color edits are aggressive. Tone fidelity risk detected.")
        } else if colorStack > colorWarningThreshold {
            score -= 7
            notes.append("Color edits are noticeable. Compare with original.")
        }

        let glowStack = settings.bloom + settings.halation + settings.fade + settings.grain
        if glowStack > 1.30 {
            score -= 11
            notes.append("Film effects are heavy and may hide true detail.")
        }

        let dynamicRangeStack = abs(settings.highlights) + abs(settings.shadows) + abs(settings.blackPoint)
        if dynamicRangeStack > 1.10 {
            score -= 8
            notes.append("Dynamic range edits are strong. Check for clipping.")
        }

        score = min(100, max(1, score))

        let title: String
        switch score {
        case 90...100:
            title = "Natural"
        case 75...89:
            title = "Balanced"
        case 60...74:
            title = "Strong Look"
        default:
            title = "Over-edited Risk"
        }

        if notes.isEmpty {
            notes = ["Natural texture and color are within a safe range."]
        }
        if hasFace {
            notes.append("Face-aware check active (\(faceAnalysis.faceCount) face\(faceAnalysis.faceCount > 1 ? "s" : "")).")
        }

        return EditQualityInsight(score: score, title: title, notes: notes)
    }

    private func buildStyleVariants(from base: EditorAdjustments) -> [StyleVariantSuggestion] {
        var natural = base
        natural.filterStrength = min(max(base.filterStrength, 0.68), 0.88)
        natural.beautyStrength = min(base.beautyStrength, 0.26)
        natural.skinTexture = min(base.skinTexture, 0.30)
        natural.removeStrength = min(base.removeStrength, 0.20)
        natural.clarity = min(base.clarity, 0.34)
        natural.sharpness = min(base.sharpness, 0.42)
        natural.saturation = clamp(base.saturation, in: -0.08...0.20)
        natural.vibrance = clamp(base.vibrance, in: -0.08...0.24)
        natural.selectedFilterID = base.selectedFilterID == "mono" ? "clean" : base.selectedFilterID

        var social = base
        social.selectedFilterID = base.selectedFilterID == "mono" ? "city_pop" : base.selectedFilterID
        social.filterStrength = min(max(base.filterStrength, 0.80), 0.98)
        social.contrast = clamp(base.contrast + 0.08, in: FineTuneKey.contrast.range)
        social.saturation = clamp(base.saturation + 0.10, in: FineTuneKey.saturation.range)
        social.vibrance = clamp(base.vibrance + 0.12, in: FineTuneKey.vibrance.range)
        social.sharpness = clamp(max(base.sharpness, 0.30), in: FineTuneKey.sharpness.range)
        social.subjectFocusStrength = min(max(base.subjectFocusStrength, 0.24), 0.62)
        social.curves.shadows = clamp(base.curves.shadows - 0.06, in: CurveComponent.shadows.range)
        social.curves.highlights = clamp(base.curves.highlights + 0.06, in: CurveComponent.highlights.range)

        var cinematic = base
        cinematic.selectedFilterID = "film_matte"
        cinematic.filterStrength = 0.90
        cinematic.fade = max(base.fade, 0.16)
        cinematic.grain = max(base.grain, 0.20)
        cinematic.halation = max(base.halation, 0.14)
        cinematic.vignette = max(base.vignette, 0.12)
        cinematic.saturation = clamp(base.saturation - 0.04, in: FineTuneKey.saturation.range)
        cinematic.highlights = clamp(base.highlights - 0.08, in: FineTuneKey.highlights.range)
        cinematic.blackPoint = clamp(max(base.blackPoint, 0.08), in: FineTuneKey.blackPoint.range)
        cinematic.curves.shadows = clamp(max(base.curves.shadows, 0.08), in: CurveComponent.shadows.range)

        return [
            StyleVariantSuggestion(
                id: "variant_natural",
                title: "Natural Pro",
                subtitle: "Clean texture and safe color",
                settings: natural
            ),
            StyleVariantSuggestion(
                id: "variant_social",
                title: "Social Pop",
                subtitle: "Crisp contrast and punchy color",
                settings: social
            ),
            StyleVariantSuggestion(
                id: "variant_cinematic",
                title: "Cinematic Film",
                subtitle: "Matte tone with film depth",
                settings: cinematic
            )
        ]
    }

    private func refreshStyleVariantPreviews() {
        guard let sourceImage, !styleVariants.isEmpty else {
            styleVariantPreviewImages = [:]
            return
        }

        let token = UUID()
        styleVariantPreviewToken = token
        let variants = styleVariants
        let source = sourceImage

        renderQueue.asyncAfter(deadline: .now() + 0.12) { [weak self] in
            guard let self else { return }

            var previews: [String: UIImage] = [:]
            for variant in variants {
                if let preview = self.renderer.renderVariantThumbnail(
                    baseImage: source,
                    settings: variant.settings
                ) {
                    previews[variant.id] = preview
                }
            }

            DispatchQueue.main.async {
                guard self.styleVariantPreviewToken == token else {
                    return
                }
                self.styleVariantPreviewImages = previews
            }
        }
    }

    private func analyzeSensitiveRegionsIfNeeded(for image: UIImage) {
        guard let cgImage = image.normalizedImage().cgImage else {
            faceAnalysis = .none
            detectedFaceBoxes = []
            detectedTextBoxes = []
            detectedFaceCount = 0
            detectedTextRegionCount = 0
            return
        }

        let token = UUID()
        faceAnalysisToken = token

        renderQueue.async { [weak self] in
            guard let self else { return }

            let faceRequest = VNDetectFaceRectanglesRequest()
            let textRequest = VNRecognizeTextRequest()
            textRequest.recognitionLevel = .fast
            textRequest.usesLanguageCorrection = false
            textRequest.minimumTextHeight = 0.016
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

            var analysis = FaceAnalysis.none
            var faceBoxes: [CGRect] = []
            var textBoxes: [CGRect] = []
            do {
                try handler.perform([faceRequest, textRequest])
                if let results = faceRequest.results, !results.isEmpty {
                    analysis.faceCount = results.count
                    let areas = results.map { Double($0.boundingBox.width * $0.boundingBox.height) }
                    analysis.largestFaceAreaRatio = areas.max() ?? 0
                    faceBoxes = results.map(\.boundingBox)
                }

                if let textResults = textRequest.results, !textResults.isEmpty {
                    textBoxes = textResults
                        .map(\.boundingBox)
                        .filter {
                            let area = $0.width * $0.height
                            return area > 0.00008 && area < 0.22
                        }
                        .sorted { ($0.width * $0.height) > ($1.width * $1.height) }
                    if textBoxes.count > 80 {
                        textBoxes = Array(textBoxes.prefix(80))
                    }
                }
            } catch {
                analysis = .none
                faceBoxes = []
                textBoxes = []
            }

            DispatchQueue.main.async {
                guard self.faceAnalysisToken == token else {
                    return
                }
                self.faceAnalysis = analysis
                self.detectedFaceBoxes = faceBoxes
                self.detectedTextBoxes = textBoxes
                self.detectedFaceCount = faceBoxes.count
                self.detectedTextRegionCount = textBoxes.count
                self.updateDifferentiatorSignals()
            }
        }
    }

    private func cloudOptions(for mode: CloudAIMode) -> CloudAIJobOptions {
        var options = CloudAIJobOptions.defaults(for: mode)
        options.quality = cloudQualitySetting
        options.preserveIdentity = cloudPreserveIdentity

        switch mode {
        case .style:
            options.stylePreset = cloudStylePreset
        case .product:
            options.productBackgroundStyle = cloudProductBackgroundStyle
            if cloudProductBackgroundStyle == "transparent" {
                options.background = "transparent"
            } else {
                options.background = "opaque"
            }
        case .idPhoto:
            options.countryCode = cloudIDCountryCode
            options.idTemplate = cloudIDTemplateID
            options.background = "opaque"
        case .headshot:
            options.background = "opaque"
        case .cleanup:
            options.background = "opaque"
        }

        return options
    }

    private func cloudTemplateID(forCountryCode code: String) -> String {
        cloudCountryTemplateMap[code.uppercased()] ?? "US_PASSPORT_2x2"
    }

    private func clamp(_ value: Double, in range: ClosedRange<Double>) -> Double {
        min(range.upperBound, max(range.lowerBound, value))
    }
}
