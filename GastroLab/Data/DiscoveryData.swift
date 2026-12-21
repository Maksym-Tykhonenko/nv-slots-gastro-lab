import Foundation

enum DiscoveryLink: Hashable, Identifiable {
  case menuItem(String)
  case event(String)
  case label(String)

  var id: String {
    switch self {
    case .menuItem(let id): return "menu-\(id)"
    case .event(let id): return "event-\(id)"
    case .label(let text): return "label-\(text)"
    }
  }

  var title: String {
    switch self {
    case .menuItem(let id):
      return MenuData.item(id: id)?.title ?? id
    case .event(let id):
      guard let event = EventData.event(id: id) else { return id }
      let shortTitle = event.title.split(separator: ":").first.map(String.init) ?? event.title
      return "\(shortTitle) · \(BookingFormatters.shortDayMonth.string(from: event.date))"
    case .label(let text):
      return text
    }
  }
}

struct DiscoveryChallenge: Identifiable, Hashable {
  let id: String
  let title: String
  let description: String
  let links: [DiscoveryLink]
}

enum DiscoveryData {
  static let all: [DiscoveryChallenge] = [
    DiscoveryChallenge(
      id: "savoury-sphere",
      title: "Try a savoury sphere",
      description: "Taste a liquid-filled sphere that bursts with savoury flavour.",
      links: [
        .menuItem("tomato-sphere-garden"),
        .event("texture-lab-spheres-foams")
      ]
    ),
    DiscoveryChallenge(
      id: "espuma",
      title: "Taste an espuma",
      description: "Experience a light, airy foam that melts as soon as it touches your tongue.",
      links: [
        .menuItem("sea-bass-citrus-clouds"),
        .menuItem("lemon-cloud-illusion"),
        .menuItem("espresso-cloud")
      ]
    ),
    DiscoveryChallenge(
      id: "edible-paper",
      title: "Try edible paper",
      description: "Dissolve a thin sheet of flavoured paper on your tongue.",
      links: [
        .menuItem("tomato-sphere-garden"),
        .menuItem("strawberry-pearl-garden")
      ]
    ),
    DiscoveryChallenge(
      id: "warm-cold",
      title: "Explore warm and cold in one bite",
      description: "Notice how two temperatures play against each other in one spoonful.",
      links: [
        .menuItem("chocolate-temperature-play")
      ]
    ),
    DiscoveryChallenge(
      id: "unexpected-form",
      title: "Discover a familiar flavour in an unexpected form",
      description: "Meet a well-known taste as a pearl, mist, or gel.",
      links: [
        .menuItem("strawberry-pearl-garden"),
        .menuItem("pink-berry-mist"),
        .event("chefs-table-molecular-signatures")
      ]
    ),
    DiscoveryChallenge(
      id: "crisp-creamy",
      title: "Combine crisp and creamy textures",
      description: "Pair a crunchy element with a silky one for contrast.",
      links: [
        .menuItem("mushroom-umami-mosaic"),
        .menuItem("lemon-cloud-illusion")
      ]
    ),
    DiscoveryChallenge(
      id: "blind-tasting",
      title: "Experience a blind tasting",
      description: "Taste without sight and let aroma and texture lead.",
      links: [
        .event("blind-tasting-beyond-appearance")
      ]
    ),
    DiscoveryChallenge(
      id: "spheres-foams-workshop",
      title: "Explore how spheres and foams are made",
      description: "Learn the technique behind spherification and espuma in a hands-on session.",
      links: [
        .event("texture-lab-spheres-foams"),
        .event("texture-lab-spheres-foams-encore")
      ]
    ),
  ]
}
