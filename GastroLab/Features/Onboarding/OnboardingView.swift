import SwiftUI

struct OnboardingView: View {
  let onFinished: () -> Void

  @State private var stepIndex = 0

  private var steps: [OnboardingStep] { OnboardingData.steps }
  private var current: OnboardingStep { steps[stepIndex] }
  private var isLast: Bool { stepIndex == steps.count - 1 }

  var body: some View {
    GeometryReader { geo in
      VStack(spacing: 0) {
        header

        Image(current.imageAsset)
          .resizable()
          .scaledToFill()
          .frame(maxWidth: .infinity)
          .frame(minHeight: 280, maxHeight: AppLayout.heroImageHeight)
          .clipped()
          .background(AppColors.card)
          .padding(.top, AppSpacing.sm)
          .frame(maxHeight: .infinity)

        AppTypography.sectionTitle(current.title)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.top, AppSpacing.xxxl)

        AppTypography.body(current.subtitle)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.top, AppSpacing.md)

        progressBars
          .padding(.top, AppSpacing.xxl)

        PrimaryButton(title: current.buttonLabel) { advance() }
          .padding(.top, AppSpacing.xxl)
          .padding(.bottom, AppSpacing.lg)
      }
      .padding(.horizontal, AppLayout.screenPadding)
      .frame(width: geo.size.width, height: geo.size.height)
    }
    .safeAreaPadding(.top)
    .safeAreaPadding(.bottom)
    .background(AppColors.background.ignoresSafeArea())
  }

  private var header: some View {
    HStack {
      Spacer(minLength: 0)
      if current.showSkip {
        Button(action: completeOnboarding) {
          AppTypography.skipLabel("Skip")
            .frame(height: AppLayout.minTouchTarget)
            .padding(.horizontal, AppSpacing.sm)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
      } else {
        Color.clear.frame(width: 44, height: AppLayout.minTouchTarget)
      }
    }
    .frame(height: AppLayout.minTouchTarget)
  }

  private var progressBars: some View {
    HStack(spacing: AppSpacing.sm) {
      ForEach(0..<steps.count, id: \.self) { index in
        Capsule()
          .fill(index <= stepIndex ? AppColors.accent : AppColors.border)
          .frame(height: 4)
          .frame(maxWidth: .infinity)
      }
    }
  }

  private func advance() {
    if isLast {
      completeOnboarding()
    } else {
      withAnimation(.easeInOut(duration: 0.2)) {
        stepIndex += 1
      }
    }
  }

  private func completeOnboarding() {
    AppStorageService.onboardingCompleted = true
    onFinished()
  }
}
