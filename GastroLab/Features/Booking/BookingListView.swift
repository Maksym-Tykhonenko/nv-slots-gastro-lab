import SwiftUI

enum BookingRoute: Hashable {
  case form
  case confirmed(String)
}

struct BookingListView: View {
  var onPathDepthChange: ((Int) -> Void)? = nil

  @Environment(BookingStore.self) private var booking
  @State private var path = NavigationPath()

  var body: some View {
    NavigationStack(path: $path) {
      VStack(spacing: 0) {
        header
        content
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
      .background(AppColors.background.ignoresSafeArea())
      .toolbar(.hidden, for: .navigationBar)
      .navigationDestination(for: BookingRoute.self) { route in
        switch route {
        case .form:
          BookingFormView(path: $path)
        case .confirmed(let id):
          BookingConfirmedView(reservationId: id, path: $path)
        }
      }
    }
    .onChange(of: path.count) { _, count in onPathDepthChange?(count) }
    .onAppear {
      onPathDepthChange?(path.count)
      openFormIfPending()
    }
    .onChange(of: booking.pendingOpenForm) { _, pending in
      if pending { openFormIfPending() }
    }
  }

  private func openFormIfPending() {
    guard booking.consumePendingOpenForm() else { return }
    if path.isEmpty {
      path.append(BookingRoute.form)
    }
  }

  private var header: some View {
    HStack(spacing: AppSpacing.sm) {
      Text("Reservations")
        .font(.system(size: 22, weight: .bold))
        .foregroundStyle(AppColors.textPrimary)
        .frame(maxWidth: .infinity, alignment: .leading)

      Button {
        path.append(BookingRoute.form)
      } label: {
        Text("Book")
          .font(.system(size: 15, weight: .semibold))
          .foregroundStyle(AppColors.buttonText)
          .padding(.horizontal, AppSpacing.lg)
          .frame(minHeight: 44)
          .background(AppColors.accent)
          .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
      }
      .buttonStyle(.plain)
    }
    .padding(.horizontal, AppLayout.screenPadding)
    .frame(minHeight: 64)
    .overlay(alignment: .bottom) {
      Rectangle().fill(AppColors.border).frame(height: 1)
    }
  }

  @ViewBuilder
  private var content: some View {
    if let next = booking.nextVisit {
      ScrollView {
        nextVisitCard(next)
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.top, AppSpacing.xl)
          .padding(.bottom, AppLayout.scrollBottomPadding)
      }
      .scrollIndicators(.hidden)
    } else {
      VStack(alignment: .leading, spacing: AppSpacing.md) {
        Text("No reservations yet")
          .font(.system(size: 18, weight: .semibold))
          .foregroundStyle(AppColors.textPrimary)
        Text("Book a table for lunch or dinner, and optionally attach your tasting set.")
          .font(.system(size: 14, weight: .regular))
          .foregroundStyle(AppColors.textSecondary)
        PrimaryButton(title: "Book a Table") {
          path.append(BookingRoute.form)
        }
        .padding(.top, AppSpacing.md)
        Spacer(minLength: 0)
      }
      .padding(AppLayout.screenPadding)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
  }

  private func nextVisitCard(_ reservation: TableReservation) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      Text("Next visit")
        .font(.system(size: 12, weight: .semibold))
        .tracking(1.2)
        .textCase(.uppercase)
        .foregroundStyle(AppColors.price)

      Text(reservation.cardTitle)
        .font(.system(size: 18, weight: .bold))
        .foregroundStyle(AppColors.textPrimary)
        .padding(.top, AppSpacing.sm)

      Text(reservation.guestsAreaLabel)
        .font(.system(size: 14, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
        .padding(.top, AppSpacing.xs)

      if let tastingSummary = reservation.tastingSummary {
        Text(tastingSummary)
          .font(.system(size: 14, weight: .regular))
          .foregroundStyle(AppColors.textSecondary)
      }

      VStack(alignment: .leading, spacing: 0) {
        Rectangle()
          .fill(AppColors.border)
          .frame(height: 1)
          .padding(.top, AppSpacing.md)
          .padding(.bottom, AppSpacing.md)
        TimelineView(.periodic(from: .now, by: 1)) { context in
          HStack(spacing: 0) {
            Text("Countdown ")
              .font(.system(size: 14, weight: .regular))
              .foregroundStyle(AppColors.textSecondary)
            Text(BookingFormatters.countdown(to: reservation.startDate, now: context.date))
              .font(.system(size: 14, weight: .semibold))
              .foregroundStyle(AppColors.accent)
              .monospacedDigit()
          }
        }
      }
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
}
