import SwiftUI

struct QuantityStepper: View {
  @Binding var value: Int
  var range: ClosedRange<Int> = 1...10
  var expands: Bool = false

  var body: some View {
    HStack(spacing: 0) {
      stepButton(systemName: "minus", enabled: value > range.lowerBound) {
        value = max(range.lowerBound, value - 1)
      }
      Text("\(value)")
        .font(.system(size: 16, weight: .semibold))
        .foregroundStyle(AppColors.textPrimary)
        .frame(width: expands ? nil : 36)
        .frame(maxWidth: expands ? .infinity : nil)
      stepButton(systemName: "plus", enabled: value < range.upperBound) {
        value = min(range.upperBound, value + 1)
      }
    }
    .background(AppColors.card)
    .overlay(
      RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
        .stroke(AppColors.border, lineWidth: 1)
    )
    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
  }

  private func stepButton(systemName: String, enabled: Bool, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      Image(systemName: systemName)
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(AppColors.price)
        .frame(width: 44, height: 44)
        .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .disabled(!enabled)
    .opacity(enabled ? 1 : 0.35)
  }
}
