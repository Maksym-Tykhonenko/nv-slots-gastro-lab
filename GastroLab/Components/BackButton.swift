import SwiftUI

struct BackButton: View {
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      Image(systemName: "chevron.left")
        .font(.system(size: 17, weight: .semibold))
        .foregroundStyle(AppColors.textPrimary)
        .frame(
          width: AppLayout.minTouchTarget,
          height: AppLayout.minTouchTarget,
          alignment: .leading
        )
        .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel("Back")
  }
}
