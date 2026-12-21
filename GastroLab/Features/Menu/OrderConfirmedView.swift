import SwiftUI

struct OrderConfirmedView: View {
  let orderId: String
  @Binding var path: NavigationPath

  @Environment(BasketStore.self) private var basket

  private var order: PlacedOrder? {
    basket.placedOrders.first { $0.id == orderId }
  }

  private static let placedFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "EEE d MMM, HH:mm"
    return formatter
  }()

  var body: some View {
    VStack(spacing: 0) {
      header
      if let order {
        ScrollView {
          VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
              Text("Thank you, your order is placed")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)
              Text("The kitchen is preparing your order for table \(order.tableNumber).")
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(AppColors.textSecondary)
            }
            .padding(AppSpacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColors.card)
            .overlay(
              RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                .stroke(AppColors.accent, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))

            metaRow("Reference", order.reference)
              .padding(.top, AppSpacing.xxl)
            metaRow("Table", order.tableNumber)
            metaRow("Placed", Self.placedFormatter.string(from: order.placedAt))

            AppTypography.sectionLabel("Items")
              .padding(.top, AppSpacing.xxl)

            VStack(spacing: AppSpacing.md) {
              ForEach(order.lines) { line in
                orderLineCard(line)
              }
            }
            .padding(.top, AppSpacing.md)

            HStack {
              Text("Total")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
              Spacer()
              Text("€\(order.total)")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
            }
            .padding(.top, AppSpacing.xxl)
            .padding(.bottom, AppSpacing.xxxl)
          }
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.top, AppSpacing.xl)
        }
        .scrollIndicators(.hidden)

        VStack(spacing: 0) {
          Rectangle().fill(AppColors.border).frame(height: 1)
          PrimaryButton(title: "Back to Menu") {
            path = NavigationPath()
          }
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.vertical, AppSpacing.md)
        }
        .background(AppColors.tabBar)
      } else {
        Text("Order unavailable")
          .foregroundStyle(AppColors.textSecondary)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
      }
    }
    .background(AppColors.background.ignoresSafeArea())
    .toolbar(.hidden, for: .navigationBar)
  }

  private var header: some View {
    HStack(spacing: AppSpacing.xs) {
      BackButton { path = NavigationPath() }

      Text("Order Confirmed")
        .font(.system(size: 22, weight: .bold))
        .foregroundStyle(AppColors.textPrimary)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(.horizontal, AppLayout.screenPadding)
    .frame(minHeight: 64)
    .overlay(alignment: .bottom) {
      Rectangle().fill(AppColors.border).frame(height: 1)
    }
  }

  private func metaRow(_ label: String, _ value: String) -> some View {
    HStack {
      Text(label)
        .font(.system(size: 14, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
      Spacer()
      Text(value)
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(AppColors.textPrimary)
    }
    .padding(.vertical, AppSpacing.sm)
  }

  private func orderLineCard(_ line: BasketLine) -> some View {
    let title = MenuData.item(id: line.menuItemId)?.title ?? "Item"
    let hasGuide = GuideData.entry(id: line.menuItemId) != nil

    return VStack(alignment: .leading, spacing: AppSpacing.md) {
      HStack {
        Text("\(line.quantity) × \(title)")
          .font(.system(size: 16, weight: .semibold))
          .foregroundStyle(AppColors.textPrimary)
        Spacer()
        Text("€\(line.lineTotal)")
          .font(.system(size: 16, weight: .semibold))
          .foregroundStyle(AppColors.textPrimary)
      }
      if hasGuide {
        SecondaryButton(title: "How to Taste") {
          path.append(MenuRoute.guide(line.menuItemId))
        }
      }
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
