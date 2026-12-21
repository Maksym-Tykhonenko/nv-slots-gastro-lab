import CoreGraphics

enum AppSpacing {
  static let xs: CGFloat = 4
  static let sm: CGFloat = 8
  static let md: CGFloat = 12
  static let lg: CGFloat = 16
  static let xl: CGFloat = 20
  static let xxl: CGFloat = 24
  static let xxxl: CGFloat = 32
  static let huge: CGFloat = 40
}

enum AppRadius {
  static let sm: CGFloat = 6
}

enum AppLayout {
  static let screenPadding: CGFloat = 20
  static let buttonHeight: CGFloat = 48
  static let heroImageHeight: CGFloat = 499
  static let minTouchTarget: CGFloat = 44
  static let tabBarContentHeight: CGFloat = 56
  static let tabIconSize: CGFloat = 24
  static let cardImageHeight: CGFloat = 252
  static let scrollBottomPadding: CGFloat = 72
  /// Max content width on wide / Duo layouts so the single column stays readable.
  static let maxContentWidth: CGFloat = 430
}
