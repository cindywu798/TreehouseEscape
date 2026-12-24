import SwiftUI
#if canImport(PencilKit)
import PencilKit
#endif

enum CrayonColor: String, CaseIterable, Identifiable {
    case sky, coral, leaf, sunny, grape, cocoa

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .sky:   return StorybookTheme.skyBlue
        case .coral: return StorybookTheme.berryPink
        case .leaf:  return StorybookTheme.leafGreen
        case .sunny: return StorybookTheme.sunnyOrange
        case .grape: return StorybookTheme.grapePurple
        case .cocoa: return StorybookTheme.cocoaInk
        }
    }

    #if canImport(UIKit)
    var uiColor: UIColor {
        switch self {
        case .sky:   return UIColor(red: 0.24, green: 0.62, blue: 0.95, alpha: 1)
        case .coral: return UIColor(red: 0.93, green: 0.36, blue: 0.56, alpha: 1)
        case .leaf:  return UIColor(red: 0.22, green: 0.70, blue: 0.44, alpha: 1)
        case .sunny: return UIColor(red: 0.97, green: 0.50, blue: 0.20, alpha: 1)
        case .grape: return UIColor(red: 0.56, green: 0.36, blue: 0.88, alpha: 1)
        case .cocoa: return UIColor(red: 0.24, green: 0.16, blue: 0.11, alpha: 1)
        }
    }
    #endif
}

#if canImport(PencilKit) && canImport(UIKit)
struct KidsPKCanvas: UIViewRepresentable {
    @Binding var drawing: PKDrawing
    var crayon: CrayonColor
    var isEraser: Bool

    func makeUIView(context: Context) -> PKCanvasView {
        let v = PKCanvasView()
        v.backgroundColor = .clear
        v.isOpaque = false
        v.drawingPolicy = .anyInput
        v.drawing = drawing
        v.delegate = context.coordinator
        apply(v)
        return v
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        if uiView.drawing.dataRepresentation() != drawing.dataRepresentation() {
            uiView.drawing = drawing
        }
        apply(uiView)
    }

    private func apply(_ canvas: PKCanvasView) {
        if isEraser {
            canvas.tool = PKEraserTool(.vector)
        } else {
            canvas.tool = PKInkingTool(.marker, color: crayon.uiColor, width: 6.5)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(drawing: $drawing) }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        @Binding var drawing: PKDrawing
        init(drawing: Binding<PKDrawing>) { self._drawing = drawing }
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            DispatchQueue.main.async { self.drawing = canvasView.drawing }
        }
    }
}
#endif

struct CrayonSketchpadView: View {
    @EnvironmentObject var store: TreehouseStore
    #if canImport(PencilKit)
    @Binding var drawing: PKDrawing
    #endif

    @State private var selectedCrayon: CrayonColor = .sky
    @State private var isEraser = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Text("🖍️").font(.system(size: 20))
                Text(store.t("Doodle & Math Pad", "彩色画板 & 算草纸"))
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(StorybookTheme.cocoaInk)
                Spacer()
                Button {
                    store.showSketchpad = false
                    KidsHaptics.shared.pop()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(StorybookTheme.berryPink)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(StorybookTheme.creamCanvas)

            HStack(spacing: 9) {
                ForEach(CrayonColor.allCases) { c in
                    Button {
                        selectedCrayon = c
                        isEraser = false
                        KidsHaptics.shared.pop()
                    } label: {
                        Circle()
                            .fill(c.color)
                            .frame(width: 26, height: 26)
                            .overlay(
                                Circle().strokeBorder(
                                    !isEraser && selectedCrayon == c ? StorybookTheme.cocoaInk : Color.white,
                                    lineWidth: !isEraser && selectedCrayon == c ? 3 : 1.5
                                )
                            )
                    }
                }

                Spacer()

                Button {
                    isEraser.toggle()
                    KidsHaptics.shared.pop()
                } label: {
                    Image(systemName: "eraser.fill")
                        .font(.system(size: 15))
                        .foregroundColor(isEraser ? .white : StorybookTheme.cocoaInk)
                        .padding(8)
                        .background(Circle().fill(isEraser ? StorybookTheme.berryPink : Color.white))
                }

                Button {
                    #if canImport(PencilKit)
                    drawing = PKDrawing()
                    #endif
                    KidsHaptics.shared.pop()
                    MarimbaSoundEngine.shared.playWoodPop()
                } label: {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 14))
                        .foregroundColor(StorybookTheme.berryPink)
                        .padding(8)
                        .background(Circle().fill(Color.white))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(StorybookTheme.honeyGold.opacity(0.28))

            ZStack(alignment: .topLeading) {
                Color.white

                Canvas { ctx, size in
                    var x: CGFloat = 24
                    while x < size.width - 12 {
                        var y: CGFloat = 24
                        while y < size.height - 12 {
                            ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 3, height: 3)), with: .color(StorybookTheme.skyBlue.opacity(0.24)))
                            y += 24
                        }
                        x += 24
                    }
                }

                Text(store.t("Draw clues or do math with Apple Pencil or finger!", "用 Apple Pencil 或手指在这里画画、做加法吧！"))
                    .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                    .foregroundColor(StorybookTheme.softCocoa.opacity(0.45))
                    .padding(10)
                    .allowsHitTesting(false)

                #if canImport(PencilKit) && canImport(UIKit)
                KidsPKCanvas(drawing: $drawing, crayon: selectedCrayon, isEraser: isEraser)
                #endif
            }
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(StorybookTheme.skyBlue.opacity(0.45), lineWidth: 2))
            .padding(10)
            .background(StorybookTheme.creamCanvas)
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(StorybookTheme.honeyGold, lineWidth: 3.5))
        .shadow(color: .black.opacity(0.22), radius: 18, x: -4, y: 6)
    }
}
