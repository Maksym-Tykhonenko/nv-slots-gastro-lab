import SwiftUI

enum TastingRoute: Hashable {
  case quiz
  case result
}

struct TastingSetView: View {
  var onPathDepthChange: ((Int) -> Void)? = nil

  @Environment(BookingStore.self) private var booking
  @Environment(\.selectAppTab) private var selectAppTab
  @State private var path = NavigationPath()
  @State private var answers = TastingAnswers()
  @State private var result: TastingSetResult?
  @State private var buildError: String?

  var body: some View {
    NavigationStack(path: $path) {
      intro
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: TastingRoute.self) { route in
          switch route {
          case .quiz:
            TastingQuizView(
              answers: $answers,
              onFinished: { reveal() },
              onCancelToIntro: { path = NavigationPath() }
            )
          case .result:
            if result != nil {
              TastingResultView(
                result: Binding(
                  get: { self.result! },
                  set: { self.result = $0 }
                ),
                onEditAnswers: {
                  path = NavigationPath()
                  path.append(TastingRoute.quiz)
                },
                onReserve: {
                  booking.prepareBookWithTastingSet(from: self.result!)
                  selectAppTab(.booking)
                }
              )
            } else {
              Text("No set yet")
                .foregroundStyle(AppColors.textSecondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(AppColors.background.ignoresSafeArea())
            }
          }
        }
    }
    .onChange(of: path.count) { _, count in onPathDepthChange?(count) }
    .onAppear { onPathDepthChange?(path.count) }
    .alert("Tasting Set", isPresented: Binding(
      get: { buildError != nil },
      set: { if !$0 { buildError = nil } }
    )) {
      Button("OK", role: .cancel) {}
    } message: {
      Text(buildError ?? "")
    }
  }

  private var intro: some View {
    VStack(spacing: 0) {
      HStack {
        Text("Tasting Set")
          .font(.system(size: 22, weight: .bold))
          .foregroundStyle(AppColors.textPrimary)
        Spacer()
      }
      .padding(.horizontal, AppLayout.screenPadding)
      .frame(minHeight: 64)
      .overlay(alignment: .bottom) {
        Rectangle().fill(AppColors.border).frame(height: 1)
      }

      ScrollView {
        VStack(alignment: .leading, spacing: 0) {
          Image("gastro-lab-onboard-2")
            .resizable()
            .scaledToFill()
            .frame(maxWidth: .infinity)
            .frame(height: 360)
            .clipped()
            .background(AppColors.cardElevated)

          Text("Your Taste, Reimagined")
            .font(.system(size: 30, weight: .bold))
            .foregroundStyle(AppColors.textPrimary)
            .padding(.top, AppSpacing.xxl)

          Text("Answer six short questions and discover a tasting set built around your preferences.")
            .font(.system(size: 16, weight: .regular))
            .foregroundStyle(AppColors.textSecondary)
            .padding(.top, AppSpacing.md)

          PrimaryButton(title: "Build My Set") {
            answers = TastingAnswers()
            result = nil
            path.append(TastingRoute.quiz)
          }
          .padding(.top, AppSpacing.xxxl)
          .padding(.bottom, AppLayout.scrollBottomPadding)
        }
        .padding(.horizontal, AppLayout.screenPadding)
        .padding(.top, AppSpacing.xl)
      }
      .scrollIndicators(.hidden)
    }
    .background(AppColors.background.ignoresSafeArea())
  }

  private func reveal() {
    let outcome = TastingMatcher.build(from: answers)
    if let built = outcome.result {
      result = built
      booking.saveDraftTastingSet(from: built)
      path.append(TastingRoute.result)
    } else {
      buildError = outcome.errorMessage
    }
  }
}
