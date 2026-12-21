import SwiftUI

struct EventTicketConfirmedView: View {
  let ticketId: String
  @Binding var path: NavigationPath
  var showsViewTickets: Bool = true

  @Environment(EventTicketStore.self) private var store
  @Environment(ToastStore.self) private var toast

  private var ticket: EventTicket? { store.ticket(id: ticketId) }

  var body: some View {
    VStack(spacing: 0) {
      header

      if let ticket {
        ScrollView {
          VStack(alignment: .leading, spacing: AppSpacing.lg) {
            ticketCard(ticket)
            reminderCard(ticket)
          }
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.top, AppSpacing.xl)
          .padding(.bottom, AppSpacing.xxxl)
        }
        .scrollIndicators(.hidden)

        if showsViewTickets {
          VStack(spacing: 0) {
            Rectangle().fill(AppColors.border).frame(height: 1)
            PrimaryButton(title: "View My Tickets") {
              store.preferTicketsSegment = true
              path = NavigationPath()
            }
            .padding(.horizontal, AppLayout.screenPadding)
            .padding(.vertical, AppSpacing.md)
          }
          .background(AppColors.tabBar)
        }
      } else {
        Text("Ticket not found")
          .foregroundStyle(AppColors.textSecondary)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
      }
    }
    .background(AppColors.background.ignoresSafeArea())
    .toolbar(.hidden, for: .navigationBar)
  }

  private var header: some View {
    HStack(spacing: AppSpacing.xs) {
      BackButton {
        if showsViewTickets {
          path = NavigationPath()
        } else if !path.isEmpty {
          path.removeLast()
        }
      }

      Text(showsViewTickets ? "Booking Confirmed" : "Electronic Ticket")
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

  private func ticketCard(_ ticket: EventTicket) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      VStack(alignment: .leading, spacing: AppSpacing.sm) {
        Text("Electronic ticket")
          .font(.system(size: 12, weight: .semibold))
          .tracking(1.2)
          .textCase(.uppercase)
          .foregroundStyle(AppColors.price)
        Text(ticket.eventTitle)
          .font(.system(size: 20, weight: .bold))
          .foregroundStyle(AppColors.textPrimary)
      }
      .padding(AppSpacing.lg)
      .frame(maxWidth: .infinity, alignment: .leading)
      .overlay(alignment: .bottom) {
        Rectangle()
          .stroke(style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
          .foregroundStyle(AppColors.border)
          .frame(height: 1)
      }

      VStack(spacing: 0) {
        detailRow("Date", BookingFormatters.longWeekdayDate.string(from: ticket.date), showDivider: true)
        detailRow("Time", ticket.time, showDivider: true)
        detailRow("Participants", "\(ticket.participants)", showDivider: true)
        detailRow("Total paid at venue", ticket.totalLabel, showDivider: true)
        detailRow("Booking reference", ticket.reference, showDivider: true)
        detailRow("Reminder", ticket.reminderLabel, showDivider: false)
      }
      .padding(.horizontal, AppSpacing.lg)
    }
    .background(AppColors.card)
    .overlay(
      RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
        .stroke(AppColors.accent, lineWidth: 1)
    )
    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
  }

  private func reminderCard(_ ticket: EventTicket) -> some View {
    HStack {
      Text("Remind me before the event")
        .font(.system(size: 16, weight: .semibold))
        .foregroundStyle(AppColors.textPrimary)
      Spacer()
      Toggle(
        "",
        isOn: Binding(
          get: { ticket.reminderEnabled },
          set: { enabled in
            store.setReminder(ticketId: ticket.id, enabled: enabled)
            toast.show(enabled ? "Reminder turned on" : "Reminder turned off")
          }
        )
      )
      .labelsHidden()
      .tint(AppColors.accent)
    }
    .padding(AppSpacing.lg)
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
