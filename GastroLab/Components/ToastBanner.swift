import SwiftUI

struct ToastBanner: View {
  let message: String

  var body: some View {
    Text(message)
      .font(.system(size: 14, weight: .semibold))
      .foregroundStyle(AppColors.buttonText)
      .padding(.horizontal, AppSpacing.lg)
      .padding(.vertical, AppSpacing.md)
      .frame(maxWidth: .infinity)
      .background(AppColors.accent)
      .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
      .padding(.horizontal, AppLayout.screenPadding)
      .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
      .transition(.move(edge: .top).combined(with: .opacity))
  }
}
