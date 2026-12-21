import SwiftUI

enum DiscoveriesRoute: Hashable {
  case menuDetails(String)
  case eventDetail(String)
  case eventConfirmed(String)
}

struct DiscoveriesView: View {
  var onPathDepthChange: ((Int) -> Void)? = nil

  @Environment(DiscoveryStore.self) private var store
  @Environment(\.selectAppTab) private var selectAppTab
  @State private var path = NavigationPath()

  var body: some View {
    NavigationStack(path: $path) {
      VStack(spacing: 0) {
        header

        ScrollView {
          VStack(alignment: .leading, spacing: 0) {
            Text(store.progressLabel)
              .font(.system(size: 16, weight: .semibold))
              .foregroundStyle(AppColors.textPrimary)

            GeometryReader { geo in
              ZStack(alignment: .leading) {
                Capsule()
                  .fill(AppColors.cardElevated)
                  .frame(height: 8)
                Capsule()
                  .fill(AppColors.accent)
                  .frame(width: max(0, geo.size.width * store.progress), height: 8)
              }
            }
            .frame(height: 8)
            .padding(.top, AppSpacing.sm)
            .clipShape(Capsule())

            LazyVStack(spacing: AppSpacing.md) {
              ForEach(DiscoveryData.all) { challenge in
                challengeCard(challenge)
              }
            }
            .padding(.top, AppSpacing.xxl)
            .padding(.bottom, AppLayout.scrollBottomPadding)
          }
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.top, AppSpacing.xl)
        }
        .scrollIndicators(.hidden)
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
      .background(AppColors.background.ignoresSafeArea())
      .toolbar(.hidden, for: .navigationBar)
      .navigationDestination(for: DiscoveriesRoute.self) { route in
        switch route {
        case .menuDetails(let id):
          MenuDetailsView(itemId: id, path: $path)
        case .eventDetail(let id):
          EventDetailView(eventId: id, path: $path) { ticketId in
            path.append(DiscoveriesRoute.eventConfirmed(ticketId))
          }
        case .eventConfirmed(let id):
          EventTicketConfirmedView(ticketId: id, path: $path, showsViewTickets: false)
        }
      }
    }
    .onChange(of: path.count) { _, count in onPathDepthChange?(count) }
    .onAppear { onPathDepthChange?(path.count) }
  }

  private var header: some View {
    Text("Discoveries")
      .font(.system(size: 22, weight: .bold))
      .foregroundStyle(AppColors.textPrimary)
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.horizontal, AppLayout.screenPadding)
      .frame(minHeight: 64)
      .overlay(alignment: .bottom) {
        Rectangle().fill(AppColors.border).frame(height: 1)
      }
  }

  private func challengeCard(_ challenge: DiscoveryChallenge) -> some View {
    let completed = store.isCompleted(challenge.id)
    return HStack(alignment: .top, spacing: AppSpacing.xs) {
      Button {
        store.toggle(challenge.id)
      } label: {
        ZStack {
          RoundedRectangle(cornerRadius: 4, style: .continuous)
            .stroke(completed ? AppColors.accent : AppColors.textSecondary, lineWidth: 1)
            .background(
              RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(completed ? AppColors.accent : Color.clear)
            )
          if completed {
            Image(systemName: "checkmark")
              .font(.system(size: 12, weight: .bold))
              .foregroundStyle(AppColors.buttonText)
          }
        }
        .frame(width: 24, height: 24)
        .frame(width: 44, height: 44)
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .accessibilityLabel(completed ? "Mark incomplete" : "Mark complete")

      VStack(alignment: .leading, spacing: 0) {
        Text(challenge.title)
          .font(.system(size: 16, weight: .semibold))
          .foregroundStyle(AppColors.textPrimary)
          .padding(.top, 10)

        Text(challenge.description)
          .font(.system(size: 14, weight: .regular))
          .foregroundStyle(AppColors.textSecondary)
          .padding(.top, AppSpacing.xs)

        FlowLinkChips(links: challenge.links) { link in
          handle(link)
        }
        .padding(.top, AppSpacing.md)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(AppSpacing.md)
    .background(AppColors.card)
    .overlay(
      RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
        .stroke(completed ? AppColors.accent : AppColors.border, lineWidth: 1)
    )
    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
  }

  private func handle(_ link: DiscoveryLink) {
    switch link {
    case .menuItem(let id):
      path.append(DiscoveriesRoute.menuDetails(id))
    case .event(let id):
      path.append(DiscoveriesRoute.eventDetail(id))
    case .label:
      selectAppTab(.events)
    }
  }
}

private struct FlowLinkChips: View {
  let links: [DiscoveryLink]
  let onTap: (DiscoveryLink) -> Void

  var body: some View {
    let columns = [GridItem(.adaptive(minimum: 140), spacing: 8, alignment: .leading)]
    LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
      ForEach(links) { link in
        Button {
          onTap(link)
        } label: {
          Text(link.title)
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(AppColors.textSecondary)
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .padding(.horizontal, AppSpacing.lg)
            .frame(height: 44)
            .frame(maxWidth: .infinity, alignment: .leading)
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
  }
}
