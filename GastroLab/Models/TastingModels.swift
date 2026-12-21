import Foundation

enum DietaryPreference: String, CaseIterable, Identifiable, Hashable, Codable {
  case noPreference
  case vegetarian
  case vegan

  var id: String { rawValue }

  var title: String {
    switch self {
    case .noPreference: return "No preference"
    case .vegetarian: return "Vegetarian"
    case .vegan: return "Vegan"
    }
  }
}

enum AllergenOption: String, CaseIterable, Identifiable, Hashable {
  case milk = "Milk"
  case eggs = "Eggs"
  case wheat = "Wheat / Gluten"
  case soy = "Soy"
  case peanuts = "Peanuts"
  case treeNuts = "Tree Nuts"
  case fish = "Fish"
  case shellfish = "Crustaceans"
  case sesame = "Sesame"
  case none = "No allergies"

  var id: String { rawValue }
}

enum TastingDirection: String, CaseIterable, Identifiable, Hashable {
  case seafood
  case plantBased
  case dessertFocused
  case mixed

  var id: String { rawValue }

  var title: String {
    switch self {
    case .seafood: return "Seafood"
    case .plantBased: return "Plant-Based"
    case .dessertFocused: return "Dessert-Focused"
    case .mixed: return "Mixed"
    }
  }

  var subtitle: String {
    switch self {
    case .seafood: return "Fish and scallops with fresh accents and delicate textures."
    case .plantBased: return "Vegetables, herbs, and plant-based ingredients in unexpected forms."
    case .dessertFocused: return "Sweet creations, liquid centres, and playful plating."
    case .mixed: return "A balanced sequence through savoury dishes and desserts."
    }
  }
}

enum FlavorPreference: String, CaseIterable, Identifiable, Hashable {
  case freshCitrusy
  case richUmami
  case fruityFloral
  case sweetCreamy

  var id: String { rawValue }

  var title: String {
    switch self {
    case .freshCitrusy: return "Fresh & Citrusy"
    case .richUmami: return "Rich & Umami"
    case .fruityFloral: return "Fruity & Floral"
    case .sweetCreamy: return "Sweet & Creamy"
    }
  }

  var subtitle: String {
    switch self {
    case .freshCitrusy: return "Bright acidity, fresh herbs, and refreshing finishes."
    case .richUmami: return "Deep savoury flavours, roasted notes, and creamy textures."
    case .fruityFloral: return "Berries, tropical fruit, rose, and delicate aromas."
    case .sweetCreamy: return "Chocolate, vanilla, coconut, and soft indulgent textures."
    }
  }
}

enum AdventureLevel: String, CaseIterable, Identifiable, Hashable {
  case familiarTwist
  case openDiscovery
  case surpriseMe

  var id: String { rawValue }

  var title: String {
    switch self {
    case .familiarTwist: return "Familiar with a Twist"
    case .openDiscovery: return "Open to Discovery"
    case .surpriseMe: return "Surprise Me"
    }
  }

  var subtitle: String {
    switch self {
    case .familiarTwist: return "Recognisable ingredients with a subtle molecular touch."
    case .openDiscovery: return "A mix of familiar flavours and unexpected textures."
    case .surpriseMe: return "Unusual forms, playful plating, and bold contrasts."
    }
  }

  var experimentalTarget: Int {
    switch self {
    case .familiarTwist: return 1
    case .openDiscovery: return 2
    case .surpriseMe: return 3
    }
  }
}

enum SetSize: String, CaseIterable, Identifiable, Hashable {
  case light
  case signature
  case full

  var id: String { rawValue }

  var title: String {
    switch self {
    case .light: return "Light Discovery"
    case .signature: return "Signature Experience"
    case .full: return "Full Exploration"
    }
  }

  var subtitle: String {
    switch self {
    case .light: return "2 food items + 1 drink"
    case .signature: return "3 food items + 1 drink"
    case .full: return "4 food items + 2 drinks"
    }
  }

  var drinkCount: Int {
    switch self {
    case .light, .signature: return 1
    case .full: return 2
    }
  }

  var durationLabel: String {
    switch self {
    case .light: return "45–60 min"
    case .signature: return "75–90 min"
    case .full: return "105–120 min"
    }
  }
}

enum DrinkPreference: String, CaseIterable, Identifiable, Hashable {
  case citrusRefreshing
  case berryFloral
  case coffeeTea
  case chooseForMe

  var id: String { rawValue }

  var title: String {
    switch self {
    case .citrusRefreshing: return "Citrus & Refreshing"
    case .berryFloral: return "Berry & Floral"
    case .coffeeTea: return "Coffee & Tea"
    case .chooseForMe: return "Choose for Me"
    }
  }

  var subtitle: String {
    switch self {
    case .citrusRefreshing: return "Bright, crisp drinks with a refreshing finish."
    case .berryFloral: return "Fruit-forward drinks with delicate botanical notes."
    case .coffeeTea: return "Espresso, matcha, or aromatic tea-based creations."
    case .chooseForMe: return "Let the food selection guide your drinks."
    }
  }
}

enum MainDirection: String, Hashable {
  case seafood
  case plantBased
  case meat
}

struct TastingAnswers: Hashable {
  var dietary: DietaryPreference = .noPreference
  var allergens: Set<AllergenOption> = [.none]
  var customAvoid: String = ""
  var direction: TastingDirection?
  var flavors: Set<FlavorPreference> = []
  var adventure: AdventureLevel?
  var size: SetSize?
  var drink: DrinkPreference?

  var canAdvanceDiet: Bool { true }
  var canAdvanceDirection: Bool { direction != nil }
  var canAdvanceFlavors: Bool { !flavors.isEmpty && flavors.count <= 2 }
  var canAdvanceAdventure: Bool { adventure != nil }
  var canAdvanceSize: Bool { size != nil }
  var canAdvanceDrink: Bool { drink != nil }

  var excludedAllergens: Set<String> {
    Set(allergens.filter { $0 != .none }.map(\.rawValue))
  }
}

struct TastingCourse: Identifiable, Hashable {
  let id: String
  let menuItemId: String
  let roleLabel: String

  var item: MenuItem? { MenuData.item(id: menuItemId) }
}

struct TastingSetResult: Hashable {
  var name: String
  var explanation: String
  var courses: [TastingCourse]
  var answers: TastingAnswers
  var warning: String?

  var total: Int {
    courses.compactMap { $0.item?.price }.reduce(0, +)
  }

  var durationLabel: String {
    answers.size?.durationLabel ?? "—"
  }
}
