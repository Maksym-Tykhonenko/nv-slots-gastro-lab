import SwiftUI

struct GuideDetailView: View {
  let entryId: String
  @Binding var path: NavigationPath
  var onViewDish: ((String) -> Void)? = nil

  private var entry: TastingGuideEntry? { GuideData.entry(id: entryId) }
  private var item: MenuItem? { entry?.menuItem }

  var body: some View {
    Group {
      if let entry, let item {
        VStack(spacing: 0) {
          header(subtitle: item.title)

          ScrollView {
            VStack(alignment: .leading, spacing: 0) {
              Image(item.imageAsset)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 240)
                .clipped()
                .background(AppColors.cardElevated)

              Text(item.title)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
                .padding(.top, AppSpacing.xl)

              Text(item.shortDescription)
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(AppColors.textSecondary)
                .padding(.top, AppSpacing.xs)

              VStack(spacing: AppSpacing.md) {
                ForEach(entry.steps) { step in
                  stepCard(step)
                }
              }
              .padding(.top, AppSpacing.xxl)

              Button {
                if let onViewDish {
                  onViewDish(item.id)
                } else {
                  path.append(GuideRoute.menuDetails(item.id))
                }
              } label: {
                HStack(spacing: AppSpacing.sm) {
                  Text("View dish details")
                    .font(.system(size: 15, weight: .semibold))
                  Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                }
                .foregroundStyle(AppColors.textPrimary)
                .frame(maxWidth: .infinity)
                .frame(height: AppLayout.buttonHeight)
                .overlay(
                  RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                    .stroke(AppColors.border, lineWidth: 1)
                )
              }
              .buttonStyle(.plain)
              .padding(.top, AppSpacing.xxl)
              .padding(.bottom, AppSpacing.xxxl)
            }
            .padding(.horizontal, AppLayout.screenPadding)
            .padding(.top, AppSpacing.xl)
          }
          .scrollIndicators(.hidden)
        }
      } else {
        Text("Guide not found")
          .foregroundStyle(AppColors.textSecondary)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
      }
    }
    .background(AppColors.background.ignoresSafeArea())
    .toolbar(.hidden, for: .navigationBar)
  }

  private func header(subtitle: String) -> some View {
    HStack(spacing: AppSpacing.xs) {
      BackButton {
        if !path.isEmpty { path.removeLast() }
      }

      VStack(alignment: .leading, spacing: 2) {
        Text("How to Taste")
          .font(.system(size: 22, weight: .bold))
          .foregroundStyle(AppColors.textPrimary)
        Text(subtitle)
          .font(.system(size: 12, weight: .regular))
          .foregroundStyle(AppColors.textSecondary)
          .lineLimit(1)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(.horizontal, AppLayout.screenPadding)
    .frame(minHeight: 64)
    .overlay(alignment: .bottom) {
      Rectangle().fill(AppColors.border).frame(height: 1)
    }
  }

  private func stepCard(_ step: TastingGuideStep) -> some View {
    HStack(alignment: .top, spacing: AppSpacing.lg) {
      Text("\(step.number)")
        .font(.system(size: 16, weight: .bold))
        .foregroundStyle(AppColors.price)
        .frame(width: 32, height: 32)
        .overlay(
          RoundedRectangle(cornerRadius: 4, style: .continuous)
            .stroke(AppColors.price, lineWidth: 1)
        )

      VStack(alignment: .leading, spacing: AppSpacing.xs) {
        Text(step.title)
          .font(.system(size: 16, weight: .semibold))
          .foregroundStyle(AppColors.textPrimary)
        Text(step.body)
          .font(.system(size: 14, weight: .regular))
          .foregroundStyle(AppColors.textSecondary)
          .fixedSize(horizontal: false, vertical: true)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(AppSpacing.lg)
    .background(AppColors.card)
    .overlay(
      RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
        .stroke(AppColors.border, lineWidth: 1)
    )
    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
  }
}
