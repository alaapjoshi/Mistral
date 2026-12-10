import SwiftUI
import UIKit

struct ImagePicker: UIViewControllerRepresentable {
  @Binding var image: UIImage?
  let sourceType: UIImagePickerController.SourceType
  @Environment(\.dismiss) private var dismiss

  init(image: Binding<UIImage?>, sourceType: UIImagePickerController.SourceType) {
    _image = image
    self.sourceType = sourceType
  }

  func makeCoordinator() -> Coordinator {
    Coordinator(picker: self)
  }

  func makeUIViewController(context: Context) -> UIImagePickerController {
    let controller = UIImagePickerController()
    controller.delegate = context.coordinator
    controller.sourceType = sourceType
    return controller
  }

  func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

  final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
    private let picker: ImagePicker

    init(picker: ImagePicker) {
      self.picker = picker
    }

    func imagePickerController(
      _ controller: UIImagePickerController,
      didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
    ) {
      if let image = info[.originalImage] as? UIImage {
        picker.image = image
      }
      picker.dismiss()
    }

    func imagePickerControllerDidCancel(_ controller: UIImagePickerController) {
      picker.dismiss()
    }
  }
}
