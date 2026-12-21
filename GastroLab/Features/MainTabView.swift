import SwiftUI

struct MainTabView: View {
  @Environment(ToastStore.self) private var toast
  @State private var selectedTab: AppTab = .menu
  @State private var menuPathDepth = 0
  @State private var tastingPathDepth = 0
  @State private var bookingPathDepth = 0
  @State private var eventsPathDepth = 0
  @State private var guidePathDepth = 0
  @State private var discoveriesPathDepth = 0

  private var hideTabBar: Bool {
    switch selectedTab {
    case .menu: return menuPathDepth > 0
    case .tastingSet: return tastingPathDepth > 0
    case .booking: return bookingPathDepth > 0
    case .events: return eventsPathDepth > 0
    case .guide: return guidePathDepth > 0
    case .discoveries: return discoveriesPathDepth > 0
    }
  }

  var body: some View {
    Group {
      switch selectedTab {
      case .menu:
        MenuListView(onPathDepthChange: { menuPathDepth = $0 })
      case .tastingSet:
        TastingSetView(onPathDepthChange: { tastingPathDepth = $0 })
      case .booking:
        BookingListView(onPathDepthChange: { bookingPathDepth = $0 })
      case .events:
        EventsListView(onPathDepthChange: { eventsPathDepth = $0 })
      case .guide:
        GuideListView(onPathDepthChange: { guidePathDepth = $0 })
      case .discoveries:
        DiscoveriesView(onPathDepthChange: { discoveriesPathDepth = $0 })
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .safeAreaInset(edge: .bottom, spacing: 0) {
      if !hideTabBar {
        customTabBar
      }
    }
    .overlay(alignment: .top) {
      if let message = toast.message {
        ToastBanner(message: message)
          .padding(.top, AppSpacing.sm)
          .zIndex(100)
      }
    }
    .animation(.easeInOut(duration: 0.22), value: toast.message)
    .background(AppColors.background.ignoresSafeArea())
    .environment(\.selectAppTab) { tab in
      selectedTab = tab
    }
  }

  private var customTabBar: some View {
    VStack(spacing: 0) {
      Rectangle()
        .fill(AppColors.border)
        .frame(height: 1)

      HStack(spacing: 0) {
        ForEach(AppTab.allCases) { tab in
          Button {
            selectedTab = tab
          } label: {
            Image(systemName: tab.systemImage)
              .font(.system(size: 18, weight: .regular))
              .foregroundStyle(selectedTab == tab ? AppColors.accent : AppColors.textSecondary)
              .frame(maxWidth: .infinity, maxHeight: .infinity)
              .contentShape(Rectangle())
          }
          .buttonStyle(.plain)
          .accessibilityLabel(tab.accessibilityLabel)
          .accessibilityAddTraits(selectedTab == tab ? [.isSelected] : [])
        }
      }
      .frame(height: AppLayout.tabBarContentHeight)
    }
    .background(AppColors.tabBar.ignoresSafeArea(edges: .bottom))
  }
}

private struct PlaceholderTabView: View {
  let title: String
  let subtitle: String

  var body: some View {
    NavigationStack {
      VStack(alignment: .leading, spacing: AppSpacing.md) {
        AppTypography.screenTitle(title)
        AppTypography.body(subtitle)
        Spacer(minLength: 0)
      }
      .padding(AppLayout.screenPadding)
      .frame(maxWidth: AppLayout.maxContentWidth, alignment: .leading)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
      .background(AppColors.background.ignoresSafeArea())
      .toolbar(.hidden, for: .navigationBar)
    }
  }
}
