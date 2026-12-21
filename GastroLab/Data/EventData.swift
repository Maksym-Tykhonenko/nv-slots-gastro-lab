import Foundation

enum EventData {
  static let all: [GastroEvent] = {
    // Offsets from today so listings stay upcoming relative to launch date.
    return [
      GastroEvent(
        id: "chefs-table-molecular-signatures",
        title: "Chef’s Table: Molecular Signatures",
        cardSummary: "An intimate chef-led dinner exploring the restaurant’s signature molecular creations.",
        descriptionParagraphs: [
          "Take a seat beside the open kitchen for a guided sequence through the restaurant’s signature creations. Chef Adrian Cole introduces each course and explains how familiar ingredients become unexpected textures. The menu moves from delicate savoury spheres to a carefully composed dessert.",
          "Watch selected finishing techniques as the kitchen prepares each plate in front of you. Between courses, discover why temperature, aroma, and plating change the way a dish is experienced. The evening ends with an informal conversation and an opportunity to ask the chef questions."
        ],
        programme: [
          "Welcome drink at the counter",
          "Signature courses finished live",
          "Technique notes between plates",
          "Questions with the chef",
          "Closing dessert"
        ],
        hostName: "Adrian Cole",
        hostRole: "Executive Chef",
        time: "18:30",
        durationMinutes: 120,
        places: 12,
        price: 95,
        imageAsset: "gastro-lab-event-chefs-table-molecular-signatures",
        date: AppDates.daysFromNow(3)
      ),
      GastroEvent(
        id: "blind-tasting-beyond-appearance",
        title: "Blind Tasting: Beyond Appearance",
        cardSummary: "Discover how aroma, texture, and temperature shape flavour when sight takes a break.",
        descriptionParagraphs: [
          "Discover what happens when you experience food without seeing its colour or shape. A guided selection of small dishes invites you to identify ingredients through aroma, texture, and temperature. Each tasting is followed by a reveal that connects your impressions with the actual composition.",
          "Your host encourages you to share guesses and compare impressions with the group. Explore how expectations influence familiar flavours and why the same ingredient can feel surprisingly different. The experience concludes with a final unmasked tasting that brings all the senses together."
        ],
        programme: [
          "Blindfold briefing",
          "Guided blind tastings",
          "Group impressions and reveals",
          "Expectation vs flavour discussion",
          "Final unmasked tasting"
        ],
        hostName: "Olivia Reed",
        hostRole: "Tasting Curator",
        time: "19:00",
        durationMinutes: 90,
        places: 16,
        price: 65,
        imageAsset: "gastro-lab-event-blind-tasting-beyond-appearance",
        date: AppDates.daysFromNow(5)
      ),
      GastroEvent(
        id: "texture-lab-spheres-foams",
        title: "Texture Lab: Spheres & Foams",
        cardSummary: "A hands-on introduction to delicate spheres, airy foams, and modern plating.",
        descriptionParagraphs: [
          "Step into a practical workshop dedicated to two distinctive molecular kitchen techniques. Under the chef’s guidance, create flavour-filled spheres and light culinary foams using prepared ingredients and specialist tools. Learn how small changes in preparation affect structure, consistency, and plating.",
          "Work at your own station before combining your creations into a small tasting plate. The chef shows how to balance soft textures with crisp elements and fresh garnishes. Finish by tasting your results and discussing how each technique changes the eating experience."
        ],
        programme: [
          "Technique introduction",
          "Create flavour-filled spheres",
          "Prepare light culinary foams",
          "Compose a tasting plate",
          "Group tasting and feedback"
        ],
        hostName: "Marcus Vale",
        hostRole: "Development Chef",
        time: "17:00",
        durationMinutes: 105,
        places: 10,
        price: 75,
        imageAsset: "gastro-lab-event-texture-lab-spheres-foams",
        date: AppDates.daysFromNow(8)
      ),
      GastroEvent(
        id: "pairing-studio-bites-botanicals",
        title: "Pairing Studio: Bites & Botanicals",
        cardSummary: "Explore unexpected connections between molecular bites and botanical drinks.",
        descriptionParagraphs: [
          "Explore a sequence of molecular bites paired with carefully crafted non-alcoholic botanical drinks. Each pairing highlights a different relationship between acidity, sweetness, bitterness, and aroma. Discover how a sip can sharpen a flavour, soften a rich texture, or reveal an unexpected ingredient.",
          "Your host introduces the ingredients and explains the idea behind each combination. Compare contrasting and complementary pairings through short guided tasting exercises. The evening finishes with a personal choice of your favourite bite and drink combination."
        ],
        programme: [
          "Botanical drink briefing",
          "Guided bite and drink pairings",
          "Contrast vs harmony exercises",
          "Favourite combination selection",
          "Closing tasting notes"
        ],
        hostName: "Sophie Lane",
        hostRole: "Beverage Curator",
        time: "19:30",
        durationMinutes: 90,
        places: 18,
        price: 70,
        imageAsset: "gastro-lab-event-pairing-studio-bites-botanicals",
        date: AppDates.daysFromNow(9)
      ),
      GastroEvent(
        id: "seasonal-reveal-new-collection",
        title: "Seasonal Reveal: The New Collection",
        cardSummary: "Be among the first to taste the kitchen’s new seasonal creations.",
        descriptionParagraphs: [
          "Discover a new seasonal collection through a tasting menu presented by the kitchen team. Each course centres on an ingredient selected for its character, freshness, and creative possibilities. Modern techniques introduce unexpected forms while keeping the ingredient’s flavour at the centre.",
          "Hear how the chefs developed the dishes from early ideas to finished plates. Selected courses include a short look at their final assembly. Share your impressions at the end of the evening and choose the creation you would most like to taste again."
        ],
        programme: [
          "Seasonal collection introduction",
          "Tasting menu courses",
          "Selected finishing moments",
          "Development stories from the kitchen",
          "Guest favourite vote"
        ],
        hostName: "Adrian Cole",
        hostRole: "Executive Chef",
        time: "18:00",
        durationMinutes: 110,
        places: 20,
        price: 85,
        imageAsset: "gastro-lab-event-seasonal-reveal-new-collection",
        date: AppDates.daysFromNow(13)
      ),
      GastroEvent(
        id: "sweet-illusions-dessert-atelier",
        title: "Sweet Illusions: Dessert Atelier",
        cardSummary: "Discover desserts that challenge appearances through surprising shapes and textures.",
        descriptionParagraphs: [
          "Enter a dessert-focused experience where appearances offer only part of the story. Taste creations with liquid centres, translucent layers, and delicate crisp domes. Pastry Chef Emma Laurent explains how shape and texture can transform expectations before the first bite.",
          "Watch a plated dessert come together during a live finishing at the pass. Then assemble a small dessert of your own using prepared creams, gels, and decorative elements. The session ends with a guided tasting that explores balance between sweetness, acidity, and texture."
        ],
        programme: [
          "Illusion dessert tasting",
          "Live finishing at the pass",
          "Assemble your own dessert",
          "Sweetness, acidity, and texture notes",
          "Guided group tasting"
        ],
        hostName: "Emma Laurent",
        hostRole: "Pastry Chef",
        time: "16:00",
        durationMinutes: 100,
        places: 12,
        price: 68,
        imageAsset: "gastro-lab-event-sweet-illusions-dessert-atelier",
        date: AppDates.daysFromNow(14)
      ),
      GastroEvent(
        id: "temperature-play-warm-meets-cold",
        title: "Temperature Play: Warm Meets Cold",
        cardSummary: "A guided tasting built around the contrast between warm and cold components.",
        descriptionParagraphs: [
          "Explore dishes designed around the meeting of warm and cold components. A guided tasting reveals how serving temperature affects aroma, texture, and the perception of sweetness. Each course invites you to try elements separately before bringing them together in one bite.",
          "The chef explains how the kitchen times each component to preserve its intended contrast. Compare a warm chocolate centre with cold cream and discover similar contrasts in savoury dishes. Finish with a discussion of the combinations that felt most surprising to you."
        ],
        programme: [
          "Warm and cold briefing",
          "Separate component tasting",
          "Combined contrast bites",
          "Chocolate centre with cold cream",
          "Surprise combinations discussion"
        ],
        hostName: "Daniel Brooks",
        hostRole: "Sous Chef",
        time: "19:00",
        durationMinutes: 80,
        places: 14,
        price: 62,
        imageAsset: "gastro-lab-event-temperature-play-warm-meets-cold",
        date: AppDates.daysFromNow(16)
      ),
      GastroEvent(
        id: "edible-design-plate-your-imagination",
        title: "Edible Design: Plate Your Imagination",
        cardSummary: "Create a contemporary tasting plate with edible paper, gels, and crisp elements.",
        descriptionParagraphs: [
          "Discover how a plate becomes a composition through colour, shape, and edible structure. Your host introduces translucent sheets, flavoured gels, crisp elements, and carefully placed sauces. A live plating walkthrough shows how spacing and proportion guide attention without overcrowding the dish.",
          "Use a selection of prepared ingredients to design your own savoury tasting plate. Experiment with different arrangements while receiving individual guidance on balance and plating. Complete the workshop by tasting your creation and comparing how its components work together."
        ],
        programme: [
          "Edible materials introduction",
          "Live plating walkthrough",
          "Design your tasting plate",
          "Individual plating guidance",
          "Taste and compare compositions"
        ],
        hostName: "Isabella Hart",
        hostRole: "Culinary Workshop Lead",
        time: "15:30",
        durationMinutes: 120,
        places: 10,
        price: 78,
        imageAsset: "gastro-lab-event-edible-design-plate-your-imagination",
        date: AppDates.daysFromNow(20)
      ),
      GastroEvent(
        id: "texture-lab-spheres-foams-encore",
        title: "Texture Lab: Spheres & Foams",
        cardSummary: "A hands-on introduction to delicate spheres, airy foams, and modern plating.",
        descriptionParagraphs: [
          "Step into a practical workshop dedicated to two distinctive molecular kitchen techniques. Under the chef’s guidance, create flavour-filled spheres and light culinary foams using prepared ingredients and specialist tools. Learn how small changes in preparation affect structure, consistency, and plating.",
          "Work at your own station before combining your creations into a small tasting plate. The chef shows how to balance soft textures with crisp elements and fresh garnishes. Finish by tasting your results and discussing how each technique changes the eating experience."
        ],
        programme: [
          "Technique introduction",
          "Create flavour-filled spheres",
          "Prepare light culinary foams",
          "Compose a tasting plate",
          "Group tasting and feedback"
        ],
        hostName: "Marcus Vale",
        hostRole: "Development Chef",
        time: "17:00",
        durationMinutes: 105,
        places: 10,
        price: 75,
        imageAsset: "gastro-lab-event-texture-lab-spheres-foams",
        date: AppDates.daysFromNow(17)
      ),
    ]
  }()

  static func event(id: String) -> GastroEvent? {
    all.first { $0.id == id }
  }
}
