import SwiftUI

struct EventDetailView: View {
  let eventId: String
  @Binding var path: NavigationPath
  var onReserved: ((String) -> Void)? = nil

  @Environment(EventTicketStore.self) private var tickets
  @State private var participants = 1

  private var event: GastroEvent? { EventData.event(id: eventId) }

  private var total: Int {
    (event?.price ?? 0) * participants
  }

  var body: some View {
    Group {
      if let event {
        VStack(spacing: 0) {
          header(event.title)

          ScrollView {
            VStack(alignment: .leading, spacing: 0) {
              Image(event.imageAsset)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 240)
                .clipped()
                .background(AppColors.cardElevated)

              Text(event.longDateTimeLabel)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(AppColors.textSecondary)
                .padding(.top, AppSpacing.xl)

              Text(event.cardSummary)
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(AppColors.textSecondary)
                .padding(.top, AppSpacing.md)

              ForEach(Array(event.descriptionParagraphs.enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph)
                  .font(.system(size: 14, weight: .regular))
                  .foregroundStyle(AppColors.textPrimary)
                  .lineSpacing(4)
                  .padding(.top, AppSpacing.lg)
              }

              AppTypography.sectionLabel("Programme")
                .padding(.top, AppSpacing.xl)

              VStack(alignment: .leading, spacing: AppSpacing.sm) {
                ForEach(Array(event.programme.enumerated()), id: \.offset) { index, item in
                  HStack(alignment: .top, spacing: AppSpacing.md) {
                    Text("\(index + 1)")
                      .font(.system(size: 14, weight: .semibold))
                      .foregroundStyle(AppColors.price)
                      .frame(width: 20, alignment: .leading)
                    Text(item)
                      .font(.system(size: 14, weight: .regular))
                      .foregroundStyle(AppColors.textPrimary)
                  }
                }
              }
              .padding(.top, AppSpacing.md)

              detailsCard(event)
                .padding(.top, AppSpacing.xxl)

              AppTypography.sectionLabel("Participants")
                .padding(.top, AppSpacing.xxl)

              HStack {
                QuantityStepper(value: $participants, range: 1...min(8, event.places))
                Spacer()
                Text("€\(total)")
                  .font(.system(size: 18, weight: .bold))
                  .foregroundStyle(AppColors.textPrimary)
              }
              .padding(.top, AppSpacing.md)

              Text("\(event.priceLabel) × \(participants)")
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(AppColors.textSecondary)
                .padding(.top, AppSpacing.sm)
                .padding(.bottom, AppSpacing.xxxl)
            }
            .padding(.horizontal, AppLayout.screenPadding)
            .padding(.top, AppSpacing.xl)
          }
          .scrollIndicators(.hidden)

          VStack(spacing: 0) {
            Rectangle().fill(AppColors.border).frame(height: 1)
            PrimaryButton(title: "Reserve · €\(total)") {
              let ticket = tickets.reserve(event: event, participants: participants)
              if let onReserved {
                onReserved(ticket.id)
              } else {
                path.append(EventsRoute.confirmed(ticket.id))
              }
            }
            .padding(.horizontal, AppLayout.screenPadding)
            .padding(.vertical, AppSpacing.md)
          }
          .background(AppColors.tabBar)
        }
      } else {
        Text("Event not found")
          .foregroundStyle(AppColors.textSecondary)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
      }
    }
    .background(AppColors.background.ignoresSafeArea())
    .toolbar(.hidden, for: .navigationBar)
  }

  private func header(_ title: String) -> some View {
    HStack(spacing: AppSpacing.xs) {
      BackButton { if !path.isEmpty { path.removeLast() } }

      Text(title)
        .font(.system(size: 22, weight: .bold))
        .foregroundStyle(AppColors.textPrimary)
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(.horizontal, AppLayout.screenPadding)
    .frame(minHeight: 64)
    .overlay(alignment: .bottom) {
      Rectangle().fill(AppColors.border).frame(height: 1)
    }
  }

  private func detailsCard(_ event: GastroEvent) -> some View {
    VStack(spacing: 0) {
      detailRow("Host", event.hostLabel, showDivider: true)
      detailRow("Duration", event.durationLabel, showDivider: true)
      detailRow("Available places", "\(event.places)", showDivider: true)
      detailRow("Price per person", event.priceLabel, showDivider: false)
    }
    .padding(.horizontal, AppSpacing.lg)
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
