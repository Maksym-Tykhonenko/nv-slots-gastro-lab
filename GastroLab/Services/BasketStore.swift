import Foundation
import Observation

@Observable
@MainActor
final class BasketStore {
  private(set) var lines: [BasketLine] = []
  private(set) var placedOrders: [PlacedOrder] = []
  var tableNumber: String = ""

  var itemCount: Int { lines.reduce(0) { $0 + $1.quantity } }
  var total: Int { lines.reduce(0) { $0 + $1.lineTotal } }
  var totalLabel: String { "€\(total)" }
  var canConfirm: Bool { !lines.isEmpty && !tableNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

  init() {
    lines = AppStorageService.loadBasket()
    placedOrders = AppStorageService.loadOrders()
  }

  func add(itemId: String, quantity: Int, modifications: [String]) {
    let mods = modifications.sorted()
    if let index = lines.firstIndex(where: { $0.menuItemId == itemId && $0.modifications == mods }) {
      lines[index].quantity = min(10, lines[index].quantity + quantity)
    } else {
      lines.append(BasketLine(menuItemId: itemId, quantity: quantity, modifications: mods))
    }
    persistBasket()
  }

  func setQuantity(for lineId: String, quantity: Int) {
    guard let index = lines.firstIndex(where: { $0.id == lineId }) else { return }
    lines[index].quantity = max(1, min(10, quantity))
    persistBasket()
  }

  func remove(lineId: String) {
    lines.removeAll { $0.id == lineId }
    persistBasket()
  }

  func clearBasket() {
    lines = []
    persistBasket()
  }

  @discardableResult
  func confirmOrder() -> PlacedOrder? {
    guard canConfirm else { return nil }
    let reference = "ORD-" + String((0..<6).map { _ in "ABCDEFGHJKLMNPQRSTUVWXYZ0123456789".randomElement()! })
    let order = PlacedOrder(
      id: UUID().uuidString,
      reference: reference,
      tableNumber: tableNumber.trimmingCharacters(in: .whitespacesAndNewlines),
      placedAt: .now,
      lines: lines,
      total: total
    )
    placedOrders.insert(order, at: 0)
    AppStorageService.saveOrders(placedOrders)
    clearBasket()
    return order
  }

  private func persistBasket() {
    AppStorageService.saveBasket(lines)
  }
}
