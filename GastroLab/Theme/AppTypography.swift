import SwiftUI

enum AppTypography {
  static func brandTitlePrefix(_ text: String) -> Text {
    Text(text)
      .font(.system(size: 60, weight: .heavy, design: .default))
      .foregroundStyle(AppColors.textPrimary)
  }

  static func brandTitleAccent(_ text: String) -> Text {
    Text(text)
      .font(.system(size: 60, weight: .heavy, design: .default))
      .foregroundStyle(AppColors.brandPink)
  }

  static func brandSubtitle(_ text: String) -> Text {
    Text(text)
      .font(.system(size: 20, weight: .regular))
      .foregroundStyle(AppColors.white)
  }

  static func sectionTitle(_ text: String) -> Text {
    Text(text)
      .font(.system(size: 24, weight: .bold))
      .foregroundStyle(AppColors.textPrimary)
  }

  static let screenTitleSize: CGFloat = 18

  static func screenTitle(_ text: String) -> Text {
    Text(text)
      .font(.system(size: screenTitleSize, weight: .semibold))
      .foregroundStyle(AppColors.textPrimary)
  }

  static func body(_ text: String) -> some View {
    Text(text)
      .font(.system(size: 16, weight: .regular))
      .foregroundStyle(AppColors.textSecondary)
      .lineSpacing(4)
  }

  static func price(_ text: String) -> Text {
    Text(text)
      .font(.system(size: 16, weight: .semibold))
      .foregroundStyle(AppColors.price)
  }

  static func priceLarge(_ text: String) -> Text {
    Text(text)
      .font(.system(size: 24, weight: .bold))
      .foregroundStyle(AppColors.price)
  }

  static func cardTitle(_ text: String) -> Text {
    Text(text)
      .font(.system(size: 16, weight: .semibold))
      .foregroundStyle(AppColors.textPrimary)
  }

  static func cardBody(_ text: String) -> Text {
    Text(text)
      .font(.system(size: 13, weight: .regular))
      .foregroundStyle(AppColors.textSecondary)
  }

  static func sectionLabel(_ text: String) -> Text {
    Text(text.uppercased())
      .font(.system(size: 12, weight: .semibold))
      .tracking(1.2)
      .foregroundStyle(AppColors.textSecondary)
  }

  static func buttonLabel(_ text: String) -> Text {
    Text(text)
      .font(.system(size: 15, weight: .semibold))
  }

  static func skipLabel(_ text: String) -> Text {
    Text(text)
      .font(.system(size: 16, weight: .medium))
      .foregroundStyle(AppColors.textSecondary)
  }

  static func tabLabel(_ text: String) -> Text {
    Text(text)
      .font(.system(size: 10, weight: .medium))
  }
}
