import SwiftUI

enum Theme {
  static let accent = Color(red: 0.24, green: 0.34, blue: 0.72)
  static let background = Color(uiColor: .systemGroupedBackground)
  static let surface = Color(uiColor: .secondarySystemGroupedBackground)
  static let canvas = Color.white
  static let inset: CGFloat = 16
  static let compactInset: CGFloat = 8
  static let radius: CGFloat = 16

  static func roundedSurface(_ color: Color = surface) -> some View {
    RoundedRectangle(cornerRadius: radius).fill(color)
  }
}
