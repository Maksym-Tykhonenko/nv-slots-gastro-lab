import FirebaseCore
import FirebaseRemoteConfig
import Foundation

struct ProductConfiguration {
    static let oneSignalAppId = "616f3052-c8e7-4b28-a195-93b782d0442b"

    let url: URL
    let id: String

    init?(baseURL: String, campaignID: String) {
        let base = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        let id = campaignID.trimmingCharacters(in: .whitespacesAndNewlines)
        let allowedIDCharacters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~")
        guard let components = URLComponents(string: base),
              components.scheme?.lowercased() == "https",
              let host = components.host, !host.isEmpty,
              components.user == nil, components.password == nil,
              components.query == nil, components.fragment == nil,
              let baseURL = components.url,
              !id.isEmpty, id != ".", id != "..",
              id.rangeOfCharacter(from: allowedIDCharacters.inverted) == nil else { return nil }

        self.url = baseURL.appendingPathComponent(id)
        self.id = id
    }

    static func fetch() async -> Self? {
        if FirebaseApp.app() == nil {
            guard let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
                  let options = FirebaseOptions(contentsOfFile: path) else { return nil }
            FirebaseApp.configure(options: options)
        }

        let remote = RemoteConfig.remoteConfig()
        let settings = RemoteConfigSettings()
        settings.fetchTimeout = 5
        settings.minimumFetchInterval = 0
        remote.configSettings = settings

        // Only accept a fresh response so a previous campaign cannot override an empty or failed fetch.
        guard let status = try? await remote.fetchAndActivate(),
              status == .successFetchedFromRemote else { return nil }
        return Self(baseURL: remote["drt"].stringValue, campaignID: remote["djrosne_fr"].stringValue)
    }
}
