import FirebaseStorage

enum GalleryStorage {
  static var images: StorageReference {
    Storage.storage().reference().child("images")
  }
}
