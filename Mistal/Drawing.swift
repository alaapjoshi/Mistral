import FirebaseStorage
import SwiftUI
import UIKit

private struct Stroke {
  var points: [CGPoint]
  let color: Color
}

private struct DrawingCanvas: View {
  @Binding var strokes: [Stroke]
  let selectedColor: Color
  let brushSize: CGFloat
  let isErasing: Bool

  var body: some View {
    Canvas { context, _ in
      for stroke in strokes {
        var path = Path()
        path.addLines(stroke.points)
        let style = StrokeStyle(lineWidth: brushSize, lineCap: .round, lineJoin: .round)
        context.stroke(path, with: .color(stroke.color), style: style)
      }
    }
    .background(Theme.canvas)
    .clipShape(RoundedRectangle(cornerRadius: Theme.radius))
    .gesture(
      DragGesture(minimumDistance: 0).onChanged { value in
        if value.translation == .zero {
          let color = isErasing ? Theme.canvas : selectedColor
          strokes.append(Stroke(points: [value.location], color: color))
        } else if let index = strokes.indices.last {
          strokes[index].points.append(value.location)
        }
      }
    )
  }
}

struct DrawingView: View {
  @State private var strokes: [Stroke] = []
  @State private var selectedColor = Color.orange
  @State private var brushSize: CGFloat = 5
  @State private var isErasing = false

  var body: some View {
    VStack(spacing: Theme.inset) {
      DrawingCanvas(
        strokes: $strokes,
        selectedColor: selectedColor,
        brushSize: brushSize,
        isErasing: isErasing
      )
      .frame(maxHeight: 300)

      HStack(spacing: Theme.inset) {
        Image(systemName: "eyedropper.full")
          .foregroundStyle(.secondary)
          .padding(Theme.compactInset)
          .accessibilityHidden(true)

        Button {
          isErasing.toggle()
        } label: {
          Label("Eraser", systemImage: isErasing ? "delete.left.fill" : "delete.left")
            .padding(Theme.compactInset)
        }
        .accessibilityValue(isErasing ? "On" : "Off")

        Button(action: uploadDrawing) {
          Label("Save drawing", systemImage: "square.and.arrow.down")
            .padding(Theme.compactInset)
        }
      }
      .labelStyle(.iconOnly)
      .font(.title2)
      .padding(Theme.compactInset)
      .background(Theme.roundedSurface())

      ColorPicker("Color", selection: $selectedColor)
      Text("Size")
      Slider(value: $brushSize, in: 1...20, step: 1)
    }
    .padding(Theme.inset)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Theme.background.ignoresSafeArea())
  }

  private func uploadDrawing() {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .filter { $0.activationState == .foregroundActive }
      .compactMap(\.keyWindow)
      .first
    guard let view = window?.rootViewController?.view else { return }
    let image = UIGraphicsImageRenderer(size: view.bounds.size).image { _ in
      view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    guard let data = image.jpegData(compressionQuality: 0.8) else { return }
    _ = GalleryStorage.images.child("\(UUID().uuidString).jpg").putData(data, metadata: nil)
  }
}
