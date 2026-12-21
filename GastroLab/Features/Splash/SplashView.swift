import SwiftUI

struct SplashView: View {
  private let loaderGradients: [LinearGradient] = [
    LinearGradient(colors: [Color(hex: 0x8BC6EC), Color(hex: 0x9599E2)], startPoint: .topLeading, endPoint: .bottomTrailing),
    LinearGradient(colors: [Color(hex: 0x4158D0), Color(hex: 0xC850C0), Color(hex: 0xFFCC70)], startPoint: .leading, endPoint: .trailing),
    LinearGradient(colors: [Color(hex: 0x0093E9), Color(hex: 0x80D0C7)], startPoint: .top, endPoint: .bottom),
    LinearGradient(colors: [Color(hex: 0x8EC5FC), Color(hex: 0xE0C3FC)], startPoint: .leading, endPoint: .trailing),
    LinearGradient(colors: [Color(hex: 0x00DBDE), Color(hex: 0xFC00FF)], startPoint: .leading, endPoint: .trailing),
  ]

  var body: some View {
    GeometryReader { geo in
      let contentWidth = DuoLayout.contentWidth(for: geo.size.width)

      ZStack {
        Image("gastro-lab-splash-bg")
          .resizable()
          .scaledToFill()
          .frame(width: geo.size.width, height: geo.size.height)
          .clipped()

        Color.black.opacity(0.3)

        VStack(spacing: AppSpacing.sm) {
          Spacer(minLength: 0)

          Image("gastro-lab-splash-logo")
            .resizable()
            .scaledToFit()
            .frame(width: min(308, contentWidth * 0.76))

          HStack(spacing: 0) {
            AppTypography.brandTitlePrefix("N")
            AppTypography.brandTitleAccent("V")
            AppTypography.brandTitlePrefix(" Slots")
          }
          .tracking(-1.2)

          AppTypography.brandSubtitle("Gastro Lab")
            .padding(.top, AppSpacing.sm)

          Spacer(minLength: 0)

          HStack(spacing: AppSpacing.sm) {
            ForEach(0..<loaderGradients.count, id: \.self) { index in
              SplashLoaderDot(gradient: loaderGradients[index], delay: Double(index) * 0.1)
            }
          }
          .padding(.bottom, AppSpacing.huge + AppSpacing.lg)
        }
        .frame(width: contentWidth)
        .frame(maxWidth: .infinity)
      }
      .frame(width: geo.size.width, height: geo.size.height)
    }
    .ignoresSafeArea()
    .background(AppColors.backgroundBlack.ignoresSafeArea())
  }
}

private struct SplashLoaderDot: View {
  let gradient: LinearGradient
  let delay: Double

  @State private var offsetY: CGFloat = 0
  @State private var animateTask: Task<Void, Never>?

  var body: some View {
    Circle()
      .fill(gradient)
      .frame(width: 14, height: 14)
      .offset(y: offsetY)
      .onAppear {
        animateTask?.cancel()
        animateTask = Task { @MainActor in
          if delay > 0 {
            try? await Task.sleep(for: .seconds(delay))
          }
          while !Task.isCancelled {
            withAnimation(.easeOut(duration: 0.32)) {
              offsetY = -16
            }
            try? await Task.sleep(for: .seconds(0.32))
            guard !Task.isCancelled else { return }

            withAnimation(.easeIn(duration: 0.32)) {
              offsetY = 0
            }
            try? await Task.sleep(for: .seconds(0.32))
            guard !Task.isCancelled else { return }

            try? await Task.sleep(for: .seconds(0.24))
          }
        }
      }
      .onDisappear {
        animateTask?.cancel()
        animateTask = nil
      }
  }
}
