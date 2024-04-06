//
//  PhotoView.swift
//  Mistal
//
//  Created by Alaap Joshi on 4/6/24.
//
import SwiftUI
import FirebaseStorage

// Model to hold image data
struct ImageData: Identifiable {
    let id = UUID()
    let url: String
}

struct PhotosView: View {
    @State private var imageDatas: [ImageData] = []
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack {
                    ForEach(imageDatas) { imageData in
                        NavigationLink(destination: DisplayImageView(imageURL: imageData.url)) {
                            AsyncImage(url: URL(string: imageData.url)) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .padding()
                            } placeholder: {
                                ProgressView()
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
    
    // Function to fetch image URLs from Firebase Storage
    func fetchImageURLs() {
        let storageRef = Storage.storage().reference().child("images")
        
        storageRef.listAll { (result, error) in
            if let error = error {
                print("Error fetching image URLs: \(error.localizedDescription)")
                return
            }
            
            if let items = result?.items {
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
            } else {
                print("No items found in storage")
            }
        }
    }

}

struct DisplayImageView: View {
    var imageURL: String
    
    var body: some View {
        VStack {
            Text("Uploaded Image")
                .font(.title)
                .padding()
            
            AsyncImage(url: URL(string: imageURL)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding()
            } placeholder: {
                ProgressView()
            }
        }
    }
}
