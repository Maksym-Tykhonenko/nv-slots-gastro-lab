import SwiftUI

/// Layout helpers for wide / dual-display (device family 7) while keeping a
/// portrait-first single column like ThreadGallery on classic iPhones.
enum DuoLayout {
  static func contentWidth(for containerWidth: CGFloat) -> CGFloat {
    min(containerWidth, AppLayout.maxContentWidth)
  }

  static func horizontalPadding(for containerWidth: CGFloat) -> CGFloat {
    let content = contentWidth(for: containerWidth)
    return max(AppLayout.screenPadding, (containerWidth - content) / 2)
  }
}

struct DuoContentWidth: ViewModifier {
  func body(content: Content) -> some View {
    GeometryReader { geo in
      content
        .frame(maxWidth: DuoLayout.contentWidth(for: geo.size.width))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
  }
}

extension View {
  func duoContentColumn() -> some View {
    modifier(DuoContentWidth())
  }
}
