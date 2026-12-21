import Foundation

enum MenuCategory: String, CaseIterable, Identifiable, Hashable {
  case mains
  case desserts
  case drinks

  var id: String { rawValue }

  var title: String {
    switch self {
    case .mains: return "Mains"
    case .desserts: return "Desserts"
    case .drinks: return "Drinks"
    }
  }
}

struct MenuItem: Identifiable, Hashable {
  let id: String
  let category: MenuCategory
  let title: String
  let shortDescription: String
  let fullDescription: String
  let price: Int
  let imageAsset: String
  let ingredients: [String]
  let allergens: [String]
  let portion: String
  let plating: String
  let modifications: [String]
  let tags: [String]
  let isVegan: Bool
  let isVegetarian: Bool

  var priceLabel: String { "€\(price)" }
}

struct BasketLine: Identifiable, Hashable, Codable {
  var id: String { "\(menuItemId)|\(modifications.sorted().joined(separator: ","))" }
  let menuItemId: String
  var quantity: Int
  var modifications: [String]

  var unitPrice: Int {
    MenuData.item(id: menuItemId)?.price ?? 0
  }

  var lineTotal: Int { unitPrice * quantity }
}

struct PlacedOrder: Identifiable, Hashable, Codable {
  let id: String
  let reference: String
  let tableNumber: String
  let placedAt: Date
  let lines: [BasketLine]
  let total: Int

  var itemCount: Int { lines.reduce(0) { $0 + $1.quantity } }
}
