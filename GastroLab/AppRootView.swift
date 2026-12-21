import Combine
import SwiftUI

struct AppRootView: View {
  private enum Phase: Equatable {
    case splash
    case onboarding
    case main
    case web(URL)
  }

  @Environment(\.displayScale) private var displayScale
  @State private var phase: Phase = .splash
  @State private var splashElapsed = false
  @State private var checksCampaign = false
  @State private var pendingProductLink: URL?
  @State private var basketStore = BasketStore()
  @State private var bookingStore = BookingStore()
  @State private var eventTicketStore = EventTicketStore()
  @State private var discoveryStore = DiscoveryStore()
  @State private var toastStore = ToastStore()

  var body: some View {
    Group {
      switch phase {
      case .splash:
        SplashView()
      case .web(let productURL):
        ProductWebView(url: productURL)
          .background(Color(red: 25 / 255, green: 29 / 255, blue: 36 / 255).ignoresSafeArea())
          .ignoresSafeArea(.container, edges: .bottom)
          .task {
            if let pendingProductLink {
              self.pendingProductLink = nil
              openProductLink(pendingProductLink)
            }
          }
      case .onboarding:
        OnboardingView {
          phase = .main
        }
      case .main:
        MainTabView()
          .environment(basketStore)
          .environment(bookingStore)
          .environment(eventTicketStore)
          .environment(discoveryStore)
          .environment(toastStore)
      }
    }
    .animation(nil, value: phase)
    .task { await runSplash() }
    .onReceive(NotificationCenter.default.publisher(for: NativeNavigator.finalLinkReadyNotification)) { _ in
      advanceIfReady()
    }
    .onReceive(NotificationCenter.default.publisher(for: NativeNavigator.routeRejectedNotification)) { _ in
      advanceIfReady()
    }
    .onOpenURL { url in
      guard ProductAppDelegate.checksProductRoute, url.scheme == "nativeproduct" else { return }
      switch phase {
      case .splash: pendingProductLink = url
      case .web: openProductLink(url)
      case .onboarding, .main: break
      }
    }
  }

  private func runSplash() async {
    guard phase == .splash else { return }
    async let minimumSplash: Void = Task.sleep(for: .seconds(5))
    AppStorageService.ensureStorageEpoch()
    let configuration = ProductAppDelegate.checksProductRoute ? await ProductConfiguration.fetch() : nil
    guard !Task.isCancelled else { return }
    checksCampaign = configuration != nil
    if let configuration {
      NativeNavigator.shared.start(configuration: configuration, screenScale: displayScale)
    }
    do { try await minimumSplash }
    catch { return }
    splashElapsed = true
    advanceIfReady()
  }

  private func advanceIfReady() {
    guard phase == .splash, splashElapsed else { return }
    if checksCampaign {
      let navigator = NativeNavigator.shared
      guard navigator.completeLink || navigator.routeApproved == false else { return }
      if navigator.completeLink, let url = URL(string: navigator.finalLink) {
        phase = .web(url)
        return
      }
    }
    pendingProductLink = nil
    phase = AppStorageService.onboardingCompleted ? .main : .onboarding
  }

  private func openProductLink(_ url: URL) {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .filter { $0.activationState != .background && $0.activationState != .unattached }
      .flatMap(\.windows)
      .first(where: \.isKeyWindow)
    NativeNavigator.shared.handleURL(url, from: window)
  }
}
