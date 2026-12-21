import SwiftUI

struct MenuItemCard: View {
  let item: MenuItem
  let onOpen: () -> Void
  let onAdd: () -> Void

  var body: some View {
    HStack(alignment: .bottom, spacing: AppSpacing.md) {
      Button(action: onOpen) {
        HStack(alignment: .top, spacing: AppSpacing.md) {
          Image(item.imageAsset)
            .resizable()
            .scaledToFill()
            .frame(width: 96, height: 96)
            .clipped()
            .background(AppColors.cardElevated)

          VStack(alignment: .leading, spacing: 0) {
            AppTypography.cardTitle(item.title)
              .lineLimit(2)
              .multilineTextAlignment(.leading)
            AppTypography.cardBody(item.shortDescription)
              .lineLimit(2)
              .padding(.top, AppSpacing.xs)
            AppTypography.price(item.priceLabel)
              .padding(.top, AppSpacing.sm)
          }
          .frame(maxWidth: .infinity, alignment: .leading)
        }
      }
      .buttonStyle(.plain)

      Button(action: onAdd) {
        Image(systemName: "plus")
          .font(.system(size: 18, weight: .semibold))
          .foregroundStyle(AppColors.buttonText)
          .frame(width: 44, height: 44)
          .background(AppColors.accent)
          .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
      }
      .buttonStyle(.plain)
      .accessibilityLabel("Add \(item.title)")
    }
    .padding(AppSpacing.md)
    .background(AppColors.card)
    .overlay(
      RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
        .stroke(AppColors.border, lineWidth: 1)
    )
    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
  }
}
