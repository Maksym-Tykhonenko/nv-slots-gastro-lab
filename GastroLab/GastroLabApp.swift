import SwiftUI

@main
struct GastroLabApp: App {
  @UIApplicationDelegateAdaptor(ProductAppDelegate.self) private var appDelegate

  var body: some Scene {
    WindowGroup {
      AppRootView()
        .preferredColorScheme(.dark)
    }
  }
}

final class ProductAppDelegate: NSObject, UIApplicationDelegate {
    static var checksProductRoute: Bool {
        return UUID(uuidString: ProductConfiguration.oneSignalAppId) != nil
    }

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        if Self.checksProductRoute {
            NativeNavigator.shared.initialize(launchOptions: launchOptions)
        }
        return true
    }
}
