import Foundation
import Observation

@Observable
@MainActor
final class EventTicketStore {
  private(set) var tickets: [EventTicket] = []
  var preferTicketsSegment = false

  init() {
    tickets = AppStorageService.loadEventTickets()
  }

  @discardableResult
  func reserve(event: GastroEvent, participants: Int) -> EventTicket {
    let ticket = EventTicket(
      id: UUID().uuidString,
      eventId: event.id,
      eventTitle: event.title,
      date: event.date,
      time: event.time,
      participants: participants,
      total: event.price * participants,
      reference: makeReference(),
      reminderEnabled: false,
      createdAt: .now
    )
    tickets.insert(ticket, at: 0)
    persist()
    return ticket
  }

  func setReminder(ticketId: String, enabled: Bool) {
    guard let index = tickets.firstIndex(where: { $0.id == ticketId }) else { return }
    tickets[index].reminderEnabled = enabled
    persist()
  }

  func ticket(id: String) -> EventTicket? {
    tickets.first { $0.id == id }
  }

  private func makeReference() -> String {
    let alphabet = Array("ABCDEFGHJKLMNPQRSTUVWXYZ0123456789")
    let suffix = String((0..<6).map { _ in alphabet.randomElement()! })
    return "EVT-\(suffix)"
  }

  private func persist() {
    AppStorageService.saveEventTickets(tickets)
  }
}
