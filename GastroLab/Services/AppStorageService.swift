import Foundation

enum AppStorageService {
  enum Keys {
    static let storageEpoch = "@glab/storageEpoch"
    static let onboardingCompleted = "@glab/onboardingCompleted"
    static let basket = "@glab/basket"
    static let orders = "@glab/orders"
    static let reservations = "@glab/reservations"
    static let eventTickets = "@glab/eventTickets"
    static let discoveries = "@glab/discoveries"
  }

  static let storageEpochValue = "2"
  private static var defaults: UserDefaults { .standard }

  static func ensureStorageEpoch() {
    let current = defaults.string(forKey: Keys.storageEpoch)
    guard current != storageEpochValue else { return }
    if let bundleId = Bundle.main.bundleIdentifier {
      defaults.removePersistentDomain(forName: bundleId)
    } else {
      [Keys.storageEpoch, Keys.onboardingCompleted, Keys.basket, Keys.orders, Keys.reservations, Keys.eventTickets, Keys.discoveries].forEach {
        defaults.removeObject(forKey: $0)
      }
    }
    defaults.set(storageEpochValue, forKey: Keys.storageEpoch)
  }

  static var onboardingCompleted: Bool {
    get { defaults.bool(forKey: Keys.onboardingCompleted) }
    set { defaults.set(newValue, forKey: Keys.onboardingCompleted) }
  }

  static func loadBasket() -> [BasketLine] {
    guard let data = defaults.data(forKey: Keys.basket) else { return [] }
    return (try? JSONDecoder().decode([BasketLine].self, from: data)) ?? []
  }

  static func saveBasket(_ lines: [BasketLine]) {
    guard let data = try? JSONEncoder().encode(lines) else { return }
    defaults.set(data, forKey: Keys.basket)
  }

  static func loadOrders() -> [PlacedOrder] {
    guard let data = defaults.data(forKey: Keys.orders) else { return [] }
    return (try? JSONDecoder().decode([PlacedOrder].self, from: data)) ?? []
  }

  static func saveOrders(_ orders: [PlacedOrder]) {
    guard let data = try? JSONEncoder().encode(orders) else { return }
    defaults.set(data, forKey: Keys.orders)
  }

  static func loadReservations() -> [TableReservation] {
    guard let data = defaults.data(forKey: Keys.reservations) else { return [] }
    return (try? JSONDecoder().decode([TableReservation].self, from: data)) ?? []
  }

  static func saveReservations(_ reservations: [TableReservation]) {
    guard let data = try? JSONEncoder().encode(reservations) else { return }
    defaults.set(data, forKey: Keys.reservations)
  }

  static func loadEventTickets() -> [EventTicket] {
    guard let data = defaults.data(forKey: Keys.eventTickets) else { return [] }
    return (try? JSONDecoder().decode([EventTicket].self, from: data)) ?? []
  }

  static func saveEventTickets(_ tickets: [EventTicket]) {
    guard let data = try? JSONEncoder().encode(tickets) else { return }
    defaults.set(data, forKey: Keys.eventTickets)
  }

  static func loadDiscoveryCompleted() -> [String] {
    defaults.stringArray(forKey: Keys.discoveries) ?? []
  }

  static func saveDiscoveryCompleted(_ ids: [String]) {
    defaults.set(ids, forKey: Keys.discoveries)
  }
}
