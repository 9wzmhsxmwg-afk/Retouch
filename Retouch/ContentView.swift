import AVFoundation
import PhotosUI
import SwiftUI
import UIKit

private enum ThemeMode: String, CaseIterable, Identifiable {
    case light
    case dark
    case highContrast

    var id: String { rawValue }

    var title: String {
        switch self {
        case .light:
            "Light"
        case .dark:
            "Dark"
        case .highContrast:
            "High Contrast"
        }
    }

    var preferredColorScheme: ColorScheme? {
        switch self {
        case .light:
            .light
        case .dark, .highContrast:
            .dark
        }
    }
}

private enum ThemeAccent: String, CaseIterable, Identifiable {
    case ocean
    case sunset
    case mint
    case rose
    case aurora
    case amber

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ocean:
            "Ocean"
        case .sunset:
            "Sunset"
        case .mint:
            "Mint"
        case .rose:
            "Rose"
        case .aurora:
            "Aurora"
        case .amber:
            "Amber"
        }
    }

    var colors: [Color] {
        switch self {
        case .ocean:
            [Color(hex: "#5EA7FF") ?? .blue, Color(hex: "#77D0FF") ?? .cyan, Color(hex: "#95B8FF") ?? .indigo]
        case .sunset:
            [Color(hex: "#FF9578") ?? .orange, Color(hex: "#FF7EA6") ?? .pink, Color(hex: "#FFC17A") ?? .yellow]
        case .mint:
            [Color(hex: "#5FD4B5") ?? .mint, Color(hex: "#7FDFA1") ?? .green, Color(hex: "#6FCFE6") ?? .cyan]
        case .rose:
            [Color(hex: "#FF90BA") ?? .pink, Color(hex: "#FFB1C9") ?? .pink, Color(hex: "#E0A4FF") ?? .purple]
        case .aurora:
            [Color(hex: "#6FA7FF") ?? .indigo, Color(hex: "#70E0E0") ?? .teal, Color(hex: "#9BA7FF") ?? .blue]
        case .amber:
            [Color(hex: "#FFB05E") ?? .orange, Color(hex: "#FFD27A") ?? .yellow, Color(hex: "#FFA46E") ?? .orange]
        }
    }
}

private enum AppSkin: String, CaseIterable, Identifiable {
    case modern
    case xpBlue
    case xpOlive
    case xpSilver
    case xpCandy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .modern:
            "Default"
        case .xpBlue:
            "XP Blue"
        case .xpOlive:
            "XP Olive"
        case .xpSilver:
            "XP Silver"
        case .xpCandy:
            "XP Candy"
        }
    }

    var subtitle: String {
        switch self {
        case .modern:
            "Current Default"
        case .xpBlue:
            "Luna Blue Window"
        case .xpOlive:
            "Olive Classic"
        case .xpSilver:
            "Silver Metal"
        case .xpCandy:
            "Pop Candy"
        }
    }

    var previewColors: [Color] {
        switch self {
        case .modern:
            [Color(hex: "#7AB8FF") ?? .blue, Color(hex: "#8FE5FF") ?? .cyan, Color(hex: "#9CB4FF") ?? .indigo]
        case .xpBlue:
            [Color(hex: "#3D73E0") ?? .blue, Color(hex: "#78A8F2") ?? .blue, Color(hex: "#2D4FA8") ?? .indigo]
        case .xpOlive:
            [Color(hex: "#6A8334") ?? .green, Color(hex: "#B7C46F") ?? .green, Color(hex: "#44571F") ?? .green]
        case .xpSilver:
            [Color(hex: "#8B97B5") ?? .gray, Color(hex: "#D4DAE8") ?? .gray, Color(hex: "#66718E") ?? .gray]
        case .xpCandy:
            [Color(hex: "#C866AA") ?? .pink, Color(hex: "#8CB8FF") ?? .blue, Color(hex: "#6B78CF") ?? .indigo]
        }
    }
}

private enum InterfaceLayoutMode: String, CaseIterable, Identifiable {
    case modern
    case xpStudio

    var id: String { rawValue }

    var title: String {
        switch self {
        case .modern:
            "Modern"
        case .xpStudio:
            "XP Studio"
        }
    }

    var subtitle: String {
        switch self {
        case .modern:
            "Photo-first minimal controls"
        case .xpStudio:
            "Classic floating desktop vibe"
        }
    }
}

private enum CollageCanvasRatio: String, CaseIterable, Identifiable {
    case square
    case portrait
    case landscape
    case story

    var id: String { rawValue }

    var title: String {
        switch self {
        case .square:
            "1:1"
        case .portrait:
            "4:5"
        case .landscape:
            "16:9"
        case .story:
            "9:16"
        }
    }

    var size: CGSize {
        switch self {
        case .square:
            CGSize(width: 1, height: 1)
        case .portrait:
            CGSize(width: 4, height: 5)
        case .landscape:
            CGSize(width: 16, height: 9)
        case .story:
            CGSize(width: 9, height: 16)
        }
    }

    var aspectRatio: CGFloat {
        max(size.width, 0.001) / max(size.height, 0.001)
    }
}

private enum CollageOrientationHint {
    case mixed
    case landscape
    case portrait
}

private enum HomeBackgroundLibrary {
    static let natureAssets = [
        "ModernNature01",
        "ModernNature02",
        "ModernNature03",
        "ModernNature04",
        "ModernNature05",
        "ModernNature06"
    ]

    static func random(excluding current: String? = nil) -> String {
        let candidates = natureAssets.filter { $0 != current }
        if let picked = candidates.randomElement() {
            return picked
        }
        return natureAssets.randomElement() ?? "ModernNature01"
    }
}

private enum StudioLaunchMode: String, CaseIterable, Identifiable {
    case headshot
    case style
    case product
    case idPhoto
    case cleanup
    case classic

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
        case .classic:
            "Classic Studio"
        }
    }

    var subtitle: String {
        switch self {
        case .headshot:
            "LinkedIn and profile-ready portraits"
        case .style:
            "Social styles and visual mood packs"
        case .product:
            "Clean listing photos with background cleanup"
        case .idPhoto:
            "Passport/ID style ratio and neutral look"
        case .cleanup:
            "Remove distractions and clutter naturally"
        case .classic:
            "Open with full manual controls"
        }
    }

    var icon: String {
        switch self {
        case .headshot:
            "person.crop.square.filled.and.at.rectangle"
        case .style:
            "sparkles.rectangle.stack"
        case .product:
            "shippingbox.fill"
        case .idPhoto:
            "person.text.rectangle.fill"
        case .cleanup:
            "eraser.fill"
        case .classic:
            "slider.horizontal.3"
        }
    }
}

private enum CollagePreset: String, CaseIterable, Identifiable {
    case splitVertical
    case splitHorizontal
    case triptychVertical
    case triptychHorizontal
    case grid2x2
    case grid3x3
    case grid4x4
    case heroTop
    case heroLeft
    case topPanoramaBottom
    case leftPanoramaRight
    case stackedFour

    var id: String { rawValue }

    var title: String {
        switch self {
        case .splitVertical:
            "2 Up"
        case .splitHorizontal:
            "2 Stack"
        case .triptychVertical:
            "3 Vertical"
        case .triptychHorizontal:
            "3 Horizontal"
        case .grid2x2:
            "2x2"
        case .grid3x3:
            "3x3"
        case .grid4x4:
            "4x4"
        case .heroTop:
            "Hero Top"
        case .heroLeft:
            "Hero Left"
        case .topPanoramaBottom:
            "Wide Top"
        case .leftPanoramaRight:
            "Tall Left"
        case .stackedFour:
            "4 Stack"
        }
    }

    var subtitle: String {
        switch self {
        case .splitVertical:
            "Left + right ratio"
        case .splitHorizontal:
            "Top + bottom ratio"
        case .triptychVertical:
            "Three side by side"
        case .triptychHorizontal:
            "Three stacked rows"
        case .grid2x2:
            "Classic square grid"
        case .grid3x3:
            "Nine frame board"
        case .grid4x4:
            "Sixteen frame board"
        case .heroTop:
            "Large top, two bottom"
        case .heroLeft:
            "Large left, two right"
        case .topPanoramaBottom:
            "Landscape friendly split"
        case .leftPanoramaRight:
            "Portrait friendly split"
        case .stackedFour:
            "Four equal rows"
        }
    }

    var supportsPrimaryRatio: Bool {
        switch self {
        case .splitVertical, .splitHorizontal, .heroTop, .heroLeft, .topPanoramaBottom, .leftPanoramaRight:
            true
        case .triptychVertical, .triptychHorizontal, .grid2x2, .grid3x3, .grid4x4, .stackedFour:
            false
        }
    }

    var preferredOrientation: CollageOrientationHint {
        switch self {
        case .splitHorizontal, .triptychHorizontal, .topPanoramaBottom, .stackedFour:
            .landscape
        case .splitVertical, .triptychVertical, .heroLeft, .leftPanoramaRight:
            .portrait
        case .grid2x2, .grid3x3, .grid4x4, .heroTop:
            .mixed
        }
    }

    func normalizedSlots(primaryRatio: CGFloat) -> [CGRect] {
        let ratio = min(max(primaryRatio, 0.28), 0.72)

        switch self {
        case .splitVertical:
            return [
                CGRect(x: 0, y: 0, width: ratio, height: 1),
                CGRect(x: ratio, y: 0, width: 1 - ratio, height: 1)
            ]

        case .splitHorizontal:
            return [
                CGRect(x: 0, y: 0, width: 1, height: ratio),
                CGRect(x: 0, y: ratio, width: 1, height: 1 - ratio)
            ]

        case .triptychVertical:
            return Self.gridSlots(columns: 3, rows: 1)

        case .triptychHorizontal:
            return Self.gridSlots(columns: 1, rows: 3)

        case .grid2x2:
            return Self.gridSlots(columns: 2, rows: 2)

        case .grid3x3:
            return Self.gridSlots(columns: 3, rows: 3)

        case .grid4x4:
            return Self.gridSlots(columns: 4, rows: 4)

        case .heroTop:
            return [
                CGRect(x: 0, y: 0, width: 1, height: ratio),
                CGRect(x: 0, y: ratio, width: 0.5, height: 1 - ratio),
                CGRect(x: 0.5, y: ratio, width: 0.5, height: 1 - ratio)
            ]

        case .heroLeft:
            return [
                CGRect(x: 0, y: 0, width: ratio, height: 1),
                CGRect(x: ratio, y: 0, width: 1 - ratio, height: 0.5),
                CGRect(x: ratio, y: 0.5, width: 1 - ratio, height: 0.5)
            ]

        case .topPanoramaBottom:
            return [
                CGRect(x: 0, y: 0, width: 1, height: ratio),
                CGRect(x: 0, y: ratio, width: 1 / 3, height: 1 - ratio),
                CGRect(x: 1 / 3, y: ratio, width: 1 / 3, height: 1 - ratio),
                CGRect(x: 2 / 3, y: ratio, width: 1 / 3, height: 1 - ratio)
            ]

        case .leftPanoramaRight:
            return [
                CGRect(x: 0, y: 0, width: ratio, height: 1),
                CGRect(x: ratio, y: 0, width: 1 - ratio, height: 1 / 3),
                CGRect(x: ratio, y: 1 / 3, width: 1 - ratio, height: 1 / 3),
                CGRect(x: ratio, y: 2 / 3, width: 1 - ratio, height: 1 / 3)
            ]

        case .stackedFour:
            return Self.gridSlots(columns: 1, rows: 4)
        }
    }

    private static func gridSlots(columns: Int, rows: Int) -> [CGRect] {
        guard columns > 0, rows > 0 else { return [] }
        let cellWidth = 1.0 / Double(columns)
        let cellHeight = 1.0 / Double(rows)

        var slots: [CGRect] = []
        slots.reserveCapacity(columns * rows)

        for row in 0..<rows {
            for column in 0..<columns {
                slots.append(
                    CGRect(
                        x: Double(column) * cellWidth,
                        y: Double(row) * cellHeight,
                        width: cellWidth,
                        height: cellHeight
                    )
                )
            }
        }
        return slots
    }
}

private struct AppThemePalette {
    var backgroundTop: Color
    var backgroundMid: Color
    var backgroundBottom: Color
    var blobA: Color
    var blobB: Color
    var blobC: Color

    var textPrimary: Color
    var textSecondary: Color

    var headerGlass: Color
    var surface: Color
    var surfaceStrong: Color
    var windowTop: Color
    var windowBottom: Color
    var bezelLight: Color
    var bezelDark: Color

    var buttonFill: Color
    var buttonPressed: Color
    var buttonPrimary: Color
    var buttonPrimaryPressed: Color

    var border: Color
    var borderStrong: Color

    var chip: Color
    var chipActive: Color

    var dim: Color

    var canvasA: Color
    var canvasB: Color
    var canvasC: Color

    static func make(mode: ThemeMode, accent: ThemeAccent, skin: AppSkin) -> AppThemePalette {
        let a = accent.colors[0]
        let b = accent.colors[1]
        let c = accent.colors[2]

        var palette: AppThemePalette

        switch mode {
        case .light:
            palette = AppThemePalette(
                backgroundTop: a.opacity(0.72),
                backgroundMid: b.opacity(0.66),
                backgroundBottom: c.opacity(0.62),
                blobA: .white.opacity(0.30),
                blobB: a.opacity(0.22),
                blobC: b.opacity(0.20),
                textPrimary: Color.black.opacity(0.86),
                textSecondary: Color.black.opacity(0.62),
                headerGlass: .white.opacity(0.18),
                surface: .white.opacity(0.26),
                surfaceStrong: .white.opacity(0.34),
                windowTop: a.opacity(0.46),
                windowBottom: b.opacity(0.34),
                bezelLight: .white.opacity(0.72),
                bezelDark: Color.black.opacity(0.20),
                buttonFill: .white.opacity(0.30),
                buttonPressed: .white.opacity(0.20),
                buttonPrimary: .white.opacity(0.36),
                buttonPrimaryPressed: .white.opacity(0.24),
                border: Color.black.opacity(0.20),
                borderStrong: Color.black.opacity(0.30),
                chip: .white.opacity(0.22),
                chipActive: .white.opacity(0.34),
                dim: .black.opacity(0.25),
                canvasA: a.opacity(0.23),
                canvasB: b.opacity(0.20),
                canvasC: c.opacity(0.18)
            )

        case .dark:
            palette = AppThemePalette(
                backgroundTop: Color.black.opacity(0.92),
                backgroundMid: a.opacity(0.34),
                backgroundBottom: b.opacity(0.30),
                blobA: a.opacity(0.26),
                blobB: b.opacity(0.20),
                blobC: c.opacity(0.16),
                textPrimary: Color.white.opacity(0.94),
                textSecondary: Color.white.opacity(0.72),
                headerGlass: Color.white.opacity(0.08),
                surface: Color.white.opacity(0.10),
                surfaceStrong: Color.white.opacity(0.16),
                windowTop: a.opacity(0.48),
                windowBottom: b.opacity(0.34),
                bezelLight: .white.opacity(0.24),
                bezelDark: Color.black.opacity(0.58),
                buttonFill: Color.white.opacity(0.14),
                buttonPressed: Color.white.opacity(0.10),
                buttonPrimary: a.opacity(0.42),
                buttonPrimaryPressed: a.opacity(0.30),
                border: Color.white.opacity(0.20),
                borderStrong: Color.white.opacity(0.34),
                chip: Color.white.opacity(0.12),
                chipActive: a.opacity(0.34),
                dim: .black.opacity(0.42),
                canvasA: a.opacity(0.22),
                canvasB: b.opacity(0.18),
                canvasC: .black.opacity(0.36)
            )

        case .highContrast:
            palette = AppThemePalette(
                backgroundTop: .black,
                backgroundMid: .black,
                backgroundBottom: .black,
                blobA: a.opacity(0.34),
                blobB: b.opacity(0.24),
                blobC: .white.opacity(0.08),
                textPrimary: .white,
                textSecondary: .white.opacity(0.86),
                headerGlass: .white.opacity(0.10),
                surface: .white.opacity(0.12),
                surfaceStrong: .white.opacity(0.18),
                windowTop: .white.opacity(0.30),
                windowBottom: a.opacity(0.48),
                bezelLight: .white.opacity(0.82),
                bezelDark: .black.opacity(0.78),
                buttonFill: .white.opacity(0.16),
                buttonPressed: .white.opacity(0.11),
                buttonPrimary: a.opacity(0.55),
                buttonPrimaryPressed: a.opacity(0.43),
                border: .white.opacity(0.52),
                borderStrong: .white.opacity(0.84),
                chip: .white.opacity(0.14),
                chipActive: a.opacity(0.46),
                dim: .black.opacity(0.52),
                canvasA: a.opacity(0.26),
                canvasB: b.opacity(0.22),
                canvasC: .white.opacity(0.04)
            )
        }

        palette.applySkin(skin, mode: mode)
        return palette
    }

    private mutating func applySkin(_ skin: AppSkin, mode: ThemeMode) {
        func tuned(_ light: Double, _ dark: Double, _ contrast: Double) -> Double {
            switch mode {
            case .light:
                light
            case .dark:
                dark
            case .highContrast:
                contrast
            }
        }

        switch skin {
        case .modern:
            return

        case .xpBlue:
            let top = Color(hex: "#3D73E0") ?? .blue
            let bottom = Color(hex: "#77A9F0") ?? .blue
            let edge = Color(hex: "#254B9E") ?? .indigo
            windowTop = top.opacity(tuned(0.94, 0.78, 0.56))
            windowBottom = bottom.opacity(tuned(0.90, 0.66, 0.44))
            chipActive = bottom.opacity(tuned(0.86, 0.42, 0.56))
            buttonPrimary = top.opacity(tuned(0.80, 0.48, 0.60))
            buttonPrimaryPressed = edge.opacity(tuned(0.56, 0.34, 0.46))
            borderStrong = edge.opacity(tuned(0.46, 0.72, 0.88))
            bezelLight = .white.opacity(tuned(0.78, 0.30, 0.84))
            bezelDark = edge.opacity(tuned(0.54, 0.70, 0.88))
            canvasA = top.opacity(tuned(0.28, 0.24, 0.30))
            canvasB = bottom.opacity(tuned(0.24, 0.20, 0.26))

        case .xpOlive:
            let top = Color(hex: "#6A8334") ?? .green
            let bottom = Color(hex: "#AEBB6D") ?? .green
            let edge = Color(hex: "#40531F") ?? .green
            windowTop = top.opacity(tuned(0.92, 0.76, 0.54))
            windowBottom = bottom.opacity(tuned(0.88, 0.64, 0.42))
            chipActive = bottom.opacity(tuned(0.84, 0.40, 0.54))
            buttonPrimary = top.opacity(tuned(0.78, 0.46, 0.58))
            buttonPrimaryPressed = edge.opacity(tuned(0.56, 0.33, 0.45))
            borderStrong = edge.opacity(tuned(0.44, 0.70, 0.86))
            bezelLight = .white.opacity(tuned(0.76, 0.28, 0.82))
            bezelDark = edge.opacity(tuned(0.52, 0.68, 0.86))
            canvasA = top.opacity(tuned(0.28, 0.24, 0.30))
            canvasB = bottom.opacity(tuned(0.24, 0.20, 0.26))

        case .xpSilver:
            let top = Color(hex: "#7E8CAD") ?? .gray
            let bottom = Color(hex: "#C9D1E4") ?? .gray
            let edge = Color(hex: "#5A667F") ?? .gray
            windowTop = top.opacity(tuned(0.92, 0.74, 0.52))
            windowBottom = bottom.opacity(tuned(0.92, 0.60, 0.42))
            chipActive = bottom.opacity(tuned(0.92, 0.36, 0.52))
            buttonPrimary = top.opacity(tuned(0.76, 0.42, 0.56))
            buttonPrimaryPressed = edge.opacity(tuned(0.54, 0.30, 0.42))
            borderStrong = edge.opacity(tuned(0.50, 0.70, 0.88))
            bezelLight = .white.opacity(tuned(0.82, 0.32, 0.86))
            bezelDark = edge.opacity(tuned(0.50, 0.66, 0.86))
            canvasA = top.opacity(tuned(0.24, 0.22, 0.28))
            canvasB = bottom.opacity(tuned(0.20, 0.18, 0.24))

        case .xpCandy:
            let top = Color(hex: "#C866AA") ?? .pink
            let bottom = Color(hex: "#8DB5FF") ?? .blue
            let edge = Color(hex: "#6A74CC") ?? .indigo
            windowTop = top.opacity(tuned(0.90, 0.74, 0.52))
            windowBottom = bottom.opacity(tuned(0.88, 0.62, 0.42))
            chipActive = bottom.opacity(tuned(0.86, 0.40, 0.54))
            buttonPrimary = top.opacity(tuned(0.76, 0.46, 0.58))
            buttonPrimaryPressed = edge.opacity(tuned(0.52, 0.32, 0.44))
            borderStrong = edge.opacity(tuned(0.48, 0.68, 0.86))
            bezelLight = .white.opacity(tuned(0.78, 0.30, 0.84))
            bezelDark = edge.opacity(tuned(0.52, 0.66, 0.86))
            canvasA = top.opacity(tuned(0.26, 0.22, 0.28))
            canvasB = bottom.opacity(tuned(0.22, 0.18, 0.24))
        }
    }
}

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel = EditorViewModel()
    @StateObject private var cameraService = CameraService()

    @AppStorage("retouch.theme.mode") private var themeModeRaw = ThemeMode.light.rawValue
    @AppStorage("retouch.theme.accent") private var themeAccentRaw = ThemeAccent.ocean.rawValue
    @AppStorage("retouch.theme.skin") private var themeSkinRaw = AppSkin.modern.rawValue
    @AppStorage("retouch.ui.layout") private var interfaceLayoutRaw = InterfaceLayoutMode.modern.rawValue
    @AppStorage("retouch.ai.backend.url") private var aiBackendURL = "http://127.0.0.1:8000"
    @AppStorage("retouch.ai.backend.apiKey") private var aiBackendAPIKey = "dev-local-key"

    @State private var screen: AppScreen = .home
    @State private var selectedEditorPickerItems: [PhotosPickerItem] = []
    @State private var quickModePickerItems: [PhotosPickerItem] = []
    @State private var batchPickerItems: [PhotosPickerItem] = []
    @State private var collagePickerItems: [PhotosPickerItem] = []
    @State private var activeStudioMode: StudioLaunchMode = .classic
    @State private var pendingStudioMode: StudioLaunchMode = .headshot
    @State private var showQuickModePicker = false
    @State private var batchUseCurrentLook = false
    @State private var batchSelectedRecipeID: UUID?
    @State private var captureTimer: Int = 0
    @State private var selectedFormat: ExportFormat = .jpg
    @State private var selectedCropRatio: CropRatioPreset = .original

    @State private var isComparingOriginal = false
    @State private var isToolDockExpanded = true
    @State private var showShareSheet = false
    @State private var alertMessage: String?
    @State private var cameraFocusPoint: CGPoint?
    @State private var selectedHSLChannel: HSLColorChannel = .orange
    @State private var lookRecipeNameDraft = ""

    @State private var canvasScale: CGFloat = 1.0
    @State private var canvasOffset: CGSize = .zero
    @State private var canvasScaleAnchor: CGFloat = 1.0
    @State private var canvasDragAnchor: CGSize = .zero
    @State private var isScalingCanvas = false
    @State private var isDraggingCanvas = false
    @State private var autoAdvancedExpanded = false
    @State private var filterAdvancedExpanded = false
    @State private var retouchAdvancedExpanded = false
    @State private var aiAdvancedExpanded = false
    @State private var aiSafetyExpanded = false
    @State private var editorDockHeight: CGFloat = 0
    @State private var multiEditorImages: [UIImage] = []
    @State private var multiEditorSelectedIndex: Int = 0
    @State private var collageSourceImages: [UIImage] = []
    @State private var collagePreset: CollagePreset = .grid2x2
    @State private var collageCanvasRatio: CollageCanvasRatio = .square
    @State private var collageSplitRatio: CGFloat = 0.56
    @State private var collageGap: CGFloat = 0
    @State private var collageSelectedSlotIndex: Int = 0
    @State private var collageSlotAssignments: [Int: Int] = [:]
    @State private var collageSlotScales: [Int: CGFloat] = [:]
    @State private var collageSlotOffsets: [Int: CGSize] = [:]
    @State private var collageScaleAnchors: [Int: CGFloat] = [:]
    @State private var collageDragAnchors: [Int: CGSize] = [:]
    @State private var homeBackgroundAsset = HomeBackgroundLibrary.random()

    private var themeMode: ThemeMode {
        ThemeMode(rawValue: themeModeRaw) ?? .light
    }

    private var themeAccent: ThemeAccent {
        ThemeAccent(rawValue: themeAccentRaw) ?? .ocean
    }

    private var themeSkin: AppSkin {
        .modern
    }

    private var isModernLayout: Bool {
        true
    }

    private var theme: AppThemePalette {
        AppThemePalette.make(mode: themeMode, accent: themeAccent, skin: themeSkin)
    }

    private var collageSlots: [CGRect] {
        collagePreset.normalizedSlots(primaryRatio: collageSplitRatio)
    }

    var body: some View {
        GeometryReader { rootProxy in
            let topSafeInset = rootProxy.safeAreaInsets.top

            ZStack {
                RetroDeskBackground(
                    theme: theme,
                    showsPhoto: screen == .home,
                    photoAssetName: homeBackgroundAsset
                )
                    .ignoresSafeArea()

                if screen == .home {
                    LinearGradient(
                        colors: [
                            Color.black.opacity(0.16),
                            Color.black.opacity(0.24)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()
                }

                VStack(spacing: (screen == .camera || screen == .editor) ? 0 : (isModernLayout ? 6 : 8)) {
                    if screen != .camera, screen != .editor {
                        topHeader
                            .padding(.top, max(topSafeInset + 2, 8))
                    }

                    Group {
                        switch screen {
                        case .home:
                            homeView
                        case .settings:
                            settingsView
                        case .camera:
                            cameraView
                        case .batch:
                            batchView
                        case .collage:
                            collageView
                        case .editor:
                            editorView
                        case .export:
                            exportView
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .padding(.top, screen == .camera ? 0 : (isModernLayout ? 0 : 2))
                .ignoresSafeArea(.container, edges: .bottom)

                if let message = viewModel.noticeMessage {
                    VStack {
                        Spacer()
                        Text(message)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .foregroundStyle(theme.textPrimary)
                            .background(theme.surfaceStrong, in: Capsule())
                            .overlay(Capsule().stroke(theme.border, lineWidth: 1))
                            .padding(.bottom, 16)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .onTapGesture {
                        viewModel.clearMessages()
                    }
                }

                if viewModel.isWorking {
                    theme.dim
                        .ignoresSafeArea()
                    ProgressView("Processing...")
                        .padding(16)
                        .tint(theme.textPrimary)
                        .foregroundStyle(theme.textPrimary)
                        .background(theme.surfaceStrong, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(theme.border, lineWidth: 1))
                }
            }
        }
        .task {
            await viewModel.refreshRecentProjects()
            homeBackgroundAsset = HomeBackgroundLibrary.random(excluding: homeBackgroundAsset)
            isToolDockExpanded = true
            if themeSkinRaw != AppSkin.modern.rawValue {
                themeSkinRaw = AppSkin.modern.rawValue
            }
            if interfaceLayoutRaw != InterfaceLayoutMode.modern.rawValue {
                interfaceLayoutRaw = InterfaceLayoutMode.modern.rawValue
            }
        }
        .onChange(of: screen) { _, newScreen in
            if newScreen == .camera {
                Task {
                    await cameraService.prepareSession()
                    cameraService.startSession()
                }
            } else {
                cameraService.stopSession()
                if newScreen == .editor {
                    isToolDockExpanded = true
                }
            }

            if newScreen == .home {
                clearMultiEditorSelection()
                homeBackgroundAsset = HomeBackgroundLibrary.random(excluding: homeBackgroundAsset)
            }

            if newScreen != .editor {
                resetCanvasTransform(animated: false)
                editorDockHeight = 0
            }
        }
        .onChange(of: interfaceLayoutRaw) { _, newValue in
            isToolDockExpanded = true
            if newValue != InterfaceLayoutMode.modern.rawValue {
                interfaceLayoutRaw = InterfaceLayoutMode.modern.rawValue
            }
            if themeSkinRaw != AppSkin.modern.rawValue {
                themeSkinRaw = AppSkin.modern.rawValue
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active, screen == .home else {
                return
            }
            homeBackgroundAsset = HomeBackgroundLibrary.random(excluding: homeBackgroundAsset)
        }
        .onChange(of: selectedEditorPickerItems.count) { _, newCount in
            guard newCount > 0 else {
                return
            }

            let items = selectedEditorPickerItems
            Task {
                await openEditorFromLibrarySelection(items)
            }
        }
        .onChange(of: quickModePickerItems.count) { _, newCount in
            guard newCount > 0 else {
                return
            }

            let items = quickModePickerItems
            let mode = pendingStudioMode
            Task {
                await openEditorFromLibrarySelection(items, mode: mode)
            }
        }
        .onChange(of: collagePickerItems.count) { _, newCount in
            guard newCount > 0 else {
                return
            }

            let items = collagePickerItems
            Task {
                await openCollageFromLibrarySelection(items)
            }
        }
        .onChange(of: cameraService.errorMessage) { _, message in
            if let message {
                alertMessage = message
            }
        }
        .onChange(of: viewModel.errorMessage) { _, message in
            if let message {
                alertMessage = message
                viewModel.clearMessages()
            }
        }
        .onChange(of: viewModel.sourceImage) { _, _ in
            resetCanvasTransform(animated: false)
        }
        .onChange(of: viewModel.selectedTab) { _, newTab in
            if newTab != .auto {
                autoAdvancedExpanded = false
            }
            if newTab != .filter {
                filterAdvancedExpanded = false
            }
            if newTab != .retouch {
                retouchAdvancedExpanded = false
            }
            if newTab != .ai {
                aiAdvancedExpanded = false
                aiSafetyExpanded = false
            }
        }
        .sheet(isPresented: $showShareSheet, onDismiss: {
            viewModel.clearShareItems()
        }) {
            if !viewModel.shareItems.isEmpty {
                ShareSheet(items: viewModel.shareItems)
            } else {
                Text("No image available to share.")
                    .padding()
            }
        }
        .photosPicker(
            isPresented: $showQuickModePicker,
            selection: $quickModePickerItems,
            maxSelectionCount: 20,
            matching: .images
        )
        .preferredColorScheme(themeMode.preferredColorScheme)
        .alert("Notice", isPresented: alertBinding) {
            Button("OK", role: .cancel) {
                alertMessage = nil
            }
        } message: {
            Text(alertMessage ?? "")
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { alertMessage != nil },
            set: { newValue in
                if !newValue {
                    alertMessage = nil
                }
            }
        )
    }

    private var settingsView: some View {
        fullWidthScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Studio UI")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundStyle(theme.textPrimary)

                    Text("Modern photo-first layout is always enabled for maximum canvas space and transparent controls.")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(theme.textSecondary)

                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 14, weight: .bold))
                        Text("Modern Studio Active")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(theme.chipActive, in: Capsule())
                    .overlay(Capsule().stroke(theme.borderStrong.opacity(0.8), lineWidth: 1))
                }
                .panelCard(theme: theme, modern: isModernLayout)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Appearance")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundStyle(theme.textPrimary)

                    HStack(spacing: 8) {
                        ForEach(ThemeMode.allCases) { mode in
                            let selected = mode.rawValue == themeModeRaw
                            Button(mode.title) {
                                themeModeRaw = mode.rawValue
                            }
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background((selected ? theme.chipActive : theme.chip), in: Capsule())
                            .overlay(Capsule().stroke(selected ? theme.borderStrong : theme.border, lineWidth: 1))
                            .foregroundStyle(theme.textPrimary)
                        }
                    }
                }
                .panelCard(theme: theme, modern: isModernLayout)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Color Theme")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundStyle(theme.textPrimary)

                    let columns = [GridItem(.flexible(minimum: 100), spacing: 10), GridItem(.flexible(minimum: 100), spacing: 10)]
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(ThemeAccent.allCases) { accent in
                            themeAccentCard(accent)
                        }
                    }
                }
                .panelCard(theme: theme, modern: isModernLayout)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Cloud AI Backend")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundStyle(theme.textPrimary)

                    Text("Set your backend URL and API key for real cloud generation.")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(theme.textSecondary)

                    TextField("Backend URL (https://...)", text: $aiBackendURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(theme.chip, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(theme.border, lineWidth: 1))

                    SecureField("API Key", text: $aiBackendAPIKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(theme.chip, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(theme.border, lineWidth: 1))

                    HStack(spacing: 8) {
                        Button("Use Localhost") {
                            aiBackendURL = "http://127.0.0.1:8000"
                        }
                        .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))

                        Text("For simulator/local worker. Production should use HTTPS.")
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .foregroundStyle(theme.textSecondary)
                    }
                }
                .panelCard(theme: theme, modern: isModernLayout)

                Button("Restore Defaults") {
                    resetThemeSelection()
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
    }

    private func themeAccentCard(_ accent: ThemeAccent) -> some View {
        let isSelected = accent.rawValue == themeAccentRaw

        return Button {
            themeAccentRaw = accent.rawValue
        } label: {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: accent.colors.map { $0.opacity(themeMode == .highContrast ? 0.95 : 0.8) },
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 32)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(theme.borderStrong.opacity(0.6), lineWidth: 1)
                    )

                Text(accent.title)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.textPrimary)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(theme.textPrimary)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
            .background(isSelected ? theme.chipActive : theme.chip, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(isSelected ? theme.borderStrong : theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func resetThemeSelection() {
        themeModeRaw = ThemeMode.light.rawValue
        themeAccentRaw = ThemeAccent.ocean.rawValue
        themeSkinRaw = AppSkin.modern.rawValue
        interfaceLayoutRaw = InterfaceLayoutMode.modern.rawValue
    }

    private var topHeader: some View {
        ZStack {
            Text(headerTitle)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(theme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .padding(.horizontal, 88)

            HStack(spacing: 8) {
                if screen != .home {
                    Button("Back") {
                        withAnimation(.snappy(duration: 0.22)) {
                            screen = previousScreen(for: screen)
                        }
                    }
                    .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                } else {
                    Color.clear
                        .frame(width: 66, height: 34)
                }

                Spacer(minLength: 0)

                HStack(spacing: 8) {
                    rightHeaderAction
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 0.8)
        )
        .shadow(color: .black.opacity(0.04), radius: 10, x: 0, y: 4)
        .padding(.horizontal, 8)
        .padding(.top, 0)
    }

    @ViewBuilder
    private var rightHeaderAction: some View {
        switch screen {
        case .home:
            HStack(spacing: 8) {
                Button {
                    withAnimation(.snappy(duration: 0.22)) {
                        screen = .settings
                    }
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 13, weight: .heavy))
                        .frame(width: 30, height: 18)
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                .accessibilityLabel("Settings")

                Button {
                    Task { await viewModel.refreshRecentProjects() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 13, weight: .heavy))
                        .frame(width: 30, height: 18)
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                .accessibilityLabel("Refresh")
            }

        case .settings:
            Button("Reset") {
                resetThemeSelection()
            }
            .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))

        case .camera:
            EmptyView()

        case .batch:
            Button("Run") {
                runBatchApply()
            }
            .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
            .disabled(batchPickerItems.isEmpty)

        case .collage:
            Button("Build") {
                buildCollageAndOpenEditor()
            }
            .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
            .disabled(collageSourceImages.isEmpty)

        case .editor:
            HStack(spacing: 8) {
                Button {
                    viewModel.undo()
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 13, weight: .heavy))
                        .frame(width: 30, height: 18)
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                .disabled(!viewModel.canUndo)
                .accessibilityLabel("Undo")

                Button {
                    viewModel.redo()
                } label: {
                    Image(systemName: "arrow.uturn.forward")
                        .font(.system(size: 13, weight: .heavy))
                        .frame(width: 30, height: 18)
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                .disabled(!viewModel.canRedo)
                .accessibilityLabel("Redo")

                Button("Save") {
                    Task {
                        await viewModel.saveCurrentProject()
                    }
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))

                Button("Export") {
                    withAnimation(.snappy(duration: 0.22)) {
                        screen = .export
                    }
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
            }

        case .export:
            Button("Share") {
                Task {
                    await viewModel.prepareShare(format: selectedFormat, cropRatio: selectedCropRatio)
                    if !viewModel.shareItems.isEmpty {
                        showShareSheet = true
                    }
                }
            }
            .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
        }
    }

    private var headerTitle: String {
        switch screen {
        case .home: "AI Photo Studio"
        case .settings: "Settings"
        case .camera: "Capture"
        case .batch: "Batch"
        case .collage: "Merge"
        case .editor:
            activeStudioMode == .classic ? "Studio" : activeStudioMode.title
        case .export: "Export"
        }
    }

    private var homeView: some View {
        fullWidthScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Spacer(minLength: 6)
                homeHeroCard
                homePrimaryActionGrid
                homeSectionTitle("AI Modes", subtitle: "Pick by outcome, then import photos.")
                studioModeGrid
                homeSectionTitle("More Tools", subtitle: "Multi-photo editing, merge, and settings.")
                homeWorkflowCards
                recentProjectsSection
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 34)
        }
    }

    private func homeSectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(Color.white.opacity(0.97))
                .shadow(color: .black.opacity(0.35), radius: 2, x: 0, y: 1)

            Text(subtitle)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.86))
                .shadow(color: .black.opacity(0.30), radius: 2, x: 0, y: 1)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.18), lineWidth: 0.8))
    }

    private var homeHeroCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("AI Photo Studio")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color.white.opacity(0.84))
                .tracking(0.3)

            Text("One screen.\nAll key actions.")
                .font(.system(size: 30, weight: .black))
                .lineSpacing(1)
                .foregroundStyle(Color.white.opacity(0.98))
                .shadow(color: .black.opacity(0.30), radius: 3, x: 0, y: 1)

            Text("Open camera, edit single or multiple photos, and build collages from one home flow.")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.90))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                homeHeroStep("1", title: "Pick", subtitle: "Import / Camera")
                homeHeroStep("2", title: "Edit", subtitle: "AI or manual")
                homeHeroStep("3", title: "Export", subtitle: "Save / Share")
            }
        }
        .padding(16)
        .homeLiquidGlassCard(theme: theme, cornerRadius: 22)
    }

    private func homeHeroStep(_ number: String, title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Text(number)
                    .font(.system(size: 10, weight: .heavy))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 0.8))
                Text(title)
                    .font(.system(size: 11, weight: .bold))
            }
            Text(subtitle)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(theme.textSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var homePrimaryActionGrid: some View {
        let columns = [
            GridItem(.flexible(minimum: 150), spacing: 10),
            GridItem(.flexible(minimum: 150), spacing: 10)
        ]

        return LazyVGrid(columns: columns, spacing: 10) {
            homePrimaryActionCard(
                title: "Edit Photos",
                subtitle: "Single or multi-select",
                icon: "photo.on.rectangle.angled",
                accent: "#64D2FF"
            ) {
                pendingStudioMode = .classic
                showQuickModePicker = true
            }

            homePrimaryActionCard(
                title: "Camera",
                subtitle: "Full-screen capture",
                icon: "camera.fill",
                accent: "#7ED4A8"
            ) {
                activeStudioMode = .classic
                withAnimation(.snappy(duration: 0.22)) {
                    screen = .camera
                }
            }

            homePrimaryActionCard(
                title: "Batch Apply",
                subtitle: "Edit many at once",
                icon: "square.stack.3d.up.fill",
                accent: "#A3B4FF"
            ) {
                withAnimation(.snappy(duration: 0.22)) {
                    screen = .batch
                }
            }

            homePrimaryActionCard(
                title: "Merge / Collage",
                subtitle: "2x2, 4x4, split layouts",
                icon: "square.grid.2x2.fill",
                accent: "#FFB57A"
            ) {
                activeStudioMode = .classic
                withAnimation(.snappy(duration: 0.22)) {
                    screen = .collage
                }
            }
        }
    }

    private func homePrimaryActionCard(
        title: String,
        subtitle: String,
        icon: String,
        accent: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .bold))
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(theme.textSecondary)
                }

                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(1)

                Text(subtitle)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(theme.textSecondary)
                    .lineLimit(2)
            }
            .padding(13)
            .frame(maxWidth: .infinity, minHeight: 108, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.04),
                                        (Color(hex: accent) ?? .cyan).opacity(0.16)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
            )
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.20), lineWidth: 0.9))
        }
        .buttonStyle(.plain)
    }

    private var studioModeGrid: some View {
        let columns = [
            GridItem(.flexible(minimum: 150), spacing: 10),
            GridItem(.flexible(minimum: 150), spacing: 10)
        ]

        return LazyVGrid(columns: columns, spacing: 10) {
            ForEach(StudioLaunchMode.allCases.filter { $0 != .classic }) { mode in
                studioModeCard(mode)
            }
        }
    }

    private func studioModeCard(_ mode: StudioLaunchMode) -> some View {
        Button {
            pendingStudioMode = mode
            showQuickModePicker = true
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: mode.icon)
                        .font(.system(size: 15, weight: .semibold))
                    Text(mode.title)
                        .font(.system(size: 16, weight: .bold))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    Text(studioModeUseCase(mode))
                        .font(.system(size: 10, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.ultraThinMaterial, in: Capsule())
                        .overlay(Capsule().stroke(Color.white.opacity(0.15), lineWidth: 0.8))
                }
                .foregroundStyle(theme.textPrimary)

                Text(mode.subtitle)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(theme.textSecondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    Image(systemName: "photo.on.rectangle")
                        .font(.system(size: 10, weight: .semibold))
                    Text("Pick Photos")
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundStyle(theme.textPrimary.opacity(0.88))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.10), in: Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 0.8))
            }
            .padding(14)
            .frame(minHeight: 132, alignment: .topLeading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: studioModeGradient(mode),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
            }
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.22), lineWidth: 0.9))
        }
        .buttonStyle(.plain)
    }

    private var homeWorkflowCards: some View {
        VStack(spacing: 10) {
            PhotosPicker(selection: $selectedEditorPickerItems, maxSelectionCount: 20, matching: .images) {
                cardLabel(
                    title: "Multi-Photo Studio",
                    subtitle: selectedEditorPickerItems.isEmpty
                        ? "Select multiple photos and switch from the top filmstrip in editor."
                        : "\(selectedEditorPickerItems.count) selected. Opening Studio..."
                )
            }
            .buttonStyle(.plain)

            collageEntryCard

            buttonCard(
                title: "Settings & Cloud",
                subtitle: "Theme, transparency, and AI backend connection."
            ) {
                withAnimation(.snappy(duration: 0.22)) {
                    screen = .settings
                }
            }
        }
    }

    private var collageEntryCard: some View {
        buttonCard(
            title: "Photo Merge / Collage",
            subtitle: "Use 2x2, 4x4, split, panorama layouts and drag to frame each slot."
        ) {
            activeStudioMode = .classic
            withAnimation(.snappy(duration: 0.22)) {
                screen = .collage
            }
        }
    }

    private func studioModeUseCase(_ mode: StudioLaunchMode) -> String {
        switch mode {
        case .headshot:
            "Profile"
        case .style:
            "Social"
        case .product:
            "Shop"
        case .idPhoto:
            "ID"
        case .cleanup:
            "Cleanup"
        case .classic:
            "Edit"
        }
    }

    private func studioModeGradient(_ mode: StudioLaunchMode) -> [Color] {
        switch mode {
        case .headshot:
            [Color.white.opacity(0.10), Color(hex: "#6CC4FF")?.opacity(0.20) ?? Color.cyan.opacity(0.18)]
        case .style:
            [Color.white.opacity(0.08), Color(hex: "#FFB37A")?.opacity(0.17) ?? Color.orange.opacity(0.15)]
        case .product:
            [Color.white.opacity(0.08), Color(hex: "#78D9B5")?.opacity(0.16) ?? Color.mint.opacity(0.14)]
        case .idPhoto:
            [Color.white.opacity(0.07), Color(hex: "#9AB0FF")?.opacity(0.16) ?? Color.indigo.opacity(0.14)]
        case .cleanup:
            [Color.white.opacity(0.08), Color(hex: "#8FD3C8")?.opacity(0.16) ?? Color.green.opacity(0.14)]
        case .classic:
            [Color.white.opacity(0.08), Color.white.opacity(0.08)]
        }
    }

    private var recentProjectsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Recent Projects")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.white.opacity(0.97))
                .shadow(color: .black.opacity(0.35), radius: 2, x: 0, y: 1)

            if viewModel.recentProjects.isEmpty {
                Text("No saved projects yet.")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .homeLiquidGlassCard(theme: theme, cornerRadius: 12)
            } else {
                ForEach(viewModel.recentProjects.prefix(8)) { summary in
                    HStack(spacing: 10) {
                        Group {
                            if let previewURL = summary.previewURL,
                               let previewImage = UIImage(contentsOfFile: previewURL.path) {
                                Image(uiImage: previewImage)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                LinearGradient(
                                    colors: [theme.canvasA.opacity(0.95), theme.canvasB.opacity(0.95), theme.canvasC.opacity(0.9)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                .overlay(
                                    Image(systemName: "photo")
                                        .foregroundStyle(theme.textPrimary.opacity(0.9))
                                )
                            }
                        }
                        .frame(width: 62, height: 62)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(summary.title)
                                .font(.system(size: 15, weight: .semibold))
                            Text(summary.updatedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(theme.textSecondary)
                        }

                        Spacer()

                        Button("Open") {
                            Task {
                                clearMultiEditorSelection()
                                await viewModel.openProject(summary)
                                activeStudioMode = .classic
                                withAnimation(.snappy(duration: 0.22)) {
                                    screen = .editor
                                }
                            }
                        }
                        .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                    }
                    .padding(10)
                    .homeLiquidGlassCard(theme: theme, cornerRadius: 12)
                }
            }
        }
    }

    private var cameraView: some View {
        GeometryReader { proxy in
            if cameraService.authorizationStatus == .authorized {
                ZStack(alignment: .topLeading) {
                    CameraPreviewView(session: cameraService.session)
                        .frame(width: proxy.size.width, height: proxy.size.height)

                    if let focusPoint = cameraFocusPoint {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(theme.textPrimary.opacity(0.92), lineWidth: 2)
                            .frame(width: 74, height: 74)
                            .position(focusPoint)
                            .transition(.scale.combined(with: .opacity))
                    }

                    VStack(spacing: 12) {
                        HStack(spacing: 10) {
                            Button("Back") {
                                withAnimation(.snappy(duration: 0.22)) {
                                    screen = .home
                                }
                            }
                            .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))

                            Spacer()

                            Text("Auto Camera")
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(.thinMaterial, in: Capsule())
                                .foregroundStyle(theme.textPrimary)
                                .overlay(Capsule().stroke(theme.borderStrong.opacity(0.20), lineWidth: 1))
                        }
                        .padding(.top, max(proxy.safeAreaInsets.top + 6, 10))

                        Spacer()

                        HStack(spacing: 10) {
                            Button(timerLabel(captureTimer)) {
                                cycleTimer()
                            }
                            .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))

                            Button("Lens") {
                                cameraService.toggleCamera()
                            }
                            .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))

                            Button(flashModeLabel(cameraService.flashMode)) {
                                cameraService.cycleFlashMode()
                            }
                            .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                        }

                        Button {
                            capturePhoto()
                        } label: {
                            Circle()
                                .fill(.thinMaterial)
                                .frame(width: 84, height: 84)
                                .overlay(Circle().stroke(theme.borderStrong.opacity(0.34), lineWidth: 3))
                                .overlay(
                                    Text("Capture")
                                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                                        .foregroundStyle(theme.textPrimary)
                                )
                        }
                        .buttonStyle(.plain)
                        .disabled(cameraService.authorizationStatus != .authorized)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal, 12)
                    .padding(.bottom, max(proxy.safeAreaInsets.bottom + 10, 16))
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0, coordinateSpace: .local)
                        .onEnded { value in
                            let width = max(1.0, proxy.size.width)
                            let height = max(1.0, proxy.size.height)
                            let location = CGPoint(
                                x: min(max(0, value.location.x), width),
                                y: min(max(0, value.location.y), height)
                            )
                            let normalizedPoint = CGPoint(x: location.x / width, y: location.y / height)
                            cameraService.focusAndExpose(at: normalizedPoint)
                            withAnimation(.snappy(duration: 0.15)) {
                                cameraFocusPoint = location
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                                withAnimation(.easeOut(duration: 0.2)) {
                                    cameraFocusPoint = nil
                                }
                            }
                        }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea(.container, edges: .bottom)
            } else {
                ZStack(alignment: .topLeading) {
                    VStack(spacing: 12) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 34, weight: .bold))
                        Text("Camera permission required")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                        Text("Allow camera access in Settings.")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(theme.textSecondary)

                        Button("Open Settings") {
                            guard let url = URL(string: UIApplication.openSettingsURLString) else {
                                return
                            }
                            UIApplication.shared.open(url)
                        }
                        .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                    }
                    .foregroundStyle(theme.textPrimary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    Button("Back") {
                        withAnimation(.snappy(duration: 0.22)) {
                            screen = .home
                        }
                    }
                    .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                    .padding(.leading, 12)
                    .padding(.top, max(proxy.safeAreaInsets.top + 6, 10))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var batchView: some View {
        fullWidthScrollView {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Batch Apply Look")
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                    Text("Apply one look to multiple photos and save results directly to Photos.")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(theme.textSecondary)
                }
                .panelCard(theme: theme, modern: isModernLayout)

                PhotosPicker(selection: $batchPickerItems, maxSelectionCount: 40, matching: .images) {
                    cardLabel(
                        title: "Select Multiple Photos",
                        subtitle: batchPickerItems.isEmpty ? "Pick up to 40 photos for one-tap batch edit" : "\(batchPickerItems.count) photos selected"
                    )
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 8) {
                    Toggle(isOn: $batchUseCurrentLook) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Use Current Editor Look")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                            Text("Uses the exact look currently opened in Studio.")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundStyle(theme.textSecondary)
                        }
                    }
                    .tint(theme.buttonPrimary)

                    if !batchUseCurrentLook {
                        if viewModel.lookRecipes.isEmpty {
                            Text("No saved looks yet. Save a look in Tone tab first, or enable current look.")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundStyle(theme.textSecondary)
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(viewModel.lookRecipes.prefix(30)) { recipe in
                                        batchLookChip(recipe)
                                    }
                                }
                            }
                        }
                    }

                    Text("Selected Look: \(selectedBatchLookName)")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.textSecondary)
                }
                .panelCard(theme: theme, modern: isModernLayout)

                if let progress = viewModel.batchProgressText {
                    Text(progress)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .foregroundStyle(theme.textPrimary)
                        .background(theme.surfaceStrong, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(theme.border, lineWidth: 1))
                }

                Button {
                    runBatchApply()
                } label: {
                    Text("Run Batch and Save")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(RetroPrimaryButtonStyle(theme: theme, modern: isModernLayout))
                .disabled(batchPickerItems.isEmpty || viewModel.isWorking)

                Text("Tip: batch saves edited results as new photos and keeps originals untouched.")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(theme.textSecondary)
                    .padding(.horizontal, 2)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
        .onAppear {
            if batchSelectedRecipeID == nil {
                batchSelectedRecipeID = viewModel.lookRecipes.first?.id
            }
            Task {
                await viewModel.refreshLookRecipes()
                if batchSelectedRecipeID == nil {
                    batchSelectedRecipeID = viewModel.lookRecipes.first?.id
                }
            }
        }
    }

    private var collageView: some View {
        fullWidthScrollView {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Photo Merge / Collage")
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                    Text("Pick many photos, choose presets like 2x2 / 4x4, then drag inside each slot to set framing.")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(theme.textSecondary)
                }
                .panelCard(theme: theme, modern: isModernLayout)

                PhotosPicker(selection: $collagePickerItems, maxSelectionCount: 64, matching: .images) {
                    cardLabel(
                        title: "Select Photos for Merge",
                        subtitle: collageSourceImages.isEmpty
                            ? "Choose 2 to 64 photos"
                            : "\(collageSourceImages.count) loaded. Tap to replace selection."
                    )
                }
                .buttonStyle(.plain)

                if collageSourceImages.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("No photos loaded")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                        Text("After selecting photos, assign each slot from the top strip and drag to adjust the crop focus.")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(theme.textSecondary)
                    }
                    .panelCard(theme: theme, modern: isModernLayout)
                } else {
                    collageSlotImageSelector
                    collagePresetSelector
                    collageCanvasRatioSelector
                    collageComposerCanvas
                    collageControlPanel

                    Button {
                        buildCollageAndOpenEditor()
                    } label: {
                        Text("Build Merged Photo in Studio")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(RetroPrimaryButtonStyle(theme: theme, modern: isModernLayout))
                    .disabled(collageSourceImages.isEmpty)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
        .onAppear {
            syncCollageAssignments(resetTransforms: false)
        }
        .onChange(of: collagePreset) { _, _ in
            syncCollageAssignments(resetTransforms: false)
        }
    }

    private var collageSlotImageSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Photo Picker")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))

                Spacer()

                Text("Slot \(collageSelectedSlotIndex + 1)/\(max(collageSlots.count, 1))")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.textSecondary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 7) {
                    ForEach(Array(collageSourceImages.enumerated()), id: \.offset) { index, image in
                        let isAssigned = collageSlotAssignments[collageSelectedSlotIndex] == index
                        Button {
                            assignCollageImage(index, to: collageSelectedSlotIndex)
                        } label: {
                            ZStack(alignment: .bottomTrailing) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 58, height: 58)
                                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                                            .stroke(isAssigned ? theme.borderStrong : theme.border, lineWidth: isAssigned ? 2 : 1)
                                    )

                                Text("\(index + 1)")
                                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                                    .foregroundStyle(theme.textPrimary)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(theme.surfaceStrong.opacity(0.9), in: Capsule())
                                    .overlay(Capsule().stroke(theme.border, lineWidth: 1))
                                    .padding(4)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 2)
            }

            Text("Tip: tap a slot on canvas, then tap a photo above to re-assign.")
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(theme.textSecondary)
        }
        .panelCard(theme: theme, modern: isModernLayout)
    }

    private var collagePresetSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text("Layout Presets")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                Text("(\(collageOrientationLabel))")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.textSecondary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(CollagePreset.allCases) { preset in
                        let isSelected = collagePreset == preset
                        let isRecommended = preset.preferredOrientation == collageOrientationHint || preset.preferredOrientation == .mixed
                        Button {
                            collagePreset = preset
                        } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                HStack(spacing: 4) {
                                    Text(preset.title)
                                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                                        .lineLimit(1)
                                    if isRecommended {
                                        Image(systemName: "sparkles")
                                            .font(.system(size: 9, weight: .bold))
                                    }
                                }
                                Text(preset.subtitle)
                                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                                    .foregroundStyle(theme.textSecondary)
                                    .lineLimit(1)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .frame(width: 132, alignment: .leading)
                            .background((isSelected ? theme.chipActive : theme.chip), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(isSelected ? theme.borderStrong : theme.border, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 2)
            }
        }
        .panelCard(theme: theme, modern: isModernLayout)
    }

    private var collageCanvasRatioSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Canvas Ratio")
                .font(.system(size: 13, weight: .heavy, design: .rounded))

            HStack(spacing: 7) {
                ForEach(CollageCanvasRatio.allCases) { ratio in
                    let isSelected = collageCanvasRatio == ratio
                    Button(ratio.title) {
                        collageCanvasRatio = ratio
                    }
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background((isSelected ? theme.chipActive : theme.chip), in: Capsule())
                    .overlay(Capsule().stroke(isSelected ? theme.borderStrong : theme.border, lineWidth: 1))
                }
            }
        }
        .panelCard(theme: theme, modern: isModernLayout)
    }

    private var collageComposerCanvas: some View {
        ZStack {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            theme.surfaceStrong.opacity(0.14),
                            theme.surface.opacity(0.08)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            GeometryReader { proxy in
                let canvasSize = proxy.size
                let slots = collageSlots

                ZStack {
                    ForEach(Array(slots.enumerated()), id: \.offset) { slotIndex, normalizedSlot in
                        let slotFrame = collageSlotFrame(for: normalizedSlot, in: canvasSize)
                        collageSlotView(slotIndex: slotIndex, frame: slotFrame)
                    }
                }
            }
            .padding(8)
        }
        .aspectRatio(collageCanvasRatio.aspectRatio, contentMode: .fit)
        .frame(maxWidth: .infinity)
        .overlay(Rectangle().stroke(theme.borderStrong.opacity(0.7), lineWidth: 1))
    }

    private func collageSlotView(slotIndex: Int, frame: CGRect) -> some View {
        let assignedImage = collageAssignedImage(for: slotIndex)
        let scale = collageSlotScales[slotIndex] ?? 1.0
        let normalizedOffset = collageSlotOffsets[slotIndex] ?? .zero
        let visualOffset = CGSize(width: normalizedOffset.width * frame.width, height: normalizedOffset.height * frame.height)
        let isSelected = collageSelectedSlotIndex == slotIndex

        return ZStack {
            Rectangle()
                .fill(theme.surfaceStrong.opacity(0.22))

            if let assignedImage {
                Image(uiImage: assignedImage)
                    .resizable()
                    .scaledToFill()
                    .scaleEffect(scale)
                    .offset(visualOffset)
            } else {
                VStack(spacing: 4) {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.system(size: 13, weight: .bold))
                    Text("Slot \(slotIndex + 1)")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                }
                .foregroundStyle(theme.textSecondary)
            }
        }
        .frame(width: frame.width, height: frame.height)
        .clipShape(Rectangle())
        .overlay(
            Rectangle()
                .stroke(isSelected ? theme.borderStrong : theme.border, lineWidth: isSelected ? 2 : 1)
        )
        .position(x: frame.midX, y: frame.midY)
        .contentShape(Rectangle())
        .onTapGesture {
            collageSelectedSlotIndex = slotIndex
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    guard assignedImage != nil else { return }
                    guard frame.width > 0, frame.height > 0 else { return }

                    let anchor = collageDragAnchors[slotIndex] ?? (collageSlotOffsets[slotIndex] ?? .zero)
                    if collageDragAnchors[slotIndex] == nil {
                        collageDragAnchors[slotIndex] = anchor
                    }

                    let translated = CGSize(
                        width: anchor.width + (value.translation.width / frame.width),
                        height: anchor.height + (value.translation.height / frame.height)
                    )
                    collageSlotOffsets[slotIndex] = clampedCollageOffset(translated, scale: scale)
                }
                .onEnded { _ in
                    collageDragAnchors[slotIndex] = nil
                }
        )
        .simultaneousGesture(
            MagnificationGesture()
                .onChanged { value in
                    guard assignedImage != nil else { return }

                    let anchorScale = collageScaleAnchors[slotIndex] ?? (collageSlotScales[slotIndex] ?? 1.0)
                    if collageScaleAnchors[slotIndex] == nil {
                        collageScaleAnchors[slotIndex] = anchorScale
                    }

                    let updatedScale = clampedCollageScale(anchorScale * value)
                    collageSlotScales[slotIndex] = updatedScale
                    let offset = collageSlotOffsets[slotIndex] ?? .zero
                    collageSlotOffsets[slotIndex] = clampedCollageOffset(offset, scale: updatedScale)
                }
                .onEnded { _ in
                    collageScaleAnchors[slotIndex] = nil
                }
        )
        .onTapGesture(count: 2) {
            collageSlotScales[slotIndex] = 1.0
            collageSlotOffsets[slotIndex] = .zero
        }
    }

    private var collageControlPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            if collagePreset.supportsPrimaryRatio {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Layout Weight")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                    Slider(value: $collageSplitRatio, in: 0.28...0.72)
                        .tint(theme.buttonPrimary)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Slot Gap")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                Slider(value: $collageGap, in: 0...20)
                    .tint(theme.buttonPrimary)
            }

            HStack(spacing: 8) {
                Button("Auto Fill") {
                    syncCollageAssignments(resetTransforms: false)
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))

                Button("Reset Framing") {
                    resetCollageFraming()
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
            }
        }
        .panelCard(theme: theme, modern: isModernLayout)
    }

    private var editorView: some View {
        GeometryReader { proxy in
            let bottomSafe = proxy.safeAreaInsets.bottom
            let topSafe = proxy.safeAreaInsets.top
            let totalHeight = proxy.size.height + bottomSafe
            let maxDockHeight = max(156, min(totalHeight * 0.36, 286))
            let fallbackDockHeight = isToolDockExpanded ? min(maxDockHeight * 0.62, 200) : 54
            let measuredDockHeight = editorDockHeight > 0 ? editorDockHeight : fallbackDockHeight
            let dockHeight = min(max(measuredDockHeight, 54), maxDockHeight)
            let imageBottomInset = dockHeight + bottomSafe + 18
            let topOverlayInset = max(topSafe + 10 + (multiEditorImages.count > 1 ? 42 : 0), 18)

            ZStack(alignment: .bottom) {
                editorCanvas(topInset: topOverlayInset, bottomInset: imageBottomInset)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                VStack(spacing: 8) {
                    editorFloatingTopBar(topSafeInset: topSafe)

                    if multiEditorImages.count > 1 {
                        multiPhotoSelectorBar
                    }

                    Spacer()
                }
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                editorToolDock(
                    maxHeight: maxDockHeight,
                    contrast: selectedTabPanelContrast,
                    bottomSafeInset: bottomSafe
                )
                .padding(.horizontal, 6)
                .ignoresSafeArea(.container, edges: .bottom)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onPreferenceChange(EditorToolDockFramePreferenceKey.self) { height in
                guard height > 0 else { return }
                editorDockHeight = height
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func editorFloatingTopBar(topSafeInset: CGFloat) -> some View {
        HStack(spacing: 10) {
            Button {
                withAnimation(.snappy(duration: 0.22)) {
                    screen = .home
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .bold))
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
            .accessibilityLabel("Back")

            VStack(alignment: .leading, spacing: 1) {
                Text("Studio")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(1)
                Text(editorTopContextLabel)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(theme.textSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            HStack(spacing: 5) {
                Button {
                    viewModel.undo()
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 12, weight: .bold))
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                .disabled(!viewModel.canUndo)
                .accessibilityLabel("Undo")

                Button {
                    viewModel.redo()
                } label: {
                    Image(systemName: "arrow.uturn.forward")
                        .font(.system(size: 12, weight: .bold))
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                .disabled(!viewModel.canRedo)
                .accessibilityLabel("Redo")

                Button {
                    Task {
                        await viewModel.saveCurrentProject()
                    }
                } label: {
                    Image(systemName: "square.and.arrow.down")
                        .font(.system(size: 12, weight: .bold))
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                .accessibilityLabel("Save")

                Button {
                    withAnimation(.snappy(duration: 0.22)) {
                        screen = .export
                    }
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 12, weight: .bold))
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                .accessibilityLabel("Export")
            }
            .padding(3)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 0.8))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.14), lineWidth: 0.8))
        .padding(.top, max(topSafeInset + 2, 8))
    }

    private var editorTopContextLabel: String {
        if multiEditorImages.count > 1 {
            let current = min(max(multiEditorSelectedIndex + 1, 1), multiEditorImages.count)
            return "Photo \(current)/\(multiEditorImages.count)"
        }
        return activeStudioMode.title
    }

    private var multiPhotoSelectorBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(Array(multiEditorImages.enumerated()), id: \.offset) { index, image in
                    Button {
                        selectMultiEditorImage(at: index)
                    } label: {
                        ZStack(alignment: .bottomTrailing) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 48, height: 48)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(
                                            multiEditorSelectedIndex == index ? theme.borderStrong : theme.border.opacity(0.75),
                                            lineWidth: multiEditorSelectedIndex == index ? 2 : 1
                                        )
                                )

                            Text("\(index + 1)")
                                .font(.system(size: 9, weight: .heavy, design: .rounded))
                                .foregroundStyle(theme.textPrimary)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(theme.surfaceStrong.opacity(0.85), in: Capsule())
                                .overlay(Capsule().stroke(theme.border, lineWidth: 1))
                                .padding(3)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
        }
        .frame(height: 58)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.white.opacity(0.015))
                )
        )
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.10), lineWidth: 0.8))
    }

    private var selectedTabPanelContrast: PanelContrast {
        switch viewModel.selectedTab {
        case .auto:
            .subtle
        case .filter:
            .subtle
        case .retouch:
            .subtle
        case .adjust:
            .subtle
        case .pro:
            .subtle
        case .ai:
            .subtle
        case .draw:
            .subtle
        }
    }

    private func editorToolDock(maxHeight: CGFloat, contrast: PanelContrast, bottomSafeInset: CGFloat) -> some View {
        let panelMaxHeight = max(108, maxHeight - 72)
        let dockMaterial: Material
        let dockTintOpacity: Double
        let dockStrokeOpacity: Double
        let dockShadowOpacity: Double

        switch contrast {
        case .subtle:
            dockMaterial = .ultraThinMaterial
            dockTintOpacity = isToolDockExpanded ? 0.0008 : 0.0004
            dockStrokeOpacity = 0.10
            dockShadowOpacity = 0.035
        case .balanced:
            dockMaterial = .ultraThinMaterial
            dockTintOpacity = isToolDockExpanded ? 0.0012 : 0.0007
            dockStrokeOpacity = 0.11
            dockShadowOpacity = 0.04
        case .strong:
            dockMaterial = .ultraThinMaterial
            dockTintOpacity = isToolDockExpanded ? 0.0016 : 0.001
            dockStrokeOpacity = 0.12
            dockShadowOpacity = 0.045
        }

        return VStack(spacing: 5) {
            Capsule()
                .fill(Color.white.opacity(0.22))
                .frame(width: 38, height: 4)
                .padding(.top, 2)

            HStack(spacing: 8) {
                bottomTabs

                Button {
                    withAnimation(.snappy(duration: 0.2)) {
                        isToolDockExpanded.toggle()
                    }
                } label: {
                    Image(systemName: isToolDockExpanded ? "chevron.down" : "chevron.up")
                        .font(.system(size: 13, weight: .heavy))
                        .frame(width: 34, height: 38)
                }
                .buttonStyle(RetroDockIconButtonStyle(isActive: true, theme: theme, modern: isModernLayout))
            }

            if isToolDockExpanded {
                HStack {
                    Text(tabDisplayTitle(viewModel.selectedTab))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(theme.textSecondary)
                    Spacer()
                }
                .padding(.horizontal, 2)

                ScrollView(.vertical, showsIndicators: false) {
                    panelForSelectedTab
                }
                .frame(maxHeight: panelMaxHeight)
                .fixedSize(horizontal: false, vertical: true)
                .scrollBounceBehavior(.basedOnSize)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 5)
        .padding(.bottom, max(bottomSafeInset, 0))
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(dockMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(theme.surfaceStrong.opacity(dockTintOpacity))
                )
        )
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(dockStrokeOpacity), lineWidth: 0.9))
        .overlay {
            GeometryReader { proxy in
                Color.clear.preference(
                    key: EditorToolDockFramePreferenceKey.self,
                    value: proxy.size.height
                )
            }
        }
        .shadow(color: .black.opacity(dockShadowOpacity), radius: 8, x: 0, y: 4)
    }

    private func editorCanvas(topInset: CGFloat, bottomInset: CGFloat) -> some View {
        let displayImage = isComparingOriginal
            ? (viewModel.sourceImage ?? viewModel.previewImage)
            : viewModel.previewImage

        return GeometryReader { proxy in
            let canvasSize = proxy.size

            ZStack {
                Rectangle()
                    .fill(Color.black.opacity(0.72))

                if let image = displayImage {
                    let canvasPadding: CGFloat = isModernLayout ? 4 : 8
                    let workingRect = CGRect(
                        x: canvasPadding,
                        y: canvasPadding + max(topInset, 0),
                        width: max(canvasSize.width - (canvasPadding * 2), 1),
                        height: max(canvasSize.height - (canvasPadding * 2) - max(topInset, 0) - max(bottomInset, 0), 1)
                    )
                    let imageAspect = image.size.width / max(image.size.height, 1)
                    let workingAspect = workingRect.width / max(workingRect.height, 1)
                    let fittedSize = imageAspect > workingAspect
                        ? CGSize(
                            width: workingRect.width,
                            height: workingRect.width / max(imageAspect, 0.001)
                        )
                        : CGSize(
                            width: workingRect.height * imageAspect,
                            height: workingRect.height
                        )
                    let imageFrame = CGRect(
                        x: workingRect.midX - (fittedSize.width * 0.5),
                        y: workingRect.minY,
                        width: fittedSize.width,
                        height: fittedSize.height
                    ).integral
                    let safeCanvasOffset = canvasScale > 1.01 ? canvasOffset : .zero

                    ZStack {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(width: imageFrame.width, height: imageFrame.height)

                        if !isComparingOriginal {
                            DrawingCanvasView(
                                strokes: viewModel.strokes,
                                texts: viewModel.textElements,
                                shapes: viewModel.shapeElements,
                                tool: viewModel.selectedDrawTool,
                                drawColor: viewModel.drawColor,
                                lineWidth: viewModel.drawWidth,
                                enabled: viewModel.selectedTab == .draw,
                                onCommitStroke: { points in
                                    viewModel.commitStroke(points: points)
                                }
                            )
                            .frame(width: imageFrame.width, height: imageFrame.height)
                            .allowsHitTesting(viewModel.selectedTab == .draw)
                        }
                    }
                    .frame(width: imageFrame.width, height: imageFrame.height)
                    .position(x: imageFrame.midX, y: imageFrame.midY)
                    .scaleEffect(canvasScale)
                    .offset(safeCanvasOffset)
                    .animation(.snappy(duration: 0.16), value: canvasScale)
                    .animation(.snappy(duration: 0.16), value: safeCanvasOffset)
                } else {
                    Text("Import or capture a photo")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(theme.textSecondary)
                }

                if viewModel.isRendering {
                    VStack(spacing: 6) {
                        ProgressView()
                        Text("Rendering")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .foregroundStyle(Color.white.opacity(0.95))
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.20), lineWidth: 0.8))
                }

                if viewModel.sourceImage != nil, viewModel.previewImage != nil {
                    VStack {
                        HStack {
                            if canvasScale > 1.01 {
                                Text(String(format: "x%.2f", canvasScale))
                                    .font(.system(size: 11, weight: .semibold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 5)
                                    .foregroundStyle(Color.white.opacity(0.95))
                                    .background(.ultraThinMaterial, in: Capsule())
                                    .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 0.8))
                            }
                            Spacer()
                        }
                        Spacer()
                        HStack {
                            Spacer()
                            compareHoldChip
                            Spacer()
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, max(topInset + 4, 10))
                    .padding(.bottom, max(bottomInset + 10, 16))
                }
            }
            .contentShape(Rectangle())
            .simultaneousGesture(
                MagnificationGesture()
                    .onChanged { value in
                        if !isScalingCanvas {
                            isScalingCanvas = true
                            canvasScaleAnchor = canvasScale
                        }
                        let proposedScale = clampedCanvasScale(canvasScaleAnchor * value)
                        canvasScale = proposedScale
                        canvasOffset = clampedCanvasOffset(canvasOffset, scale: proposedScale, in: canvasSize)
                    }
                    .onEnded { _ in
                        isScalingCanvas = false
                        canvasScaleAnchor = canvasScale
                        if canvasScale <= 1.01 {
                            resetCanvasTransform()
                        } else {
                            canvasOffset = clampedCanvasOffset(canvasOffset, scale: canvasScale, in: canvasSize)
                        }
                    }
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 2, coordinateSpace: .local)
                    .onChanged { value in
                        guard canvasScale > 1.01 else { return }
                        guard viewModel.selectedTab != .draw else { return }
                        if !isDraggingCanvas {
                            isDraggingCanvas = true
                            canvasDragAnchor = canvasOffset
                        }

                        let proposed = CGSize(
                            width: canvasDragAnchor.width + value.translation.width,
                            height: canvasDragAnchor.height + value.translation.height
                        )
                        canvasOffset = clampedCanvasOffset(proposed, scale: canvasScale, in: canvasSize)
                    }
                    .onEnded { _ in
                        isDraggingCanvas = false
                        canvasDragAnchor = canvasOffset
                    }
            )
            .onLongPressGesture(
                minimumDuration: 0.05,
                maximumDistance: 50,
                pressing: { isPressing in
                    guard viewModel.selectedTab != .draw else { return }
                    isComparingOriginal = isPressing
                },
                perform: {}
            )
            .onTapGesture(count: 2) {
                resetCanvasTransform()
            }
        }
    }

    private var primaryEditorTabs: [BottomEditorTab] {
        [.auto, .filter, .retouch, .adjust, .ai]
    }

    private var secondaryEditorTabs: [BottomEditorTab] {
        BottomEditorTab.allCases.filter { !primaryEditorTabs.contains($0) }
    }

    private func tabDisplayTitle(_ tab: BottomEditorTab) -> String {
        switch tab {
        case .auto:
            "Looks"
        case .filter:
            "Filters"
        case .retouch:
            "Retouch"
        case .adjust:
            "Adjust"
        case .pro:
            "Pro"
        case .ai:
            "AI"
        case .draw:
            "Draw"
        }
    }

    private var bottomTabs: some View {
        let selectedSecondary = secondaryEditorTabs.contains(viewModel.selectedTab)
        let moreTitle = selectedSecondary ? tabDisplayTitle(viewModel.selectedTab) : "More"

        return HStack(spacing: 6) {
            ForEach(primaryEditorTabs) { tab in
                Button {
                    viewModel.selectedTab = tab
                    if !isToolDockExpanded {
                        withAnimation(.snappy(duration: 0.2)) {
                            isToolDockExpanded = true
                        }
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tabSystemImage(tab))
                            .font(.system(size: 13, weight: .semibold))
                        Text(tabDisplayTitle(tab))
                            .font(.system(size: 9, weight: .medium))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, minHeight: 38)
                }
                .buttonStyle(RetroDockIconButtonStyle(isActive: viewModel.selectedTab == tab, theme: theme, modern: isModernLayout))
            }

            Menu {
                ForEach(secondaryEditorTabs) { tab in
                    Button {
                        viewModel.selectedTab = tab
                        if !isToolDockExpanded {
                            withAnimation(.snappy(duration: 0.2)) {
                                isToolDockExpanded = true
                            }
                        }
                    } label: {
                        Label(tabDisplayTitle(tab), systemImage: tabSystemImage(tab))
                    }
                }
            } label: {
                VStack(spacing: 3) {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 13, weight: .semibold))
                    Text(moreTitle)
                        .font(.system(size: 9, weight: .medium))
                        .lineLimit(1)
                }
                .frame(width: 60, height: 38)
            }
            .buttonStyle(RetroDockIconButtonStyle(isActive: selectedSecondary, theme: theme, modern: isModernLayout))
        }
    }

    @ViewBuilder
    private var panelForSelectedTab: some View {
        switch viewModel.selectedTab {
        case .auto:
            autoPanel
        case .filter:
            filterPanel
        case .retouch:
            retouchPanel
        case .adjust:
            adjustPanel
        case .pro:
            proPanel
        case .ai:
            aiPanel
        case .draw:
            drawPanel
        }
    }

    private var autoPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let recommendation = viewModel.smartRecommendation {
                HStack(alignment: .top, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Smart Suggestion: \(recommendation.title)")
                            .font(.system(size: 12, weight: .semibold))
                        Text(recommendation.reason)
                            .font(.system(size: 11, weight: .regular))
                            .foregroundStyle(theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer()

                    Button("Apply") {
                        viewModel.applySmartRecommendation()
                    }
                    .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                }
            }

            Text("Quick Looks")
                .font(.system(size: 12, weight: .semibold))

            LazyVGrid(columns: [GridItem(.flexible(minimum: 120), spacing: 8), GridItem(.flexible(minimum: 120), spacing: 8)], spacing: 8) {
                aiQuickToolButton("Selfie", icon: "person.crop.square") {
                    viewModel.applyOneTapPreset("selfie")
                }
                aiQuickToolButton("K-Beauty", icon: "sparkles") {
                    viewModel.applyOneTapPreset("kbeauty")
                }
                aiQuickToolButton("Natural", icon: "leaf.fill") {
                    viewModel.applyBeautyPreset("natural")
                }
                aiQuickToolButton("Daily", icon: "sparkles.tv.fill") {
                    viewModel.applyOneTapPreset("daily")
                }
            }

            HStack(spacing: 8) {
                Button("Re-analyze Scene") {
                    viewModel.refreshSmartRecommendation()
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))

                if viewModel.smartRecommendation != nil {
                    Button("Apply Suggestion") {
                        viewModel.applySmartRecommendation()
                    }
                    .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                }
            }

            DisclosureGroup(isExpanded: $autoAdvancedExpanded) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Portrait styles")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(theme.textSecondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            presetChip("Glow", icon: "sun.max.fill") {
                                viewModel.applyBeautyPreset("glow")
                            }
                            presetChip("Crisp Face", icon: "viewfinder") {
                                viewModel.applyPopularPortraitAction("focus")
                            }
                            presetChip("Night Portrait", icon: "moon.stars.fill") {
                                viewModel.applyPopularPortraitAction("night")
                            }
                        }
                        .padding(.vertical, 1)
                    }

                    Text("Scene styles")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(theme.textSecondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            presetChip("Travel Boost", icon: "airplane.departure") {
                                viewModel.applyOneTapPreset("travel")
                            }
                            presetChip("City Pop", icon: "building.2.crop.circle") {
                                viewModel.applyOneTapPreset("city")
                            }
                            presetChip("Sunset Film", icon: "sun.horizon.fill") {
                                viewModel.applyOneTapPreset("sunset")
                            }
                            presetChip("Rainy Mood", icon: "cloud.rain.fill") {
                                viewModel.applyOneTapPreset("rainy")
                            }
                        }
                        .padding(.vertical, 1)
                    }
                }
                .padding(.top, 6)
            } label: {
                Label("Advanced Looks", systemImage: "slider.horizontal.3")
                    .font(.system(size: 12, weight: .semibold))
            }
            .tint(theme.textSecondary)
        }
        .panelCard(theme: theme, modern: isModernLayout, contrast: .subtle)
    }

    private var filterPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Filter Strength")
                    .font(.system(size: 12, weight: .semibold))
                Spacer()
                HStack(spacing: 6) {
                    filterStrengthChip("Soft", value: 0.62)
                    filterStrengthChip("Medium", value: 0.80)
                    filterStrengthChip("Strong", value: 1.00)
                }
            }

            Text("Quick Filters")
                .font(.system(size: 12, weight: .semibold))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if !viewModel.favoriteQuickFilters.isEmpty {
                        ForEach(viewModel.favoriteQuickFilters.prefix(8)) { filter in
                            filterQuickChip(filter)
                        }
                    } else {
                        ForEach(viewModel.portraitQuickFilters.prefix(8)) { filter in
                            filterQuickChip(filter)
                        }
                    }
                }
                .padding(.vertical, 1)
            }

            DisclosureGroup(isExpanded: $filterAdvancedExpanded) {
                VStack(alignment: .leading, spacing: 8) {
                    if !viewModel.favoriteQuickFilters.isEmpty {
                        filterGroupRow(title: "Favorite Filters", filters: viewModel.favoriteQuickFilters)
                    }
                    filterGroupRow(title: QuickFilterGroup.portrait.title, filters: viewModel.portraitQuickFilters)
                    filterGroupRow(title: QuickFilterGroup.scene.title, filters: viewModel.sceneQuickFilters)
                }
                .padding(.top, 6)
            } label: {
                Label("Advanced Filters", systemImage: "slider.horizontal.3")
                    .font(.system(size: 12, weight: .semibold))
            }
            .tint(theme.textSecondary)
        }
        .panelCard(theme: theme, modern: isModernLayout, contrast: .subtle)
        .onAppear {
            viewModel.loadFilterPreviewImagesIfNeeded()
        }
    }

    private func filterQuickChip(_ filter: QuickFilter) -> some View {
        let isSelected = viewModel.settings.selectedFilterID == filter.id
        return Button {
            viewModel.applyFilter(id: filter.id)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: filter.symbol)
                    .font(.system(size: 10, weight: .semibold))
                Text(filter.title)
                    .font(.system(size: 10, weight: .semibold))
                    .lineLimit(1)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(isSelected ? 0.22 : 0.12), lineWidth: 0.8))
        }
        .buttonStyle(.plain)
    }

    private func filterGroupRow(title: String, filters: [QuickFilter]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(theme.textSecondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(filters) { filter in
                        filterCard(filter)
                    }
                }
            }
            .padding(.vertical, 1)
        }
    }

    private func filterCard(_ filter: QuickFilter) -> some View {
        let isSelected = viewModel.settings.selectedFilterID == filter.id
        let isFavorite = viewModel.favoriteFilterIDs.contains(filter.id)
        let previewImage = viewModel.filterPreviewImages[filter.id]

        return Button {
            viewModel.applyFilter(id: filter.id)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                ZStack {
                    Group {
                        if let previewImage {
                            Image(uiImage: previewImage)
                                .resizable()
                                .scaledToFill()
                        } else {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(hex: filter.colorAHex) ?? .pink,
                                            Color(hex: filter.colorBHex) ?? .orange
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                    }
                    .frame(width: 72, height: 46)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(.white.opacity(0.34), lineWidth: 1)
                    )

                }
                .overlay(alignment: .topLeading) {
                    HStack(spacing: 4) {
                        Capsule()
                            .fill(.white.opacity(0.30))
                            .frame(width: 24, height: 4)
                        if isFavorite {
                            Image(systemName: "star.fill")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.yellow.opacity(0.92))
                        }
                    }
                    .padding(6)
                }
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: filter.symbol)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white.opacity(0.96))
                        .padding(6)
                        .background(.black.opacity(0.45), in: Circle())
                        .padding(4)
                }
                .overlay(alignment: .topTrailing) {
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(theme.textPrimary)
                            .padding(4)
                    }
                }

                Text(filter.title)
                    .font(.system(size: 10, weight: .semibold))
                    .lineLimit(1)

                Text(filter.subtitle)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(theme.textSecondary)
                    .lineLimit(1)
            }
            .padding(.vertical, 9)
            .padding(.horizontal, 9)
            .frame(width: 94)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(.ultraThinMaterial)
                    LinearGradient(
                        colors: [Color.white.opacity(isSelected ? 0.05 : 0.02), .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(isSelected ? 0.24 : 0.14), lineWidth: 0.85))
            .shadow(color: isSelected ? theme.dim.opacity(0.2) : .clear, radius: 7, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(isFavorite ? "Remove Favorite" : "Add Favorite") {
                viewModel.toggleFavoriteFilter(filter.id)
            }
        }
    }

    private var retouchPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Quick Retouch")
                .font(.system(size: 12, weight: .semibold))

            LazyVGrid(columns: [GridItem(.flexible(minimum: 120), spacing: 8), GridItem(.flexible(minimum: 120), spacing: 8)], spacing: 8) {
                aiQuickToolButton("Natural Skin", icon: "face.smiling") {
                    viewModel.applyRetouchPreset("natural_skin")
                }
                aiQuickToolButton("Soft Glam", icon: "sparkles") {
                    viewModel.applyRetouchPreset("soft_glam")
                }
                aiQuickToolButton("Relight", icon: "sun.max.trianglebadge.exclamationmark") {
                    viewModel.runRelightAI()
                }
                aiQuickToolButton("Beauty+", icon: "face.smiling.fill") {
                    viewModel.runBeautyAI()
                }
            }

            DisclosureGroup(isExpanded: $retouchAdvancedExpanded) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Detailed retouch")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(theme.textSecondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            presetChip("Clean Beauty", icon: "wand.and.stars.inverse") {
                                viewModel.applyRetouchPreset("clean_beauty")
                            }
                            presetChip("Portrait Depth", icon: "person.crop.rectangle.stack") {
                                viewModel.applyRetouchPreset("portrait_depth")
                            }
                            presetChip("Studio Face", icon: "camera.aperture") {
                                viewModel.applyRetouchPreset("studio_face")
                            }
                        }
                        .padding(.vertical, 1)
                    }

                    Text("AI helpers")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(theme.textSecondary)

                    LazyVGrid(columns: [GridItem(.flexible(minimum: 120), spacing: 8), GridItem(.flexible(minimum: 120), spacing: 8)], spacing: 8) {
                        aiQuickToolButton("Blemish", icon: "bandage.fill") {
                            viewModel.runRemoveAI()
                        }
                        aiQuickToolButton("Subject Focus", icon: "person.crop.circle.badge.checkmark") {
                            viewModel.runSubjectFocusAI()
                        }
                    }
                }
                .padding(.top, 6)
            } label: {
                Label("Advanced Retouch", systemImage: "slider.horizontal.3")
                    .font(.system(size: 12, weight: .semibold))
            }
            .tint(theme.textSecondary)
        }
        .panelCard(theme: theme, modern: isModernLayout, contrast: .subtle)
    }

    private var proPanel: some View {
        let columns = Array(repeating: GridItem(.flexible(minimum: 120), spacing: 8), count: 2)

        return VStack(alignment: .leading, spacing: 10) {
            Text("Pro Controls")
                .font(.system(size: 13, weight: .heavy, design: .rounded))

            Text("Curves")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(theme.textSecondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    presetChip("Soft Contrast", icon: "waveform.path.ecg") {
                        viewModel.applyCurvePreset("soft_contrast")
                    }
                    presetChip("Matte Film", icon: "camera.filters") {
                        viewModel.applyCurvePreset("matte_film")
                    }
                    presetChip("Clean Pop", icon: "sparkles.tv.fill") {
                        viewModel.applyCurvePreset("clean_pop")
                    }
                    presetChip("Reset Curves", icon: "arrow.counterclockwise") {
                        viewModel.applyCurvePreset("reset")
                    }
                }
            }

            HStack(spacing: 8) {
                ForEach(CurveComponent.allCases) { component in
                    curveCard(component)
                }
            }

            Text("HSL Mixer")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(theme.textSecondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(HSLColorChannel.allCases) { channel in
                        hslChannelChip(channel)
                    }
                }
            }

            HStack(spacing: 8) {
                ForEach(HSLComponent.allCases) { component in
                    hslComponentCard(component)
                }
            }

            HStack(spacing: 8) {
                Button("Reset HSL") {
                    viewModel.resetHSL()
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))

                Text("Selected: \(selectedHSLChannel.title)")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(theme.textSecondary)
                Spacer()
            }

            ScrollView(.vertical, showsIndicators: false) {
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(proFineTuneKeys, id: \.id) { key in
                        fineTuneCard(key)
                    }
                }
                .padding(.vertical, 1)
            }
            .frame(maxHeight: 206)
        }
        .panelCard(theme: theme, modern: isModernLayout, contrast: .balanced)
    }

    private var adjustPanel: some View {
        let columns = Array(repeating: GridItem(.flexible(minimum: 120), spacing: 8), count: 2)

        return VStack(alignment: .leading, spacing: 10) {
            Text("Tone Presets")
                .font(.system(size: 13, weight: .heavy, design: .rounded))

            HStack(spacing: 8) {
                presetChip("Brighten", icon: "sun.max.fill") {
                    viewModel.applyTonePreset("bright_soft")
                }
                presetChip("Crisp", icon: "viewfinder") {
                    viewModel.applyTonePreset("contrast_clean")
                }
                presetChip("Warm", icon: "flame.fill") {
                    viewModel.applyTonePreset("warm_skin")
                }
            }

            HStack(spacing: 8) {
                presetChip("Cool Tone", icon: "snowflake") {
                    viewModel.applyTonePreset("cool_clear")
                }
                presetChip("Film", icon: "film.fill") {
                    viewModel.applyTonePreset("film_mood")
                }
                presetChip("Reset", icon: "arrow.counterclockwise") {
                    viewModel.applyTonePreset("reset")
                }
            }

            HStack(spacing: 8) {
                Button("Copy Adjustments") {
                    viewModel.copyCurrentLook()
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))

                Button("Paste Adjustments") {
                    viewModel.pasteCopiedLook()
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                .disabled(!viewModel.canPasteLook)
            }

            Text("Saved Looks")
                .font(.system(size: 13, weight: .heavy, design: .rounded))

            HStack(spacing: 8) {
                TextField("Look name", text: $lookRecipeNameDraft)
                    .textInputAutocapitalization(.words)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(theme.chip, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(theme.border, lineWidth: 1))

                Button("Save Look") {
                    let name = lookRecipeNameDraft
                    lookRecipeNameDraft = ""
                    Task {
                        await viewModel.saveCurrentLookRecipe(named: name)
                    }
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
            }

            if viewModel.lookRecipes.isEmpty {
                Text("Save your favorite edits and reuse them in one tap.")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(theme.textSecondary)
                    .padding(.vertical, 2)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(viewModel.lookRecipes.prefix(24)) { recipe in
                            lookRecipeChip(recipe)
                        }
                    }
                }
            }

            Text("Fine Tune")
                .font(.system(size: 13, weight: .heavy, design: .rounded))

            ScrollView(.vertical, showsIndicators: false) {
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(basicFineTuneKeys, id: \.id) { key in
                        fineTuneCard(key)
                    }
                }
                .padding(.vertical, 1)
            }
            .frame(maxHeight: 188)
        }
        .panelCard(theme: theme, modern: isModernLayout, contrast: .balanced)
    }

    private var aiPanel: some View {
        let stylePresets = [("cinematic", "Cinematic"), ("vintage", "Vintage"), ("social", "Social"), ("editorial", "Editorial"), ("dreamy", "Dreamy")]
        let productBackgrounds = [("white", "White Studio"), ("soft_gray", "Soft Gray"), ("lifestyle", "Lifestyle"), ("transparent", "Transparent")]
        let idCountries = ["US", "KR", "JP", "EU", "IN", "BR"]
        let qualityLevels = [("low", "Low"), ("medium", "Medium"), ("high", "High")]
        let quickColumns = [
            GridItem(.flexible(minimum: 120), spacing: 8),
            GridItem(.flexible(minimum: 120), spacing: 8)
        ]

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Label("AI Tools", systemImage: "sparkles")
                    .font(.system(size: 13, weight: .semibold))

                Spacer()

                Text(viewModel.cloudAIStatusText ?? "Ready")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(theme.textSecondary)
                    .lineLimit(1)
            }

            Text("Pick a mode and run once. Use Advanced only when needed.")
                .font(.system(size: 11, weight: .regular))
                .foregroundStyle(theme.textSecondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(CloudAIMode.allCases) { mode in
                        aiOptionChip(mode.title, selected: viewModel.selectedCloudAIMode == mode) {
                            viewModel.selectCloudAIMode(mode)
                        }
                    }
                }
                .padding(.vertical, 1)
            }

            HStack(spacing: 8) {
                Button {
                    viewModel.runCloudAIPipeline()
                } label: {
                    Label(viewModel.cloudAIIsRunning ? "Running..." : "Run \(viewModel.selectedCloudAIMode.title)", systemImage: "wand.and.stars")
                        .font(.system(size: 12, weight: .semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                .disabled(viewModel.cloudAIIsRunning || viewModel.sourceImage == nil)

                if viewModel.cloudAIIsRunning {
                    ProgressView()
                        .controlSize(.small)
                }
            }

            Text("Quick Actions")
                .font(.system(size: 12, weight: .semibold))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    aiOptionChip(
                        viewModel.settings.autoFixEnabled ? "Auto Analyze On" : "Auto Analyze Off",
                        selected: viewModel.settings.autoFixEnabled
                    ) {
                        viewModel.settings.autoFixEnabled.toggle()
                        viewModel.scheduleRender()
                    }
                    aiOptionChip("Relight", selected: false) {
                        viewModel.runRelightAI()
                    }
                    aiOptionChip("Cleanup", selected: false) {
                        viewModel.runBackgroundCleanAI()
                    }
                    aiOptionChip("Beauty+", selected: false) {
                        viewModel.runBeautyAI()
                    }
                    aiOptionChip("Blemish", selected: false) {
                        viewModel.runRemoveAI()
                    }
                }
                .padding(.vertical, 1)
            }

            Text("AI runs only when you tap Run. No auto apply on open.")
                .font(.system(size: 10, weight: .regular))
                .foregroundStyle(theme.textSecondary)

            DisclosureGroup(isExpanded: $aiAdvancedExpanded) {
                VStack(alignment: .leading, spacing: 8) {
                    if viewModel.selectedCloudAIMode == .style {
                        Text("Style preset")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(theme.textSecondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(stylePresets, id: \.0) { preset in
                                    aiOptionChip(preset.1, selected: viewModel.cloudStylePreset == preset.0) {
                                        viewModel.cloudStylePreset = preset.0
                                    }
                                }
                            }
                            .padding(.vertical, 1)
                        }
                    }

                    if viewModel.selectedCloudAIMode == .product {
                        Text("Product background")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(theme.textSecondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(productBackgrounds, id: \.0) { item in
                                    aiOptionChip(item.1, selected: viewModel.cloudProductBackgroundStyle == item.0) {
                                        viewModel.cloudProductBackgroundStyle = item.0
                                    }
                                }
                            }
                            .padding(.vertical, 1)
                        }
                    }

                    if viewModel.selectedCloudAIMode == .idPhoto {
                        Text("ID country")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(theme.textSecondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(idCountries, id: \.self) { code in
                                    aiOptionChip(code, selected: viewModel.cloudIDCountryCode == code) {
                                        viewModel.setCloudIDCountry(code)
                                    }
                                }
                            }
                            .padding(.vertical, 1)
                        }

                        Text("ID template")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(theme.textSecondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(viewModel.cloudIDTemplatePresets) { preset in
                                    aiOptionChip(preset.title, selected: viewModel.cloudIDTemplateID == preset.id) {
                                        viewModel.cloudIDTemplateID = preset.id
                                    }
                                }
                            }
                            .padding(.vertical, 1)
                        }
                    }

                    Text("Output quality")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(theme.textSecondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(qualityLevels, id: \.0) { level in
                                aiOptionChip(level.1, selected: viewModel.cloudQualitySetting == level.0) {
                                    viewModel.cloudQualitySetting = level.0
                                }
                            }
                        }
                        .padding(.vertical, 1)
                    }

                    Toggle(isOn: $viewModel.cloudPreserveIdentity) {
                        Text("Keep identity natural")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundStyle(theme.textSecondary)
                    }
                    .toggleStyle(.switch)
                    .tint(theme.borderStrong)

                    TextField("Cloud prompt (optional)", text: $viewModel.cloudAIPromptDraft, axis: .vertical)
                        .lineLimit(2...4)
                        .textInputAutocapitalization(.sentences)
                        .autocorrectionDisabled(false)
                        .font(.system(size: 11, weight: .regular))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.12), lineWidth: 0.8))

                    Text("Extra AI tools")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(theme.textSecondary)

                    LazyVGrid(columns: quickColumns, spacing: 8) {
                        aiQuickToolButton("Background Clean", icon: "person.crop.circle.badge.checkmark") {
                            viewModel.runBackgroundCleanAI()
                        }
                        aiQuickToolButton("Color Pop", icon: "paintpalette.fill") {
                            viewModel.runColorPopAI()
                        }
                        aiQuickToolButton("Subject", icon: "person.crop.circle") {
                            viewModel.runSubjectFocusAI()
                        }
                    }
                }
                .padding(.top, 6)
            } label: {
                Label("Advanced Options", systemImage: "slider.horizontal.3")
                    .font(.system(size: 12, weight: .semibold))
            }
            .tint(theme.textSecondary)

            DisclosureGroup(isExpanded: $aiSafetyExpanded) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Privacy")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(theme.textSecondary)

                    LazyVGrid(columns: quickColumns, spacing: 8) {
                        aiQuickToolButton(
                            viewModel.settings.privacyFaceBlurStrength > 0.01 ? "Face Blur On" : "Face Blur",
                            icon: "person.crop.circle.badge.exclamationmark"
                        ) {
                            viewModel.toggleFacePrivacyBlur()
                        }
                        aiQuickToolButton(
                            viewModel.settings.privacyTextBlurStrength > 0.01 ? "Text Blur On" : "Text Blur",
                            icon: "text.viewfinder"
                        ) {
                            viewModel.toggleTextPrivacyBlur()
                        }
                        aiQuickToolButton("Safe Share", icon: "lock.shield.fill") {
                            viewModel.applySafeSharePrivacyPreset()
                        }
                        aiQuickToolButton("Reset Guard", icon: "arrow.uturn.backward.circle") {
                            viewModel.clearPrivacyRedaction()
                        }
                    }

                    Toggle(isOn: Binding(
                        get: { viewModel.settings.privacyKeepPrimaryFace },
                        set: { value in
                            viewModel.settings.privacyKeepPrimaryFace = value
                            viewModel.scheduleRender()
                        }
                    )) {
                        Text("Keep primary face visible")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundStyle(theme.textSecondary)
                    }
                    .toggleStyle(.switch)
                    .tint(theme.borderStrong)

                    Text("Detected: \(viewModel.detectedFaceCount) faces, \(viewModel.detectedTextRegionCount) text regions.")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundStyle(theme.textSecondary)

                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("Naturalness Insight")
                            .font(.system(size: 12, weight: .semibold))
                        Spacer()
                        Text("\(viewModel.qualityInsight.score)")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(viewModel.qualityInsight.score >= 90 ? .green : (viewModel.qualityInsight.score >= 75 ? .yellow : .orange))
                        Text(viewModel.qualityInsight.title)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(theme.textSecondary)
                    }

                    ForEach(Array(viewModel.qualityInsight.notes.prefix(2)).indices, id: \.self) { index in
                        Text("• \(viewModel.qualityInsight.notes[index])")
                            .font(.system(size: 10, weight: .regular))
                            .foregroundStyle(theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Button("Apply Natural Guard") {
                        viewModel.applyNaturalGuard()
                    }
                    .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))

                    if !viewModel.styleVariants.isEmpty {
                        Text("Smart Variants")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(theme.textSecondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(viewModel.styleVariants) { variant in
                                    styleVariantChip(variant)
                                }
                            }
                        }
                    }
                }
                .padding(.top, 6)
            } label: {
                Label("Safety & Quality", systemImage: "shield.lefthalf.filled")
                    .font(.system(size: 12, weight: .semibold))
            }
            .tint(theme.textSecondary)
        }
        .panelCard(theme: theme, modern: isModernLayout, contrast: .subtle)
    }

    private func aiOptionChip(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 10, weight: .semibold))
                .lineLimit(1)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(selected ? 0.24 : 0.12), lineWidth: 0.8))
        }
        .buttonStyle(.plain)
    }

    private func aiQuickToolButton(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .foregroundStyle(theme.textPrimary)
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(Color.white.opacity(0.12), lineWidth: 0.8))
        }
        .buttonStyle(.plain)
    }

    private var drawPanel: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                ForEach(DrawTool.allCases) { tool in
                    Button {
                        viewModel.selectedDrawTool = tool
                        if tool == .text {
                            viewModel.addQuickText()
                        } else if tool == .shape {
                            viewModel.addQuickShape()
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: tool.systemImage)
                                .font(.system(size: 14, weight: .bold))
                            Text(tool.title)
                                .font(.system(size: 10, weight: .semibold, design: .rounded))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(
                            (viewModel.selectedDrawTool == tool ? theme.chipActive : theme.chip),
                            in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                        )
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(theme.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 10) {
                ColorPicker("Color", selection: $viewModel.drawColor, supportsOpacity: true)
                    .font(.system(size: 12, weight: .bold, design: .rounded))

                HStack {
                    Text("Size")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                    Slider(value: $viewModel.drawWidth, in: 1...30)
                    Text("\(Int(viewModel.drawWidth))")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .frame(width: 24)
                }
            }

            HStack(spacing: 8) {
                Button("Add Text") {
                    viewModel.addQuickText()
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))

                Button("Add Shape") {
                    viewModel.addQuickShape()
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))

                Button("Undo") {
                    viewModel.undo()
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                .disabled(!viewModel.canUndo)

                Button("Redo") {
                    viewModel.redo()
                }
                .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
                .disabled(!viewModel.canRedo)
            }
        }
        .panelCard(theme: theme, modern: isModernLayout, contrast: .balanced)
    }

    private var exportView: some View {
        VStack(spacing: 14) {
            editorCanvas(topInset: 0, bottomInset: 0)
                .frame(maxHeight: .infinity)

            VStack(alignment: .leading, spacing: 10) {
                Text("Format")
                    .font(.system(size: 14, weight: .bold, design: .rounded))

                HStack(spacing: 8) {
                    formatTag(.png)
                    formatTag(.jpg)
                    formatTag(.sns1080)
                    formatTag(.original)
                }

                Text("Ratio")
                    .font(.system(size: 14, weight: .bold, design: .rounded))

                HStack(spacing: 8) {
                    cropRatioTag(.original)
                    cropRatioTag(.square)
                    cropRatioTag(.portrait45)
                    cropRatioTag(.story916)
                    cropRatioTag(.landscape169)
                }

                Text(selectedFormat.detail)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(theme.textSecondary)

                Text(selectedCropRatio.detail)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(theme.textSecondary)

                Text("Default: Remove location metadata")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(theme.textSecondary)
            }
            .panelCard(theme: theme, modern: isModernLayout)

            HStack(spacing: 10) {
                Button("Save to Photos") {
                    Task {
                        await viewModel.saveExportToPhotos(format: selectedFormat, cropRatio: selectedCropRatio)
                    }
                }
                .buttonStyle(RetroPrimaryButtonStyle(theme: theme, modern: isModernLayout))

                Button("Share") {
                    Task {
                        await viewModel.prepareShare(format: selectedFormat, cropRatio: selectedCropRatio)
                        if !viewModel.shareItems.isEmpty {
                            showShareSheet = true
                        }
                    }
                }
                .buttonStyle(RetroPrimaryButtonStyle(theme: theme, modern: isModernLayout))
            }

            Button("Back to Home") {
                withAnimation(.snappy(duration: 0.22)) {
                    screen = .home
                    viewModel.clearMessages()
                }
                Task {
                    await viewModel.refreshRecentProjects()
                }
            }
            .buttonStyle(RetroHeaderButtonStyle(theme: theme, modern: isModernLayout))
            .padding(.bottom, 12)
        }
        .padding(14)
    }

    private func formatTag(_ format: ExportFormat) -> some View {
        Button(format.label) {
            selectedFormat = format
        }
        .font(.system(size: 12, weight: .semibold, design: .rounded))
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            (selectedFormat == format ? theme.chipActive : theme.chip),
            in: Capsule()
        )
        .overlay(Capsule().stroke(theme.border, lineWidth: 1))
    }

    private func cropRatioTag(_ cropRatio: CropRatioPreset) -> some View {
        Button(cropRatio.label) {
            selectedCropRatio = cropRatio
        }
        .font(.system(size: 12, weight: .semibold, design: .rounded))
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            (selectedCropRatio == cropRatio ? theme.chipActive : theme.chip),
            in: Capsule()
        )
        .overlay(Capsule().stroke(theme.border, lineWidth: 1))
    }

    private var compareHoldChip: some View {
        Text(isComparingOriginal ? "Original" : "Hold: Original")
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(Color.white.opacity(0.96))
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.white.opacity(0.015))
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color.white.opacity(0.16), lineWidth: 0.8)
            )
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        isComparingOriginal = true
                    }
                    .onEnded { _ in
                        isComparingOriginal = false
                    }
            )
    }

    private var selectedBatchSettings: EditorAdjustments {
        if batchUseCurrentLook {
            return viewModel.settings
        }

        if let selectedID = batchSelectedRecipeID,
           let recipe = viewModel.lookRecipes.first(where: { $0.id == selectedID }) {
            return recipe.settings
        }

        if let firstRecipe = viewModel.lookRecipes.first {
            return firstRecipe.settings
        }

        return viewModel.settings
    }

    private var selectedBatchLookName: String {
        if batchUseCurrentLook {
            return "Current Editor Look"
        }
        if let selectedID = batchSelectedRecipeID,
           let recipe = viewModel.lookRecipes.first(where: { $0.id == selectedID }) {
            return recipe.name
        }
        return viewModel.lookRecipes.first?.name ?? "Default Look"
    }

    private func runBatchApply() {
        Task {
            guard !batchPickerItems.isEmpty else {
                alertMessage = "Select at least one photo."
                return
            }

            var images: [UIImage] = []
            var skippedCount = 0

            for item in batchPickerItems {
                do {
                    guard let data = try await item.loadTransferable(type: Data.self),
                          let image = UIImage(data: data)?.normalizedImage() else {
                        skippedCount += 1
                        continue
                    }
                    images.append(image)
                } catch {
                    skippedCount += 1
                }
            }

            guard !images.isEmpty else {
                alertMessage = "Could not load selected photos."
                return
            }

            await viewModel.batchApplyLookToPhotos(
                images: images,
                settings: selectedBatchSettings,
                lookName: selectedBatchLookName
            )

            if skippedCount > 0 {
                alertMessage = "\(skippedCount) photo(s) were skipped due to load errors."
            }
        }
    }

    private func openEditorFromLibrarySelection(_ items: [PhotosPickerItem], mode: StudioLaunchMode? = nil) async {
        var images: [UIImage] = []
        var skippedCount = 0

        for item in items {
            do {
                guard let data = try await item.loadTransferable(type: Data.self),
                      let image = UIImage(data: data)?.normalizedImage() else {
                    skippedCount += 1
                    continue
                }
                images.append(image)
            } catch {
                skippedCount += 1
            }
        }

        await MainActor.run {
            selectedEditorPickerItems = []
            quickModePickerItems = []

            guard let firstImage = images.first else {
                alertMessage = "Could not load selected photos."
                return
            }

            let launchMode = mode ?? .classic
            activeStudioMode = launchMode
            multiEditorImages = images
            multiEditorSelectedIndex = 0
            viewModel.startNewProject(with: firstImage, title: editorProjectTitle(for: 0, mode: launchMode))
            applyStudioLaunchMode(launchMode)
            resetCanvasTransform(animated: false)
            withAnimation(.snappy(duration: 0.22)) {
                screen = .editor
            }

            if skippedCount > 0 {
                alertMessage = "\(skippedCount) photo(s) were skipped due to load errors."
            }
        }
    }

    private func editorProjectTitle(for index: Int, mode: StudioLaunchMode? = nil) -> String {
        let mode = mode ?? activeStudioMode
        let prefix: String
        switch mode {
        case .headshot:
            prefix = "Headshot"
        case .style:
            prefix = "Style"
        case .product:
            prefix = "Product"
        case .idPhoto:
            prefix = "ID"
        case .cleanup:
            prefix = "Cleanup"
        case .classic:
            prefix = "Studio"
        }

        guard multiEditorImages.count > 1 else {
            return "\(prefix) Photo"
        }
        let position = min(max(index + 1, 1), multiEditorImages.count)
        return "\(prefix) \(position)/\(multiEditorImages.count)"
    }

    private func selectMultiEditorImage(at index: Int) {
        guard multiEditorImages.indices.contains(index) else { return }
        guard multiEditorSelectedIndex != index else { return }

        multiEditorSelectedIndex = index
        let image = multiEditorImages[index]
        viewModel.startNewProject(with: image, title: editorProjectTitle(for: index))
        applyStudioLaunchMode(activeStudioMode)
        resetCanvasTransform(animated: false)
    }

    private func clearMultiEditorSelection() {
        selectedEditorPickerItems = []
        quickModePickerItems = []
        multiEditorImages = []
        multiEditorSelectedIndex = 0
    }

    private func applyStudioLaunchMode(_ mode: StudioLaunchMode) {
        switch mode {
        case .headshot:
            viewModel.selectCloudAIMode(.headshot)
            viewModel.selectedTab = .auto
        case .style:
            viewModel.selectCloudAIMode(.style)
            viewModel.selectedTab = .auto
        case .product:
            viewModel.selectCloudAIMode(.product)
            viewModel.selectedTab = .auto
        case .idPhoto:
            viewModel.selectCloudAIMode(.idPhoto)
            viewModel.selectedTab = .auto
        case .cleanup:
            viewModel.selectCloudAIMode(.cleanup)
            viewModel.selectedTab = .auto
        case .classic:
            viewModel.selectedTab = .auto
        }
    }

    private var collageOrientationHint: CollageOrientationHint {
        collageOrientationHint(for: collageSourceImages)
    }

    private var collageOrientationLabel: String {
        switch collageOrientationHint {
        case .landscape:
            "landscape friendly"
        case .portrait:
            "portrait friendly"
        case .mixed:
            "mixed orientation"
        }
    }

    private func collageOrientationHint(for images: [UIImage]) -> CollageOrientationHint {
        guard !images.isEmpty else {
            return .mixed
        }

        var landscapeCount = 0
        var portraitCount = 0

        for image in images {
            let ratio = image.size.width / max(image.size.height, 1)
            if ratio > 1.12 {
                landscapeCount += 1
            } else if ratio < 0.88 {
                portraitCount += 1
            }
        }

        if landscapeCount > portraitCount + 1 {
            return .landscape
        }
        if portraitCount > landscapeCount + 1 {
            return .portrait
        }
        return .mixed
    }

    private func openCollageFromLibrarySelection(_ items: [PhotosPickerItem]) async {
        var images: [UIImage] = []
        var skippedCount = 0

        for item in items {
            do {
                guard let data = try await item.loadTransferable(type: Data.self),
                      let image = UIImage(data: data)?.normalizedImage() else {
                    skippedCount += 1
                    continue
                }
                images.append(image)
            } catch {
                skippedCount += 1
            }
        }

        await MainActor.run {
            collagePickerItems = []

            guard !images.isEmpty else {
                alertMessage = "Could not load selected photos."
                return
            }

            collageSourceImages = images
            selectAutomaticCollagePreset(for: images)
            syncCollageAssignments(resetTransforms: true)

            withAnimation(.snappy(duration: 0.22)) {
                screen = .collage
            }

            if skippedCount > 0 {
                alertMessage = "\(skippedCount) photo(s) were skipped due to load errors."
            }
        }
    }

    private func selectAutomaticCollagePreset(for images: [UIImage]) {
        let orientation = collageOrientationHint(for: images)
        let count = images.count

        if count >= 16 {
            collagePreset = .grid4x4
            collageCanvasRatio = .square
            collageSplitRatio = 0.56
            return
        }

        if count >= 9 {
            collagePreset = .grid3x3
            collageCanvasRatio = .square
            collageSplitRatio = 0.56
            return
        }

        if count >= 4 {
            switch orientation {
            case .landscape:
                collagePreset = .topPanoramaBottom
                collageCanvasRatio = .landscape
            case .portrait:
                collagePreset = .leftPanoramaRight
                collageCanvasRatio = .portrait
            case .mixed:
                collagePreset = .grid2x2
                collageCanvasRatio = .square
            }
            collageSplitRatio = 0.56
            return
        }

        if count == 3 {
            switch orientation {
            case .landscape:
                collagePreset = .triptychHorizontal
                collageCanvasRatio = .landscape
            case .portrait:
                collagePreset = .triptychVertical
                collageCanvasRatio = .portrait
            case .mixed:
                collagePreset = .heroTop
                collageCanvasRatio = .square
            }
            collageSplitRatio = 0.56
            return
        }

        switch orientation {
        case .landscape:
            collagePreset = .splitHorizontal
            collageCanvasRatio = .landscape
        case .portrait:
            collagePreset = .splitVertical
            collageCanvasRatio = .portrait
        case .mixed:
            collagePreset = .splitVertical
            collageCanvasRatio = .square
        }
        collageSplitRatio = 0.56
    }

    private func syncCollageAssignments(resetTransforms: Bool) {
        let slots = collageSlots
        let slotCount = slots.count

        guard slotCount > 0 else {
            collageSlotAssignments = [:]
            collageSelectedSlotIndex = 0
            resetCollageFraming()
            return
        }

        guard !collageSourceImages.isEmpty else {
            collageSlotAssignments = [:]
            collageSelectedSlotIndex = 0
            resetCollageFraming()
            return
        }

        var nextAssignments: [Int: Int] = [:]
        for slotIndex in 0..<slotCount {
            if let existing = collageSlotAssignments[slotIndex], collageSourceImages.indices.contains(existing) {
                nextAssignments[slotIndex] = existing
            } else {
                nextAssignments[slotIndex] = slotIndex % collageSourceImages.count
            }
        }
        collageSlotAssignments = nextAssignments
        collageSelectedSlotIndex = min(max(collageSelectedSlotIndex, 0), slotCount - 1)

        if resetTransforms {
            resetCollageFraming()
            return
        }

        collageSlotScales = collageSlotScales.filter { key, _ in key < slotCount }
        collageSlotOffsets = collageSlotOffsets.filter { key, _ in key < slotCount }
        collageScaleAnchors = collageScaleAnchors.filter { key, _ in key < slotCount }
        collageDragAnchors = collageDragAnchors.filter { key, _ in key < slotCount }

        for slotIndex in 0..<slotCount {
            let scale = clampedCollageScale(collageSlotScales[slotIndex] ?? 1.0)
            collageSlotScales[slotIndex] = scale
            let offset = collageSlotOffsets[slotIndex] ?? .zero
            collageSlotOffsets[slotIndex] = clampedCollageOffset(offset, scale: scale)
        }
    }

    private func assignCollageImage(_ imageIndex: Int, to slotIndex: Int) {
        guard collageSourceImages.indices.contains(imageIndex) else { return }
        guard collageSlots.indices.contains(slotIndex) else { return }
        collageSlotAssignments[slotIndex] = imageIndex
        collageSelectedSlotIndex = slotIndex
    }

    private func resetCollageFraming() {
        collageSlotScales = [:]
        collageSlotOffsets = [:]
        collageScaleAnchors = [:]
        collageDragAnchors = [:]
    }

    private func collageSlotFrame(for normalizedSlot: CGRect, in canvasSize: CGSize) -> CGRect {
        collageSlotFrame(for: normalizedSlot, in: canvasSize, gap: collageGap)
    }

    private func collageSlotFrame(for normalizedSlot: CGRect, in canvasSize: CGSize, gap: CGFloat) -> CGRect {
        let rawFrame = CGRect(
            x: normalizedSlot.minX * canvasSize.width,
            y: normalizedSlot.minY * canvasSize.height,
            width: normalizedSlot.width * canvasSize.width,
            height: normalizedSlot.height * canvasSize.height
        )

        let inset = min(max(gap, 0), min(rawFrame.width, rawFrame.height) * 0.44) * 0.5
        return rawFrame.insetBy(dx: inset, dy: inset)
    }

    private func collageAssignedImage(for slotIndex: Int) -> UIImage? {
        guard let imageIndex = collageSlotAssignments[slotIndex],
              collageSourceImages.indices.contains(imageIndex) else {
            return nil
        }
        return collageSourceImages[imageIndex]
    }

    private func clampedCollageScale(_ proposedScale: CGFloat) -> CGFloat {
        min(max(1.0, proposedScale), 4.0)
    }

    private func clampedCollageOffset(_ proposedOffset: CGSize, scale: CGFloat) -> CGSize {
        guard scale > 1.001 else {
            return .zero
        }

        let maxTravel = (scale - 1.0) * 0.5
        return CGSize(
            width: min(max(proposedOffset.width, -maxTravel), maxTravel),
            height: min(max(proposedOffset.height, -maxTravel), maxTravel)
        )
    }

    private func buildCollageAndOpenEditor() {
        guard !collageSourceImages.isEmpty else {
            alertMessage = "Select photos to build a merge."
            return
        }

        guard let mergedImage = renderCollageImage()?.normalizedImage() else {
            alertMessage = "Could not build merged photo."
            return
        }

        clearMultiEditorSelection()
        activeStudioMode = .classic
        viewModel.startNewProject(with: mergedImage, title: "Collage Merge")
        resetCanvasTransform(animated: false)

        withAnimation(.snappy(duration: 0.22)) {
            screen = .editor
        }
    }

    private func renderCollageImage() -> UIImage? {
        let slots = collageSlots
        guard !slots.isEmpty else { return nil }

        let longSide: CGFloat = 3200
        let aspectRatio = max(collageCanvasRatio.aspectRatio, 0.01)
        let canvasSize: CGSize

        if aspectRatio >= 1 {
            canvasSize = CGSize(width: longSide, height: max(1200, longSide / aspectRatio))
        } else {
            canvasSize = CGSize(width: max(1200, longSide * aspectRatio), height: longSide)
        }

        let scaledGap = collageGap * (min(canvasSize.width, canvasSize.height) / 360)
        let renderer = UIGraphicsImageRenderer(size: canvasSize)

        return renderer.image { context in
            UIColor.clear.setFill()
            context.fill(CGRect(origin: .zero, size: canvasSize))

            for (slotIndex, normalizedSlot) in slots.enumerated() {
                guard let image = collageAssignedImage(for: slotIndex) else {
                    continue
                }

                let slotFrame = collageSlotFrame(for: normalizedSlot, in: canvasSize, gap: scaledGap)
                guard slotFrame.width > 1, slotFrame.height > 1 else {
                    continue
                }

                let scale = collageSlotScales[slotIndex] ?? 1.0
                let normalizedOffset = collageSlotOffsets[slotIndex] ?? .zero
                let offset = CGSize(width: normalizedOffset.width * slotFrame.width, height: normalizedOffset.height * slotFrame.height)
                drawCollageImage(image, in: slotFrame, scale: scale, offset: offset, context: context.cgContext)
            }
        }
    }

    private func drawCollageImage(
        _ image: UIImage,
        in frame: CGRect,
        scale: CGFloat,
        offset: CGSize,
        context: CGContext
    ) {
        let imageSize = image.size
        guard imageSize.width > 0, imageSize.height > 0 else {
            return
        }

        context.saveGState()
        context.addRect(frame)
        context.clip()

        let fillScale = max(frame.width / imageSize.width, frame.height / imageSize.height)
        let drawSize = CGSize(width: imageSize.width * fillScale * scale, height: imageSize.height * fillScale * scale)
        let drawRect = CGRect(
            x: frame.midX - (drawSize.width * 0.5) + offset.width,
            y: frame.midY - (drawSize.height * 0.5) + offset.height,
            width: drawSize.width,
            height: drawSize.height
        )

        image.draw(in: drawRect)
        context.restoreGState()
    }

    private func capturePhoto() {
        Task {
            do {
                if captureTimer > 0 {
                    try await Task.sleep(nanoseconds: UInt64(captureTimer) * 1_000_000_000)
                }

                let image = try await cameraService.capturePhoto()
                clearMultiEditorSelection()
                activeStudioMode = .classic
                viewModel.startNewProject(with: image, title: "Camera Capture")

                withAnimation(.snappy(duration: 0.22)) {
                    screen = .editor
                }
            } catch {
                alertMessage = error.localizedDescription
            }
        }
    }

    private func cycleTimer() {
        switch captureTimer {
        case 0: captureTimer = 3
        case 3: captureTimer = 10
        default: captureTimer = 0
        }
    }

    private func timerLabel(_ value: Int) -> String {
        switch value {
        case 0: "Timer Off"
        case 3: "3s Timer"
        default: "10s Timer"
        }
    }

    private func flashModeLabel(_ mode: AVCaptureDevice.FlashMode) -> String {
        switch mode {
        case .off: "Flash Off"
        case .auto: "Flash Auto"
        case .on: "Flash On"
        @unknown default: "Flash"
        }
    }

    private func previousScreen(for current: AppScreen) -> AppScreen {
        switch current {
        case .home:
            .home
        case .settings:
            .home
        case .camera:
            .home
        case .batch:
            .home
        case .collage:
            .home
        case .editor:
            .home
        case .export:
            .editor
        }
    }

    private func buttonCard(title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            cardLabel(title: title, subtitle: subtitle)
        }
        .buttonStyle(.plain)
    }

    private func fullWidthScrollView<Content: View>(@ViewBuilder content: @escaping () -> Content) -> some View {
        GeometryReader { proxy in
            ScrollView(.vertical, showsIndicators: false) {
                content()
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .padding(.horizontal, 0)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func cardLabel(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(Color.white.opacity(0.98))
                .shadow(color: .black.opacity(0.35), radius: 2, x: 0, y: 1)
            Text(subtitle)
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(Color.white.opacity(0.88))
                .shadow(color: .black.opacity(0.30), radius: 2, x: 0, y: 1)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .homeLiquidGlassCard(theme: theme, cornerRadius: 14)
    }

    private func presetChip(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .bold))
                    .frame(width: 18, height: 18)
                    .background(.ultraThinMaterial, in: Circle())
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
            }
            .frame(minWidth: 84)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(.ultraThinMaterial)
                    LinearGradient(
                        colors: [Color.white.opacity(0.03), .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Color.white.opacity(0.13), lineWidth: 0.8))
        }
        .buttonStyle(.plain)
    }

    private func filterStrengthChip(_ title: String, value: Double) -> some View {
        let current = viewModel.filterStrengthValue()
        let isSelected = abs(current - value) < 0.08

        return Button(title) {
            viewModel.setFilterStrength(value)
        }
        .font(.system(size: 11, weight: .semibold))
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(isSelected ? 0.22 : 0.12), lineWidth: 0.8))
    }

    private func lookRecipeChip(_ recipe: LookRecipe) -> some View {
        Button {
            viewModel.applyLookRecipe(recipe)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.name)
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .lineLimit(1)
                Text(recipe.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .foregroundStyle(theme.textSecondary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(minWidth: 100, alignment: .leading)
            .background(theme.chip, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Delete Look", role: .destructive) {
                Task {
                    await viewModel.deleteLookRecipe(recipe)
                }
            }
        }
    }

    private func batchLookChip(_ recipe: LookRecipe) -> some View {
        let isSelected = batchSelectedRecipeID == recipe.id

        return Button {
            batchSelectedRecipeID = recipe.id
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.name)
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .lineLimit(1)
                Text(recipe.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .foregroundStyle(theme.textSecondary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(minWidth: 110, alignment: .leading)
            .background((isSelected ? theme.chipActive : theme.chip), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(isSelected ? theme.borderStrong : theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func styleVariantChip(_ variant: StyleVariantSuggestion) -> some View {
        let previewImage = viewModel.styleVariantPreviewImages[variant.id]

        return Button {
            viewModel.applyStyleVariant(variant)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                ZStack {
                    Group {
                        if let previewImage {
                            Image(uiImage: previewImage)
                                .resizable()
                                .scaledToFill()
                        } else {
                            LinearGradient(
                                colors: [theme.canvasA.opacity(0.95), theme.canvasB.opacity(0.9), theme.canvasC.opacity(0.9)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        }
                    }
                    .frame(height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(theme.borderStrong.opacity(0.7), lineWidth: 1))

                    if previewImage == nil {
                        ProgressView()
                            .controlSize(.small)
                    }
                }

                Text(variant.title)
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .lineLimit(1)

                Text(variant.subtitle)
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .foregroundStyle(theme.textSecondary)
                    .lineLimit(2)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(width: 140, alignment: .leading)
            .background(theme.chip, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var basicFineTuneKeys: [FineTuneKey] {
        [
            .brightness, .contrast, .saturation, .warmth,
            .highlights, .shadows, .skinTexture, .sharpness
        ]
    }

    private var proFineTuneKeys: [FineTuneKey] {
        [
            .vibrance, .tint, .blackPoint, .clarity,
            .dehaze, .bloom, .halation, .grain,
            .vignette, .fade
        ]
    }

    private func curveCard(_ component: CurveComponent) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(component.title)
                .font(.system(size: 10, weight: .heavy, design: .rounded))
                .lineLimit(1)

            HStack(spacing: 6) {
                Button {
                    viewModel.stepCurve(component, direction: -1)
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 10, weight: .bold))
                        .frame(width: 20, height: 20)
                }
                .buttonStyle(.plain)
                .background(theme.buttonFill, in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(theme.border, lineWidth: 1))

                Text(String(format: "%.2f", viewModel.curveValue(component)))
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .frame(maxWidth: .infinity)

                Button {
                    viewModel.stepCurve(component, direction: 1)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 10, weight: .bold))
                        .frame(width: 20, height: 20)
                }
                .buttonStyle(.plain)
                .background(theme.buttonFill, in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(theme.border, lineWidth: 1))
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(theme.surfaceStrong, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 9).stroke(theme.border, lineWidth: 1))
    }

    private func hslChannelChip(_ channel: HSLColorChannel) -> some View {
        let isSelected = selectedHSLChannel == channel
        let swatch = Color(hex: channel.swatchHex) ?? .white

        return Button {
            selectedHSLChannel = channel
        } label: {
            HStack(spacing: 6) {
                Circle()
                    .fill(swatch)
                    .frame(width: 10, height: 10)
                    .overlay(Circle().stroke(.white.opacity(0.35), lineWidth: 1))
                Text(channel.title)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background((isSelected ? theme.chipActive : theme.chip), in: Capsule())
            .overlay(Capsule().stroke(isSelected ? theme.borderStrong : theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func hslComponentCard(_ component: HSLComponent) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(component.title)
                .font(.system(size: 10, weight: .heavy, design: .rounded))
                .lineLimit(1)

            HStack(spacing: 6) {
                Button {
                    viewModel.stepHSL(selectedHSLChannel, component: component, direction: -1)
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 10, weight: .bold))
                        .frame(width: 20, height: 20)
                }
                .buttonStyle(.plain)
                .background(theme.buttonFill, in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(theme.border, lineWidth: 1))

                Text(String(format: "%.2f", viewModel.hslValue(selectedHSLChannel, component: component)))
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .frame(maxWidth: .infinity)

                Button {
                    viewModel.stepHSL(selectedHSLChannel, component: component, direction: 1)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 10, weight: .bold))
                        .frame(width: 20, height: 20)
                }
                .buttonStyle(.plain)
                .background(theme.buttonFill, in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(theme.border, lineWidth: 1))
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(theme.surfaceStrong, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 9).stroke(theme.border, lineWidth: 1))
    }

    private func fineTuneCard(_ key: FineTuneKey) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(key.title)
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .lineLimit(1)

            HStack(spacing: 6) {
                Button {
                    viewModel.stepFineTune(key, direction: -1)
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 10, weight: .bold))
                        .frame(width: 22, height: 22)
                }
                .buttonStyle(.plain)
                .background(theme.buttonFill, in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(theme.border, lineWidth: 1))

                Text(String(format: "%.2f", viewModel.fineTuneValue(key)))
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .lineLimit(1)

                Button {
                    viewModel.stepFineTune(key, direction: 1)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 10, weight: .bold))
                        .frame(width: 22, height: 22)
                }
                .buttonStyle(.plain)
                .background(theme.buttonFill, in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(theme.border, lineWidth: 1))
            }
        }
        .padding(8)
        .background(theme.surfaceStrong, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 9).stroke(theme.border, lineWidth: 1))
    }

    private func tabSystemImage(_ tab: BottomEditorTab) -> String {
        switch tab {
        case .auto:
            "sparkles"
        case .filter:
            "camera.filters"
        case .retouch:
            "face.smiling"
        case .adjust:
            "dial.low"
        case .pro:
            "slider.horizontal.3"
        case .ai:
            "wand.and.stars"
        case .draw:
            "pencil.and.outline"
        }
    }

    private func clampedCanvasScale(_ proposedScale: CGFloat) -> CGFloat {
        min(max(1.0, proposedScale), 6.0)
    }

    private func clampedCanvasOffset(_ proposedOffset: CGSize, scale: CGFloat, in size: CGSize) -> CGSize {
        guard scale > 1.001 else {
            return .zero
        }

        let maxX = (size.width * (scale - 1.0)) * 0.5
        let maxY = (size.height * (scale - 1.0)) * 0.5
        return CGSize(
            width: min(max(proposedOffset.width, -maxX), maxX),
            height: min(max(proposedOffset.height, -maxY), maxY)
        )
    }

    private func resetCanvasTransform(animated: Bool = true) {
        let updates = {
            canvasScale = 1.0
            canvasOffset = .zero
            canvasScaleAnchor = 1.0
            canvasDragAnchor = .zero
            isScalingCanvas = false
            isDraggingCanvas = false
        }

        if animated {
            withAnimation(.snappy(duration: 0.2)) {
                updates()
            }
        } else {
            updates()
        }
    }
}

private struct RetroDeskBackground: View {
    let theme: AppThemePalette
    var showsPhoto = false
    var photoAssetName: String? = nil

    var body: some View {
        ZStack {
            if showsPhoto {
                if let photoAssetName {
                    Image(photoAssetName)
                        .resizable()
                        .scaledToFill()
                        .saturation(1.0)
                        .contrast(1.0)
                        .brightness(0.0)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .overlay(
                            LinearGradient(
                                colors: [
                                    Color.black.opacity(0.06),
                                    Color.black.opacity(0.12),
                                    Color.black.opacity(0.30)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                } else {
                    LinearGradient(
                        colors: [
                            Color(red: 0.10, green: 0.12, blue: 0.16),
                            Color(red: 0.08, green: 0.10, blue: 0.14),
                            Color(red: 0.06, green: 0.08, blue: 0.12)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
            } else {
                LinearGradient(
                    colors: [
                        Color(red: 0.09, green: 0.11, blue: 0.15),
                        Color(red: 0.07, green: 0.09, blue: 0.13),
                        Color(red: 0.05, green: 0.07, blue: 0.11)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }

            LinearGradient(
                colors: [
                    Color.white.opacity(showsPhoto ? 0.03 : 0.025),
                    .clear,
                    Color.black.opacity(showsPhoto ? 0.12 : 0.10)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Rectangle()
                .fill(.ultraThinMaterial)
                .opacity(showsPhoto ? 0.008 : 0.012)
        }
        .ignoresSafeArea()
    }
}

private struct EditorToolDockFramePreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

private struct RetroHeaderButtonStyle: ButtonStyle {
    let theme: AppThemePalette
    var modern = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(themeModeColor(theme: theme))
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .fill(Color.white.opacity(configuration.isPressed ? 0.016 : 0.008))
                    )
            )
            .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(Color.white.opacity(0.12), lineWidth: 0.8))
            .shadow(color: .black.opacity(configuration.isPressed ? 0.01 : 0.015), radius: 6, x: 0, y: 3)
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
    }

    private func themeModeColor(theme: AppThemePalette) -> Color {
        theme.textPrimary.opacity(0.94)
    }
}

private struct RetroPrimaryButtonStyle: ButtonStyle {
    let theme: AppThemePalette
    var modern = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .font(.system(size: 14, weight: .heavy, design: .rounded))
            .foregroundStyle(theme.textPrimary)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(theme.buttonPrimary.opacity(configuration.isPressed ? 0.04 : 0.08))
                    )
            )
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(theme.borderStrong.opacity(0.12), lineWidth: 0.9))
            .shadow(color: .black.opacity(configuration.isPressed ? 0.008 : 0.018), radius: 5, x: 0, y: 2)
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
    }
}

private struct RetroDockIconButtonStyle: ButtonStyle {
    let isActive: Bool
    let theme: AppThemePalette
    var modern = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(theme.textPrimary.opacity(isActive ? 0.98 : 0.82))
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white.opacity(isActive ? 0.042 : 0.010))
                    )
            )
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(isActive ? 0.20 : 0.08), lineWidth: 0.8))
            .shadow(color: isActive ? .black.opacity(0.018) : .clear, radius: 5, x: 0, y: 2)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}

private enum PanelContrast {
    case subtle
    case balanced
    case strong
}

private extension View {
    func homeLiquidGlassCard(theme: AppThemePalette, cornerRadius: CGFloat) -> some View {
        self
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .opacity(0.22)

                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.22),
                                    Color.white.opacity(0.10),
                                    .clear
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(theme.surfaceStrong.opacity(0.22))
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.24), lineWidth: 0.9)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(theme.borderStrong.opacity(0.10), lineWidth: 1.0)
            )
            .shadow(color: .black.opacity(0.03), radius: 10, x: 0, y: 4)
    }

    func panelCard(theme: AppThemePalette, modern: Bool = false, contrast: PanelContrast = .balanced) -> some View {
        let material: Material
        let tintOpacity: Double
        let strokeOpacity: Double
        let shadowOpacity: Double

        switch contrast {
        case .subtle:
            material = .ultraThinMaterial
            tintOpacity = 0.001
            strokeOpacity = 0.05
            shadowOpacity = 0.008
        case .balanced:
            material = .ultraThinMaterial
            tintOpacity = 0.0015
            strokeOpacity = 0.055
            shadowOpacity = 0.010
        case .strong:
            material = .ultraThinMaterial
            tintOpacity = 0.002
            strokeOpacity = 0.065
            shadowOpacity = 0.012
        }

        return self
            .foregroundStyle(theme.textPrimary)
            .padding(10)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(material)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(theme.surfaceStrong.opacity(tintOpacity))
                    )
            )
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(strokeOpacity), lineWidth: 0.8))
            .shadow(color: .black.opacity(shadowOpacity), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    ContentView()
}
