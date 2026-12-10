import CoreImage
import CoreML
import SwiftUI
import UIKit
import Vision

struct StyleTransferView: View {
  @State private var isShowingImagePicker = false
  @State private var capturedImage: UIImage?
  @State private var stylizedImage: UIImage?

  var body: some View {
    VStack(spacing: Theme.inset) {
      if let capturedImage {
        Image(uiImage: capturedImage)
          .resizable()
          .scaledToFit()

        Button("Stylize", action: stylizeImage)
      } else {
        Button("Take Picture") {
          isShowingImagePicker = UIImagePickerController.isSourceTypeAvailable(.camera)
        }
      }

      if let stylizedImage {
        Image(uiImage: stylizedImage)
          .resizable()
          .scaledToFit()
      }
    }
    .buttonStyle(.borderedProminent)
    .padding(Theme.inset)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Theme.background.ignoresSafeArea())
    .sheet(isPresented: $isShowingImagePicker) {
      ImagePicker(image: $capturedImage, sourceType: .camera)
    }
  }

  private func stylizeImage() {
    guard let capturedImage,
          let input = CIImage(image: capturedImage),
          let model = try? fast_neural_style_mosaic(configuration: MLModelConfiguration()),
          let visionModel = try? VNCoreMLModel(for: model.model) else { return }

    let request = VNCoreMLRequest(model: visionModel)
    let handler = VNImageRequestHandler(ciImage: input, options: [:])
    guard (try? handler.perform([request])) != nil,
          let result = request.results?.first as? VNPixelBufferObservation else { return }

    let output = CIImage(cvPixelBuffer: result.pixelBuffer)
    if let image = CIContext().createCGImage(output, from: output.extent) {
      stylizedImage = UIImage(cgImage: image)
    }
    self.capturedImage = nil
  }
}
