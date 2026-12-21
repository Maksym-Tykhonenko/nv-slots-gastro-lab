import Foundation

struct GastroEvent: Identifiable, Hashable {
  let id: String
  let title: String
  let cardSummary: String
  let descriptionParagraphs: [String]
  let programme: [String]
  let hostName: String
  let hostRole: String
  let time: String
  let durationMinutes: Int
  let places: Int
  let price: Int
  let imageAsset: String
  let date: Date

  var priceLabel: String { "€\(price)" }
  var hostLabel: String { "\(hostName) · \(hostRole)" }
  var durationLabel: String {
    let hours = durationMinutes / 60
    let minutes = durationMinutes % 60
    if hours > 0, minutes > 0 { return "\(hours) h \(minutes) min" }
    if hours > 0 { return "\(hours) h" }
    return "\(minutes) min"
  }

  var shortDateTimeLabel: String {
    "\(BookingFormatters.shortDayMonth.string(from: date)) · \(time)"
  }

  var longDateTimeLabel: String {
    "\(BookingFormatters.longWeekdayDate.string(from: date)) · \(time)"
  }

  var longDateLabel: String {
    BookingFormatters.longWeekdayDate.string(from: date)
  }

  var metaLine: String {
    "\(time) · \(durationMinutes) min · \(places) places · \(priceLabel) per person"
  }
}

struct EventTicket: Identifiable, Hashable, Codable {
  let id: String
  let eventId: String
  let eventTitle: String
  let date: Date
  let time: String
  let participants: Int
  let total: Int
  let reference: String
  var reminderEnabled: Bool
  let createdAt: Date

  var shortSummary: String {
    "\(BookingFormatters.shortDayMonth.string(from: date)) · \(time) · \(participants) people"
  }

  var totalLabel: String { "€\(total)" }
  var reminderLabel: String { reminderEnabled ? "On" : "Off" }
}
