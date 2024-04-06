//
//  Drawing.swift
//  Mistal
//
//  Created by Alaap Joshi on 4/6/24.

import SwiftUI
import BackgroundRemoval

struct ContentView6: View {
    @State private var image: UIImage?
    @State private var outputImage: UIImage?
    @State private var showingImagePicker = false
    @State private var errorMessage: String?

    var body: some View {
        VStack {
            if let image = outputImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .padding()
            } else {
                Text(errorMessage ?? "No image selected")
                    .padding()
            }

            Button("Select Image") {
                showingImagePicker.toggle()
            }
            .sheet(isPresented: $showingImagePicker, onDismiss: processImage) {
                ImagePicker2(image: $image)
            }
        }
    }

    func processImage() {
        guard let image = image else { return }

        // Initialize BackgroundRemoval instance
        let backgroundRemoval = BackgroundRemoval()

        // Remove background from the image
        do {
            // Get the output image with removed background
            let outputImage = try backgroundRemoval.removeBackground(image: image)

            // Apply white color filter to make the object white
            let processedImage = applyWhiteColorFilter(to: outputImage)

            // Set the processed image to outputImage
            self.outputImage = processedImage
        } catch {
            self.errorMessage = "Error: \(error.localizedDescription)"
            print("Error processing image: \(error.localizedDescription)")
        }
    }

    func applyWhiteColorFilter(to image: UIImage) -> UIImage {
        guard let ciImage = CIImage(image: image) else { return image }

        let filter = CIFilter(name: "CIColorControls")!
        filter.setValue(ciImage, forKey: kCIInputImageKey)
        filter.setValue(0.0, forKey: kCIInputSaturationKey)
        filter.setValue(1.0, forKey: kCIInputBrightnessKey)
        filter.setValue(1.0, forKey: kCIInputContrastKey)

        guard let outputCIImage = filter.outputImage else { return image }

        let context = CIContext(options: nil)
        if let outputCGImage = context.createCGImage(outputCIImage, from: outputCIImage.extent) {
            return UIImage(cgImage: outputCGImage)
        } else {
            return image
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView6()
    }
}

struct ImagePicker2: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.presentationMode) var presentationMode

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker2

        init(_ parent: ImagePicker2) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }

            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}
