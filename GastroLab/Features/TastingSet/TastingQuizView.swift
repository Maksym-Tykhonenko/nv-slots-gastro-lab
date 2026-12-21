import SwiftUI

struct TastingQuizView: View {
  @Binding var answers: TastingAnswers
  let onFinished: () -> Void
  let onCancelToIntro: () -> Void

  @Environment(\.dismiss) private var dismiss
  @State private var step = 0

  private let totalSteps = 6

  var body: some View {
    VStack(spacing: 0) {
      header
      progress
        .padding(.horizontal, AppLayout.screenPadding)
        .padding(.top, AppSpacing.xl)

      ScrollView {
        stepContent
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.top, AppSpacing.xl)
          .padding(.bottom, AppSpacing.xxxl)
      }
      .scrollIndicators(.hidden)
      .scrollDismissesKeyboard(.interactively)

      footer
    }
    .background(AppColors.background.ignoresSafeArea())
    .toolbar(.hidden, for: .navigationBar)
  }

  private var header: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text("Tasting Set")
        .font(.system(size: 22, weight: .bold))
        .foregroundStyle(AppColors.textPrimary)
      Text("Step \(step + 1) of \(totalSteps)")
        .font(.system(size: 12, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(.horizontal, AppLayout.screenPadding)
    .frame(minHeight: 64)
    .overlay(alignment: .bottom) {
      Rectangle().fill(AppColors.border).frame(height: 1)
    }
  }

  private var progress: some View {
    HStack(spacing: 4) {
      ForEach(0..<totalSteps, id: \.self) { index in
        Capsule()
          .fill(index <= step ? AppColors.accent : AppColors.cardElevated)
          .frame(height: 4)
          .frame(maxWidth: .infinity)
      }
    }
  }

  @ViewBuilder
  private var stepContent: some View {
    Text("Step \(step + 1) of \(totalSteps)")
      .font(.system(size: 14, weight: .semibold))
      .foregroundStyle(AppColors.price)
      .frame(maxWidth: .infinity, alignment: .leading)

    switch step {
    case 0: dietStep
    case 1: directionStep
    case 2: flavorStep
    case 3: adventureStep
    case 4: sizeStep
    default: drinkStep
    }
  }

  private var dietStep: some View {
    VStack(alignment: .leading, spacing: 0) {
      questionTitle("Any dietary preferences or allergies?")
      Text("Tell us what to include and what to leave out.")
        .font(.system(size: 14, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
        .padding(.top, AppSpacing.sm)

      AppTypography.sectionLabel("Dietary preference")
        .padding(.top, AppSpacing.xxl)

      HStack(spacing: AppSpacing.sm) {
        ForEach(DietaryPreference.allCases) { option in
          selectChip(
            title: option.title,
            selected: answers.dietary == option
          ) {
            answers.dietary = option
            if option != .noPreference, answers.direction == .seafood {
              answers.direction = nil
            }
          }
        }
      }
      .padding(.top, AppSpacing.md)

      AppTypography.sectionLabel("Allergens to exclude")
        .padding(.top, AppSpacing.xxl)

      allergenWrap
        .padding(.top, AppSpacing.md)

      AppTypography.sectionLabel("Other ingredients to avoid")
        .padding(.top, AppSpacing.xxl)

      TextField("Enter an ingredient", text: $answers.customAvoid)
        .font(.system(size: 16, weight: .regular))
        .foregroundStyle(AppColors.textPrimary)
        .padding(.horizontal, AppSpacing.lg)
        .frame(height: 48)
        .background(AppColors.card)
        .overlay(
          RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
            .stroke(AppColors.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
        .padding(.top, AppSpacing.md)

      Text("Your preferences apply to every dish and drink in your set.")
        .font(.system(size: 13, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
        .padding(.top, AppSpacing.md)
    }
  }

  private var allergenWrap: some View {
    let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)
    return LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
      ForEach(AllergenOption.allCases) { option in
        selectChip(
          title: option.rawValue,
          selected: answers.allergens.contains(option),
          expands: true
        ) {
          toggleAllergen(option)
        }
      }
    }
  }

  private var directionStep: some View {
    VStack(alignment: .leading, spacing: 0) {
      questionTitle("Which direction would you like to explore?")
      Text("Choose the focus of your tasting experience.")
        .font(.system(size: 14, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
        .padding(.top, AppSpacing.sm)

      VStack(spacing: AppSpacing.md) {
        ForEach(TastingDirection.allCases) { option in
          let disabled = (option == .seafood) && answers.dietary != .noPreference
          optionCard(
            title: option.title,
            subtitle: option.subtitle,
            selected: answers.direction == option,
            disabled: disabled
          ) {
            answers.direction = option
          }
        }
      }
      .padding(.top, AppSpacing.xxl)
    }
  }

  private var flavorStep: some View {
    VStack(alignment: .leading, spacing: 0) {
      questionTitle("Which flavours do you enjoy most?")
      Text("Select up to two.")
        .font(.system(size: 14, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
        .padding(.top, AppSpacing.sm)

      VStack(spacing: AppSpacing.md) {
        ForEach(FlavorPreference.allCases) { option in
          let selected = answers.flavors.contains(option)
          optionCard(
            title: option.title,
            subtitle: option.subtitle,
            selected: selected,
            disabled: false
          ) {
            toggleFlavor(option)
          }
        }
      }
      .padding(.top, AppSpacing.xxl)
    }
  }

  private var adventureStep: some View {
    VStack(alignment: .leading, spacing: 0) {
      questionTitle("How adventurous are you feeling?")
      Text("Choose your preferred level of surprise.")
        .font(.system(size: 14, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
        .padding(.top, AppSpacing.sm)

      VStack(spacing: AppSpacing.md) {
        ForEach(AdventureLevel.allCases) { option in
          optionCard(
            title: option.title,
            subtitle: option.subtitle,
            selected: answers.adventure == option,
            disabled: false
          ) {
            answers.adventure = option
          }
        }
      }
      .padding(.top, AppSpacing.xxl)
    }
  }

  private var sizeStep: some View {
    VStack(alignment: .leading, spacing: 0) {
      questionTitle("How much would you like to taste?")
      Text("Choose the size of your experience. Each set is designed for one guest.")
        .font(.system(size: 14, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
        .padding(.top, AppSpacing.sm)

      VStack(spacing: AppSpacing.md) {
        ForEach(SetSize.allCases) { option in
          optionCard(
            title: option.title,
            subtitle: option.subtitle,
            selected: answers.size == option,
            disabled: false
          ) {
            answers.size = option
          }
        }
      }
      .padding(.top, AppSpacing.xxl)

      Text("The final price depends on the dishes and drinks selected.")
        .font(.system(size: 13, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
        .padding(.top, AppSpacing.lg)
    }
  }

  private var drinkStep: some View {
    VStack(alignment: .leading, spacing: 0) {
      questionTitle("What would you like to drink?")
      Text("All drinks are non-alcoholic.")
        .font(.system(size: 14, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
        .padding(.top, AppSpacing.sm)

      VStack(spacing: AppSpacing.md) {
        ForEach(DrinkPreference.allCases) { option in
          optionCard(
            title: option.title,
            subtitle: option.subtitle,
            selected: answers.drink == option,
            disabled: false
          ) {
            answers.drink = option
          }
        }
      }
      .padding(.top, AppSpacing.xxl)
    }
  }

  private var footer: some View {
    VStack(spacing: 0) {
      Rectangle().fill(AppColors.border).frame(height: 1)
      HStack(spacing: AppSpacing.md) {
        SecondaryButton(title: "Back") { goBack() }
        PrimaryButton(title: step == totalSteps - 1 ? "Reveal My Set" : "Next", disabled: !canAdvance) {
          goNext()
        }
      }
      .padding(.horizontal, AppLayout.screenPadding)
      .padding(.vertical, AppSpacing.md)
    }
    .background(AppColors.tabBar)
  }

  private var canAdvance: Bool {
    switch step {
    case 0: return answers.canAdvanceDiet
    case 1: return answers.canAdvanceDirection
    case 2: return answers.canAdvanceFlavors
    case 3: return answers.canAdvanceAdventure
    case 4: return answers.canAdvanceSize
    default: return answers.canAdvanceDrink
    }
  }

  private func goBack() {
    if step == 0 {
      onCancelToIntro()
    } else {
      step -= 1
    }
  }

  private func goNext() {
    if step == totalSteps - 1 {
      onFinished()
    } else {
      step += 1
    }
  }

  private func toggleAllergen(_ option: AllergenOption) {
    if option == .none {
      answers.allergens = [.none]
      return
    }
    answers.allergens.remove(.none)
    if answers.allergens.contains(option) {
      answers.allergens.remove(option)
      if answers.allergens.isEmpty { answers.allergens = [.none] }
    } else {
      answers.allergens.insert(option)
    }
  }

  private func toggleFlavor(_ option: FlavorPreference) {
    if answers.flavors.contains(option) {
      answers.flavors.remove(option)
    } else if answers.flavors.count < 2 {
      answers.flavors.insert(option)
    }
  }

  private func questionTitle(_ text: String) -> some View {
    Text(text)
      .font(.system(size: 24, weight: .bold))
      .foregroundStyle(AppColors.textPrimary)
      .padding(.top, AppSpacing.xs)
  }

  private func selectChip(
    title: String,
    selected: Bool,
    expands: Bool = false,
    action: @escaping () -> Void
  ) -> some View {
    Button(action: action) {
      HStack(spacing: AppSpacing.sm) {
        if selected {
          Image(systemName: "checkmark")
            .font(.system(size: 12, weight: .semibold))
        }
        Text(title)
          .font(.system(size: 14, weight: .medium))
          .lineLimit(1)
          .minimumScaleFactor(0.75)
      }
      .foregroundStyle(selected ? AppColors.textPrimary : AppColors.textSecondary)
      .padding(.horizontal, AppSpacing.md)
      .frame(maxWidth: expands ? .infinity : nil)
      .frame(height: 44)
      .background(selected ? AppColors.cardElevated : AppColors.card)
      .overlay(
        RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
          .stroke(selected ? AppColors.accent : AppColors.border, lineWidth: 1)
      )
      .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
    }
    .buttonStyle(.plain)
  }

  private func optionCard(
    title: String,
    subtitle: String,
    selected: Bool,
    disabled: Bool,
    action: @escaping () -> Void
  ) -> some View {
    Button(action: action) {
      VStack(alignment: .leading, spacing: AppSpacing.xs) {
        Text(title)
          .font(.system(size: 16, weight: .semibold))
          .foregroundStyle(AppColors.textPrimary)
        Text(subtitle)
          .font(.system(size: 13, weight: .regular))
          .foregroundStyle(AppColors.textSecondary)
          .multilineTextAlignment(.leading)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.horizontal, AppSpacing.lg)
      .padding(.vertical, AppSpacing.md)
      .background(selected ? AppColors.cardElevated : AppColors.card)
      .overlay(
        RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
          .stroke(selected ? AppColors.accent : AppColors.border, lineWidth: 1)
      )
      .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
      .opacity(disabled ? 0.35 : 1)
    }
    .buttonStyle(.plain)
    .disabled(disabled)
  }
}
