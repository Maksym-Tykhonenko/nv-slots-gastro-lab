import Foundation

enum AppDates {
  static func daysFromNow(_ offset: Int, from reference: Date = .now) -> Date {
    let calendar = Calendar.current
    let start = calendar.startOfDay(for: reference)
    return calendar.date(byAdding: .day, value: offset, to: start) ?? start
  }
}
