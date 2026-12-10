import SwiftUI

private struct GalleryPhoto: Identifiable {
  let id = UUID()
  let url: URL
}

struct PhotosView: View {
  @State private var photos: [GalleryPhoto] = []

  var body: some View {
    NavigationView {
      ScrollView {
        LazyVStack(spacing: Theme.inset) {
          ForEach(photos) { photo in
            NavigationLink {
              PhotoDetailView(url: photo.url, author: randomAuthor())
            } label: {
              VStack(spacing: 0) {
                GalleryImage(url: photo.url, author: randomAuthor())

                HStack {
                  Text("Views: \(Int.random(in: 100...100_000))")
                  Spacer()
                  Text("❤️ \(Int.random(in: 1...100))")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(Theme.inset)
              }
              .background(Theme.roundedSurface())
            }
            .buttonStyle(.plain)
          }
        }
        .padding(Theme.inset)
      }
      .background(Theme.background.ignoresSafeArea())
      .navigationTitle("Photos")
    }
    .onAppear(perform: fetchPhotos)
  }

  private func fetchPhotos() {
    GalleryStorage.images.listAll { result, _ in
      guard let items = result?.items else { return }
      for item in items {
        item.downloadURL { url, _ in
          guard let url else { return }
          DispatchQueue.main.async {
            photos.append(GalleryPhoto(url: url))
          }
        }
      }
    }
  }

  private func randomAuthor() -> String {
    let names = ["John Doe", "Jane Smith", "Alice Johnson", "Bob Williams", "Emily Brown"]
    return names.randomElement() ?? "Unknown Author"
  }
}

private struct PhotoDetailView: View {
  let url: URL
  let author: String

  var body: some View {
    VStack(spacing: Theme.inset) {
      Text("Uploaded Image")
        .font(.title)
      GalleryImage(url: url, author: author)
    }
    .padding(Theme.inset)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Theme.background.ignoresSafeArea())
  }
}

private struct GalleryImage: View {
  let url: URL
  let author: String

  var body: some View {
    AsyncImage(url: url) { image in
      image.resizable().scaledToFit()
    } placeholder: {
      ProgressView()
    }
    .frame(maxWidth: .infinity)
    .clipShape(RoundedRectangle(cornerRadius: Theme.radius))
    .overlay(alignment: .topLeading) {
      Text(author)
        .font(.caption.weight(.semibold))
        .foregroundStyle(.primary)
        .padding(Theme.compactInset)
        .background(.regularMaterial, in: Capsule())
        .padding(Theme.compactInset)
    }
  }
}
