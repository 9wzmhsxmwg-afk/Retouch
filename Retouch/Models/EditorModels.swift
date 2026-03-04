import Foundation
import SwiftUI

nonisolated enum AppScreen: String, CaseIterable, Identifiable {
    case home
    case settings
    case camera
    case batch
    case collage
    case editor
    case export

    var id: String { rawValue }
}

nonisolated enum BottomEditorTab: String, CaseIterable, Identifiable {
    case auto = "One Tap"
    case filter = "Filter"
    case retouch = "Retouch"
    case adjust = "Tone"
    case pro = "Pro"
    case ai = "AI"
    case draw = "Draw"

    var id: String { rawValue }
}

nonisolated enum DrawTool: String, CaseIterable, Codable, Identifiable {
    case pencil
    case brush
    case eraser
    case text
    case shape

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pencil: "Pencil"
        case .brush: "Brush"
        case .eraser: "Eraser"
        case .text: "Text"
        case .shape: "Shape"
        }
    }

    var systemImage: String {
        switch self {
        case .pencil: "pencil"
        case .brush: "paintbrush"
        case .eraser: "eraser"
        case .text: "textformat"
        case .shape: "square.on.circle"
        }
    }

    var isStrokeTool: Bool {
        switch self {
        case .pencil, .brush, .eraser: true
        case .text, .shape: false
        }
    }
}

nonisolated struct QuickFilter: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let intensity: Double
    let group: QuickFilterGroup
    let symbol: String
    let colorAHex: String
    let colorBHex: String

    static let `default`: [QuickFilter] = [
        .init(id: "clean", title: "Clean", subtitle: "Default", intensity: 0.34, group: .portrait, symbol: "sparkles", colorAHex: "#DDEBFF", colorBHex: "#B8D7FF"),
        .init(id: "selfie", title: "Selfie", subtitle: "Popular Selfie", intensity: 0.44, group: .portrait, symbol: "camera.fill", colorAHex: "#FFE9EF", colorBHex: "#FFD7E1"),
        .init(id: "glass", title: "Glass", subtitle: "Clear Tone", intensity: 0.42, group: .portrait, symbol: "sun.max", colorAHex: "#FFE7F2", colorBHex: "#FFD5EA"),
        .init(id: "kbeauty", title: "K-Beauty", subtitle: "Skin Glow", intensity: 0.50, group: .portrait, symbol: "sparkle.magnifyingglass", colorAHex: "#FFE5F3", colorBHex: "#F7D3FF"),
        .init(id: "peach", title: "Peach", subtitle: "Warm Skin", intensity: 0.46, group: .portrait, symbol: "heart.fill", colorAHex: "#FFDCCB", colorBHex: "#FFC6B7"),
        .init(id: "rose", title: "Rose", subtitle: "Vital Glow", intensity: 0.47, group: .portrait, symbol: "camera.aperture", colorAHex: "#FFD1E1", colorBHex: "#FBB7D2"),
        .init(id: "blossom", title: "Blossom", subtitle: "Bright", intensity: 0.48, group: .portrait, symbol: "camera.macro", colorAHex: "#FFD9EA", colorBHex: "#FFC4DE"),
        .init(id: "porcelain", title: "Porcelain", subtitle: "Smooth Skin", intensity: 0.52, group: .portrait, symbol: "face.smiling", colorAHex: "#FCEBFF", colorBHex: "#EEDCFF"),
        .init(id: "apricot_glow", title: "Apricot", subtitle: "Apricot Glow", intensity: 0.49, group: .portrait, symbol: "sun.max.fill", colorAHex: "#FFE4C4", colorBHex: "#FFCFA6"),
        .init(id: "ivory", title: "Ivory", subtitle: "Soft", intensity: 0.43, group: .portrait, symbol: "drop.circle", colorAHex: "#FFF2D9", colorBHex: "#F7E2B2"),
        .init(id: "honey", title: "Honey", subtitle: "Honey Tone", intensity: 0.45, group: .portrait, symbol: "sun.haze.fill", colorAHex: "#FFE2A6", colorBHex: "#FFC97F"),
        .init(id: "latte", title: "Latte", subtitle: "Neutral", intensity: 0.44, group: .portrait, symbol: "cup.and.saucer.fill", colorAHex: "#E6D7C6", colorBHex: "#CFBEA9"),
        .init(id: "berry", title: "Berry", subtitle: "Cool Pink", intensity: 0.50, group: .portrait, symbol: "camera.metering.matrix", colorAHex: "#FFC2DB", colorBHex: "#F09BC4"),
        .init(id: "beige_mood", title: "Beige", subtitle: "Moody", intensity: 0.46, group: .portrait, symbol: "sun.min.fill", colorAHex: "#EEDCC3", colorBHex: "#D8C3A3"),
        .init(id: "contour", title: "Contour", subtitle: "Depth", intensity: 0.53, group: .portrait, symbol: "circle.lefthalf.filled", colorAHex: "#DEE3EF", colorBHex: "#B7C2D9"),
        .init(id: "airy", title: "Airy", subtitle: "Clean & Bright", intensity: 0.50, group: .portrait, symbol: "wind", colorAHex: "#EAF6FF", colorBHex: "#D5EBFF"),
        .init(id: "clarendon", title: "Clarendon", subtitle: "Punchy Contrast", intensity: 0.56, group: .portrait, symbol: "camera.aperture", colorAHex: "#BDD8FF", colorBHex: "#8EB7FF"),
        .init(id: "gingham", title: "Gingham", subtitle: "Vintage Soft", intensity: 0.47, group: .portrait, symbol: "cloud.sun.fill", colorAHex: "#F2E6DA", colorBHex: "#DCC6B3"),
        .init(id: "juno", title: "Juno", subtitle: "Warm Vivid", intensity: 0.54, group: .portrait, symbol: "sun.max.fill", colorAHex: "#FFCFA8", colorBHex: "#FFAE7A"),
        .init(id: "lark", title: "Lark", subtitle: "Clear Cool", intensity: 0.50, group: .portrait, symbol: "leaf.fill", colorAHex: "#DDF4FF", colorBHex: "#BDE4FF"),
        .init(id: "aden", title: "Aden", subtitle: "Pastel", intensity: 0.48, group: .portrait, symbol: "drop.fill", colorAHex: "#EADFF4", colorBHex: "#D1C3E7"),
        .init(id: "ludwig", title: "Ludwig", subtitle: "Minimal", intensity: 0.52, group: .portrait, symbol: "viewfinder", colorAHex: "#D5D9E2", colorBHex: "#AEB7C7"),
        .init(id: "studio_pop", title: "Studio", subtitle: "Clear Glow", intensity: 0.52, group: .portrait, symbol: "flashlight.on.fill", colorAHex: "#D7E0FF", colorBHex: "#B8C7FF"),
        .init(id: "edge_sharp", title: "Sharp", subtitle: "Detail", intensity: 0.48, group: .portrait, symbol: "viewfinder", colorAHex: "#E1E5EC", colorBHex: "#C9CED8"),
        .init(id: "film_matte", title: "Matte", subtitle: "Soft Film", intensity: 0.50, group: .portrait, symbol: "camera.filters", colorAHex: "#D9D2C7", colorBHex: "#BFB7AB"),
        .init(id: "daily", title: "Daily", subtitle: "Everyday", intensity: 0.36, group: .scene, symbol: "sunrise.fill", colorAHex: "#FFE8D4", colorBHex: "#FFD5B5"),
        .init(id: "travel_boost", title: "Travel", subtitle: "Travel Clarity", intensity: 0.47, group: .scene, symbol: "airplane.departure", colorAHex: "#CDEBFF", colorBHex: "#9FD3FF"),
        .init(id: "skyline", title: "Skyline", subtitle: "City Clarity", intensity: 0.50, group: .scene, symbol: "building.2.fill", colorAHex: "#D6E1FF", colorBHex: "#AEC3FF"),
        .init(id: "clear_sky", title: "Sky", subtitle: "Outdoor", intensity: 0.34, group: .scene, symbol: "cloud.fill", colorAHex: "#E2F2FF", colorBHex: "#CBE6FF"),
        .init(id: "warm_sun", title: "Warm", subtitle: "Indoor Warm", intensity: 0.48, group: .scene, symbol: "sunset.fill", colorAHex: "#FFD5AA", colorBHex: "#FFB88E"),
        .init(id: "forest_fresh", title: "Forest", subtitle: "Green Boost", intensity: 0.48, group: .scene, symbol: "leaf.fill", colorAHex: "#D7F0CF", colorBHex: "#A8D595"),
        .init(id: "cool_soft", title: "Cool", subtitle: "Calm", intensity: 0.41, group: .scene, symbol: "snowflake", colorAHex: "#DAECFF", colorBHex: "#BEDCFF"),
        .init(id: "valencia", title: "Valencia", subtitle: "Golden Warm", intensity: 0.52, group: .scene, symbol: "sunset.fill", colorAHex: "#FFD9A8", colorBHex: "#FFBA86"),
        .init(id: "reyes", title: "Reyes", subtitle: "Washed", intensity: 0.49, group: .scene, symbol: "circle.lefthalf.filled", colorAHex: "#E8E2D9", colorBHex: "#CFC7BB"),
        .init(id: "slumber", title: "Slumber", subtitle: "Soft Mood", intensity: 0.48, group: .scene, symbol: "moon.stars.fill", colorAHex: "#D9D4E6", colorBHex: "#B9B2CD"),
        .init(id: "lo_fi", title: "Lo-Fi", subtitle: "Vivid Color", intensity: 0.58, group: .scene, symbol: "dial.high.fill", colorAHex: "#9DC0FF", colorBHex: "#6E9EFF"),
        .init(id: "sunset_film", title: "Sunset", subtitle: "Sunset Film", intensity: 0.53, group: .scene, symbol: "sun.horizon.fill", colorAHex: "#FFC48A", colorBHex: "#FF9E8C"),
        .init(id: "city_pop", title: "City Pop", subtitle: "Urban Mood", intensity: 0.52, group: .scene, symbol: "building.2.crop.circle.fill", colorAHex: "#C7D9FF", colorBHex: "#99B5FF"),
        .init(id: "rainy_mood", title: "Rainy", subtitle: "Rainy Day", intensity: 0.50, group: .scene, symbol: "cloud.rain.fill", colorAHex: "#C8D3E8", colorBHex: "#9FAFC9"),
        .init(id: "neon_night", title: "Neon", subtitle: "Night Neon", intensity: 0.57, group: .scene, symbol: "bolt.fill", colorAHex: "#9CC8FF", colorBHex: "#7BA0FF"),
        .init(id: "cocoa_film", title: "Cocoa", subtitle: "Brown Film", intensity: 0.52, group: .scene, symbol: "cup.and.saucer.fill", colorAHex: "#D5BEA8", colorBHex: "#B2937D"),
        .init(id: "m5", title: "M5", subtitle: "VSCO Mood", intensity: 0.52, group: .scene, symbol: "film.fill", colorAHex: "#D9D0C5", colorBHex: "#BBAF9F"),
        .init(id: "c1", title: "C1", subtitle: "VSCO Clean", intensity: 0.50, group: .scene, symbol: "camera.filters", colorAHex: "#D6E8FF", colorBHex: "#B7D2FF"),
        .init(id: "t1", title: "T1", subtitle: "VSCO Warm", intensity: 0.50, group: .scene, symbol: "sparkles", colorAHex: "#FFE1B8", colorBHex: "#FFC590"),
        .init(id: "p5", title: "P5", subtitle: "VSCO Pastel", intensity: 0.49, group: .scene, symbol: "wand.and.stars", colorAHex: "#E6D6FF", colorBHex: "#CDB6FF"),
        .init(id: "x1", title: "X1", subtitle: "VSCO Dark", intensity: 0.56, group: .scene, symbol: "x.circle.fill", colorAHex: "#C9D0E8", colorBHex: "#9EA8C7"),
        .init(id: "dreamy", title: "Dreamy", subtitle: "Dreamy", intensity: 0.47, group: .scene, symbol: "moonphase.waning.crescent", colorAHex: "#DCCEFF", colorBHex: "#C0B0F2"),
        .init(id: "pastel_blue", title: "Pastel", subtitle: "Soft Blue", intensity: 0.46, group: .scene, symbol: "drop.fill", colorAHex: "#D5EDFF", colorBHex: "#BBDFFF"),
        .init(id: "film_soft", title: "Film", subtitle: "Mood", intensity: 0.49, group: .scene, symbol: "film.fill", colorAHex: "#EADCBF", colorBHex: "#D6C7A7"),
        .init(id: "night", title: "Night", subtitle: "Low Light", intensity: 0.58, group: .scene, symbol: "moon.stars.fill", colorAHex: "#AEC0E6", colorBHex: "#879ECA"),
        .init(id: "vintage", title: "Vintage", subtitle: "Retro", intensity: 0.52, group: .scene, symbol: "clock.fill", colorAHex: "#E2D0B0", colorBHex: "#C7AE8A"),
        .init(id: "mono", title: "Mono", subtitle: "Monochrome", intensity: 0.60, group: .scene, symbol: "circle.lefthalf.filled", colorAHex: "#D3D3D3", colorBHex: "#9C9C9C")
    ]
}

nonisolated enum QuickFilterGroup: String, Codable {
    case portrait
    case scene

    var title: String {
        switch self {
        case .portrait:
            "Popular Portrait"
        case .scene:
            "Scene Essentials"
        }
    }
}

nonisolated enum FineTuneKey: String, CaseIterable, Identifiable {
    case brightness
    case contrast
    case saturation
    case vibrance
    case warmth
    case tint
    case highlights
    case shadows
    case blackPoint
    case clarity
    case dehaze
    case sharpness
    case skinTexture
    case bloom
    case halation
    case grain
    case vignette
    case fade

    var id: String { rawValue }

    var title: String {
        switch self {
        case .brightness: "Brightness"
        case .contrast: "Contrast"
        case .saturation: "Saturation"
        case .vibrance: "Vibrance"
        case .warmth: "Warmth"
        case .tint: "Tint"
        case .highlights: "Highlights"
        case .shadows: "Shadows"
        case .blackPoint: "Black Point"
        case .clarity: "Clarity"
        case .dehaze: "Dehaze"
        case .sharpness: "Sharpness"
        case .skinTexture: "Skin Texture"
        case .bloom: "Bloom"
        case .halation: "Halation"
        case .grain: "Grain"
        case .vignette: "Vignette"
        case .fade: "Fade"
        }
    }

    var step: Double {
        switch self {
        case .brightness, .contrast, .saturation, .warmth, .vibrance:
            0.05
        case .tint:
            0.06
        case .highlights, .shadows:
            0.06
        case .blackPoint, .clarity, .dehaze, .sharpness, .skinTexture, .bloom, .halation, .grain, .vignette:
            0.08
        case .fade:
            0.05
        }
    }

    var range: ClosedRange<Double> {
        switch self {
        case .brightness:
            -0.6...0.6
        case .contrast:
            -0.4...0.6
        case .saturation:
            -0.4...0.8
        case .vibrance:
            -0.6...0.9
        case .warmth:
            -0.5...0.5
        case .tint:
            -0.5...0.5
        case .highlights, .shadows:
            -0.6...0.6
        case .blackPoint:
            -0.4...0.6
        case .clarity:
            0...1.2
        case .dehaze:
            0...1.0
        case .sharpness:
            0...1.2
        case .skinTexture:
            0...0.8
        case .bloom:
            0...1.0
        case .halation:
            0...0.8
        case .grain:
            0...0.8
        case .vignette:
            0...0.9
        case .fade:
            0...0.6
        }
    }
}

nonisolated enum CurveComponent: String, CaseIterable, Identifiable {
    case shadows
    case midtones
    case highlights

    var id: String { rawValue }

    var title: String {
        switch self {
        case .shadows: "Shadows Curve"
        case .midtones: "Midtones Curve"
        case .highlights: "Highlights Curve"
        }
    }

    var step: Double { 0.06 }
    var range: ClosedRange<Double> { -0.6...0.6 }
}

nonisolated struct CurveSettings: Codable, Equatable {
    var shadows = 0.0
    var midtones = 0.0
    var highlights = 0.0

    var isNeutral: Bool {
        abs(shadows) < 0.0001 && abs(midtones) < 0.0001 && abs(highlights) < 0.0001
    }
}

nonisolated enum HSLColorChannel: String, CaseIterable, Identifiable, Codable {
    case red
    case orange
    case yellow
    case green
    case aqua
    case blue
    case purple
    case magenta

    var id: String { rawValue }

    var title: String {
        switch self {
        case .red: "Red"
        case .orange: "Orange"
        case .yellow: "Yellow"
        case .green: "Green"
        case .aqua: "Aqua"
        case .blue: "Blue"
        case .purple: "Purple"
        case .magenta: "Magenta"
        }
    }

    var swatchHex: String {
        switch self {
        case .red: "#FF4B4B"
        case .orange: "#FF9F3F"
        case .yellow: "#FFD94B"
        case .green: "#63D972"
        case .aqua: "#54E3D8"
        case .blue: "#4E8CFF"
        case .purple: "#8C66FF"
        case .magenta: "#FF62C7"
        }
    }
}

nonisolated enum HSLComponent: String, CaseIterable, Identifiable {
    case hue
    case saturation
    case luminance

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hue: "Hue"
        case .saturation: "Saturation"
        case .luminance: "Luminance"
        }
    }

    var step: Double { 0.08 }
    var range: ClosedRange<Double> { -1.0...1.0 }
}

nonisolated struct HSLChannelSettings: Codable, Equatable {
    var hue = 0.0
    var saturation = 0.0
    var luminance = 0.0

    var isNeutral: Bool {
        abs(hue) < 0.0001 && abs(saturation) < 0.0001 && abs(luminance) < 0.0001
    }
}

nonisolated struct HSLSettings: Codable, Equatable {
    var red = HSLChannelSettings()
    var orange = HSLChannelSettings()
    var yellow = HSLChannelSettings()
    var green = HSLChannelSettings()
    var aqua = HSLChannelSettings()
    var blue = HSLChannelSettings()
    var purple = HSLChannelSettings()
    var magenta = HSLChannelSettings()

    var isNeutral: Bool {
        red.isNeutral &&
            orange.isNeutral &&
            yellow.isNeutral &&
            green.isNeutral &&
            aqua.isNeutral &&
            blue.isNeutral &&
            purple.isNeutral &&
            magenta.isNeutral
    }

    func settings(for channel: HSLColorChannel) -> HSLChannelSettings {
        switch channel {
        case .red: red
        case .orange: orange
        case .yellow: yellow
        case .green: green
        case .aqua: aqua
        case .blue: blue
        case .purple: purple
        case .magenta: magenta
        }
    }

    mutating func set(_ value: HSLChannelSettings, for channel: HSLColorChannel) {
        switch channel {
        case .red: red = value
        case .orange: orange = value
        case .yellow: yellow = value
        case .green: green = value
        case .aqua: aqua = value
        case .blue: blue = value
        case .purple: purple = value
        case .magenta: magenta = value
        }
    }
}

nonisolated struct EditorAdjustments: Codable, Equatable {
    var selectedFilterID = "clean"
    var filterStrength = 0.0

    var autoFixEnabled = false
    var beautyStrength = 0.0

    var brightness = 0.0
    var contrast = 0.0
    var saturation = 0.0
    var vibrance = 0.0
    var warmth = 0.0
    var tint = 0.0
    var highlights = 0.0
    var shadows = 0.0
    var blackPoint = 0.0
    var clarity = 0.0
    var dehaze = 0.0
    var sharpness = 0.0
    var skinTexture = 0.0
    var bloom = 0.0
    var halation = 0.0
    var grain = 0.0
    var vignette = 0.0
    var fade = 0.0
    var curves = CurveSettings()
    var hsl = HSLSettings()

    var removeStrength = 0.0
    var subjectFocusStrength = 0.0
    var privacyFaceBlurStrength = 0.0
    var privacyTextBlurStrength = 0.0
    var privacyKeepPrimaryFace = false

    private enum CodingKeys: String, CodingKey {
        case selectedFilterID
        case filterStrength
        case autoFixEnabled
        case beautyStrength
        case brightness
        case contrast
        case saturation
        case vibrance
        case warmth
        case tint
        case highlights
        case shadows
        case blackPoint
        case clarity
        case dehaze
        case sharpness
        case skinTexture
        case bloom
        case halation
        case grain
        case vignette
        case fade
        case curves
        case hsl
        case removeStrength
        case subjectFocusStrength
        case privacyFaceBlurStrength
        case privacyTextBlurStrength
        case privacyKeepPrimaryFace
    }

    init() {}

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        selectedFilterID = try container.decodeIfPresent(String.self, forKey: .selectedFilterID) ?? "clean"
        filterStrength = try container.decodeIfPresent(Double.self, forKey: .filterStrength) ?? 0.0
        autoFixEnabled = try container.decodeIfPresent(Bool.self, forKey: .autoFixEnabled) ?? false
        beautyStrength = try container.decodeIfPresent(Double.self, forKey: .beautyStrength) ?? 0.0
        brightness = try container.decodeIfPresent(Double.self, forKey: .brightness) ?? 0.0
        contrast = try container.decodeIfPresent(Double.self, forKey: .contrast) ?? 0.0
        saturation = try container.decodeIfPresent(Double.self, forKey: .saturation) ?? 0.0
        vibrance = try container.decodeIfPresent(Double.self, forKey: .vibrance) ?? 0.0
        warmth = try container.decodeIfPresent(Double.self, forKey: .warmth) ?? 0.0
        tint = try container.decodeIfPresent(Double.self, forKey: .tint) ?? 0.0
        highlights = try container.decodeIfPresent(Double.self, forKey: .highlights) ?? 0.0
        shadows = try container.decodeIfPresent(Double.self, forKey: .shadows) ?? 0.0
        blackPoint = try container.decodeIfPresent(Double.self, forKey: .blackPoint) ?? 0.0
        clarity = try container.decodeIfPresent(Double.self, forKey: .clarity) ?? 0.0
        dehaze = try container.decodeIfPresent(Double.self, forKey: .dehaze) ?? 0.0
        sharpness = try container.decodeIfPresent(Double.self, forKey: .sharpness) ?? 0.0
        skinTexture = try container.decodeIfPresent(Double.self, forKey: .skinTexture) ?? 0.0
        bloom = try container.decodeIfPresent(Double.self, forKey: .bloom) ?? 0.0
        halation = try container.decodeIfPresent(Double.self, forKey: .halation) ?? 0.0
        grain = try container.decodeIfPresent(Double.self, forKey: .grain) ?? 0.0
        vignette = try container.decodeIfPresent(Double.self, forKey: .vignette) ?? 0.0
        fade = try container.decodeIfPresent(Double.self, forKey: .fade) ?? 0.0
        curves = try container.decodeIfPresent(CurveSettings.self, forKey: .curves) ?? CurveSettings()
        hsl = try container.decodeIfPresent(HSLSettings.self, forKey: .hsl) ?? HSLSettings()
        removeStrength = try container.decodeIfPresent(Double.self, forKey: .removeStrength) ?? 0.0
        subjectFocusStrength = try container.decodeIfPresent(Double.self, forKey: .subjectFocusStrength) ?? 0.0
        privacyFaceBlurStrength = try container.decodeIfPresent(Double.self, forKey: .privacyFaceBlurStrength) ?? 0.0
        privacyTextBlurStrength = try container.decodeIfPresent(Double.self, forKey: .privacyTextBlurStrength) ?? 0.0
        privacyKeepPrimaryFace = try container.decodeIfPresent(Bool.self, forKey: .privacyKeepPrimaryFace) ?? false
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(selectedFilterID, forKey: .selectedFilterID)
        try container.encode(filterStrength, forKey: .filterStrength)
        try container.encode(autoFixEnabled, forKey: .autoFixEnabled)
        try container.encode(beautyStrength, forKey: .beautyStrength)
        try container.encode(brightness, forKey: .brightness)
        try container.encode(contrast, forKey: .contrast)
        try container.encode(saturation, forKey: .saturation)
        try container.encode(vibrance, forKey: .vibrance)
        try container.encode(warmth, forKey: .warmth)
        try container.encode(tint, forKey: .tint)
        try container.encode(highlights, forKey: .highlights)
        try container.encode(shadows, forKey: .shadows)
        try container.encode(blackPoint, forKey: .blackPoint)
        try container.encode(clarity, forKey: .clarity)
        try container.encode(dehaze, forKey: .dehaze)
        try container.encode(sharpness, forKey: .sharpness)
        try container.encode(skinTexture, forKey: .skinTexture)
        try container.encode(bloom, forKey: .bloom)
        try container.encode(halation, forKey: .halation)
        try container.encode(grain, forKey: .grain)
        try container.encode(vignette, forKey: .vignette)
        try container.encode(fade, forKey: .fade)
        try container.encode(curves, forKey: .curves)
        try container.encode(hsl, forKey: .hsl)
        try container.encode(removeStrength, forKey: .removeStrength)
        try container.encode(subjectFocusStrength, forKey: .subjectFocusStrength)
        try container.encode(privacyFaceBlurStrength, forKey: .privacyFaceBlurStrength)
        try container.encode(privacyTextBlurStrength, forKey: .privacyTextBlurStrength)
        try container.encode(privacyKeepPrimaryFace, forKey: .privacyKeepPrimaryFace)
    }
}

nonisolated struct StrokePoint: Codable, Hashable {
    var x: Double
    var y: Double
}

nonisolated struct Stroke: Codable, Hashable, Identifiable {
    var id = UUID()
    var tool: DrawTool
    var colorHex: String
    var lineWidth: Double
    var points: [StrokePoint]
}

nonisolated enum ShapeKind: String, Codable, CaseIterable {
    case rectangle
    case ellipse
}

nonisolated struct TextElement: Codable, Hashable, Identifiable {
    var id = UUID()
    var text: String
    var colorHex: String
    var fontSize: Double
    var x: Double
    var y: Double
}

nonisolated struct ShapeElement: Codable, Hashable, Identifiable {
    var id = UUID()
    var kind: ShapeKind
    var strokeHex: String
    var lineWidth: Double
    var x: Double
    var y: Double
    var width: Double
    var height: Double
}

nonisolated struct DrawingSnapshot {
    var strokes: [Stroke]
    var texts: [TextElement]
    var shapes: [ShapeElement]
}

nonisolated enum ExportFormat: String, CaseIterable, Identifiable {
    case png
    case jpg
    case sns1080
    case original

    var id: String { rawValue }

    var label: String {
        switch self {
        case .png: "PNG"
        case .jpg: "JPG"
        case .sns1080: "SNS 1080"
        case .original: "Original"
        }
    }

    var detail: String {
        switch self {
        case .png:
            "Prioritize sharpness, lossless save"
        case .jpg:
            "Balanced size for sharing"
        case .sns1080:
            "Long edge 1080px, optimized for upload"
        case .original:
            "Keep original resolution, high quality"
        }
    }

    var fileExtension: String {
        switch self {
        case .png:
            "png"
        case .jpg, .sns1080, .original:
            "jpg"
        }
    }

    var jpegQuality: CGFloat {
        switch self {
        case .jpg:
            0.92
        case .sns1080:
            0.88
        case .original:
            0.98
        case .png:
            1.0
        }
    }

    var maxDimension: CGFloat? {
        switch self {
        case .sns1080:
            1080
        case .png, .jpg, .original:
            nil
        }
    }

    var usesPNG: Bool {
        self == .png
    }
}

nonisolated enum CropRatioPreset: String, CaseIterable, Identifiable {
    case original
    case square
    case portrait34
    case portrait45
    case story916
    case landscape169

    var id: String { rawValue }

    var label: String {
        switch self {
        case .original:
            "Original"
        case .square:
            "1:1"
        case .portrait34:
            "3:4"
        case .portrait45:
            "4:5"
        case .story916:
            "9:16"
        case .landscape169:
            "16:9"
        }
    }

    var detail: String {
        switch self {
        case .original:
            "Keep original aspect ratio"
        case .square:
            "Feed square"
        case .portrait34:
            "Natural camera portrait"
        case .portrait45:
            "Instagram feed portrait"
        case .story916:
            "Story/Reels portrait"
        case .landscape169:
            "Landscape thumbnail/video cover"
        }
    }

    var aspectRatio: CGFloat? {
        switch self {
        case .original:
            nil
        case .square:
            1.0
        case .portrait34:
            3.0 / 4.0
        case .portrait45:
            4.0 / 5.0
        case .story916:
            9.0 / 16.0
        case .landscape169:
            16.0 / 9.0
        }
    }
}

nonisolated struct SmartRecommendation: Equatable {
    var title: String
    var reason: String
    var settings: EditorAdjustments
}

nonisolated struct EditQualityInsight: Equatable {
    var score: Int
    var title: String
    var notes: [String]

    static let neutral = EditQualityInsight(
        score: 88,
        title: "Balanced",
        notes: ["Natural texture and color are within a safe range."]
    )
}

nonisolated struct StyleVariantSuggestion: Identifiable, Equatable {
    var id: String
    var title: String
    var subtitle: String
    var settings: EditorAdjustments
}

nonisolated struct LookRecipe: Codable, Equatable, Identifiable {
    var id = UUID()
    var name: String
    var settings: EditorAdjustments
    var createdAt = Date()
}

nonisolated struct DrawingPayload: Codable {
    var schemaVersion = 1
    var strokes: [Stroke]
}

nonisolated struct RetouchProjectManifest: Codable {
    var schemaVersion = 1
    var id: UUID
    var title: String
    var createdAt: Date
    var updatedAt: Date

    var originalFilename: String
    var previewFilename: String
    var drawingFilename: String

    var settings: EditorAdjustments
    var textElements: [TextElement]
    var shapeElements: [ShapeElement]
}

nonisolated struct RetouchProjectSummary: Identifiable, Hashable {
    var id: UUID
    var title: String
    var updatedAt: Date
    var previewURL: URL?
}

nonisolated struct LoadedRetouchProject {
    var manifest: RetouchProjectManifest
    var originalImageData: Data
    var previewImageData: Data?
    var drawing: DrawingPayload
}
