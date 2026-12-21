import SwiftUI

enum EventsRoute: Hashable {
  case detail(String)
  case confirmed(String)
  case ticket(String)
}

private enum EventsSegment: Hashable {
  case upcoming
  case tickets
}

struct EventsListView: View {
  var onPathDepthChange: ((Int) -> Void)? = nil

  @Environment(EventTicketStore.self) private var tickets
  @State private var path = NavigationPath()
  @State private var segment: EventsSegment = .upcoming

  var body: some View {
    NavigationStack(path: $path) {
      VStack(spacing: 0) {
        header
        segmentChips
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.top, AppSpacing.xl)
        content
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
      .background(AppColors.background.ignoresSafeArea())
      .toolbar(.hidden, for: .navigationBar)
      .navigationDestination(for: EventsRoute.self) { route in
        switch route {
        case .detail(let id):
          EventDetailView(eventId: id, path: $path)
        case .confirmed(let id):
          EventTicketConfirmedView(ticketId: id, path: $path, showsViewTickets: true)
        case .ticket(let id):
          EventTicketConfirmedView(ticketId: id, path: $path, showsViewTickets: false)
        }
      }
    }
    .onChange(of: path.count) { _, count in
      onPathDepthChange?(count)
      if count == 0 { consumePreferTickets() }
    }
    .onAppear {
      onPathDepthChange?(path.count)
      consumePreferTickets()
    }
  }

  private func consumePreferTickets() {
    guard tickets.preferTicketsSegment else { return }
    tickets.preferTicketsSegment = false
    segment = .tickets
  }

  private var header: some View {
    Text("Events")
      .font(.system(size: 22, weight: .bold))
      .foregroundStyle(AppColors.textPrimary)
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.horizontal, AppLayout.screenPadding)
      .frame(minHeight: 64)
      .overlay(alignment: .bottom) {
        Rectangle().fill(AppColors.border).frame(height: 1)
      }
  }

  private var segmentChips: some View {
    HStack(spacing: AppSpacing.sm) {
      segmentChip(
        title: "Upcoming",
        selected: segment == .upcoming
      ) {
        segment = .upcoming
      }
      segmentChip(
        title: "My Tickets (\(tickets.tickets.count))",
        selected: segment == .tickets
      ) {
        segment = .tickets
      }
    }
  }

  private func segmentChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      HStack(spacing: AppSpacing.sm) {
        if selected {
          Image(systemName: "checkmark")
            .font(.system(size: 12, weight: .semibold))
        }
        Text(title)
          .font(.system(size: 14, weight: .medium))
      }
      .foregroundStyle(selected ? AppColors.textPrimary : AppColors.textSecondary)
      .frame(maxWidth: .infinity)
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

  @ViewBuilder
  private var content: some View {
    switch segment {
    case .upcoming:
      ScrollView {
        LazyVStack(spacing: AppSpacing.lg) {
          ForEach(EventData.all) { event in
            Button {
              path.append(EventsRoute.detail(event.id))
            } label: {
              eventCard(event)
            }
            .buttonStyle(.plain)
          }
        }
        .padding(.horizontal, AppLayout.screenPadding)
        .padding(.top, AppSpacing.xl)
        .padding(.bottom, AppLayout.scrollBottomPadding)
      }
      .scrollIndicators(.hidden)

    case .tickets:
      if tickets.tickets.isEmpty {
        emptyTickets
      } else {
        ScrollView {
          LazyVStack(spacing: AppSpacing.md) {
            ForEach(tickets.tickets) { ticket in
              Button {
                path.append(EventsRoute.ticket(ticket.id))
              } label: {
                ticketRow(ticket)
              }
              .buttonStyle(.plain)
            }
          }
          .padding(.horizontal, AppLayout.screenPadding)
          .padding(.top, AppSpacing.xl)
          .padding(.bottom, AppLayout.scrollBottomPadding)
        }
        .scrollIndicators(.hidden)
      }
    }
  }

  private var emptyTickets: some View {
    VStack(spacing: AppSpacing.md) {
      Text("No tickets yet")
        .font(.system(size: 18, weight: .semibold))
        .foregroundStyle(AppColors.textPrimary)
      Text("Reserve a place at an event and your electronic ticket will appear here.")
        .font(.system(size: 14, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
        .multilineTextAlignment(.center)
      PrimaryButton(title: "Browse Events") {
        segment = .upcoming
      }
      .padding(.top, AppSpacing.sm)
    }
    .padding(AppSpacing.xxl)
    .frame(maxWidth: .infinity)
    .overlay(
      RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
        .stroke(style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
        .foregroundStyle(AppColors.border)
    )
    .padding(.horizontal, AppLayout.screenPadding)
    .padding(.top, AppSpacing.xl)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
  }

  private func eventCard(_ event: GastroEvent) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      Image(event.imageAsset)
        .resizable()
        .scaledToFill()
        .frame(maxWidth: .infinity)
        .frame(height: 220)
        .clipped()
        .background(AppColors.cardElevated)

      Text(event.title)
        .font(.system(size: 18, weight: .semibold))
        .foregroundStyle(AppColors.textPrimary)
        .multilineTextAlignment(.leading)
        .padding(.top, AppSpacing.md)

      Text(event.shortDateTimeLabel)
        .font(.system(size: 14, weight: .regular))
        .foregroundStyle(AppColors.textSecondary)
        .padding(.top, AppSpacing.xs)

      HStack(alignment: .firstTextBaseline, spacing: 4) {
        Text(event.priceLabel)
          .font(.system(size: 16, weight: .semibold))
          .foregroundStyle(AppColors.price)
        Text("per person")
          .font(.system(size: 14, weight: .regular))
          .foregroundStyle(AppColors.textSecondary)
      }
      .padding(.top, AppSpacing.sm)
    }
    .padding(AppSpacing.md)
    .background(AppColors.card)
    .overlay(
      RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
        .stroke(AppColors.border, lineWidth: 1)
    )
    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
  }

  private func ticketRow(_ ticket: EventTicket) -> some View {
    HStack(spacing: AppSpacing.md) {
      VStack(alignment: .leading, spacing: 4) {
        Text(ticket.eventTitle)
          .font(.system(size: 16, weight: .semibold))
          .foregroundStyle(AppColors.textPrimary)
          .multilineTextAlignment(.leading)
        Text(ticket.shortSummary)
          .font(.system(size: 14, weight: .regular))
          .foregroundStyle(AppColors.textSecondary)
      }
      Spacer(minLength: 0)
      Image(systemName: "chevron.right")
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(AppColors.textSecondary)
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
