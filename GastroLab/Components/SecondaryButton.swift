import SwiftUI

struct SecondaryButton: View {
  let title: String
  var disabled: Bool = false
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      AppTypography.buttonLabel(title)
        .foregroundStyle(AppColors.white)
        .frame(maxWidth: .infinity)
        .frame(height: AppLayout.buttonHeight)
        .background(AppColors.card)
        .overlay(
          RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
            .stroke(AppColors.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
    }
    .buttonStyle(.plain)
    .disabled(disabled)
    .opacity(disabled ? 0.45 : 1)
    .accessibilityLabel(title)
  }
}
