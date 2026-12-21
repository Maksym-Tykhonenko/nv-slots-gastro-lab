import SwiftUI

enum AppTab: Int, Hashable, CaseIterable, Identifiable {
  case menu
  case tastingSet
  case booking
  case events
  case guide
  case discoveries

  var id: Int { rawValue }

  var title: String {
    switch self {
    case .menu: return "Menu"
    case .tastingSet: return "Tasting"
    case .booking: return "Booking"
    case .events: return "Events"
    case .guide: return "Guide"
    case .discoveries: return "Discover"
    }
  }

  var accessibilityLabel: String { title }

  var systemImage: String {
    switch self {
    case .menu: return "fork.knife"
    case .tastingSet: return "sparkles"
    case .booking: return "calendar"
    case .events: return "ticket"
    case .guide: return "book"
    case .discoveries: return "checklist"
    }
  }
}

private struct SelectAppTabKey: EnvironmentKey {
  static let defaultValue: (AppTab) -> Void = { _ in }
}

extension EnvironmentValues {
  var selectAppTab: (AppTab) -> Void {
    get { self[SelectAppTabKey.self] }
    set { self[SelectAppTabKey.self] = newValue }
  }
}
