import SwiftUI
import FirebaseStorage

// Model to hold image data
struct ImageData: Identifiable {
    let id = UUID()
    let url: String
}

// Function to generate random author names
func generateRandomAuthorName() -> String {
    let authorNames = ["John Doe", "Jane Smith", "Alice Johnson", "Bob Williams", "Emily Brown"]
    return authorNames.randomElement() ?? "Unknown Author"
}

struct PhotosView: View {
    @State private var imageDatas: [ImageData] = []
    
    // Function to fetch image URLs from Firebase Storage
    func fetchImageURLs() {
        let storageRef = Storage.storage().reference().child("images")
        
        storageRef.listAll { (result, error) in
            if let error = error {
                print("Error fetching image URLs: \(error.localizedDescription)")
                return
            }
            
            guard let items = result?.items else {
                print("No items found in storage")
                return
            }
            
            for item in items {
                item.downloadURL { (url, error) in
                    if let error = error {
                        print("Error fetching download URL: \(error.localizedDescription)")
                        return
                    }
                    
                    if let url = url?.absoluteString {
                        DispatchQueue.main.async {
                            imageDatas.append(ImageData(url: url))
                        }
                    }
                }
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack {
                    ForEach(imageDatas) { imageData in
                        NavigationLink(destination: DisplayImageView(imageURL: imageData.url, author: generateRandomAuthorName())) {
                            VStack {
                                AsyncImage(url: URL(string: imageData.url)) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .clipped() // Ensure the image stays within its frame
                                        .background(Color.clear) // Clear background color
                                } placeholder: {
                                    ProgressView()
                                }
                                .overlay(Text(generateRandomAuthorName()).foregroundColor(.red).padding(8), alignment: .topLeading)
                                
                                // View and heart emojis with random numbers
                                HStack {
                                    Text("Views: \(Int.random(in: 100...100000)) ")
                                    Spacer()
                                    Text("❤️ \(Int.random(in: 1...100))")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Photos")
        }
        .onAppear {
            fetchImageURLs()
        }
    }
}

struct DisplayImageView: View {
    var imageURL: String
    var author: String
    
    var body: some View {
        VStack {
            Text("Uploaded Image")
                .font(.title)
                .padding()
            
            AsyncImage(url: URL(string: imageURL)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .clipped() // Ensure the image stays within its frame
                    .background(Color.clear) // Clear background color
            } placeholder: {
                ProgressView()
            }
            .overlay(Text(author).foregroundColor(.red).padding(8), alignment: .topLeading)
        }
    }
}

struct PhotosView_Previews: PreviewProvider {
    static var previews: some View {
        PhotosView()
    }
}
