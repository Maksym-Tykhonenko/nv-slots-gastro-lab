import Foundation

enum TastingCatalog {
  static func flavorTags(for id: String) -> Set<FlavorPreference> {
    flavors[id] ?? []
  }

  static func experimentalLevel(for id: String) -> Int {
    levels[id] ?? 2
  }

  static func mainDirection(for id: String) -> MainDirection? {
    directions[id]
  }

  static func primaryIngredientKey(for id: String) -> String {
    switch id {
    case "tomato-sphere-garden": return "tomato"
    case "sea-bass-citrus-clouds": return "seabass"
    case "mushroom-umami-mosaic": return "mushroom"
    case "beef-smoked-cherry": return "beef"
    case "scallop-pearl-tide": return "scallop"
    case "beetroot-velvet": return "beetroot"
    case "duck-orange-reimagined": return "duck"
    case "cauliflower-cloudscape": return "cauliflower"
    case "chocolate-temperature-play": return "chocolate"
    case "strawberry-pearl-garden": return "strawberry"
    case "lemon-cloud-illusion": return "lemon"
    case "mango-liquid-heart": return "mango"
    case "pistachio-glasshouse": return "pistachio"
    case "vanilla-egg-surprise": return "vanilla"
    case "black-sesame-eclipse": return "sesame"
    case "rosewater-berry-veil": return "berry"
    case "violet-citrus-fizz": return "citrus"
    case "pink-berry-mist": return "berry"
    case "espresso-cloud": return "coffee"
    case "cucumber-pearl-cooler": return "cucumber"
    case "mango-passion-float": return "mango"
    case "hibiscus-ruby-spark": return "hibiscus"
    case "matcha-velvet": return "matcha"
    case "smoked-apple-amber": return "apple"
    default: return id
    }
  }

  private static let directions: [String: MainDirection] = [
    "tomato-sphere-garden": .plantBased,
    "sea-bass-citrus-clouds": .seafood,
    "mushroom-umami-mosaic": .plantBased,
    "beef-smoked-cherry": .meat,
    "scallop-pearl-tide": .seafood,
    "beetroot-velvet": .plantBased,
    "duck-orange-reimagined": .meat,
    "cauliflower-cloudscape": .plantBased,
  ]

  private static let levels: [String: Int] = [
    "tomato-sphere-garden": 3,
    "sea-bass-citrus-clouds": 2,
    "mushroom-umami-mosaic": 2,
    "beef-smoked-cherry": 1,
    "scallop-pearl-tide": 2,
    "beetroot-velvet": 2,
    "duck-orange-reimagined": 1,
    "cauliflower-cloudscape": 2,
    "chocolate-temperature-play": 1,
    "strawberry-pearl-garden": 2,
    "lemon-cloud-illusion": 2,
    "mango-liquid-heart": 3,
    "pistachio-glasshouse": 2,
    "vanilla-egg-surprise": 3,
    "black-sesame-eclipse": 2,
    "rosewater-berry-veil": 3,
    "violet-citrus-fizz": 2,
    "pink-berry-mist": 2,
    "espresso-cloud": 1,
    "cucumber-pearl-cooler": 2,
    "mango-passion-float": 2,
    "hibiscus-ruby-spark": 2,
    "matcha-velvet": 1,
    "smoked-apple-amber": 2,
  ]

  private static let flavors: [String: Set<FlavorPreference>] = [
    "tomato-sphere-garden": [.freshCitrusy],
    "sea-bass-citrus-clouds": [.freshCitrusy],
    "mushroom-umami-mosaic": [.richUmami],
    "beef-smoked-cherry": [.richUmami, .fruityFloral],
    "scallop-pearl-tide": [.freshCitrusy, .richUmami],
    "beetroot-velvet": [.richUmami, .fruityFloral],
    "duck-orange-reimagined": [.richUmami, .freshCitrusy],
    "cauliflower-cloudscape": [.richUmami],
    "chocolate-temperature-play": [.sweetCreamy],
    "strawberry-pearl-garden": [.fruityFloral],
    "lemon-cloud-illusion": [.freshCitrusy, .sweetCreamy],
    "mango-liquid-heart": [.fruityFloral],
    "pistachio-glasshouse": [.sweetCreamy, .fruityFloral],
    "vanilla-egg-surprise": [.sweetCreamy, .fruityFloral],
    "black-sesame-eclipse": [.sweetCreamy, .freshCitrusy],
    "rosewater-berry-veil": [.fruityFloral],
    "violet-citrus-fizz": [.freshCitrusy],
    "pink-berry-mist": [.fruityFloral],
    "espresso-cloud": [.richUmami, .sweetCreamy],
    "cucumber-pearl-cooler": [.freshCitrusy],
    "mango-passion-float": [.fruityFloral],
    "hibiscus-ruby-spark": [.fruityFloral],
    "matcha-velvet": [.richUmami, .sweetCreamy],
    "smoked-apple-amber": [.fruityFloral, .richUmami],
  ]
}
