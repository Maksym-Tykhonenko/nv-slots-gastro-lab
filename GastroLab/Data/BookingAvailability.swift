import Foundation

struct BookingDay: Identifiable, Hashable {
  let id: Date
  let date: Date

  var dayNumber: String {
    "\(Calendar.current.component(.day, from: date))"
  }

  var weekdayLabel: String {
    BookingFormatters.weekdayShort.string(from: date)
  }

  var monthLabel: String {
    BookingFormatters.monthAbbrev.string(from: date)
  }
}

struct BookingTimeSlot: Identifiable, Hashable {
  let id: String
  let label: String
  let period: Period
  let isAvailable: Bool

  enum Period: String {
    case lunch = "Lunch"
    case dinner = "Dinner"
  }
}

enum BookingAvailability {
  static let guestRange = 1...8

  static func upcomingDays(count: Int = 14, from reference: Date = .now) -> [BookingDay] {
    let calendar = Calendar.current
    let start = calendar.startOfDay(for: reference)
    return (0..<count).compactMap { offset in
      guard let date = calendar.date(byAdding: .day, value: offset, to: start) else { return nil }
      return BookingDay(id: date, date: date)
    }
  }

  static func slots(for date: Date) -> [BookingTimeSlot] {
    let lunch = ["12:00", "12:30", "13:00", "13:30", "14:00"]
    let dinner = ["18:00", "18:30", "19:00", "19:30", "20:00", "20:30", "21:00", "21:30"]
    let daySeed = Calendar.current.component(.day, from: date)
      + Calendar.current.component(.month, from: date) * 31

    func available(_ time: String, index: Int) -> Bool {
      // Deterministic “booked” slots so the form matches Figma’s mixed availability.
      let timeSeed = time.unicodeScalars.reduce(0) { $0 + Int($1.value) }
      let hash = abs(daySeed * 17 + index * 13 + timeSeed * 7)
      return hash % 5 != 0
    }

    var slots: [BookingTimeSlot] = []
    for (index, time) in lunch.enumerated() {
      slots.append(
        BookingTimeSlot(
          id: "lunch-\(time)",
          label: time,
          period: .lunch,
          isAvailable: available(time, index: index)
        )
      )
    }
    for (index, time) in dinner.enumerated() {
      slots.append(
        BookingTimeSlot(
          id: "dinner-\(time)",
          label: time,
          period: .dinner,
          isAvailable: available(time, index: index + 10)
        )
      )
    }
    return slots
  }
}
