import Foundation

struct TastingGuideEntry: Identifiable, Hashable {
  let id: String
  let steps: [TastingGuideStep]

  var menuItem: MenuItem? { MenuData.item(id: id) }
}

struct TastingGuideStep: Identifiable, Hashable {
  var id: String { "\(number)-\(title)" }
  let number: Int
  let title: String
  let body: String
}

enum GuideData {
  static let all: [TastingGuideEntry] = [
    entry(
      "tomato-sphere-garden",
      [
        "Place a tomato sphere in your mouth whole and gently press it against your palate to release its liquid centre.",
        "Taste a little basil gel with the olive crumble to explore the herbal and savoury notes.",
        "Combine the remaining sphere with the gel and crumble, then finish with the crisp edible herb paper."
      ]
    ),
    entry(
      "sea-bass-citrus-clouds",
      [
        "Try a small piece of sea bass on its own, including some caramelised skin.",
        "Pair the next bite with citrus espuma and a little shaved fennel.",
        "Add a few lemon pearls to your final bite and notice how their acidity brightens the fish."
      ]
    ),
    entry(
      "mushroom-umami-mosaic",
      [
        "Begin with a roasted mushroom to experience its deep savoury flavour.",
        "Combine another piece with mushroom gel and parmesan foam, exploring the different textures.",
        "Finish with a rice crisp topped with a little of each component for a crunchy, creamy bite."
      ]
    ),
    entry(
      "beef-smoked-cherry",
      [
        "Taste a slice of beef on its own to appreciate its seared exterior and tender centre.",
        "Add a small amount of smoked cherry gel to the next bite.",
        "Combine the beef with potato purée and a little crisp shallot, noticing the balance of richness, fruit, and crunch."
      ]
    ),
    entry(
      "scallop-pearl-tide",
      [
        "Cut a scallop in half and taste one piece on its own, including its caramelised seared surface.",
        "Pair the remaining half with cauliflower cream and a small cucumber ribbon.",
        "Add a few seaweed pearls to the next bite for a delicate savoury finish."
      ]
    ),
    entry(
      "beetroot-velvet",
      [
        "Taste a piece of roasted beetroot to explore its natural sweetness and earthy flavour.",
        "Combine the next piece with cashew cream and a small balsamic sphere.",
        "Finish with a beetroot crisp, adding a little cream to contrast its delicate crunch."
      ]
    ),
    entry(
      "duck-orange-reimagined",
      [
        "Begin with a slice of duck that includes both the meat and crisp skin.",
        "Add a little orange gel to your next bite, noticing how the acidity balances the richness.",
        "Combine the duck with carrot espuma and toasted buckwheat for a soft, crisp, and savoury finish."
      ]
    ),
    entry(
      "cauliflower-cloudscape",
      [
        "Try a small piece of roasted cauliflower on its own, including a caramelised edge.",
        "Combine the next bite with white bean cream and a little curry foam.",
        "Add a few herb oil pearls and notice how their fresh flavour lifts the warm spices."
      ]
    ),
    entry(
      "chocolate-temperature-play",
      [
        "Gently open the fondant with your spoon to release its warm chocolate centre.",
        "Combine a little warm fondant with cold vanilla cream in one spoonful to experience the temperature contrast.",
        "Break off a piece of cocoa tuile and add it to the next bite for a delicate crunch."
      ]
    ),
    entry(
      "strawberry-pearl-garden",
      [
        "Begin with a small spoonful of strawberry pearls and gently press them against your palate.",
        "Combine the next spoonful with coconut cream and a little mint gel.",
        "Finish with a piece of edible rice paper, tasting its crisp texture alongside the soft cream."
      ]
    ),
    entry(
      "lemon-cloud-illusion",
      [
        "Taste a small spoonful of lemon mousse on its own to explore its light texture and citrus flavour.",
        "Add yoghurt espuma to the next bite and notice its gentle tang.",
        "Combine both with almond crumble for a balance of airy, creamy, and crisp textures."
      ]
    ),
    entry(
      "mango-liquid-heart",
      [
        "Gently open the mango sphere with your spoon to release its liquid centre.",
        "Taste the mango on its own, then add a small amount of passion fruit gel.",
        "Combine the remaining fruit with coconut snow and notice the contrast between bright acidity and soft coconut."
      ]
    ),
    entry(
      "pistachio-glasshouse",
      [
        "Gently crack the clear sugar dome with the back of your spoon.",
        "Taste the pistachio cream on its own, then pair it with a little raspberry gel.",
        "Add small pieces of the sugar dome and pastry flakes to the next spoonful for a crisp finish."
      ]
    ),
    entry(
      "vanilla-egg-surprise",
      [
        "Open the egg-shaped vanilla mousse with your spoon to reveal the mango centre.",
        "Taste the vanilla and mango separately before combining them in one bite.",
        "Add a little buttery crumble to explore the contrast between the smooth filling and crisp nest."
      ]
    ),
    entry(
      "black-sesame-eclipse",
      [
        "Cut into the black sesame mousse to reveal its bright yuzu centre.",
        "Taste a small amount of mousse on its own, then combine it with the citrus filling.",
        "Add white chocolate cream and a small piece of sesame brittle to balance the roasted notes with sweetness and crunch."
      ]
    ),
    entry(
      "rosewater-berry-veil",
      [
        "Take a small spoonful of berries with a piece of the translucent rosewater veil.",
        "Add lychee cream to the next bite and notice how its softness complements the fruit.",
        "Finish with berry pearls, combining them with the remaining components for a fresh, floral final spoonful."
      ]
    ),
  ]

  static func entry(id: String) -> TastingGuideEntry? {
    all.first { $0.id == id }
  }

  static func filtered(_ filter: GuideFilter) -> [TastingGuideEntry] {
    switch filter {
    case .all: return all
    case .mains: return all.filter { $0.menuItem?.category == .mains }
    case .desserts: return all.filter { $0.menuItem?.category == .desserts }
    }
  }

  private static let stepTitles = ["Taste first", "Combine", "Notice"]

  private static func entry(_ id: String, _ bodies: [String]) -> TastingGuideEntry {
    let steps = bodies.enumerated().map { index, body in
      TastingGuideStep(
        number: index + 1,
        title: stepTitles[min(index, stepTitles.count - 1)],
        body: body
      )
    }
    return TastingGuideEntry(id: id, steps: steps)
  }
}

enum GuideFilter: String, CaseIterable, Identifiable {
  case all
  case mains
  case desserts

  var id: String { rawValue }

  var title: String {
    switch self {
    case .all: return "All"
    case .mains: return "Mains"
    case .desserts: return "Desserts"
    }
  }
}
