//
//  StyleTranfer.swift
//  Mistal
//
//  Created by Alaap Joshi on 4/6/24.
//

import SwiftUI
import AVFoundation
import CoreML
import Vision
import UIKit
import CoreVideo

struct ContentView2: View {
    @State private var isShowingImagePicker = false
    @State private var capturedImage: UIImage?
    @State private var stylizedImage: UIImage?
    let model = try! fast_neural_style_mosaic(configuration: MLModelConfiguration()).model

    var body: some View {
        VStack {
            if let capturedImage = capturedImage {
                Image(uiImage: capturedImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding()

                Button("Stylize") {
                    stylizeImage()
                }
                .padding()
            } else {
                Button("Take Picture") {
                    isShowingImagePicker.toggle()
                }
                .padding()
            }

            if let stylizedImage = stylizedImage {
                Image(uiImage: stylizedImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding()
            }
        }
        .sheet(isPresented: $isShowingImagePicker) {
            ImagePicker(image: self.$capturedImage)
        }
    }

    func stylizeImage() {
        guard let image = capturedImage else { return }

        if let ciImage = CIImage(image: image) {
            let vnModel = try! VNCoreMLModel(for: model)
            let request = VNCoreMLRequest(model: vnModel) { request, error in
                guard let results = request.results as? [VNPixelBufferObservation],
                      let firstResult = results.first else {
                    return
                }

                let pixelBuffer = firstResult.pixelBuffer
                if let cgImage = CGImage.create(pixelBuffer: pixelBuffer, orientation: image.imageOrientation) {
                    self.stylizedImage = UIImage(cgImage: cgImage)
                }
                // Set capturedImage to nil after processing to prevent original photo from displaying
                self.capturedImage = nil
            }
            let handler = VNImageRequestHandler(ciImage: ciImage, options: [:])
            try! handler.perform([request])
        }
    }

}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker

        init(parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }

            picker.dismiss(animated: true)
        }
    }

    func makeCoordinator() -> Coordinator {
        return Coordinator(parent: self)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {

    }
}

extension CGImage {
    static func create(pixelBuffer: CVPixelBuffer, orientation: UIImage.Orientation) -> CGImage? {
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let context = CIContext()
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else {
            return nil
        }

        return cgImage
    }
}
