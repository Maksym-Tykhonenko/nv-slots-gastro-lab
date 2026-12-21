import SwiftUI

struct TastingResultView: View {
  @Binding var result: TastingSetResult
  let onEditAnswers: () -> Void
  let onReserve: () -> Void

  @Environment(BasketStore.self) private var basket
  @Environment(ToastStore.self) private var toast
  @Environment(\.selectAppTab) private var selectAppTab
  @State private var replaceCourse: TastingCourse?

  var body: some View {
    VStack(spacing: 0) {
      header

      ScrollView {
        VStack(alignment: .leading, spacing: 0) {
          Text(result.name)
            .font(.system(size: 22, weight: .bold))
            .foregroundStyle(AppColors.textPrimary)

          Text(result.explanation)
            .font(.system(size: 14, weight: .regular))
            .foregroundStyle(AppColors.textSecondary)
            .padding(.top, AppSpacing.sm)

          if let warning = result.warning {
            Text(warning)
              .font(.system(size: 13, weight: .regular))
              .foregroundStyle(AppColors.price)
              .padding(.top, AppSpacing.md)
          }

          preferencesSummary
            .padding(.top, AppSpacing.xl)

          VStack(spacing: AppSpacing.md) {
            ForEach(result.courses) { course in
              courseCard(course)
            }
          }
          .padding(.top, AppSpacing.xl)

          VStack(spacing: AppSpacing.sm) {
            HStack {
              Text("Estimated tasting duration")
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(AppColors.textSecondary)
              Spacer()
              Text(result.durationLabel)
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(AppColors.textSecondary)
            }
            HStack {
              Text("Total")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
              Spacer()
              Text("€\(result.total)")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
            }
          }
          .padding(.top, AppSpacing.xxl)

          Button(action: onEditAnswers) {
            Text("Edit My Answers")
              .font(.system(size: 15, weight: .semibold))
              .foregroundStyle(AppColors.accent)
              .frame(maxWidth: .infinity)
              .frame(height: 44)
          }
          .buttonStyle(.plain)
          .padding(.top, AppSpacing.xxl)
          .padding(.bottom, AppSpacing.xxxl)
        }
        .padding(.horizontal, AppLayout.screenPadding)
        .padding(.top, AppSpacing.xl)
      }
      .scrollIndicators(.hidden)

      VStack(spacing: AppSpacing.sm) {
        Rectangle().fill(AppColors.border).frame(height: 1)
        PrimaryButton(title: "Add Set to Cart") {
          for course in result.courses {
            basket.add(itemId: course.menuItemId, quantity: 1, modifications: [])
          }
          toast.show("Set added to cart")
          selectAppTab(.menu)
        }
        SecondaryButton(title: "Reserve with This Set", action: onReserve)
      }
      .padding(.horizontal, AppLayout.screenPadding)
      .padding(.vertical, AppSpacing.md)
      .background(AppColors.tabBar)
    }
    .background(AppColors.background.ignoresSafeArea())
    .toolbar(.hidden, for: .navigationBar)
    .sheet(item: $replaceCourse) { course in
      ReplaceItemSheet(course: course, result: result) { itemId in
        result = TastingMatcher.replace(courseId: course.id, with: itemId, in: result)
        replaceCourse = nil
      }
    }
  }

  private var header: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text("Your Tasting Set")
        .font(.system(size: 22, weight: .bold))
        .foregroundStyle(AppColors.textPrimary)
      Text("Built around your preferences")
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

  private var preferencesSummary: some View {
    VStack(alignment: .leading, spacing: AppSpacing.xs) {
      AppTypography.sectionLabel("Dietary preferences & exclusions")
      Text("Diet: \(result.answers.dietary.title)")
        .font(.system(size: 13, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
      let allergens = result.answers.allergens.map(\.rawValue).sorted().joined(separator: ", ")
      Text("Exclusions: \(allergens)")
        .font(.system(size: 13, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
      if !result.answers.customAvoid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        Text("Avoid: \(result.answers.customAvoid)")
          .font(.system(size: 13, weight: .regular))
          .foregroundStyle(AppColors.textSecondary)
      }
    }
  }

  private func courseCard(_ course: TastingCourse) -> some View {
    let item = course.item
    return VStack(alignment: .leading, spacing: AppSpacing.md) {
      HStack(alignment: .top) {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
          Text(course.roleLabel.uppercased())
            .font(.system(size: 12, weight: .semibold))
            .tracking(0.6)
            .foregroundStyle(AppColors.price)
          Text(item?.title ?? "Item")
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(AppColors.textPrimary)
          Text(item?.shortDescription ?? "")
            .font(.system(size: 14, weight: .regular))
            .foregroundStyle(AppColors.textSecondary)
        }
        Spacer(minLength: AppSpacing.sm)
        Text(item?.priceLabel ?? "")
          .font(.system(size: 16, weight: .semibold))
          .foregroundStyle(AppColors.textPrimary)
      }

      Button {
        replaceCourse = course
      } label: {
        Text("Replace")
          .font(.system(size: 15, weight: .semibold))
          .foregroundStyle(AppColors.textPrimary)
          .frame(maxWidth: .infinity)
          .frame(height: 44)
          .overlay(
            RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
              .stroke(AppColors.border, lineWidth: 1)
          )
      }
      .buttonStyle(.plain)
    }
    .padding(AppSpacing.lg)
    .background(AppColors.card)
    .overlay(
      RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
        .stroke(AppColors.border, lineWidth: 1)
    )
    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
  }
}

private struct ReplaceItemSheet: View {
  let course: TastingCourse
  let result: TastingSetResult
  let onPick: (String) -> Void

  @Environment(\.dismiss) private var dismiss

  private var alternatives: [MenuItem] {
    TastingMatcher.alternatives(for: course, in: result)
  }

  var body: some View {
    NavigationStack {
      Group {
        if alternatives.isEmpty {
          Text("No compatible alternatives available.")
            .font(.system(size: 15, weight: .regular))
            .foregroundStyle(AppColors.textSecondary)
            .multilineTextAlignment(.center)
            .padding(AppLayout.screenPadding)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
          ScrollView {
            VStack(spacing: AppSpacing.md) {
              ForEach(alternatives) { item in
                Button {
                  onPick(item.id)
                } label: {
                  HStack(spacing: AppSpacing.md) {
                    Image(item.imageAsset)
                      .resizable()
                      .scaledToFill()
                      .frame(width: 72, height: 72)
                      .clipped()
                    VStack(alignment: .leading, spacing: 4) {
                      Text(item.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)
                      Text(item.shortDescription)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(AppColors.textSecondary)
                        .lineLimit(2)
                      AppTypography.price(item.priceLabel)
                    }
                    Spacer(minLength: 0)
                  }
                  .padding(AppSpacing.md)
                  .background(AppColors.card)
                  .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                      .stroke(AppColors.border, lineWidth: 1)
                  )
                  .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
                }
                .buttonStyle(.plain)
              }
            }
            .padding(AppLayout.screenPadding)
          }
        }
      }
      .background(AppColors.background.ignoresSafeArea())
      .navigationTitle("Replace")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Close") { dismiss() }
        }
      }
    }
    .presentationDetents([.medium, .large])
    .preferredColorScheme(.dark)
  }
}
