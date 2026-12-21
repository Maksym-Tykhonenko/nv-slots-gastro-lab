import Foundation

enum RestaurantArea: String, CaseIterable, Identifiable, Hashable, Codable {
  case mainDining = "Main Dining Room"
  case openKitchen = "Open Kitchen"

  var id: String { rawValue }
  var title: String { rawValue }
}

struct AttachedTastingSetItem: Identifiable, Hashable, Codable {
  var id: String { menuItemId }
  let menuItemId: String
  let title: String
  let price: Int

  var priceLabel: String { "€\(price)" }
}

struct AttachedTastingSet: Hashable, Codable {
  let items: [AttachedTastingSetItem]

  var total: Int { items.reduce(0) { $0 + $1.price } }
  var itemCount: Int { items.count }
  var totalLabel: String { "€\(total)" }

  static func from(result: TastingSetResult) -> AttachedTastingSet {
    AttachedTastingSet(
      items: result.courses.compactMap { course in
        guard let item = course.item else { return nil }
        return AttachedTastingSetItem(
          menuItemId: item.id,
          title: item.title,
          price: item.price
        )
      }
    )
  }
}

struct TableReservation: Identifiable, Hashable, Codable {
  let id: String
  let reference: String
  let date: Date
  let time: String
  let guests: Int
  let area: RestaurantArea
  let dietary: DietaryPreference
  let allergens: [String]
  let comment: String
  let tastingSet: AttachedTastingSet?
  let createdAt: Date

  var startDate: Date {
    let calendar = Calendar.current
    let parts = time.split(separator: ":").compactMap { Int($0) }
    guard parts.count == 2 else { return date }
    return calendar.date(
      bySettingHour: parts[0],
      minute: parts[1],
      second: 0,
      of: date
    ) ?? date
  }

  var shortDateLabel: String {
    BookingFormatters.shortDayMonth.string(from: date)
  }

  var longDateLabel: String {
    BookingFormatters.longWeekdayDate.string(from: date)
  }

  var cardTitle: String {
    "\(shortDateLabel) · \(time)"
  }

  var guestsAreaLabel: String {
    "\(guests) guests · \(area.title)"
  }

  var tastingSummary: String? {
    guard let tastingSet else { return nil }
    return "Tasting set attached (\(tastingSet.itemCount) items, \(tastingSet.totalLabel))"
  }

  var allergensLabel: String {
    allergens.isEmpty ? "No allergies" : allergens.joined(separator: ", ")
  }
}

enum BookingFormatters {
  static let shortDayMonth: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_GB")
    formatter.dateFormat = "EEE d MMM"
    return formatter
  }()

  static let longWeekdayDate: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_GB")
    formatter.dateFormat = "EEEE, d MMMM yyyy"
    return formatter
  }()

  static let monthAbbrev: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_GB")
    formatter.dateFormat = "MMM"
    return formatter
  }()

  static let weekdayShort: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_GB")
    formatter.dateFormat = "EEE d MMM"
    return formatter
  }()

  static func countdown(to date: Date, now: Date = .now) -> String {
    let interval = max(0, Int(date.timeIntervalSince(now)))
    let days = interval / 86_400
    let hours = (interval % 86_400) / 3_600
    let minutes = (interval % 3_600) / 60
    let seconds = interval % 60
    if days > 0 {
      return String(format: "%dd %02dh %02dm %02ds", days, hours, minutes, seconds)
    }
    return String(format: "%02dh %02dm %02ds", hours, minutes, seconds)
  }
}

extension AllergenOption {
  var bookingTitle: String {
    switch self {
    case .treeNuts: return "Almonds / Tree Nuts"
    default: return rawValue
    }
  }
}
