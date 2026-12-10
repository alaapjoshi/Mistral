import SwiftUI

struct ContentView: View {
  var body: some View {
    TabView {
      PhotosView()
        .tabItem { Label("Photo viewing", systemImage: "photo") }

      DrawingView()
        .tabItem { Label("Art", systemImage: "pencil") }

      StyleTransferView()
        .tabItem { Label("Transfer", systemImage: "photo") }

      SegmentationView()
        .tabItem { Label("Photo viewing", systemImage: "photo") }
    }
    .tint(Theme.accent)
  }
}
