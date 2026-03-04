import SwiftUI

struct DrawingCanvasView: View {
    let strokes: [Stroke]
    let texts: [TextElement]
    let shapes: [ShapeElement]

    var tool: DrawTool
    var drawColor: Color
    var lineWidth: Double
    var enabled: Bool

    let onCommitStroke: ([StrokePoint]) -> Void

    @State private var activePoints: [CGPoint] = []

    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                drawShapes(in: &context, size: size)
                drawStrokes(in: &context, size: size)
                drawTexts(in: &context, size: size)
                drawActiveStroke(in: &context)
            }
            .contentShape(Rectangle())
            .compositingGroup()
            .gesture(drawingGesture(size: geometry.size))
            .allowsHitTesting(enabled && tool.isStrokeTool)
        }
    }

    private func drawingGesture(size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .local)
            .onChanged { value in
                guard enabled, tool.isStrokeTool else { return }

                let x = min(max(0, value.location.x), size.width)
                let y = min(max(0, value.location.y), size.height)
                activePoints.append(CGPoint(x: x, y: y))
            }
            .onEnded { _ in
                guard enabled, tool.isStrokeTool, !activePoints.isEmpty else {
                    activePoints.removeAll()
                    return
                }

                let normalized = activePoints.map {
                    StrokePoint(
                        x: max(0.0, min(1.0, $0.x / max(1.0, size.width))),
                        y: max(0.0, min(1.0, $0.y / max(1.0, size.height)))
                    )
                }

                onCommitStroke(normalized)
                activePoints.removeAll()
            }
    }

    private func drawShapes(in context: inout GraphicsContext, size: CGSize) {
        for shape in shapes {
            let rect = CGRect(
                x: shape.x * size.width,
                y: shape.y * size.height,
                width: shape.width * size.width,
                height: shape.height * size.height
            )
            let path: Path
            switch shape.kind {
            case .rectangle:
                path = Path(rect)
            case .ellipse:
                path = Path(ellipseIn: rect)
            }

            let color = Color(hex: shape.strokeHex) ?? .white
            context.stroke(path, with: .color(color), lineWidth: shape.lineWidth)
        }
    }

    private func drawStrokes(in context: inout GraphicsContext, size: CGSize) {
        for stroke in strokes {
            let color = Color(hex: stroke.colorHex) ?? .white
            var path = Path()

            let points = stroke.points.map {
                CGPoint(x: $0.x * size.width, y: $0.y * size.height)
            }

            guard let first = points.first else { continue }

            if points.count == 1 {
                let dotRect = CGRect(
                    x: first.x - stroke.lineWidth * 0.5,
                    y: first.y - stroke.lineWidth * 0.5,
                    width: stroke.lineWidth,
                    height: stroke.lineWidth
                )
                path.addEllipse(in: dotRect)
                if stroke.tool == .eraser {
                    context.blendMode = .destinationOut
                    context.fill(path, with: .color(.black))
                    context.blendMode = .normal
                } else {
                    context.fill(path, with: .color(color))
                }
                continue
            }

            path.move(to: first)
            for point in points.dropFirst() {
                path.addLine(to: point)
            }

            if stroke.tool == .eraser {
                context.blendMode = .destinationOut
                context.stroke(path, with: .color(.black), lineWidth: stroke.lineWidth)
                context.blendMode = .normal
            } else {
                context.stroke(path, with: .color(color), lineWidth: stroke.lineWidth)
            }
        }
    }

    private func drawTexts(in context: inout GraphicsContext, size: CGSize) {
        for text in texts {
            let color = Color(hex: text.colorHex) ?? .white
            let x = text.x * size.width
            let y = text.y * size.height
            let content = Text(text.text)
                .font(.system(size: text.fontSize, weight: .bold, design: .rounded))
                .foregroundStyle(color)

            context.draw(content, at: CGPoint(x: x, y: y), anchor: .topLeading)
        }
    }

    private func drawActiveStroke(in context: inout GraphicsContext) {
        guard !activePoints.isEmpty else {
            return
        }

        if activePoints.count == 1 {
            let dot = CGRect(
                x: activePoints[0].x - lineWidth * 0.5,
                y: activePoints[0].y - lineWidth * 0.5,
                width: lineWidth,
                height: lineWidth
            )
            var path = Path()
            path.addEllipse(in: dot)
            if tool == .eraser {
                context.blendMode = .destinationOut
                context.fill(path, with: .color(.black))
                context.blendMode = .normal
            } else {
                context.fill(path, with: .color(drawColor))
            }
            return
        }

        var path = Path()
        path.move(to: activePoints[0])
        for point in activePoints.dropFirst() {
            path.addLine(to: point)
        }

        if tool == .eraser {
            context.blendMode = .destinationOut
            context.stroke(path, with: .color(.black), lineWidth: lineWidth)
            context.blendMode = .normal
        } else {
            context.stroke(path, with: .color(drawColor), lineWidth: lineWidth)
        }
    }
}
