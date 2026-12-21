import SwiftUI

struct BasketView: View {
  @Binding var path: NavigationPath

  @Environment(BasketStore.self) private var basket
  @Environment(\.dismiss) private var dismiss
  @FocusState private var tableFocused: Bool

  var body: some View {
    @Bindable var basket = basket

    VStack(spacing: 0) {
      basketHeader

      if basket.lines.isEmpty {
        emptyState
      } else {
        filledBasket(basket: basket)
      }
    }
    .background(AppColors.background.ignoresSafeArea())
    .toolbar(.hidden, for: .navigationBar)
  }

  private var basketHeader: some View {
    HStack(spacing: AppSpacing.xs) {
      BackButton { dismiss() }

      Text("Cart")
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

  private func filledBasket(basket: BasketStore) -> some View {
    ScrollView {
      VStack(alignment: .leading, spacing: AppSpacing.md) {
        ForEach(basket.lines) { line in
          BasketLineCard(line: line)
        }

        HStack {
          Text("Total")
            .font(.system(size: 18, weight: .bold))
            .foregroundStyle(AppColors.textPrimary)
          Spacer()
          Text(basket.totalLabel)
            .font(.system(size: 18, weight: .bold))
            .foregroundStyle(AppColors.textPrimary)
        }
        .padding(.top, AppSpacing.lg)

        AppTypography.sectionLabel("Table number")
          .padding(.top, AppSpacing.lg)

        TextField("e.g. 12", text: Binding(
          get: { basket.tableNumber },
          set: { basket.tableNumber = $0 }
        ))
        .keyboardType(.numberPad)
        .focused($tableFocused)
        .font(.system(size: 16, weight: .regular))
        .foregroundStyle(AppColors.textPrimary)
        .padding(.horizontal, AppSpacing.lg)
        .frame(height: 48)
        .background(AppColors.card)
        .overlay(
          RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
            .stroke(AppColors.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))

        PrimaryButton(
          title: "Confirm Order · \(basket.totalLabel)",
          disabled: !basket.canConfirm
        ) {
          if let order = basket.confirmOrder() {
            path.append(MenuRoute.order(order.id))
          }
        }
        .padding(.top, AppSpacing.xl)
        .padding(.bottom, AppSpacing.xxxl)
      }
      .padding(.horizontal, AppLayout.screenPadding)
      .padding(.top, AppSpacing.xl)
    }
    .scrollIndicators(.hidden)
    .scrollDismissesKeyboard(.interactively)
  }

  private var emptyState: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 0) {
        VStack(spacing: AppSpacing.sm) {
          Text("Your cart is empty")
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(AppColors.textPrimary)
          Text("Add dishes and drinks from the menu, or build a tasting set.")
            .font(.system(size: 14, weight: .regular))
            .foregroundStyle(AppColors.textSecondary)
            .multilineTextAlignment(.center)
          PrimaryButton(title: "Browse Menu") { dismiss() }
            .padding(.top, AppSpacing.xl)
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.xxl)
        .overlay(
          RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
            .stroke(style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
            .foregroundStyle(AppColors.border)
        )

        if !basket.placedOrders.isEmpty {
          AppTypography.sectionLabel("Placed orders")
            .padding(.top, AppSpacing.huge)

          VStack(spacing: AppSpacing.md) {
            ForEach(basket.placedOrders) { order in
              Button {
                path.append(MenuRoute.order(order.id))
              } label: {
                HStack {
                  VStack(alignment: .leading, spacing: 2) {
                    Text(order.reference)
                      .font(.system(size: 16, weight: .semibold))
                      .foregroundStyle(AppColors.textPrimary)
                    Text("Table \(order.tableNumber) · \(order.itemCount) items")
                      .font(.system(size: 12, weight: .regular))
                      .foregroundStyle(AppColors.textSecondary)
                  }
                  Spacer()
                  Text("€\(order.total)")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                  Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppColors.textSecondary)
                }
                .padding(AppSpacing.md)
                .background(AppColors.card)
                .overlay(
                  RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                    .stroke(AppColors.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
              }
              .buttonStyle(.plain)
            }
          }
          .padding(.top, AppSpacing.md)
        }
      }
      .padding(.horizontal, AppLayout.screenPadding)
      .padding(.top, AppSpacing.xl)
      .padding(.bottom, AppSpacing.xxxl)
    }
    .scrollIndicators(.hidden)
  }
}

private struct BasketLineCard: View {
  let line: BasketLine
  @Environment(BasketStore.self) private var basket

  private var item: MenuItem? { MenuData.item(id: line.menuItemId) }
  @State private var quantity: Int = 1

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack(alignment: .top) {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
          Text(item?.title ?? "Item")
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(AppColors.textPrimary)
          Text("€\(line.unitPrice) each")
            .font(.system(size: 14, weight: .regular))
            .foregroundStyle(AppColors.textSecondary)
          if !line.modifications.isEmpty {
            Text(line.modifications.joined(separator: " · "))
              .font(.system(size: 12, weight: .regular))
              .foregroundStyle(AppColors.textSecondary)
          }
        }
        Spacer()
        Text("€\(line.lineTotal)")
          .font(.system(size: 16, weight: .semibold))
          .foregroundStyle(AppColors.textPrimary)
      }

      HStack {
        QuantityStepper(value: $quantity)
        Spacer()
        Button {
          basket.remove(lineId: line.id)
        } label: {
          Image(systemName: "trash")
            .font(.system(size: 15, weight: .regular))
            .foregroundStyle(AppColors.price)
            .frame(width: 44, height: 44)
            .overlay(
              RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                .stroke(AppColors.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Remove")
      }
      .padding(.top, AppSpacing.md)
    }
    .padding(AppSpacing.md)
    .background(AppColors.card)
    .overlay(
      RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
        .stroke(AppColors.border, lineWidth: 1)
    )
    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
    .onAppear { quantity = line.quantity }
    .onChange(of: quantity) { _, newValue in
      basket.setQuantity(for: line.id, quantity: newValue)
    }
  }
}
