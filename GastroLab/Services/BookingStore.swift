import Foundation
import Observation

@Observable
@MainActor
final class BookingStore {
  private(set) var reservations: [TableReservation] = []
  var draftTastingSet: AttachedTastingSet?
  var shouldAttachDraftOnNextBook = false
  var pendingOpenForm = false

  var nextVisit: TableReservation? {
    reservations
      .filter { $0.startDate > .now.addingTimeInterval(-30 * 60) }
      .sorted { $0.startDate < $1.startDate }
      .first
  }

  init() {
    reservations = AppStorageService.loadReservations()
  }

  func saveDraftTastingSet(from result: TastingSetResult) {
    draftTastingSet = AttachedTastingSet.from(result: result)
  }

  func prepareBookWithTastingSet(from result: TastingSetResult) {
    saveDraftTastingSet(from: result)
    shouldAttachDraftOnNextBook = true
    pendingOpenForm = true
  }

  func consumePendingOpenForm() -> Bool {
    guard pendingOpenForm else { return false }
    pendingOpenForm = false
    return true
  }

  @discardableResult
  func confirm(
    date: Date,
    time: String,
    guests: Int,
    area: RestaurantArea,
    dietary: DietaryPreference,
    allergens: Set<AllergenOption>,
    comment: String,
    attachTastingSet: Bool
  ) -> TableReservation {
    let allergenLabels = allergens
      .filter { $0 != .none }
      .map(\.bookingTitle)
      .sorted()
    let tasting = attachTastingSet ? draftTastingSet : nil
    let reservation = TableReservation(
      id: UUID().uuidString,
      reference: makeReference(),
      date: Calendar.current.startOfDay(for: date),
      time: time,
      guests: guests,
      area: area,
      dietary: dietary,
      allergens: allergenLabels,
      comment: comment.trimmingCharacters(in: .whitespacesAndNewlines),
      tastingSet: tasting,
      createdAt: .now
    )
    reservations.insert(reservation, at: 0)
    persist()
    shouldAttachDraftOnNextBook = false
    return reservation
  }

  private func makeReference() -> String {
    let alphabet = Array("ABCDEFGHJKLMNPQRSTUVWXYZ0123456789")
    let suffix = String((0..<6).map { _ in alphabet.randomElement()! })
    return "RES-\(suffix)"
  }

  private func persist() {
    AppStorageService.saveReservations(reservations)
  }
}
