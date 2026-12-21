import SwiftUI

struct MenuDetailsView: View {
  let itemId: String
  @Binding var path: NavigationPath

  @Environment(BasketStore.self) private var basket
  @Environment(ToastStore.self) private var toast
  @Environment(\.dismiss) private var dismiss

  @State private var quantity = 1
  @State private var selectedMods: Set<String> = []

  private var item: MenuItem? { MenuData.item(id: itemId) }

  var body: some View {
    VStack(spacing: 0) {
      detailHeader
      if let item {
        ScrollView {
          VStack(alignment: .leading, spacing: 0) {
            Image(item.imageAsset)
              .resizable()
              .scaledToFill()
              .frame(maxWidth: .infinity)
              .frame(height: 272)
              .clipped()
              .background(AppColors.cardElevated)

            HStack(alignment: .top) {
              AppTypography.priceLarge(item.priceLabel)
              Spacer(minLength: AppSpacing.sm)
              FlowTags(tags: item.tags)
            }
            .padding(.top, AppSpacing.xl)

            Text(item.fullDescription)
              .font(.system(size: 16, weight: .regular))
              .foregroundStyle(AppColors.textSecondary)
              .padding(.top, AppSpacing.md)

            sectionLabel("Ingredients")
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
              ForEach(item.ingredients, id: \.self) { ingredient in
                Text(ingredient)
                  .font(.system(size: 14, weight: .regular))
                  .foregroundStyle(AppColors.textPrimary)
              }
            }
            .padding(.top, AppSpacing.md)

            sectionLabel("Allergens")
            Text(item.allergens.isEmpty ? "No listed allergens." : item.allergens.joined(separator: ", "))
              .font(.system(size: 14, weight: .semibold))
              .foregroundStyle(AppColors.textPrimary)
              .frame(maxWidth: .infinity, alignment: .leading)
              .padding(AppSpacing.md)
              .background(AppColors.card)
              .overlay(
                RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                  .stroke(AppColors.border, lineWidth: 1)
              )
              .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
              .padding(.top, AppSpacing.md)

            sectionLabel("Portion")
            Text(item.portion)
              .font(.system(size: 14, weight: .regular))
              .foregroundStyle(AppColors.textPrimary)
              .padding(.top, AppSpacing.md)

            sectionLabel("Plating")
            Text(item.plating)
              .font(.system(size: 14, weight: .regular))
              .foregroundStyle(AppColors.textSecondary)
              .padding(.top, AppSpacing.md)

            if !item.modifications.isEmpty {
              sectionLabel("Modifications")
              FlowChips(
                options: item.modifications,
                selection: $selectedMods
              )
              .padding(.top, AppSpacing.md)
            }

            sectionLabel("Quantity")
            QuantityStepper(value: $quantity, expands: true)
              .padding(.top, AppSpacing.md)
              .padding(.bottom, AppSpacing.xxxl)
          }
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.top, AppSpacing.xl)
        }
        .scrollIndicators(.hidden)

        VStack(spacing: 0) {
          Rectangle().fill(AppColors.border).frame(height: 1)
          PrimaryButton(title: "Add to Cart · €\(item.price * quantity)") {
            basket.add(
              itemId: item.id,
              quantity: quantity,
              modifications: Array(selectedMods)
            )
            toast.show("Added to cart")
            dismiss()
          }
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.vertical, AppSpacing.md)
        }
        .background(AppColors.tabBar)
      } else {
        Text("Item unavailable")
          .foregroundStyle(AppColors.textSecondary)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
      }
    }
    .background(AppColors.background.ignoresSafeArea())
    .toolbar(.hidden, for: .navigationBar)
  }

  private var detailHeader: some View {
    HStack(spacing: AppSpacing.xs) {
      BackButton { dismiss() }

      Text(item?.title ?? "Details")
        .font(.system(size: 22, weight: .bold))
        .foregroundStyle(AppColors.textPrimary)
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(.horizontal, AppLayout.screenPadding)
    .frame(minHeight: 64)
    .overlay(alignment: .bottom) {
      Rectangle().fill(AppColors.border).frame(height: 1)
    }
  }

  private func sectionLabel(_ text: String) -> some View {
    AppTypography.sectionLabel(text)
      .padding(.top, AppSpacing.xxl)
  }
}

private struct FlowTags: View {
  let tags: [String]

  var body: some View {
    HStack(spacing: AppSpacing.sm) {
      ForEach(tags, id: \.self) { tag in
        Text(tag)
          .font(.system(size: 12, weight: .regular))
          .foregroundStyle(AppColors.price)
          .padding(.horizontal, AppSpacing.sm)
          .padding(.vertical, AppSpacing.xs)
          .overlay(
            RoundedRectangle(cornerRadius: 4, style: .continuous)
              .stroke(AppColors.price.opacity(0.6), lineWidth: 1)
          )
      }
    }
  }
}

private struct FlowChips: View {
  let options: [String]
  @Binding var selection: Set<String>

  var body: some View {
    FlexibleChipWrap(options: options, selection: $selection)
  }
}

private struct FlexibleChipWrap: View {
  let options: [String]
  @Binding var selection: Set<String>

  var body: some View {
    VStack(alignment: .leading, spacing: AppSpacing.sm) {
      ForEach(options, id: \.self) { option in
        let selected = selection.contains(option)
        Button {
          if selected { selection.remove(option) } else { selection.insert(option) }
        } label: {
          Text(option)
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(selected ? AppColors.textPrimary : AppColors.textSecondary)
            .padding(.horizontal, AppSpacing.lg)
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
