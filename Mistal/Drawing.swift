import SwiftUI
import UIKit
import FirebaseStorage

struct Line {
    var points: [CGPoint]
    var color: Color
}

struct DrawingCanvas: View {
    @Binding var lines: [Line]
    @Binding var selectedColor: Color
    @Binding var brushSize: CGFloat
    @Binding var eraserMode: Bool
    
    var body: some View {
        ZStack {
            Color.white
            Canvas { ctx, size in
                for line in lines {
                    var path = Path()
                    path.addLines(line.points)
                    
                    ctx.stroke(path, with: .color(line.color), style: StrokeStyle(lineWidth: eraserMode ? brushSize * 1 : brushSize, lineCap: .round, lineJoin: .round))
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .local)
                    .onChanged({ value in
                        let position = value.location
                        
                        if value.translation == .zero {
                            lines.append(Line(points: [position], color: eraserMode ? .white : selectedColor))
                        } else {
                            guard let lastIdx = lines.indices.last else {
                                return
                            }
                            
                            lines[lastIdx].points.append(position)
                        }
                    })
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct CanvasDrawingExample: View {
    @State private var lines: [Line] = []
    @State private var selectedColor = Color.orange
    @State private var brushSize: CGFloat = 5
    @State private var eraserMode = false
    
    var body: some View {
        VStack {
            DrawingCanvas(lines: $lines, selectedColor: $selectedColor, brushSize: $brushSize, eraserMode: $eraserMode)
                .frame(maxHeight: 300) // Adjust the height of the canvas
            
            HStack {
                Button(action: {
                    // Eyedropper functionality
                }) {
                    Image(systemName: "eyedropper.full")
                        .font(.system(size: 30))
                        .padding()
                }
                
                Button(action: {
                    // Eraser functionality
                    eraserMode.toggle()
                }) {
                    Image(systemName: "delete.left")
                        .foregroundColor(.pink)
                        .font(.system(size: 30))
                        .padding()
                }
                
                Button(action: {
                    // Save functionality
                    sendDrawing()
                }) {
                    Image(systemName: "square.and.arrow.down")
                        .font(.system(size: 30))
                        .padding()
                }
                
            }
            
            ColorPicker("Color", selection: $selectedColor)
                .font(.system(size: 20))
                .padding()
            Text("Size")
                .font(.system(size: 20))
            Slider(value: $brushSize, in: 1...20, step: 1)
                .padding(.horizontal)
        }
    }
    
    func sendDrawing() {
        guard let view = UIApplication.shared.windows.first?.rootViewController?.view else {
            return
        }
        
        let drawingImage = takeScreenshot(of: view)
        
        // Create a unique filename for the image
        let imageName = "\(UUID().uuidString).jpg"
        
        // Reference to the Firebase Storage root
        let storageRef = Storage.storage().reference()
        
        // Reference to the image file
        let imageRef = storageRef.child("images/\(imageName)")
        
        // Convert image to data
        if let imageData = drawingImage.jpegData(compressionQuality: 0.8) {
            // Upload the image data to Firebase Storage
            imageRef.putData(imageData, metadata: nil) { metadata, error in
                guard let _ = metadata else {
                    // Error uploading image
                    print("Error uploading image: \(error?.localizedDescription ?? "Unknown error")")
                    return
                }
                
                // Image uploaded successfully
                print("Image uploaded to Firebase Storage")
                
                // Optionally, you can get the download URL of the uploaded image
                imageRef.downloadURL { url, error in
                    guard let downloadURL = url else {
                        // Error getting download URL
                        print("Error getting download URL: \(error?.localizedDescription ?? "Unknown error")")
                        return
                    }
                    
                    // Use downloadURL to do whatever you want, like sharing the link or saving it in a database
                    print("Download URL: \(downloadURL)")
                }
            }
        }
    }
    
    func takeScreenshot(of view: UIView) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: view.bounds.size)
        let image = renderer.image { ctx in
            view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
        }
        return image
    }

}

