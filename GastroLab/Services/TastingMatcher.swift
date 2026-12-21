import Foundation

enum TastingMatcher {
  struct BuildOutcome {
    let result: TastingSetResult?
    let errorMessage: String?
  }

  static func build(from answers: TastingAnswers) -> BuildOutcome {
    guard let direction = answers.direction,
          let size = answers.size,
          let adventure = answers.adventure,
          let drinkPref = answers.drink else {
      return BuildOutcome(result: nil, errorMessage: "Please complete every question.")
    }

    if let unknown = unrecognizedCustomIngredient(answers.customAvoid) {
      return BuildOutcome(
        result: nil,
        errorMessage: "We couldn’t match “\(unknown)” to an ingredient. Please clarify or remove it before revealing your set."
      )
    }

    let sizeOrder: [SetSize] = {
      switch size {
      case .full: return [.full, .signature, .light]
      case .signature: return [.signature, .light]
      case .light: return [.light]
      }
    }()

    var lastFailure: BuildOutcome?
    for candidateSize in sizeOrder {
      let outcome = buildExact(
        answers: answers,
        direction: direction,
        size: candidateSize,
        requestedSize: size,
        adventure: adventure,
        drinkPref: drinkPref
      )
      if outcome.result != nil { return outcome }
      lastFailure = outcome
    }
    return lastFailure ?? insufficient()
  }

  private static func buildExact(
    answers: TastingAnswers,
    direction: TastingDirection,
    size: SetSize,
    requestedSize: SetSize,
    adventure: AdventureLevel,
    drinkPref: DrinkPreference
  ) -> BuildOutcome {
    let pool = MenuData.all.filter { isCompatible($0, answers: answers, direction: direction) }
    let structure = requiredStructure(direction: direction, size: size)

    var selectedFood: [MenuItem] = []
    var usedIds = Set<String>()
    var coveredFlavors = Set<FlavorPreference>()

    for slot in structure.foodSlots {
      let candidates = pool
        .filter { !usedIds.contains($0.id) && matchesSlot($0, slot: slot, direction: direction) }
        .sorted {
          score($0, answers: answers, adventure: adventure, covered: coveredFlavors)
            > score($1, answers: answers, adventure: adventure, covered: coveredFlavors)
        }

      guard let pick = pickBest(from: candidates, selected: selectedFood) else {
        return insufficient()
      }
      selectedFood.append(pick)
      usedIds.insert(pick.id)
      coveredFlavors.formUnion(TastingCatalog.flavorTags(for: pick.id).intersection(answers.flavors))
    }

    let drinksNeeded = size.drinkCount
    var selectedDrinks: [MenuItem] = []
    let drinkPool = pool.filter { $0.category == .drinks && !usedIds.contains($0.id) }
    let rankedDrinks = rankDrinks(drinkPool, preference: drinkPref, foods: selectedFood, answers: answers, adventure: adventure)

    for drink in rankedDrinks.prefix(drinksNeeded) {
      selectedDrinks.append(drink)
      usedIds.insert(drink.id)
    }

    if selectedDrinks.count < drinksNeeded {
      return insufficient()
    }

    let orderedFood = orderFood(selectedFood)
    var courses: [TastingCourse] = []
    for item in orderedFood {
      if item.category == .mains {
        courses.append(TastingCourse(id: UUID().uuidString, menuItemId: item.id, roleLabel: "Course \(courses.count + 1) · Main"))
      } else {
        courses.append(TastingCourse(id: UUID().uuidString, menuItemId: item.id, roleLabel: "Course \(courses.count + 1) · Dessert"))
      }
    }
    for (index, drink) in selectedDrinks.enumerated() {
      let label = selectedDrinks.count == 1 ? "Drink" : "Drink \(index + 1)"
      courses.append(TastingCourse(id: UUID().uuidString, menuItemId: drink.id, roleLabel: label))
    }

    var resultAnswers = answers
    resultAnswers.size = size
    let warning: String? = size == requestedSize
      ? nil
      : "There aren’t enough matching items for this set size. Try a smaller set or edit your preferences."

    return BuildOutcome(
      result: TastingSetResult(
        name: setName(direction: direction, size: size),
        explanation: "Selected around your preferences, from the first savoury bite to the final sip.",
        courses: courses,
        answers: resultAnswers,
        warning: warning
      ),
      errorMessage: nil
    )
  }

  static func alternatives(for course: TastingCourse, in result: TastingSetResult) -> [MenuItem] {
    guard let current = course.item,
          let direction = result.answers.direction else { return [] }
    let used = Set(result.courses.map(\.menuItemId))
    return MenuData.all.filter { candidate in
      candidate.id != current.id
        && !used.contains(candidate.id)
        && candidate.category == current.category
        && isCompatible(candidate, answers: result.answers, direction: direction)
        && matchesReplacementSlot(candidate, current: current, direction: direction)
    }
    .sorted {
      score($0, answers: result.answers, adventure: result.answers.adventure ?? .openDiscovery, covered: [])
        > score($1, answers: result.answers, adventure: result.answers.adventure ?? .openDiscovery, covered: [])
    }
  }

  static func replace(courseId: String, with itemId: String, in result: TastingSetResult) -> TastingSetResult {
    var updated = result
    guard let index = updated.courses.firstIndex(where: { $0.id == courseId }),
          let newItem = MenuData.item(id: itemId) else { return result }
    let role: String
    if newItem.category == .drinks {
      role = updated.courses[index].roleLabel.contains("Drink") ? updated.courses[index].roleLabel : "Drink"
    } else if newItem.category == .mains {
      role = updated.courses[index].roleLabel
    } else {
      role = updated.courses[index].roleLabel
    }
    updated.courses[index] = TastingCourse(id: courseId, menuItemId: itemId, roleLabel: role)
    return updated
  }

  // MARK: - Filters

  private static func isCompatible(_ item: MenuItem, answers: TastingAnswers, direction: TastingDirection) -> Bool {
    switch answers.dietary {
    case .noPreference: break
    case .vegetarian:
      guard item.isVegetarian else { return false }
    case .vegan:
      guard item.isVegan else { return false }
    }

    if direction == .plantBased && !item.isVegan { return false }

    let excluded = answers.excludedAllergens
    if !excluded.isEmpty {
      let itemAllergens = Set(item.allergens)
      if !itemAllergens.isDisjoint(with: excluded) { return false }
      if excluded.contains("Tree Nuts"),
         item.allergens.contains(where: { $0.localizedCaseInsensitiveContains("nut") }) {
        return false
      }
      if excluded.contains("Crustaceans"),
         item.allergens.contains(where: {
           $0.localizedCaseInsensitiveContains("mollusc")
             || $0.localizedCaseInsensitiveContains("shellfish")
             || $0.localizedCaseInsensitiveContains("crustacean")
             || $0.localizedCaseInsensitiveContains("scallop")
         }) {
        return false
      }
    }

    let avoid = answers.customAvoid.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    if !avoid.isEmpty {
      let haystack = (item.ingredients + [item.title, item.fullDescription]).joined(separator: " ").lowercased()
      if haystack.contains(avoid) { return false }
    }

    return true
  }

  private static func unrecognizedCustomIngredient(_ raw: String) -> String? {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return nil }
    let needle = trimmed.lowercased()
    let known = Set(
      MenuData.all.flatMap { item in
        item.ingredients.map { $0.lowercased() } + [item.title.lowercased()]
      }
    )
    if known.contains(where: { $0.contains(needle) || needle.contains($0) }) {
      return nil
    }
    // Allow common words that appear in descriptions
    let corpus = MenuData.all.map { ($0.fullDescription + " " + $0.shortDescription).lowercased() }.joined(separator: " ")
    if corpus.contains(needle) { return nil }
    return trimmed
  }

  // MARK: - Structure

  private enum FoodSlot {
    case seafoodMain
    case veganMain
    case anyMain
    case dessert
    case veganDessert
  }

  private struct Structure {
    let foodSlots: [FoodSlot]
  }

  private static func requiredStructure(direction: TastingDirection, size: SetSize) -> Structure {
    switch (direction, size) {
    case (.seafood, .light): return Structure(foodSlots: [.seafoodMain, .dessert])
    case (.seafood, .signature): return Structure(foodSlots: [.seafoodMain, .seafoodMain, .dessert])
    case (.seafood, .full): return Structure(foodSlots: [.seafoodMain, .seafoodMain, .dessert, .dessert])
    case (.plantBased, .light): return Structure(foodSlots: [.veganMain, .veganDessert])
    case (.plantBased, .signature): return Structure(foodSlots: [.veganMain, .veganMain, .veganDessert])
    case (.plantBased, .full): return Structure(foodSlots: [.veganMain, .veganMain, .veganDessert, .veganDessert])
    case (.dessertFocused, .light): return Structure(foodSlots: [.dessert, .dessert])
    case (.dessertFocused, .signature): return Structure(foodSlots: [.dessert, .dessert, .dessert])
    case (.dessertFocused, .full): return Structure(foodSlots: [.dessert, .dessert, .dessert, .dessert])
    case (.mixed, .light): return Structure(foodSlots: [.anyMain, .dessert])
    case (.mixed, .signature): return Structure(foodSlots: [.anyMain, .anyMain, .dessert])
    case (.mixed, .full): return Structure(foodSlots: [.anyMain, .anyMain, .dessert, .dessert])
    }
  }

  private static func matchesSlot(_ item: MenuItem, slot: FoodSlot, direction: TastingDirection) -> Bool {
    switch slot {
    case .seafoodMain:
      return item.category == .mains && TastingCatalog.mainDirection(for: item.id) == .seafood
    case .veganMain:
      return item.category == .mains && item.isVegan
    case .anyMain:
      return item.category == .mains
    case .dessert:
      return item.category == .desserts
    case .veganDessert:
      return item.category == .desserts && item.isVegan
    }
  }

  private static func matchesReplacementSlot(_ candidate: MenuItem, current: MenuItem, direction: TastingDirection) -> Bool {
    if current.category == .drinks { return candidate.category == .drinks }
    if current.category == .desserts {
      return direction == .plantBased ? candidate.isVegan : true
    }
    if current.category == .mains {
      switch direction {
      case .seafood: return TastingCatalog.mainDirection(for: candidate.id) == .seafood
      case .plantBased: return candidate.isVegan
      case .dessertFocused, .mixed: return true
      }
    }
    return true
  }

  // MARK: - Scoring

  private static func score(
    _ item: MenuItem,
    answers: TastingAnswers,
    adventure: AdventureLevel,
    covered: Set<FlavorPreference>
  ) -> Int {
    var value = 0
    let tags = TastingCatalog.flavorTags(for: item.id)
    for flavor in answers.flavors where tags.contains(flavor) {
      value += 3
      if !covered.contains(flavor) { value += 2 }
    }
    if TastingCatalog.experimentalLevel(for: item.id) == adventure.experimentalTarget {
      value += 2
    }
    // Soft priority lists from the brief
    value += priorityBoost(item.id, adventure: adventure)
    return value
  }

  private static func priorityBoost(_ id: String, adventure: AdventureLevel) -> Int {
    let familiar = ["beef-smoked-cherry", "duck-orange-reimagined", "chocolate-temperature-play"]
    let discovery = ["sea-bass-citrus-clouds", "mushroom-umami-mosaic", "strawberry-pearl-garden"]
    let surprise = ["tomato-sphere-garden", "mango-liquid-heart", "vanilla-egg-surprise", "rosewater-berry-veil"]
    switch adventure {
    case .familiarTwist: return familiar.contains(id) ? 2 : 0
    case .openDiscovery: return discovery.contains(id) ? 2 : 0
    case .surpriseMe: return surprise.contains(id) ? 2 : 0
    }
  }

  private static func pickBest(from candidates: [MenuItem], selected: [MenuItem]) -> MenuItem? {
    guard !candidates.isEmpty else { return nil }
    let usedKeys = Set(selected.map { TastingCatalog.primaryIngredientKey(for: $0.id) })
    if let diverse = candidates.first(where: { !usedKeys.contains(TastingCatalog.primaryIngredientKey(for: $0.id)) }) {
      return diverse
    }
    return candidates.first
  }

  private static func orderFood(_ items: [MenuItem]) -> [MenuItem] {
    let mains = items.filter { $0.category == .mains }.sorted {
      richness($0) < richness($1)
    }
    let desserts = items.filter { $0.category == .desserts }
    return mains + desserts
  }

  private static func richness(_ item: MenuItem) -> Int {
    switch TastingCatalog.mainDirection(for: item.id) {
    case .seafood: return 1
    case .plantBased: return 2
    case .meat: return 3
    case .none: return 2
    }
  }

  private static func rankDrinks(
    _ drinks: [MenuItem],
    preference: DrinkPreference,
    foods: [MenuItem],
    answers: TastingAnswers,
    adventure: AdventureLevel
  ) -> [MenuItem] {
    let preferredIds: Set<String> = {
      switch preference {
      case .citrusRefreshing: return ["violet-citrus-fizz", "cucumber-pearl-cooler"]
      case .berryFloral: return ["pink-berry-mist", "hibiscus-ruby-spark", "mango-passion-float"]
      case .coffeeTea: return ["espresso-cloud", "matcha-velvet", "smoked-apple-amber"]
      case .chooseForMe: return autoDrinkIds(for: foods)
      }
    }()

    return drinks.sorted { lhs, rhs in
      let lBoost = preferredIds.contains(lhs.id) ? 10 : 0
      let rBoost = preferredIds.contains(rhs.id) ? 10 : 0
      let lScore = lBoost + score(lhs, answers: answers, adventure: adventure, covered: [])
      let rScore = rBoost + score(rhs, answers: answers, adventure: adventure, covered: [])
      return lScore > rScore
    }
  }

  private static func autoDrinkIds(for foods: [MenuItem]) -> Set<String> {
    let tags = Set(foods.flatMap { TastingCatalog.flavorTags(for: $0.id) })
    if tags.contains(.freshCitrusy) { return ["violet-citrus-fizz", "cucumber-pearl-cooler"] }
    if tags.contains(.fruityFloral) { return ["pink-berry-mist", "mango-passion-float", "hibiscus-ruby-spark"] }
    if tags.contains(.sweetCreamy) || tags.contains(.richUmami) {
      return ["espresso-cloud", "matcha-velvet", "smoked-apple-amber"]
    }
    return ["violet-citrus-fizz", "pink-berry-mist", "espresso-cloud"]
  }

  private static func insufficient() -> BuildOutcome {
    BuildOutcome(
      result: nil,
      errorMessage: "There aren’t enough matching items for this set size. Try a smaller set or edit your preferences."
    )
  }

  private static func setName(direction: TastingDirection, size: SetSize) -> String {
    "\(direction.title) · \(size.title)"
  }

}
