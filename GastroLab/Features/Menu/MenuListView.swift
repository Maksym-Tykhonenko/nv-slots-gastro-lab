import SwiftUI

enum MenuRoute: Hashable {
  case details(String)
  case basket
  case order(String)
  case guide(String)
}

struct MenuListView: View {
  var onPathDepthChange: ((Int) -> Void)? = nil

  @Environment(BasketStore.self) private var basket
  @Environment(ToastStore.self) private var toast
  @State private var path = NavigationPath()
  @State private var category: MenuCategory = .mains

  private var items: [MenuItem] { MenuData.items(in: category) }

  var body: some View {
    NavigationStack(path: $path) {
      VStack(spacing: 0) {
        header
        categoryChips
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.top, AppSpacing.xl)

        ScrollView {
          LazyVStack(spacing: AppSpacing.md) {
            ForEach(items) { item in
              MenuItemCard(
                item: item,
                onOpen: { path.append(MenuRoute.details(item.id)) },
                onAdd: {
                  basket.add(itemId: item.id, quantity: 1, modifications: [])
                  toast.show("Added to cart")
                }
              )
            }
          }
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.top, AppSpacing.xl)
          .padding(.bottom, AppLayout.scrollBottomPadding)
        }
        .scrollIndicators(.hidden)
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
      .background(AppColors.background.ignoresSafeArea())
      .toolbar(.hidden, for: .navigationBar)
      .navigationDestination(for: MenuRoute.self) { route in
        switch route {
        case .details(let id):
          MenuDetailsView(itemId: id, path: $path)
        case .basket:
          BasketView(path: $path)
        case .order(let id):
          OrderConfirmedView(orderId: id, path: $path)
        case .guide(let id):
          GuideDetailView(entryId: id, path: $path) { dishId in
            path.append(MenuRoute.details(dishId))
          }
        }
      }
    }
    .onChange(of: path.count) { _, count in onPathDepthChange?(count) }
    .onAppear { onPathDepthChange?(path.count) }
  }

  private var header: some View {
    HStack(spacing: AppSpacing.xs) {
      Text("Menu")
        .font(.system(size: 22, weight: .bold))
        .foregroundStyle(AppColors.textPrimary)
        .frame(maxWidth: .infinity, alignment: .leading)

      Button {
        path.append(MenuRoute.basket)
      } label: {
        ZStack(alignment: .topTrailing) {
          Image(systemName: "bag")
            .font(.system(size: 18, weight: .regular))
            .foregroundStyle(AppColors.textPrimary)
            .frame(width: 44, height: 44)
            .background(AppColors.card)
            .overlay(
              RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                .stroke(AppColors.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))

          if basket.itemCount > 0 {
            Text("\(min(basket.itemCount, 99))")
              .font(.system(size: 11, weight: .bold))
              .foregroundStyle(AppColors.buttonText)
              .padding(.horizontal, 5)
              .frame(minWidth: 18, minHeight: 18)
              .background(AppColors.accent)
              .clipShape(Capsule())
              .offset(x: 6, y: -6)
          }
        }
      }
      .buttonStyle(.plain)
      .accessibilityLabel("Cart")
    }
    .padding(.horizontal, AppLayout.screenPadding)
    .frame(minHeight: 64)
    .overlay(alignment: .bottom) {
      Rectangle().fill(AppColors.border).frame(height: 1)
    }
  }

  private var categoryChips: some View {
    HStack(spacing: AppSpacing.sm) {
      ForEach(MenuCategory.allCases) { chip in
        let selected = category == chip
        Button {
          category = chip
        } label: {
          HStack(spacing: AppSpacing.sm) {
            if selected {
              Image(systemName: "checkmark")
                .font(.system(size: 12, weight: .semibold))
            }
            Text(chip.title)
              .font(.system(size: 14, weight: .medium))
          }
          .foregroundStyle(selected ? AppColors.textPrimary : AppColors.textSecondary)
          .frame(maxWidth: .infinity)
          .frame(height: 44)
          .background(selected ? AppColors.cardElevated : AppColors.card)
          .overlay(
            RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
              .stroke(selected ? AppColors.accent : AppColors.border, lineWidth: 1)
          )
          .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
        }
        .buttonStyle(.plain)
      }
    }
  }
}
