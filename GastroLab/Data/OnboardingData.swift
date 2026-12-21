import Foundation

struct OnboardingStep: Identifiable, Hashable {
  var id: String { title }
  let title: String
  let subtitle: String
  let imageAsset: String
  let buttonLabel: String
  let showSkip: Bool
}

enum OnboardingData {
  static let steps: [OnboardingStep] = [
    OnboardingStep(
      title: "A New Dimension of Taste",
      subtitle: "Explore molecular dishes, unexpected textures, and drinks designed to surprise.",
      imageAsset: "gastro-lab-splash-bg",
      buttonLabel: "Next",
      showSkip: true
    ),
    OnboardingStep(
      title: "Find Your Tasting Set",
      subtitle: "Answer six questions to discover a selection of dishes and drinks matched to your preferences.",
      imageAsset: "gastro-lab-onboard-2",
      buttonLabel: "Next",
      showSkip: true
    ),
    OnboardingStep(
      title: "Plan an Extraordinary Evening",
      subtitle: "Reserve your table and discover chef-led dinners, blind tastings, and hands-on workshops.",
      imageAsset: "gastro-lab-onboard-3",
      buttonLabel: "Next",
      showSkip: true
    ),
    OnboardingStep(
      title: "Discover Every Bite",
      subtitle: "Learn how to enjoy each dish and track the culinary discoveries you have tried.",
      imageAsset: "gastro-lab-onboard-4",
      buttonLabel: "Get Started",
      showSkip: false
    ),
  ]
}
