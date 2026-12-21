import SwiftUI

enum GuideRoute: Hashable {
  case detail(String)
  case menuDetails(String)
}

struct GuideListView: View {
  var onPathDepthChange: ((Int) -> Void)? = nil

  @State private var path = NavigationPath()
  @State private var filter: GuideFilter = .all

  private var entries: [TastingGuideEntry] { GuideData.filtered(filter) }

  var body: some View {
    NavigationStack(path: $path) {
      VStack(spacing: 0) {
        header
        filterChips
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.top, AppSpacing.xl)

        ScrollView {
          LazyVStack(spacing: AppSpacing.md) {
            ForEach(entries) { entry in
              if let item = entry.menuItem {
                Button {
                  path.append(GuideRoute.detail(entry.id))
                } label: {
                  guideRow(item)
                }
                .buttonStyle(.plain)
              }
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
      .navigationDestination(for: GuideRoute.self) { route in
        switch route {
        case .detail(let id):
          GuideDetailView(entryId: id, path: $path)
        case .menuDetails(let id):
          MenuDetailsView(itemId: id, path: $path)
        }
      }
    }
    .onChange(of: path.count) { _, count in onPathDepthChange?(count) }
    .onAppear { onPathDepthChange?(path.count) }
  }

  private var header: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text("Tasting Guide")
        .font(.system(size: 22, weight: .bold))
        .foregroundStyle(AppColors.textPrimary)
      Text("\(GuideData.all.count) dishes")
        .font(.system(size: 12, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(.horizontal, AppLayout.screenPadding)
    .frame(minHeight: 64)
    .overlay(alignment: .bottom) {
      Rectangle().fill(AppColors.border).frame(height: 1)
    }
  }

  private var filterChips: some View {
    HStack(spacing: AppSpacing.sm) {
      ForEach(GuideFilter.allCases) { option in
        Button {
          filter = option
        } label: {
          HStack(spacing: AppSpacing.sm) {
            if filter == option {
              Image(systemName: "checkmark")
                .font(.system(size: 12, weight: .semibold))
            }
            Text(option.title)
              .font(.system(size: 14, weight: .medium))
          }
          .foregroundStyle(filter == option ? AppColors.textPrimary : AppColors.textSecondary)
          .frame(maxWidth: .infinity)
          .frame(height: 44)
          .background(filter == option ? AppColors.cardElevated : AppColors.card)
          .overlay(
            RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
              .stroke(filter == option ? AppColors.accent : AppColors.border, lineWidth: 1)
          )
          .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
        }
        .buttonStyle(.plain)
      }
    }
  }

  private func guideRow(_ item: MenuItem) -> some View {
    HStack(spacing: AppSpacing.md) {
      Image(item.imageAsset)
        .resizable()
        .scaledToFill()
        .frame(width: 64, height: 64)
        .clipped()
        .background(AppColors.cardElevated)

      VStack(alignment: .leading, spacing: 4) {
        Text(item.title)
          .font(.system(size: 16, weight: .semibold))
          .foregroundStyle(AppColors.textPrimary)
          .multilineTextAlignment(.leading)
        Text(item.category == .mains ? "Main" : "Dessert")
          .font(.system(size: 12, weight: .regular))
          .foregroundStyle(AppColors.textSecondary)
      }
      .frame(maxWidth: .infinity, alignment: .leading)

      Image(systemName: "chevron.right")
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(AppColors.textSecondary)
    }
    .padding(AppSpacing.md)
    .frame(minHeight: 80)
    .background(AppColors.card)
    .overlay(
      RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
        .stroke(AppColors.border, lineWidth: 1)
    )
    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
  }
}
