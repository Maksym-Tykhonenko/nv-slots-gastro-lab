import SwiftUI

enum AppColors {
  static let background = Color(hex: 0x101014)
  static let backgroundBlack = Color(hex: 0x000000)
  static let card = Color(hex: 0x1A1A22)
  static let cardElevated = Color(hex: 0x242430)
  static let textPrimary = Color(hex: 0xF5F2FA)
  static let textSecondary = Color(hex: 0xAAA5B8)
  static let textBody = Color(hex: 0xD8D4E0)
  static let border = Color(hex: 0x33313F)
  static let accent = Color(hex: 0x9B6DFF)
  static let price = Color(hex: 0xED77B5)
  static let brandPink = Color(hex: 0xF4016C)
  static let buttonText = Color(hex: 0x101014)
  static let tabBar = Color(hex: 0x1A1A22)
  static let white = Color.white
}

extension Color {
  init(hex: UInt, alpha: Double = 1) {
    self.init(
      .sRGB,
      red: Double((hex >> 16) & 0xFF) / 255,
      green: Double((hex >> 8) & 0xFF) / 255,
      blue: Double(hex & 0xFF) / 255,
      opacity: alpha
    )
  }
}
