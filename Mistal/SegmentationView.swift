import BackgroundRemoval
import CoreImage
import CoreImage.CIFilterBuiltins
import SwiftUI
import UIKit

struct SegmentationView: View {
  @State private var selectedImage: UIImage?
  @State private var outputImage: UIImage?
  @State private var isShowingImagePicker = false
  @State private var errorMessage: String?

  var body: some View {
    VStack(spacing: Theme.inset) {
      if let outputImage {
        Image(uiImage: outputImage)
          .resizable()
          .scaledToFit()
      } else {
        Text(errorMessage ?? "No image selected")
          .foregroundStyle(.secondary)
      }

      Button("Select Image") {
        isShowingImagePicker = true
      }
      .buttonStyle(.borderedProminent)
    }
    .padding(Theme.inset)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Theme.background.ignoresSafeArea())
    .sheet(isPresented: $isShowingImagePicker, onDismiss: processImage) {
      ImagePicker(image: $selectedImage, sourceType: .photoLibrary)
    }
  }

  private func processImage() {
    guard let selectedImage else { return }
    do {
      let foreground = try BackgroundRemoval().removeBackground(image: selectedImage)
      outputImage = whitenForeground(foreground)
    } catch {
      errorMessage = "Error: \(error.localizedDescription)"
    }
  }

  private func whitenForeground(_ image: UIImage) -> UIImage {
    guard let input = CIImage(image: image) else { return image }
    let filter = CIFilter.colorControls()
    filter.inputImage = input
    filter.saturation = 0
    filter.brightness = 1

    guard let output = filter.outputImage,
          let rendered = CIContext().createCGImage(output, from: output.extent) else { return image }
    return UIImage(cgImage: rendered)
  }
}
