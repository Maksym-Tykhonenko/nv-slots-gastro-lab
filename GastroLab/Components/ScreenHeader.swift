import SwiftUI

struct ScreenHeader: View {
  let title: String?
  var onBack: (() -> Void)?

  var body: some View {
    HStack(spacing: AppSpacing.sm) {
      if let onBack {
        BackButton(action: onBack)
      }

      if let title {
        AppTypography.screenTitle(title)
          .frame(maxWidth: .infinity, alignment: .leading)
      } else {
        Spacer(minLength: 0)
      }
    }
    .padding(.horizontal, AppLayout.screenPadding)
    .frame(height: AppLayout.minTouchTarget)
  }
}
