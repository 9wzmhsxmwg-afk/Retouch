import CoreImage
import UIKit

final class ImageRenderService {
    private let context: CIContext
    private var hslCubeCache: [String: Data] = [:]

    init() {
        context = CIContext(options: [
            CIContextOption.cacheIntermediates: true,
            CIContextOption.useSoftwareRenderer: false
        ])
    }

    func renderPreview(
        baseImage: UIImage,
        settings: EditorAdjustments,
        drawing: DrawingSnapshot,
        faceBoxes: [CGRect] = [],
        textBoxes: [CGRect] = [],
        maxDimension: CGFloat = 1440
    ) -> UIImage? {
        render(
            baseImage: baseImage,
            settings: settings,
            drawing: drawing,
            faceBoxes: faceBoxes,
            textBoxes: textBoxes,
            maxDimension: maxDimension,
            includeDrawing: false
        )
    }

    func renderExport(
        baseImage: UIImage,
        settings: EditorAdjustments,
        drawing: DrawingSnapshot,
        faceBoxes: [CGRect] = [],
        textBoxes: [CGRect] = []
    ) -> UIImage? {
        render(
            baseImage: baseImage,
            settings: settings,
            drawing: drawing,
            faceBoxes: faceBoxes,
            textBoxes: textBoxes,
            maxDimension: nil,
            includeDrawing: true
        )
    }

    func renderFilterThumbnail(
        baseImage: UIImage,
        filterID: String,
        intensity: Double,
        targetSize: CGSize = CGSize(width: 160, height: 104)
    ) -> UIImage? {
        let normalized = baseImage.normalizedImage()
        guard var image = CIImage(image: normalized) else {
            return nil
        }

        image = downsampleIfNeeded(image, maxDimension: max(targetSize.width, targetSize.height) * 2.0)
        image = cropToAspect(image, aspectRatio: max(0.5, targetSize.width / max(1, targetSize.height)))
        image = applyPreset(id: filterID, to: image, strength: intensity)

        guard let cgImage = context.createCGImage(image, from: image.extent) else {
            return nil
        }

        return UIImage(cgImage: cgImage, scale: normalized.scale, orientation: .up)
    }

    func renderVariantThumbnail(
        baseImage: UIImage,
        settings: EditorAdjustments,
        targetSize: CGSize = CGSize(width: 200, height: 122)
    ) -> UIImage? {
        let drawing = DrawingSnapshot(strokes: [], texts: [], shapes: [])
        guard let rendered = render(
            baseImage: baseImage,
            settings: settings,
            drawing: drawing,
            maxDimension: max(targetSize.width, targetSize.height) * 2.2,
            includeDrawing: false
        ) else {
            return nil
        }

        guard var image = CIImage(image: rendered) else {
            return nil
        }

        image = downsampleIfNeeded(image, maxDimension: max(targetSize.width, targetSize.height) * 2.0)
        image = cropToAspect(image, aspectRatio: max(0.5, targetSize.width / max(1, targetSize.height)))

        guard let cgImage = context.createCGImage(image, from: image.extent) else {
            return nil
        }

        return UIImage(cgImage: cgImage, scale: rendered.scale, orientation: .up)
    }

    func makeSmartRecommendation(for baseImage: UIImage) -> SmartRecommendation {
        guard let image = CIImage(image: baseImage.normalizedImage()),
              let metrics = analyzeImage(image) else {
            return SmartRecommendation(
                title: "Balanced Clean",
                reason: "Starts with natural base tone adjustments.",
                settings: EditorAdjustments()
            )
        }

        var settings = EditorAdjustments()
        settings.autoFixEnabled = true
        settings.removeStrength = 0
        settings.subjectFocusStrength = 0

        let title: String
        let reason: String

        if metrics.luminance < 0.34 {
            settings.selectedFilterID = "night"
            settings.brightness = 0.18
            settings.contrast = 0.18
            settings.saturation = 0.08
            settings.warmth = metrics.temperature < -0.10 ? 0.14 : 0.05
            settings.skinTexture = 0.28
            settings.beautyStrength = 0.22
            settings.grain = 0.12
            settings.subjectFocusStrength = 0.35
            title = "Night Lift"
            reason = "Dark scene detected, so brightness and subject separation are prioritized."
        } else if metrics.luminance > 0.72 {
            settings.selectedFilterID = "soft"
            settings.brightness = -0.07
            settings.contrast = 0.06
            settings.saturation = 0.02
            settings.warmth = -0.03
            settings.skinTexture = 0.30
            settings.beautyStrength = 0.24
            settings.grain = 0.08
            title = "Highlight Soft"
            reason = "Bright scene detected, so highlights are reduced for smoother skin and background balance."
        } else if metrics.saturation < 0.16 {
            settings.selectedFilterID = "film"
            settings.brightness = 0.03
            settings.contrast = 0.14
            settings.saturation = 0.24
            settings.warmth = 0.03
            settings.skinTexture = 0.25
            settings.beautyStrength = 0.2
            settings.grain = 0.17
            title = "Color Boost"
            reason = "Low color richness detected, so contrast and saturation are increased in balance."
        } else if metrics.temperature > 0.13 {
            settings.selectedFilterID = "cool"
            settings.brightness = 0.02
            settings.contrast = 0.12
            settings.saturation = 0.11
            settings.warmth = -0.18
            settings.skinTexture = 0.24
            settings.beautyStrength = 0.18
            settings.grain = 0.1
            title = "Cool Balance"
            reason = "Strong warm cast detected, so a cooler balance is recommended for neutral skin tones."
        } else if metrics.temperature < -0.13 {
            settings.selectedFilterID = "warm"
            settings.brightness = 0.03
            settings.contrast = 0.1
            settings.saturation = 0.1
            settings.warmth = 0.17
            settings.skinTexture = 0.24
            settings.beautyStrength = 0.2
            settings.grain = 0.1
            title = "Warm Balance"
            reason = "Cool cast detected, so warmth is increased for healthier-looking skin."
        } else {
            settings.selectedFilterID = "clean"
            settings.brightness = 0.02
            settings.contrast = 0.08
            settings.saturation = 0.08
            settings.warmth = 0.0
            settings.skinTexture = 0.24
            settings.beautyStrength = 0.2
            settings.grain = 0.1
            title = "Balanced Clean"
            reason = "Lighting and saturation are balanced, so a clean and crisp base tone is recommended."
        }

        return SmartRecommendation(title: title, reason: reason, settings: settings)
    }

    private func render(
        baseImage: UIImage,
        settings: EditorAdjustments,
        drawing: DrawingSnapshot,
        faceBoxes: [CGRect] = [],
        textBoxes: [CGRect] = [],
        maxDimension: CGFloat?,
        includeDrawing: Bool
    ) -> UIImage? {
        let normalized = baseImage.normalizedImage()
        guard var outputImage = CIImage(image: normalized) else {
            return nil
        }

        if let maxDimension {
            outputImage = downsampleIfNeeded(outputImage, maxDimension: maxDimension)
        }

        outputImage = applyPreset(
            id: settings.selectedFilterID,
            to: outputImage,
            strength: settings.filterStrength
        )

        if settings.autoFixEnabled {
            outputImage = applyAutoAdjustment(to: outputImage)
        }

        outputImage = outputImage.applyingFilter("CIExposureAdjust", parameters: [
            kCIInputEVKey: settings.brightness
        ])

        outputImage = outputImage.applyingFilter("CIColorControls", parameters: [
            kCIInputSaturationKey: max(0.0, 1.0 + settings.saturation),
            kCIInputContrastKey: max(0.5, 1.0 + settings.contrast),
            kCIInputBrightnessKey: 0.0
        ])

        outputImage = applyVibrance(settings.vibrance, to: outputImage)
        outputImage = applyHighlightShadow(
            highlights: settings.highlights,
            shadows: settings.shadows,
            to: outputImage
        )
        outputImage = applyWarmth(settings.warmth, to: outputImage)
        outputImage = applyTint(settings.tint, to: outputImage)
        outputImage = applyHSL(settings.hsl, to: outputImage)
        outputImage = applyBlackPoint(settings.blackPoint, to: outputImage)
        outputImage = applyClarity(settings.clarity, to: outputImage)
        outputImage = applyDehaze(settings.dehaze, to: outputImage)
        outputImage = applyCurves(settings.curves, to: outputImage)
        outputImage = applySharpness(settings.sharpness, to: outputImage)
        outputImage = applySkinTexture(settings.skinTexture, beauty: settings.beautyStrength, to: outputImage)
        outputImage = applyBloom(settings.bloom, to: outputImage)
        outputImage = applyHalation(settings.halation, to: outputImage)
        outputImage = applyRemove(settings.removeStrength, to: outputImage)
        outputImage = applySubjectFocus(settings.subjectFocusStrength, to: outputImage)
        outputImage = applyPrivacyFaceRedaction(
            settings.privacyFaceBlurStrength,
            keepPrimaryFace: settings.privacyKeepPrimaryFace,
            faceBoxes: faceBoxes,
            to: outputImage
        )
        outputImage = applyPrivacyTextRedaction(
            settings.privacyTextBlurStrength,
            textBoxes: textBoxes,
            to: outputImage
        )
        outputImage = applyVignette(settings.vignette, to: outputImage)
        outputImage = applyFade(settings.fade, to: outputImage)
        outputImage = applyGrain(settings.grain, to: outputImage)

        if includeDrawing,
           let drawingImage = DrawingComposer.makeDrawingImage(
               targetSize: outputImage.extent.size,
               strokes: drawing.strokes,
               texts: drawing.texts,
               shapes: drawing.shapes
           ),
           let drawingCI = CIImage(image: drawingImage) {
            outputImage = drawingCI.composited(over: outputImage)
        }

        guard let cgImage = context.createCGImage(outputImage, from: outputImage.extent) else {
            return nil
        }

        return UIImage(cgImage: cgImage, scale: normalized.scale, orientation: .up)
    }

    private func downsampleIfNeeded(_ image: CIImage, maxDimension: CGFloat) -> CIImage {
        let width = image.extent.width
        let height = image.extent.height
        let largest = max(width, height)

        guard largest > maxDimension else {
            return image
        }

        let scale = maxDimension / largest
        return image.applyingFilter("CILanczosScaleTransform", parameters: [
            kCIInputScaleKey: scale,
            kCIInputAspectRatioKey: 1.0
        ])
    }

    private func cropToAspect(_ image: CIImage, aspectRatio: CGFloat) -> CIImage {
        let extent = image.extent
        guard extent.width > 1, extent.height > 1 else {
            return image
        }

        let currentAspect = extent.width / extent.height
        if abs(currentAspect - aspectRatio) < 0.0001 {
            return image
        }

        let cropRect: CGRect
        if currentAspect > aspectRatio {
            let targetWidth = extent.height * aspectRatio
            cropRect = CGRect(
                x: extent.midX - (targetWidth * 0.5),
                y: extent.origin.y,
                width: targetWidth,
                height: extent.height
            )
        } else {
            let targetHeight = extent.width / aspectRatio
            cropRect = CGRect(
                x: extent.origin.x,
                y: extent.midY - (targetHeight * 0.5),
                width: extent.width,
                height: targetHeight
            )
        }

        return image.cropped(to: cropRect.integral)
    }

    private func applyPreset(id: String, to image: CIImage, strength: Double) -> CIImage {
        let presetImage: CIImage

        switch id {
        case "glass":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.08,
                kCIInputContrastKey: 1.06,
                kCIInputBrightnessKey: 0.02
            ])
            output = applyWarmth(0.06, to: output)
            output = applySkinTexture(0.16, beauty: 0.08, to: output)
            presetImage = applyTintOverlay(output, red: 1.0, green: 0.91, blue: 0.96, alpha: 0.06)

        case "kbeauty":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.05,
                kCIInputContrastKey: 1.01,
                kCIInputBrightnessKey: 0.03
            ])
            output = applySkinTexture(0.28, beauty: 0.24, to: output)
            output = applyWarmth(0.04, to: output)
            presetImage = applyTintOverlay(output, red: 1.0, green: 0.90, blue: 0.96, alpha: 0.09)

        case "porcelain":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.97,
                kCIInputContrastKey: 0.95,
                kCIInputBrightnessKey: 0.05
            ])
            output = applySkinTexture(0.36, beauty: 0.28, to: output)
            presetImage = applyTintOverlay(output, red: 0.98, green: 0.95, blue: 1.0, alpha: 0.08)

        case "apricot_glow":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.06,
                kCIInputContrastKey: 1.00,
                kCIInputBrightnessKey: 0.03
            ])
            output = applyWarmth(0.16, to: output)
            output = applySkinTexture(0.24, beauty: 0.16, to: output)
            presetImage = applyTintOverlay(output, red: 1.0, green: 0.87, blue: 0.76, alpha: 0.09)

        case "clarendon":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.12,
                kCIInputContrastKey: 1.16,
                kCIInputBrightnessKey: 0.0
            ])
            output = applyWarmth(-0.05, to: output)
            output = output.applyingFilter("CIUnsharpMask", parameters: [
                kCIInputIntensityKey: 0.86,
                kCIInputRadiusKey: 1.6
            ])
            presetImage = applyTintOverlay(output, red: 0.88, green: 0.94, blue: 1.0, alpha: 0.05)

        case "gingham":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.88,
                kCIInputContrastKey: 0.94,
                kCIInputBrightnessKey: 0.03
            ])
            output = applyWarmth(0.10, to: output)
            output = applyFade(0.16, to: output)
            presetImage = applyTintOverlay(output, red: 0.98, green: 0.91, blue: 0.83, alpha: 0.08)

        case "juno":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.17,
                kCIInputContrastKey: 1.08,
                kCIInputBrightnessKey: 0.01
            ])
            output = applyWarmth(0.12, to: output)
            presetImage = applyTintOverlay(output, red: 1.0, green: 0.82, blue: 0.69, alpha: 0.08)

        case "lark":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.02,
                kCIInputContrastKey: 1.00,
                kCIInputBrightnessKey: 0.05
            ])
            output = applyWarmth(-0.08, to: output)
            output = applyHighlightShadow(highlights: -0.04, shadows: 0.10, to: output)
            presetImage = applyTintOverlay(output, red: 0.90, green: 0.98, blue: 0.92, alpha: 0.06)

        case "aden":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.90,
                kCIInputContrastKey: 0.93,
                kCIInputBrightnessKey: 0.04
            ])
            output = applyFade(0.14, to: output)
            output = applyWarmth(0.02, to: output)
            presetImage = applyTintOverlay(output, red: 0.92, green: 0.88, blue: 0.98, alpha: 0.08)

        case "ludwig":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.92,
                kCIInputContrastKey: 1.14,
                kCIInputBrightnessKey: 0.01
            ])
            output = applyHighlightShadow(highlights: 0.06, shadows: -0.03, to: output)
            presetImage = output

        case "peach":
            let tuned = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.06,
                kCIInputContrastKey: 0.97,
                kCIInputBrightnessKey: 0.03
            ])
            let warmed = applyWarmth(0.14, to: tuned)
            presetImage = applyTintOverlay(warmed, red: 1.0, green: 0.86, blue: 0.78, alpha: 0.10)

        case "rose":
            let tuned = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.05,
                kCIInputContrastKey: 1.03,
                kCIInputBrightnessKey: 0.02
            ])
            presetImage = applyTintOverlay(tuned, red: 1.0, green: 0.84, blue: 0.91, alpha: 0.08)

        case "ivory":
            let tuned = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.95,
                kCIInputContrastKey: 0.97,
                kCIInputBrightnessKey: 0.04
            ])
            let warmed = applyWarmth(0.10, to: tuned)
            presetImage = applyTintOverlay(warmed, red: 1.0, green: 0.95, blue: 0.83, alpha: 0.09)

        case "latte":
            let tuned = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.90,
                kCIInputContrastKey: 1.05,
                kCIInputBrightnessKey: 0.01
            ])
            let warmed = applyWarmth(0.18, to: tuned)
            presetImage = applyTintOverlay(warmed, red: 0.94, green: 0.84, blue: 0.70, alpha: 0.10)

        case "berry":
            let tuned = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.12,
                kCIInputContrastKey: 1.10,
                kCIInputBrightnessKey: 0.00
            ])
            presetImage = applyTintOverlay(tuned, red: 0.96, green: 0.72, blue: 0.84, alpha: 0.07)

        case "honey":
            let tuned = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.06,
                kCIInputContrastKey: 1.03,
                kCIInputBrightnessKey: 0.02
            ])
            let warmed = applyWarmth(0.20, to: tuned)
            presetImage = applyTintOverlay(warmed, red: 1.0, green: 0.90, blue: 0.65, alpha: 0.08)

        case "daily":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.04,
                kCIInputContrastKey: 1.04,
                kCIInputBrightnessKey: 0.01
            ])
            output = applyWarmth(0.05, to: output)
            presetImage = applySkinTexture(0.11, beauty: 0.08, to: output)

        case "travel_boost":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.14,
                kCIInputContrastKey: 1.08,
                kCIInputBrightnessKey: 0.02
            ])
            output = applyWarmth(0.08, to: output)
            output = output.applyingFilter("CIUnsharpMask", parameters: [
                kCIInputIntensityKey: 0.5,
                kCIInputRadiusKey: 1.6
            ])
            presetImage = output.applyingFilter("CIVignette", parameters: [
                kCIInputIntensityKey: 0.12,
                kCIInputRadiusKey: 1.3
            ])

        case "skyline":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.08,
                kCIInputContrastKey: 1.16,
                kCIInputBrightnessKey: 0.01
            ])
            output = applyWarmth(-0.06, to: output)
            output = output.applyingFilter("CIUnsharpMask", parameters: [
                kCIInputIntensityKey: 0.82,
                kCIInputRadiusKey: 1.7
            ])
            presetImage = applyTintOverlay(output, red: 0.90, green: 0.95, blue: 1.0, alpha: 0.05)

        case "selfie":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.07,
                kCIInputContrastKey: 1.03,
                kCIInputBrightnessKey: 0.02
            ])
            output = applySkinTexture(0.24, beauty: 0.18, to: output)
            presetImage = applyTintOverlay(output, red: 1.0, green: 0.88, blue: 0.93, alpha: 0.07)

        case "cool_soft":
            let tuned = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.00,
                kCIInputContrastKey: 0.98,
                kCIInputBrightnessKey: 0.03
            ])
            let cooled = applyWarmth(-0.16, to: tuned)
            presetImage = applyTintOverlay(cooled, red: 0.84, green: 0.92, blue: 1.0, alpha: 0.08)

        case "valencia":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.03,
                kCIInputContrastKey: 1.02,
                kCIInputBrightnessKey: 0.02
            ])
            output = applyWarmth(0.18, to: output)
            output = applyFade(0.10, to: output)
            presetImage = applyTintOverlay(output, red: 1.0, green: 0.86, blue: 0.72, alpha: 0.08)

        case "reyes":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.84,
                kCIInputContrastKey: 0.92,
                kCIInputBrightnessKey: 0.05
            ])
            output = applyFade(0.22, to: output)
            presetImage = applyTintOverlay(output, red: 0.94, green: 0.90, blue: 0.84, alpha: 0.07)

        case "slumber":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.88,
                kCIInputContrastKey: 0.96,
                kCIInputBrightnessKey: 0.03
            ])
            output = applyWarmth(0.08, to: output)
            output = applyFade(0.16, to: output)
            presetImage = applyTintOverlay(output, red: 0.92, green: 0.87, blue: 0.97, alpha: 0.08)

        case "lo_fi":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.20,
                kCIInputContrastKey: 1.22,
                kCIInputBrightnessKey: 0.0
            ])
            output = output.applyingFilter("CIUnsharpMask", parameters: [
                kCIInputIntensityKey: 0.9,
                kCIInputRadiusKey: 1.8
            ])
            presetImage = output.applyingFilter("CIVignette", parameters: [
                kCIInputIntensityKey: 0.22,
                kCIInputRadiusKey: 1.35
            ])

        case "warm_sun":
            let tuned = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.08,
                kCIInputContrastKey: 1.05,
                kCIInputBrightnessKey: 0.03
            ])
            let warmed = applyWarmth(0.26, to: tuned)
            let tinted = applyTintOverlay(warmed, red: 1.0, green: 0.82, blue: 0.68, alpha: 0.09)
            presetImage = tinted.applyingFilter("CIVignette", parameters: [
                kCIInputIntensityKey: 0.20,
                kCIInputRadiusKey: 1.3
            ])

        case "blossom":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.06,
                kCIInputContrastKey: 0.96,
                kCIInputBrightnessKey: 0.04
            ])
            output = applySkinTexture(0.20, beauty: 0.15, to: output)
            presetImage = applyTintOverlay(output, red: 1.0, green: 0.86, blue: 0.92, alpha: 0.10)

        case "candy":
            let tuned = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.16,
                kCIInputContrastKey: 1.08,
                kCIInputBrightnessKey: 0.01
            ])
            presetImage = applyTintOverlay(tuned, red: 0.98, green: 0.83, blue: 1.0, alpha: 0.08)

        case "film_soft", "film":
            var tone = image.applyingFilter("CIToneCurve", parameters: [
                "inputPoint0": CIVector(x: 0.0, y: 0.06),
                "inputPoint1": CIVector(x: 0.25, y: 0.22),
                "inputPoint2": CIVector(x: 0.5, y: 0.53),
                "inputPoint3": CIVector(x: 0.75, y: 0.82),
                "inputPoint4": CIVector(x: 1.0, y: 0.95)
            ])
            tone = tone.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.95,
                kCIInputContrastKey: 1.03,
                kCIInputBrightnessKey: 0.01
            ])
            presetImage = applyTintOverlay(tone, red: 0.98, green: 0.92, blue: 0.82, alpha: 0.08)

        case "film_matte":
            let tone = image.applyingFilter("CIToneCurve", parameters: [
                "inputPoint0": CIVector(x: 0.0, y: 0.10),
                "inputPoint1": CIVector(x: 0.25, y: 0.27),
                "inputPoint2": CIVector(x: 0.5, y: 0.52),
                "inputPoint3": CIVector(x: 0.75, y: 0.77),
                "inputPoint4": CIVector(x: 1.0, y: 0.92)
            ])
            presetImage = tone.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.88,
                kCIInputContrastKey: 0.95,
                kCIInputBrightnessKey: 0.02
            ])

        case "night":
            let dark = image.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: -0.08])
            let tuned = dark.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.90,
                kCIInputContrastKey: 1.18,
                kCIInputBrightnessKey: 0.0
            ])
            presetImage = applyTintOverlay(tuned, red: 0.80, green: 0.88, blue: 1.0, alpha: 0.06)

        case "dreamy":
            let soft = image
                .clampedToExtent()
                .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: 2.2])
                .cropped(to: image.extent)
            let mixed = blend(image, with: soft, alpha: 0.20)
            presetImage = applyTintOverlay(mixed, red: 0.92, green: 0.87, blue: 1.0, alpha: 0.08)

        case "beige_mood":
            let tuned = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.90,
                kCIInputContrastKey: 1.00,
                kCIInputBrightnessKey: 0.02
            ])
            let warmed = applyWarmth(0.15, to: tuned)
            presetImage = applyTintOverlay(warmed, red: 0.94, green: 0.88, blue: 0.78, alpha: 0.08)

        case "studio_pop":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.06,
                kCIInputContrastKey: 1.14,
                kCIInputBrightnessKey: 0.01
            ])
            output = output.applyingFilter("CIUnsharpMask", parameters: [
                kCIInputIntensityKey: 0.9,
                kCIInputRadiusKey: 1.8
            ])
            presetImage = applyTintOverlay(output, red: 0.95, green: 0.90, blue: 1.0, alpha: 0.05)

        case "contour":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.02,
                kCIInputContrastKey: 1.18,
                kCIInputBrightnessKey: 0.0
            ])
            output = applyHighlightShadow(highlights: 0.08, shadows: -0.06, to: output)
            output = output.applyingFilter("CIUnsharpMask", parameters: [
                kCIInputIntensityKey: 0.78,
                kCIInputRadiusKey: 1.5
            ])
            presetImage = output

        case "airy":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.96,
                kCIInputContrastKey: 0.92,
                kCIInputBrightnessKey: 0.06
            ])
            output = applyHighlightShadow(highlights: -0.04, shadows: 0.14, to: output)
            presetImage = applyTintOverlay(output, red: 0.92, green: 0.97, blue: 1.0, alpha: 0.07)

        case "pastel_blue":
            let tuned = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.97,
                kCIInputContrastKey: 0.95,
                kCIInputBrightnessKey: 0.04
            ])
            let cooled = applyWarmth(-0.12, to: tuned)
            presetImage = applyTintOverlay(cooled, red: 0.85, green: 0.93, blue: 1.0, alpha: 0.09)

        case "clear_sky":
            let tuned = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.03,
                kCIInputContrastKey: 1.02,
                kCIInputBrightnessKey: 0.03
            ])
            presetImage = applyTintOverlay(tuned, red: 0.90, green: 0.96, blue: 1.0, alpha: 0.05)

        case "sunset_film":
            var output = image.applyingFilter("CIToneCurve", parameters: [
                "inputPoint0": CIVector(x: 0.0, y: 0.08),
                "inputPoint1": CIVector(x: 0.25, y: 0.26),
                "inputPoint2": CIVector(x: 0.5, y: 0.53),
                "inputPoint3": CIVector(x: 0.75, y: 0.81),
                "inputPoint4": CIVector(x: 1.0, y: 0.95)
            ])
            output = output.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.03,
                kCIInputContrastKey: 1.03,
                kCIInputBrightnessKey: 0.01
            ])
            output = applyWarmth(0.24, to: output)
            output = applyFade(0.12, to: output)
            presetImage = applyTintOverlay(output, red: 1.0, green: 0.78, blue: 0.62, alpha: 0.10)

        case "city_pop":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.08,
                kCIInputContrastKey: 1.14,
                kCIInputBrightnessKey: 0.0
            ])
            output = applyWarmth(-0.10, to: output)
            output = output.applyingFilter("CIUnsharpMask", parameters: [
                kCIInputIntensityKey: 0.7,
                kCIInputRadiusKey: 1.7
            ])
            presetImage = applyTintOverlay(output, red: 0.86, green: 0.92, blue: 1.0, alpha: 0.06)

        case "forest_fresh":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.10,
                kCIInputContrastKey: 1.04,
                kCIInputBrightnessKey: 0.02
            ])
            output = applyWarmth(-0.03, to: output)
            presetImage = applyTintOverlay(output, red: 0.86, green: 0.98, blue: 0.88, alpha: 0.08)

        case "rainy_mood":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.88,
                kCIInputContrastKey: 1.04,
                kCIInputBrightnessKey: 0.01
            ])
            output = applyWarmth(-0.16, to: output)
            output = applyFade(0.18, to: output)
            presetImage = applyTintOverlay(output, red: 0.84, green: 0.89, blue: 0.98, alpha: 0.08)

        case "neon_night":
            var output = image.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: -0.06])
            output = output.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.18,
                kCIInputContrastKey: 1.22,
                kCIInputBrightnessKey: 0.0
            ])
            output = applyWarmth(-0.10, to: output)
            presetImage = applyTintOverlay(output, red: 0.80, green: 0.90, blue: 1.0, alpha: 0.10)

        case "cocoa_film":
            var output = image.applyingFilter("CIToneCurve", parameters: [
                "inputPoint0": CIVector(x: 0.0, y: 0.10),
                "inputPoint1": CIVector(x: 0.25, y: 0.28),
                "inputPoint2": CIVector(x: 0.5, y: 0.53),
                "inputPoint3": CIVector(x: 0.75, y: 0.78),
                "inputPoint4": CIVector(x: 1.0, y: 0.92)
            ])
            output = output.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.86,
                kCIInputContrastKey: 1.04,
                kCIInputBrightnessKey: 0.01
            ])
            output = applyWarmth(0.14, to: output)
            presetImage = applyTintOverlay(output, red: 0.86, green: 0.74, blue: 0.64, alpha: 0.11)

        case "m5":
            var output = image.applyingFilter("CIToneCurve", parameters: [
                "inputPoint0": CIVector(x: 0.0, y: 0.10),
                "inputPoint1": CIVector(x: 0.25, y: 0.29),
                "inputPoint2": CIVector(x: 0.5, y: 0.53),
                "inputPoint3": CIVector(x: 0.75, y: 0.78),
                "inputPoint4": CIVector(x: 1.0, y: 0.92)
            ])
            output = output.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.90,
                kCIInputContrastKey: 1.04,
                kCIInputBrightnessKey: 0.02
            ])
            output = applyWarmth(0.08, to: output)
            presetImage = applyTintOverlay(output, red: 0.94, green: 0.86, blue: 0.74, alpha: 0.07)

        case "c1":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.06,
                kCIInputContrastKey: 1.06,
                kCIInputBrightnessKey: 0.02
            ])
            output = applyWarmth(-0.08, to: output)
            output = applyHighlightShadow(highlights: -0.03, shadows: 0.08, to: output)
            presetImage = applyTintOverlay(output, red: 0.90, green: 0.95, blue: 1.0, alpha: 0.06)

        case "t1":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.04,
                kCIInputContrastKey: 1.00,
                kCIInputBrightnessKey: 0.04
            ])
            output = applyWarmth(0.14, to: output)
            output = applyFade(0.08, to: output)
            presetImage = applyTintOverlay(output, red: 1.0, green: 0.90, blue: 0.76, alpha: 0.07)

        case "p5":
            var output = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.94,
                kCIInputContrastKey: 0.96,
                kCIInputBrightnessKey: 0.04
            ])
            output = applyFade(0.15, to: output)
            presetImage = applyTintOverlay(output, red: 0.90, green: 0.83, blue: 1.0, alpha: 0.08)

        case "x1":
            var output = image.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: -0.05])
            output = output.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.96,
                kCIInputContrastKey: 1.24,
                kCIInputBrightnessKey: 0.0
            ])
            output = applyHighlightShadow(highlights: 0.10, shadows: -0.06, to: output)
            presetImage = output

        case "edge_sharp":
            let sharp = image.applyingFilter("CIUnsharpMask", parameters: [
                kCIInputIntensityKey: 0.95,
                kCIInputRadiusKey: 2.0
            ])
            presetImage = sharp.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.02,
                kCIInputContrastKey: 1.12,
                kCIInputBrightnessKey: 0.0
            ])

        case "soft":
            presetImage = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.94,
                kCIInputContrastKey: 0.94,
                kCIInputBrightnessKey: 0.02
            ])

        case "warm":
            presetImage = applyWarmth(0.20, to: image)

        case "cool":
            presetImage = applyWarmth(-0.20, to: image)

        case "vintage":
            let sepia = image.applyingFilter("CISepiaTone", parameters: [kCIInputIntensityKey: 0.35])
            presetImage = blend(image, with: sepia, alpha: 0.45)

        case "mono":
            presetImage = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.0,
                kCIInputContrastKey: 1.08,
                kCIInputBrightnessKey: 0.0
            ])

        case "clean":
            fallthrough
        default:
            presetImage = image.applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 1.03,
                kCIInputContrastKey: 1.04,
                kCIInputBrightnessKey: 0.0
            ])
        }

        let clampedStrength = min(1.0, max(0.0, strength))
        guard clampedStrength < 0.999 else {
            return presetImage
        }
        return blend(image, with: presetImage, alpha: clampedStrength)
    }

    private func applyAutoAdjustment(to image: CIImage) -> CIImage {
        var output = image
        let filters = image.autoAdjustmentFilters(options: [
            CIImageAutoAdjustmentOption.enhance: true,
            CIImageAutoAdjustmentOption.redEye: false
        ])

        for filter in filters {
            filter.setValue(output, forKey: kCIInputImageKey)
            if let next = filter.outputImage {
                output = next
            }
        }

        return output
    }

    private func applyWarmth(_ warmth: Double, to image: CIImage) -> CIImage {
        guard abs(warmth) > 0.001 else {
            return image
        }

        let neutral = CIVector(x: 6500, y: 0)
        let target = CIVector(x: CGFloat(6500 + warmth * 2000), y: 0)
        return image.applyingFilter("CITemperatureAndTint", parameters: [
            "inputNeutral": neutral,
            "inputTargetNeutral": target
        ])
    }

    private func applyTint(_ tint: Double, to image: CIImage) -> CIImage {
        guard abs(tint) > 0.001 else {
            return image
        }

        let neutral = CIVector(x: 6500, y: 0)
        let target = CIVector(x: 6500, y: CGFloat(tint * 220))
        return image.applyingFilter("CITemperatureAndTint", parameters: [
            "inputNeutral": neutral,
            "inputTargetNeutral": target
        ])
    }

    private func applyVibrance(_ vibrance: Double, to image: CIImage) -> CIImage {
        guard abs(vibrance) > 0.001 else {
            return image
        }

        return image.applyingFilter("CIVibrance", parameters: [
            "inputAmount": vibrance
        ])
    }

    private func applyHighlightShadow(highlights: Double, shadows: Double, to image: CIImage) -> CIImage {
        guard abs(highlights) > 0.0001 || abs(shadows) > 0.0001 else {
            return image
        }

        let highlightAmount = min(1.8, max(0.1, 1.0 - highlights))
        let shadowAmount = min(1.8, max(0.1, 1.0 + shadows))
        return image.applyingFilter("CIHighlightShadowAdjust", parameters: [
            "inputHighlightAmount": highlightAmount,
            "inputShadowAmount": shadowAmount
        ])
    }

    private func applyBlackPoint(_ blackPoint: Double, to image: CIImage) -> CIImage {
        let amount = min(0.6, max(-0.4, blackPoint))
        guard abs(amount) > 0.001 else {
            return image
        }

        if amount >= 0 {
            return image.applyingFilter("CIToneCurve", parameters: [
                "inputPoint0": CIVector(x: 0.0, y: amount * 0.18),
                "inputPoint1": CIVector(x: 0.25, y: 0.25 + amount * 0.06),
                "inputPoint2": CIVector(x: 0.5, y: 0.5),
                "inputPoint3": CIVector(x: 0.75, y: 0.75 - amount * 0.03),
                "inputPoint4": CIVector(x: 1.0, y: 1.0)
            ])
        }

        return image.applyingFilter("CIToneCurve", parameters: [
            "inputPoint0": CIVector(x: 0.0, y: 0.0),
            "inputPoint1": CIVector(x: 0.25, y: 0.25 + amount * 0.08),
            "inputPoint2": CIVector(x: 0.5, y: 0.5 + amount * 0.02),
            "inputPoint3": CIVector(x: 0.75, y: 0.75),
            "inputPoint4": CIVector(x: 1.0, y: 1.0)
        ])
    }

    private func applyClarity(_ clarity: Double, to image: CIImage) -> CIImage {
        let amount = min(1.2, max(0.0, clarity))
        guard amount > 0.001 else {
            return image
        }

        let sharpened = image.applyingFilter("CISharpenLuminance", parameters: [
            kCIInputSharpnessKey: 0.22 + (amount * 0.72)
        ])
        let localContrast = sharpened.applyingFilter("CIUnsharpMask", parameters: [
            kCIInputIntensityKey: 0.32 + (amount * 0.72),
            kCIInputRadiusKey: 1.4 + (amount * 1.5)
        ])

        return blend(image, with: localContrast, alpha: min(1.0, 0.36 + (amount * 0.42)))
    }

    private func applyDehaze(_ dehaze: Double, to image: CIImage) -> CIImage {
        let amount = min(1.0, max(0.0, dehaze))
        guard amount > 0.001 else {
            return image
        }

        var enhanced = image.applyingFilter("CIColorControls", parameters: [
            kCIInputSaturationKey: 1.0 + (amount * 0.16),
            kCIInputContrastKey: 1.0 + (amount * 0.24),
            kCIInputBrightnessKey: 0.0
        ])
        enhanced = enhanced.applyingFilter("CIExposureAdjust", parameters: [
            kCIInputEVKey: amount * 0.03
        ])

        return blend(image, with: enhanced, alpha: min(1.0, amount * 0.76))
    }

    private func applyCurves(_ curves: CurveSettings, to image: CIImage) -> CIImage {
        guard !curves.isNeutral else {
            return image
        }

        let shadows = min(0.6, max(-0.6, curves.shadows))
        let midtones = min(0.6, max(-0.6, curves.midtones))
        let highlights = min(0.6, max(-0.6, curves.highlights))

        let p0 = clamp01((max(shadows, 0.0) * 0.16) + (max(-highlights, 0.0) * 0.02))
        var p1 = clamp01(0.25 + (shadows * 0.10) + (midtones * 0.05))
        var p2 = clamp01(0.50 + (midtones * 0.14))
        var p3 = clamp01(0.75 + (highlights * 0.09) + (midtones * 0.04))
        var p4 = clamp01(1.0 - (max(-highlights, 0.0) * 0.14))

        p1 = max(p1, min(0.35, p0 + 0.03))
        p2 = max(p2, min(0.72, p1 + 0.04))
        p3 = max(p3, min(0.94, p2 + 0.04))
        p4 = max(p4, min(1.0, p3 + 0.03))

        return image.applyingFilter("CIToneCurve", parameters: [
            "inputPoint0": CIVector(x: 0.0, y: p0),
            "inputPoint1": CIVector(x: 0.25, y: p1),
            "inputPoint2": CIVector(x: 0.5, y: p2),
            "inputPoint3": CIVector(x: 0.75, y: p3),
            "inputPoint4": CIVector(x: 1.0, y: p4)
        ])
    }

    private func applyHSL(_ hsl: HSLSettings, to image: CIImage) -> CIImage {
        guard !hsl.isNeutral else {
            return image
        }

        let dimension = 32
        let cacheKey = hslCacheKey(hsl)
        let cubeData: Data
        if let cached = hslCubeCache[cacheKey] {
            cubeData = cached
        } else {
            let generated = makeHSLColorCubeData(hsl: hsl, dimension: dimension)
            hslCubeCache[cacheKey] = generated
            cubeData = generated
            if hslCubeCache.count > 24 {
                hslCubeCache.removeAll(keepingCapacity: true)
                hslCubeCache[cacheKey] = cubeData
            }
        }

        return image.applyingFilter("CIColorCube", parameters: [
            "inputCubeDimension": dimension,
            "inputCubeData": cubeData
        ])
    }

    private func applySharpness(_ sharpness: Double, to image: CIImage) -> CIImage {
        let amount = min(1.2, max(0.0, sharpness))
        guard amount > 0.001 else {
            return image
        }

        return image.applyingFilter("CIUnsharpMask", parameters: [
            kCIInputIntensityKey: 0.2 + (amount * 1.6),
            kCIInputRadiusKey: 1.1 + (amount * 1.1)
        ])
    }

    private func applyBloom(_ bloom: Double, to image: CIImage) -> CIImage {
        let amount = min(1.0, max(0.0, bloom))
        guard amount > 0.001 else {
            return image
        }

        return image.applyingFilter("CIBloom", parameters: [
            kCIInputIntensityKey: amount * 0.55,
            kCIInputRadiusKey: 5.0 + (amount * 11.0)
        ])
    }

    private func applyHalation(_ halation: Double, to image: CIImage) -> CIImage {
        let amount = min(0.8, max(0.0, halation))
        guard amount > 0.001 else {
            return image
        }

        let glow = image.applyingFilter("CIBloom", parameters: [
            kCIInputIntensityKey: 0.52 + (amount * 0.42),
            kCIInputRadiusKey: 8.0 + (amount * 14.0)
        ])
        let warmGlow = applyTintOverlay(glow, red: 1.0, green: 0.45, blue: 0.30, alpha: 0.12 + (amount * 0.12))
        return blend(image, with: warmGlow, alpha: 0.16 + (amount * 0.26))
    }

    private func applySkinTexture(_ skin: Double, beauty: Double, to image: CIImage) -> CIImage {
        let strength = min(1.0, max(0.0, skin + beauty))
        guard strength > 0.001 else {
            return image
        }

        return image.applyingFilter("CINoiseReduction", parameters: [
            "inputNoiseLevel": 0.02 + strength * 0.05,
            "inputSharpness": max(0.1, 0.5 - strength * 0.3)
        ])
    }

    private func applyRemove(_ removeStrength: Double, to image: CIImage) -> CIImage {
        let amount = min(1.0, max(0.0, removeStrength))
        guard amount > 0.001 else {
            return image
        }

        let median = image.applyingFilter("CIMedianFilter")
        return blend(image, with: median, alpha: amount * 0.5)
    }

    private func applySubjectFocus(_ strength: Double, to image: CIImage) -> CIImage {
        let amount = min(1.0, max(0.0, strength))
        guard amount > 0.001 else {
            return image
        }

        let extent = image.extent
        let blurred = image
            .clampedToExtent()
            .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: 6.0 + amount * 22.0])
            .cropped(to: extent)

        let minSize = min(extent.width, extent.height)
        let mask = CIFilter(name: "CIRadialGradient", parameters: [
            "inputCenter": CIVector(x: extent.midX, y: extent.midY),
            "inputRadius0": minSize * 0.2,
            "inputRadius1": minSize * (0.52 + amount * 0.16),
            "inputColor0": CIColor(red: 1, green: 1, blue: 1, alpha: 1),
            "inputColor1": CIColor(red: 0, green: 0, blue: 0, alpha: 1)
        ])?.outputImage?.cropped(to: extent)

        guard let mask else {
            return image
        }

        return image.applyingFilter("CIBlendWithMask", parameters: [
            kCIInputBackgroundImageKey: blurred,
            kCIInputMaskImageKey: mask
        ])
    }

    private func applyPrivacyFaceRedaction(
        _ strength: Double,
        keepPrimaryFace: Bool,
        faceBoxes: [CGRect],
        to image: CIImage
    ) -> CIImage {
        let amount = min(1.0, max(0.0, strength))
        guard amount > 0.001, !faceBoxes.isEmpty else {
            return image
        }

        let boxesToUse: [CGRect]
        if keepPrimaryFace, faceBoxes.count > 1 {
            let largest = faceBoxes.enumerated().max { lhs, rhs in
                let leftArea = lhs.element.width * lhs.element.height
                let rightArea = rhs.element.width * rhs.element.height
                return leftArea < rightArea
            }?.offset
            if let largest {
                boxesToUse = faceBoxes.enumerated().compactMap { $0.offset == largest ? nil : $0.element }
            } else {
                boxesToUse = faceBoxes
            }
        } else {
            boxesToUse = faceBoxes
        }

        guard !boxesToUse.isEmpty,
              let mask = makeSoftMask(
                  fromNormalizedBoxes: boxesToUse,
                  in: image.extent,
                  expansion: (0.03 + amount * 0.03) * min(image.extent.width, image.extent.height),
                  blurRadius: 10 + amount * 10
              ) else {
            return image
        }

        let pixelated = image.applyingFilter("CIPixellate", parameters: [
            kCIInputScaleKey: 14 + amount * 44,
            kCIInputCenterKey: CIVector(x: image.extent.midX, y: image.extent.midY)
        ])
        let softened = pixelated
            .clampedToExtent()
            .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: 1.0 + amount * 2.4])
            .cropped(to: image.extent)

        return softened.applyingFilter("CIBlendWithMask", parameters: [
            kCIInputBackgroundImageKey: image,
            kCIInputMaskImageKey: mask
        ])
    }

    private func applyPrivacyTextRedaction(
        _ strength: Double,
        textBoxes: [CGRect],
        to image: CIImage
    ) -> CIImage {
        let amount = min(1.0, max(0.0, strength))
        guard amount > 0.001, !textBoxes.isEmpty else {
            return image
        }

        guard let mask = makeSoftMask(
            fromNormalizedBoxes: textBoxes,
            in: image.extent,
            expansion: (0.012 + amount * 0.02) * min(image.extent.width, image.extent.height),
            blurRadius: 6 + amount * 10
        ) else {
            return image
        }

        let pixelated = image.applyingFilter("CIPixellate", parameters: [
            kCIInputScaleKey: 10 + amount * 34,
            kCIInputCenterKey: CIVector(x: image.extent.midX, y: image.extent.midY)
        ])
        return pixelated.applyingFilter("CIBlendWithMask", parameters: [
            kCIInputBackgroundImageKey: image,
            kCIInputMaskImageKey: mask
        ])
    }

    private func makeSoftMask(
        fromNormalizedBoxes normalizedBoxes: [CGRect],
        in extent: CGRect,
        expansion: CGFloat,
        blurRadius: Double
    ) -> CIImage? {
        guard !normalizedBoxes.isEmpty,
              let black = CIFilter(name: "CIConstantColorGenerator", parameters: [
                  kCIInputColorKey: CIColor(red: 0, green: 0, blue: 0, alpha: 1)
              ])?.outputImage?.cropped(to: extent),
              let white = CIFilter(name: "CIConstantColorGenerator", parameters: [
                  kCIInputColorKey: CIColor(red: 1, green: 1, blue: 1, alpha: 1)
              ])?.outputImage else {
            return nil
        }

        var mask = black
        for normalized in normalizedBoxes {
            let converted = normalizedRectToImageRect(normalized, extent: extent)
                .insetBy(dx: -expansion, dy: -expansion)
                .intersection(extent)
            guard converted.width > 2, converted.height > 2 else {
                continue
            }

            let region = white
                .cropped(to: converted)
                .clampedToExtent()
                .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: blurRadius])
                .cropped(to: extent)

            mask = region.composited(over: mask)
        }

        return mask
    }

    private func normalizedRectToImageRect(_ normalized: CGRect, extent: CGRect) -> CGRect {
        CGRect(
            x: extent.origin.x + normalized.origin.x * extent.width,
            y: extent.origin.y + normalized.origin.y * extent.height,
            width: normalized.width * extent.width,
            height: normalized.height * extent.height
        )
    }

    private func applyVignette(_ vignette: Double, to image: CIImage) -> CIImage {
        let amount = min(0.9, max(0.0, vignette))
        guard amount > 0.001 else {
            return image
        }

        return image.applyingFilter("CIVignette", parameters: [
            kCIInputIntensityKey: amount,
            kCIInputRadiusKey: 1.5
        ])
    }

    private func applyFade(_ fade: Double, to image: CIImage) -> CIImage {
        let amount = min(0.6, max(0.0, fade))
        guard amount > 0.001 else {
            return image
        }

        return image.applyingFilter("CIToneCurve", parameters: [
            "inputPoint0": CIVector(x: 0.0, y: 0.02 + amount * 0.20),
            "inputPoint1": CIVector(x: 0.25, y: 0.24 + amount * 0.05),
            "inputPoint2": CIVector(x: 0.5, y: 0.5),
            "inputPoint3": CIVector(x: 0.75, y: 0.76 - amount * 0.03),
            "inputPoint4": CIVector(x: 1.0, y: 0.98 - amount * 0.06)
        ])
    }

    private func applyGrain(_ grain: Double, to image: CIImage) -> CIImage {
        let amount = min(1.0, max(0.0, grain))
        guard amount > 0.001,
              let noise = CIFilter(name: "CIRandomGenerator")?.outputImage?.cropped(to: image.extent) else {
            return image
        }

        let monochrome = noise.applyingFilter("CIColorControls", parameters: [
            kCIInputSaturationKey: 0.0,
            kCIInputContrastKey: 1.0,
            kCIInputBrightnessKey: 0.0
        ])

        let alpha = min(0.20, amount * 0.22)
        let tinted = monochrome.applyingFilter("CIColorMatrix", parameters: [
            "inputRVector": CIVector(x: 1, y: 0, z: 0, w: 0),
            "inputGVector": CIVector(x: 0, y: 1, z: 0, w: 0),
            "inputBVector": CIVector(x: 0, y: 0, z: 1, w: 0),
            "inputAVector": CIVector(x: 0, y: 0, z: 0, w: alpha)
        ])

        return tinted.composited(over: image)
    }

    private func blend(_ base: CIImage, with overlay: CIImage, alpha: Double) -> CIImage {
        let clampedAlpha = min(1.0, max(0.0, alpha))
        guard clampedAlpha > 0.001 else {
            return base
        }

        let adjustedOverlay = overlay.applyingFilter("CIColorMatrix", parameters: [
            "inputRVector": CIVector(x: 1, y: 0, z: 0, w: 0),
            "inputGVector": CIVector(x: 0, y: 1, z: 0, w: 0),
            "inputBVector": CIVector(x: 0, y: 0, z: 1, w: 0),
            "inputAVector": CIVector(x: 0, y: 0, z: 0, w: clampedAlpha)
        ])

        return adjustedOverlay.composited(over: base)
    }

    private func applyTintOverlay(
        _ image: CIImage,
        red: Double,
        green: Double,
        blue: Double,
        alpha: Double
    ) -> CIImage {
        guard alpha > 0.001,
              let tint = CIFilter(name: "CIConstantColorGenerator", parameters: [
                  kCIInputColorKey: CIColor(red: red, green: green, blue: blue, alpha: 1.0)
              ])?.outputImage?.cropped(to: image.extent) else {
            return image
        }

        return blend(image, with: tint, alpha: alpha)
    }

    private func hslCacheKey(_ hsl: HSLSettings) -> String {
        let parts = HSLColorChannel.allCases.flatMap { channel -> [String] in
            let values = hsl.settings(for: channel)
            return [
                String(format: "%.3f", values.hue),
                String(format: "%.3f", values.saturation),
                String(format: "%.3f", values.luminance)
            ]
        }
        return parts.joined(separator: "|")
    }

    private func makeHSLColorCubeData(hsl: HSLSettings, dimension: Int) -> Data {
        let cubeCount = dimension * dimension * dimension
        var cubeData = [Float](repeating: 0, count: cubeCount * 4)
        var offset = 0

        for blue in 0..<dimension {
            let b = Double(blue) / Double(dimension - 1)
            for green in 0..<dimension {
                let g = Double(green) / Double(dimension - 1)
                for red in 0..<dimension {
                    let r = Double(red) / Double(dimension - 1)
                    var hsv = rgbToHSV(r: r, g: g, b: b)
                    hsv = applyHSLAdjustments(hsv, settings: hsl)
                    let rgb = hsvToRGB(h: hsv.h, s: hsv.s, v: hsv.v)

                    cubeData[offset] = Float(clamp01(rgb.r))
                    cubeData[offset + 1] = Float(clamp01(rgb.g))
                    cubeData[offset + 2] = Float(clamp01(rgb.b))
                    cubeData[offset + 3] = 1.0
                    offset += 4
                }
            }
        }

        return cubeData.withUnsafeBufferPointer { Data(buffer: $0) }
    }

    private func applyHSLAdjustments(_ hsv: HSVColor, settings: HSLSettings) -> HSVColor {
        let descriptors: [(center: Double, values: HSLChannelSettings)] = [
            (0.0, settings.red),
            (30.0, settings.orange),
            (60.0, settings.yellow),
            (120.0, settings.green),
            (180.0, settings.aqua),
            (240.0, settings.blue),
            (270.0, settings.purple),
            (300.0, settings.magenta)
        ]

        let hueDegrees = hsv.h * 360.0
        let influenceWidth = 34.0

        var totalWeight = 0.0
        var hueShift = 0.0
        var satShift = 0.0
        var lumShift = 0.0

        for descriptor in descriptors {
            let distance = circularDistanceDegrees(hueDegrees, descriptor.center)
            guard distance < influenceWidth else {
                continue
            }

            let weight = 1.0 - (distance / influenceWidth)
            totalWeight += weight
            hueShift += descriptor.values.hue * weight
            satShift += descriptor.values.saturation * weight
            lumShift += descriptor.values.luminance * weight
        }

        guard totalWeight > 0.0001 else {
            return hsv
        }

        let normalizedHueShift = (hueShift / totalWeight) * 34.0
        let normalizedSatShift = (satShift / totalWeight) * 0.62
        let normalizedLumShift = (lumShift / totalWeight) * 0.30

        let adjustedHue = wrapUnit(hsv.h + (normalizedHueShift / 360.0))
        let adjustedSat = clamp01(hsv.s * (1.0 + normalizedSatShift))
        let adjustedValue = clamp01(hsv.v + normalizedLumShift)

        return HSVColor(h: adjustedHue, s: adjustedSat, v: adjustedValue)
    }

    private func rgbToHSV(r: Double, g: Double, b: Double) -> HSVColor {
        let maxValue = max(r, g, b)
        let minValue = min(r, g, b)
        let delta = maxValue - minValue

        var hue = 0.0
        if delta > 0.00001 {
            if maxValue == r {
                hue = ((g - b) / delta).truncatingRemainder(dividingBy: 6.0)
            } else if maxValue == g {
                hue = ((b - r) / delta) + 2.0
            } else {
                hue = ((r - g) / delta) + 4.0
            }
            hue /= 6.0
            if hue < 0 {
                hue += 1.0
            }
        }

        let saturation = maxValue <= 0.00001 ? 0.0 : (delta / maxValue)
        return HSVColor(h: hue, s: saturation, v: maxValue)
    }

    private func hsvToRGB(h: Double, s: Double, v: Double) -> RGBColor {
        if s <= 0.00001 {
            return RGBColor(r: v, g: v, b: v)
        }

        let wrappedHue = wrapUnit(h) * 6.0
        let segment = floor(wrappedHue)
        let fraction = wrappedHue - segment

        let p = v * (1.0 - s)
        let q = v * (1.0 - (s * fraction))
        let t = v * (1.0 - (s * (1.0 - fraction)))

        switch Int(segment) % 6 {
        case 0:
            return RGBColor(r: v, g: t, b: p)
        case 1:
            return RGBColor(r: q, g: v, b: p)
        case 2:
            return RGBColor(r: p, g: v, b: t)
        case 3:
            return RGBColor(r: p, g: q, b: v)
        case 4:
            return RGBColor(r: t, g: p, b: v)
        default:
            return RGBColor(r: v, g: p, b: q)
        }
    }

    private func circularDistanceDegrees(_ a: Double, _ b: Double) -> Double {
        let direct = abs(a - b)
        return min(direct, 360.0 - direct)
    }

    private func wrapUnit(_ value: Double) -> Double {
        var wrapped = value.truncatingRemainder(dividingBy: 1.0)
        if wrapped < 0 {
            wrapped += 1.0
        }
        return wrapped
    }

    private func clamp01(_ value: Double) -> Double {
        min(1.0, max(0.0, value))
    }

    private struct HSVColor {
        var h: Double
        var s: Double
        var v: Double
    }

    private struct RGBColor {
        var r: Double
        var g: Double
        var b: Double
    }

    private struct ImageMetrics {
        var luminance: Double
        var saturation: Double
        var temperature: Double
    }

    private func analyzeImage(_ image: CIImage) -> ImageMetrics? {
        let extent = image.extent.integral
        guard !extent.isEmpty else {
            return nil
        }

        let averaged = image.applyingFilter("CIAreaAverage", parameters: [
            kCIInputExtentKey: CIVector(cgRect: extent)
        ])

        var pixel = [UInt8](repeating: 0, count: 4)
        context.render(
            averaged,
            toBitmap: &pixel,
            rowBytes: 4,
            bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
            format: .RGBA8,
            colorSpace: CGColorSpaceCreateDeviceRGB()
        )

        let r = Double(pixel[0]) / 255.0
        let g = Double(pixel[1]) / 255.0
        let b = Double(pixel[2]) / 255.0

        let maxChannel = max(r, g, b)
        let minChannel = min(r, g, b)
        let saturation = maxChannel <= 0.0001 ? 0.0 : (maxChannel - minChannel) / maxChannel
        let luminance = (0.2126 * r) + (0.7152 * g) + (0.0722 * b)
        let temperature = r - b

        return ImageMetrics(
            luminance: luminance,
            saturation: saturation,
            temperature: temperature
        )
    }
}
