# Mistral

> An iOS art app for drawing, sharing artwork, and turning photos into stylized images.

![Swift](https://img.shields.io/badge/Swift-5-F05138?style=flat) ![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-38BDF8?style=flat) ![Core ML](https://img.shields.io/badge/ML-Core%20ML-94A3B8?style=flat)

![Project cover](docs/images/cover.png)

## About

Mistral brings drawing and image processing into one iOS app. Users can sketch on a SwiftUI canvas, upload their artwork to a shared Firebase gallery, and apply a mosaic style-transfer model to photos. A separate image-processing flow removes photo backgrounds and creates white silhouettes using native iOS frameworks.

## Features

- Draw freehand with a color picker, adjustable brush size, and a white-paint eraser.
- Upload a screenshot of the drawing screen to Firebase Storage.
- Browse images stored under the Firebase Storage `images/` prefix.
- Apply a bundled mosaic style-transfer model to a camera photo using Core ML and Vision.
- Remove a selected photo's background and apply a white silhouette effect.

## Gallery

<table>
  <tr>
    <td width="50%"><img src="docs/images/gallery-1.png" alt="Diagram of drawing and Firebase gallery data flow" /><br /><sub>Drawing and shared image storage</sub></td>
    <td width="50%"><img src="docs/images/gallery-2.png" alt="Diagram of the two implemented image-processing paths" /><br /><sub>Mosaic transfer and background processing</sub></td>
  </tr>
</table>

## Tech Stack

| Layer | Technology |
|---|---|
| App | Swift 5, SwiftUI, UIKit |
| Image processing | Core ML, Vision, Core Image, BackgroundRemoval |
| Storage | Firebase Storage; Firebase SDK initialized at launch |
| Tools | Xcode, Swift Package Manager |

## Getting Started

### Prerequisites

- macOS with Xcode and an iOS SDK.
- An iPhone running iOS 15 or later for camera-based style transfer.
- A Firebase project with Storage enabled and appropriate access rules.
- A signing team and a bundle identifier matching your Firebase iOS app.

### Installation

```bash
git clone https://github.com/alaapjoshi/RidgeHacks2024.git
cd RidgeHacks2024
open Mistal.xcodeproj
```

The Xcode project and scheme are named `Mistal`. In Xcode, allow the pinned Swift packages to resolve, choose your signing team and bundle identifier, then replace `Mistal/GoogleService-Info.plist` with the configuration downloaded for your own Firebase iOS app. Set Firebase Storage rules deliberately; this prototype has no sign-in flow.

### Usage

Select the `Mistal` scheme and a connected iPhone in Xcode, then choose **Product → Run**. Use **Art** to draw, choose a color and brush size, and upload the drawing screen. The first **Photo viewing** tab lists the Firebase images; **Transfer** opens the camera and applies the mosaic model. The final **Photo viewing** tab selects a library image for background processing.

For a simulator compilation check without signing:

```bash
xcodebuild -project Mistal.xcodeproj -scheme Mistal \
  -sdk iphonesimulator -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath build CODE_SIGNING_ALLOWED=NO build
```

Camera-based style transfer requires a physical iPhone. The drawing canvas and navigation can run in the iOS Simulator.

## Project Structure

```text
RidgeHacks2024/
  Mistal.xcodeproj/                 # App target and Swift package references
  Mistal/
    MistalApp.swift                 # Firebase initialization and app entry
    ContentView.swift              # Four-tab navigation
    Drawing.swift                  # Canvas and Firebase screenshot upload
    PhotoView.swift                # Firebase image listing and detail view
    StyleTranfer.swift             # Camera, Vision request, and mosaic model
    Seg.swift                      # Photo selection and background processing
    fast_neural_style_mosaic.mlpackage/  # Core ML model package
    DeepLabV3.mlmodel               # Additional bundled model
    model/                         # Bundled TensorFlow Lite assets
  docs/images/                     # Portfolio graphics and editable sources
```

## How It Works

SwiftUI holds drawing strokes and image state. The drawing upload captures the current root view as JPEG and writes it to Firebase Storage; the gallery lists that same `images/` prefix. The transfer tab wraps the mosaic Core ML model in a Vision request, while the separate library-processing tab uses BackgroundRemoval followed by a Core Image white-color filter. The TensorFlow Lite assets and DeepLab model are present, but these Swift flows do not use them directly.

```mermaid
flowchart LR
    Canvas[SwiftUI canvas] --> Capture[Screen capture]
    Capture --> Storage[Firebase Storage images/]
    Storage --> Gallery[Photo gallery]
    Camera[Camera photo] --> Vision[Vision + mosaic Core ML model]
    Vision --> Mosaic[Stylized image]
    Library[Photo library] --> Removal[BackgroundRemoval]
    Removal --> Filter[Core Image white filter]
```

## Known Limitations

Gallery names and engagement counts are demo data. Drawing uploads capture the full screen rather than only the canvas, and the eyedropper control is unfinished. The app does not include authentication; configure Firebase Storage rules before enabling shared uploads.

## Future Improvements

- Replace generated gallery metadata with stored author and engagement records.
- Export only the drawing canvas and show upload progress and failures in the interface.
- Add safe model-loading errors and background inference.
- Add authenticated storage access and device-level coverage for camera and photo-library flows.

## Author

**Alaap Joshi** - Computer Science + Cognitive Science, Rutgers University-New Brunswick
[GitHub](https://github.com/alaapjoshi) | [LinkedIn](https://linkedin.com/in/alaapjoshi)

## License

No project license is currently provided.
