import SwiftUI
import PencilKit

/// True native Apple PencilKit canvas (120Hz ProMotion, ~9ms latency, hardware Palm Rejection,
/// native Ballpoint / Fountain / Monoline / Marker / Crayon / Lasso / Pixel & Object Eraser / Ruler).
struct PencilCanvasView: UIViewRepresentable {
    let pageId: UUID
    @Binding var drawingData: Data
    var pencilOnly: Bool
    var isDrawingEnabled: Bool
    var showToolPicker: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.delegate = context.coordinator
        canvas.isScrollEnabled = false
        canvas.drawingPolicy = pencilOnly ? .pencilOnly : .anyInput
        canvas.overrideUserInterfaceStyle = .light
        canvas.isUserInteractionEnabled = isDrawingEnabled

        if let drawing = try? PKDrawing(data: drawingData) {
            canvas.drawing = drawing
        }

        context.coordinator.loadedPageId = pageId
        context.coordinator.attachToolPicker(to: canvas, visible: showToolPicker && isDrawingEnabled)
        return canvas
    }

    func updateUIView(_ canvas: PKCanvasView, context: Context) {
        context.coordinator.parent = self
        canvas.drawingPolicy = pencilOnly ? .pencilOnly : .anyInput
        canvas.isUserInteractionEnabled = isDrawingEnabled

        if context.coordinator.loadedPageId != pageId {
            context.coordinator.isProgrammaticUpdate = true
            context.coordinator.loadedPageId = pageId
            if let drawing = try? PKDrawing(data: drawingData) {
                canvas.drawing = drawing
            } else {
                canvas.drawing = PKDrawing()
            }
            context.coordinator.isProgrammaticUpdate = false
        }

        context.coordinator.setToolPickerVisible(showToolPicker && isDrawingEnabled, for: canvas)
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: PencilCanvasView
        var loadedPageId: UUID?
        var isProgrammaticUpdate = false
        let toolPicker = PKToolPicker()

        init(_ parent: PencilCanvasView) {
            self.parent = parent
        }

        func attachToolPicker(to canvas: PKCanvasView, visible: Bool) {
            toolPicker.addObserver(canvas)
            setToolPickerVisible(visible, for: canvas)
        }

        func setToolPickerVisible(_ visible: Bool, for canvas: PKCanvasView) {
            toolPicker.setVisible(visible, forFirstResponder: canvas)
            if visible {
                DispatchQueue.main.async {
                    if !canvas.isFirstResponder {
                        canvas.becomeFirstResponder()
                    }
                }
            }
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            guard !isProgrammaticUpdate else { return }
            let newData = canvasView.drawing.dataRepresentation()
            DispatchQueue.main.async {
                self.parent.drawingData = newData
            }
        }
    }
}
