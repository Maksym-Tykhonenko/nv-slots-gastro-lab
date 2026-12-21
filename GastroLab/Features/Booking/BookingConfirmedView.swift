import SwiftUI

struct BookingConfirmedView: View {
  let reservationId: String
  @Binding var path: NavigationPath

  @Environment(BookingStore.self) private var booking

  private var reservation: TableReservation? {
    booking.reservations.first { $0.id == reservationId }
  }

  var body: some View {
    VStack(spacing: 0) {
      header

      if let reservation {
        ScrollView {
          VStack(alignment: .leading, spacing: AppSpacing.lg) {
            statusCard(reservation)
            detailsCard(reservation)
            if let tasting = reservation.tastingSet {
              tastingCard(tasting)
            }
          }
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.top, AppSpacing.xl)
          .padding(.bottom, AppSpacing.xxxl)
        }
        .scrollIndicators(.hidden)

        VStack(spacing: 0) {
          Rectangle().fill(AppColors.border).frame(height: 1)
          PrimaryButton(title: "Done") {
            path = NavigationPath()
          }
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.vertical, AppSpacing.md)
        }
        .background(AppColors.tabBar)
      } else {
        Text("Reservation not found")
          .foregroundStyle(AppColors.textSecondary)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
      }
    }
    .background(AppColors.background.ignoresSafeArea())
    .toolbar(.hidden, for: .navigationBar)
  }

  private var header: some View {
    HStack(spacing: AppSpacing.xs) {
      BackButton { path = NavigationPath() }

      Text("Reservation Confirmed")
        .font(.system(size: 22, weight: .bold))
        .foregroundStyle(AppColors.textPrimary)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(.horizontal, AppLayout.screenPadding)
    .frame(minHeight: 64)
    .overlay(alignment: .bottom) {
      Rectangle().fill(AppColors.border).frame(height: 1)
    }
  }

  private func statusCard(_ reservation: TableReservation) -> some View {
    VStack(alignment: .leading, spacing: AppSpacing.xs) {
      Text("Your table is confirmed")
        .font(.system(size: 18, weight: .semibold))
        .foregroundStyle(AppColors.textPrimary)
      Text("We look forward to welcoming you on \(reservation.shortDateLabel) at \(reservation.time).")
        .font(.system(size: 14, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
    }
    .padding(AppSpacing.lg)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(AppColors.card)
    .overlay(
      RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
        .stroke(AppColors.accent, lineWidth: 1)
    )
    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
  }

  private func detailsCard(_ reservation: TableReservation) -> some View {
    VStack(spacing: 0) {
      detailRow("Reference", reservation.reference, showDivider: true)
      detailRow("Date", reservation.longDateLabel, showDivider: true)
      detailRow("Time", reservation.time, showDivider: true)
      detailRow("Guests", "\(reservation.guests)", showDivider: true)
      detailRow("Area", reservation.area.title, showDivider: true)
      detailRow("Dietary", reservation.dietary.title, showDivider: true)
      detailRow("Allergens", reservation.allergensLabel, showDivider: false)
    }
    .padding(.horizontal, AppSpacing.lg)
    .background(AppColors.card)
    .overlay(
      RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
        .stroke(AppColors.border, lineWidth: 1)
    )
    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
  }

  private func tastingCard(_ tasting: AttachedTastingSet) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      Text("Attached tasting set")
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(AppColors.textPrimary)

      ForEach(tasting.items) { item in
        HStack {
          Text(item.title)
            .font(.system(size: 14, weight: .regular))
            .foregroundStyle(AppColors.textPrimary)
          Spacer()
          Text(item.priceLabel)
            .font(.system(size: 14, weight: .regular))
            .foregroundStyle(AppColors.textSecondary)
        }
        .padding(.top, AppSpacing.sm)
      }

      HStack {
        Text("One tasting set")
          .font(.system(size: 14, weight: .semibold))
          .foregroundStyle(AppColors.textPrimary)
        Spacer()
        Text(tasting.totalLabel)
          .font(.system(size: 14, weight: .semibold))
          .foregroundStyle(AppColors.textPrimary)
      }
      .padding(.top, AppSpacing.md)

      Text("Quantities and price are for one tasting set, separate from the guest count.")
        .font(.system(size: 14, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
        .padding(.top, AppSpacing.sm)
    }
    .padding(AppSpacing.lg)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(AppColors.card)
    .overlay(
      RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
        .stroke(AppColors.border, lineWidth: 1)
    )
    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
  }

  private func detailRow(_ label: String, _ value: String, showDivider: Bool) -> some View {
    VStack(spacing: 0) {
      HStack(alignment: .top) {
        Text(label)
          .font(.system(size: 14, weight: .regular))
          .foregroundStyle(AppColors.textSecondary)
        Spacer(minLength: AppSpacing.md)
        Text(value)
          .font(.system(size: 14, weight: .medium))
          .foregroundStyle(AppColors.textPrimary)
          .multilineTextAlignment(.trailing)
      }
      .padding(.vertical, 10)

      if showDivider {
        Rectangle().fill(AppColors.border).frame(height: 1)
      }
    }
  }
}
