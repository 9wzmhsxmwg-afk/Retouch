import SwiftUI
import UIKit

enum DrawingComposer {
    static func makeDrawingImage(
        targetSize: CGSize,
        strokes: [Stroke],
        texts: [TextElement],
        shapes: [ShapeElement]
    ) -> UIImage? {
        guard targetSize.width > 0, targetSize.height > 0 else {
            return nil
        }

        let format = UIGraphicsImageRendererFormat.default()
        format.opaque = false
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)

        return renderer.image { context in
            let cgContext = context.cgContext
            let rect = CGRect(origin: .zero, size: targetSize)
            cgContext.clear(rect)

            drawShapes(shapes, size: targetSize, in: cgContext)
            drawStrokes(strokes, size: targetSize, in: cgContext)
            drawTexts(texts, size: targetSize)
        }
    }

    private static func drawStrokes(_ strokes: [Stroke], size: CGSize, in context: CGContext) {
        for stroke in strokes {
            guard !stroke.points.isEmpty else {
                continue
            }

            let points = stroke.points.map {
                CGPoint(x: $0.x * size.width, y: $0.y * size.height)
            }

            context.saveGState()
            context.setLineWidth(CGFloat(stroke.lineWidth))
            context.setLineJoin(.round)
            context.setLineCap(stroke.tool == .pencil ? .butt : .round)

            if stroke.tool == .eraser {
                context.setBlendMode(.clear)
                context.setStrokeColor(UIColor.clear.cgColor)
            } else {
                let color = UIColor(hex: stroke.colorHex) ?? .white
                context.setBlendMode(.normal)
                context.setStrokeColor(color.cgColor)
            }

            if points.count == 1 {
                let radius = max(1.0, CGFloat(stroke.lineWidth) * 0.5)
                let dotRect = CGRect(
                    x: points[0].x - radius,
                    y: points[0].y - radius,
                    width: radius * 2,
                    height: radius * 2
                )
                context.fillEllipse(in: dotRect)
            } else {
                context.beginPath()
                context.addLines(between: points)
                context.strokePath()
            }
            context.restoreGState()
        }
    }

    private static func drawTexts(_ texts: [TextElement], size: CGSize) {
        for element in texts {
            let color = UIColor(hex: element.colorHex) ?? .white
            let attributes: [NSAttributedString.Key: Any] = [
                .foregroundColor: color,
                .font: UIFont.systemFont(ofSize: max(8, CGFloat(element.fontSize)), weight: .bold)
            ]

            let point = CGPoint(
                x: element.x * size.width,
                y: element.y * size.height
            )

            (element.text as NSString).draw(at: point, withAttributes: attributes)
        }
    }

    private static func drawShapes(_ shapes: [ShapeElement], size: CGSize, in context: CGContext) {
        for shape in shapes {
            let strokeColor = UIColor(hex: shape.strokeHex) ?? .white
            let rect = CGRect(
                x: shape.x * size.width,
                y: shape.y * size.height,
                width: shape.width * size.width,
                height: shape.height * size.height
            )

            context.saveGState()
            context.setLineWidth(CGFloat(shape.lineWidth))
            context.setStrokeColor(strokeColor.cgColor)

            switch shape.kind {
            case .rectangle:
                context.stroke(rect)
            case .ellipse:
                context.strokeEllipse(in: rect)
            }

            context.restoreGState()
        }
    }
}
