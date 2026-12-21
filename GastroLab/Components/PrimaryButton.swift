import SwiftUI

struct PrimaryButton: View {
  let title: String
  var disabled: Bool = false
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      AppTypography.buttonLabel(title)
        .foregroundStyle(disabled ? AppColors.textSecondary : AppColors.buttonText)
        .frame(maxWidth: .infinity)
        .frame(height: AppLayout.buttonHeight)
        .background(disabled ? AppColors.border : AppColors.accent)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
        .overlay(
          RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
            .stroke(disabled ? AppColors.border : AppColors.accent, lineWidth: 1)
        )
    }
    .buttonStyle(.plain)
    .disabled(disabled)
    .accessibilityLabel(title)
  }
}
