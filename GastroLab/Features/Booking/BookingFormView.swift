import SwiftUI

struct BookingFormView: View {
  @Binding var path: NavigationPath

  @Environment(BookingStore.self) private var booking
  @State private var selectedDate: Date?
  @State private var selectedTime: String?
  @State private var guests = 2
  @State private var area: RestaurantArea?
  @State private var dietary: DietaryPreference = .noPreference
  @State private var allergens: Set<AllergenOption> = [.none]
  @State private var comment = ""
  @State private var attachTastingSet = false

  private let days = BookingAvailability.upcomingDays()

  private var slots: [BookingTimeSlot] {
    guard let selectedDate else { return [] }
    return BookingAvailability.slots(for: selectedDate)
  }

  private var canConfirm: Bool {
    selectedDate != nil && selectedTime != nil && area != nil
  }

  var body: some View {
    VStack(spacing: 0) {
      header

      ScrollView {
        VStack(alignment: .leading, spacing: 0) {
          dateSection
          timeSection
            .padding(.top, AppSpacing.xxl)
          guestsSection
            .padding(.top, AppSpacing.xxl)
          areaSection
            .padding(.top, AppSpacing.xxl)
          dietarySection
            .padding(.top, AppSpacing.xxl)
          allergenSection
            .padding(.top, AppSpacing.xxl)
          commentSection
            .padding(.top, AppSpacing.xxl)
          tastingSection
            .padding(.top, AppSpacing.xxl)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .padding(.horizontal, AppLayout.screenPadding)
        .padding(.top, AppSpacing.xl)
      }
      .scrollIndicators(.hidden)
      .scrollDismissesKeyboard(.interactively)

      footer
    }
    .background(AppColors.background.ignoresSafeArea())
    .toolbar(.hidden, for: .navigationBar)
    .onAppear {
      if booking.shouldAttachDraftOnNextBook, booking.draftTastingSet != nil {
        attachTastingSet = true
      }
    }
  }

  private var header: some View {
    HStack(spacing: AppSpacing.xs) {
      BackButton { if !path.isEmpty { path.removeLast() } }

      Text("Reserve a Table")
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

  private var dateSection: some View {
    VStack(alignment: .leading, spacing: AppSpacing.md) {
      AppTypography.sectionLabel("Date")
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: AppSpacing.sm) {
          ForEach(days) { day in
            let selected = selectedDate.map { Calendar.current.isDate($0, inSameDayAs: day.date) } ?? false
            Button {
              selectedDate = day.date
              selectedTime = nil
            } label: {
              VStack(spacing: AppSpacing.xs) {
                Text(day.weekdayLabel)
                  .font(.system(size: 12, weight: .regular))
                  .foregroundStyle(AppColors.textSecondary)
                  .lineLimit(1)
                  .minimumScaleFactor(0.8)
                Text(day.dayNumber)
                  .font(.system(size: 22, weight: .bold))
                  .foregroundStyle(AppColors.textPrimary)
                Text(day.monthLabel)
                  .font(.system(size: 12, weight: .regular))
                  .foregroundStyle(AppColors.textSecondary)
              }
              .frame(width: 72, height: 88)
              .background(AppColors.card)
              .overlay(
                RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                  .stroke(selected ? AppColors.accent : AppColors.border, lineWidth: 1)
              )
              .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
            }
            .buttonStyle(.plain)
          }
        }
      }
    }
  }

  private var timeSection: some View {
    VStack(alignment: .leading, spacing: AppSpacing.md) {
      AppTypography.sectionLabel("Available time")
      if selectedDate == nil {
        Text("Choose a date to see available times.")
          .font(.system(size: 14, weight: .regular))
          .foregroundStyle(AppColors.textSecondary)
      } else {
        timePeriod(title: "Lunch", slots: slots.filter { $0.period == .lunch })
        timePeriod(title: "Dinner", slots: slots.filter { $0.period == .dinner })
          .padding(.top, AppSpacing.md)
      }
    }
  }

  private func timePeriod(title: String, slots: [BookingTimeSlot]) -> some View {
    VStack(alignment: .leading, spacing: AppSpacing.sm) {
      Text(title)
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(AppColors.textPrimary)
      let columns = [GridItem(.adaptive(minimum: 72), spacing: 8)]
      LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
        ForEach(slots) { slot in
          Button {
            guard slot.isAvailable else { return }
            selectedTime = slot.label
          } label: {
            HStack(spacing: 4) {
              if selectedTime == slot.label {
                Image(systemName: "checkmark")
                  .font(.system(size: 11, weight: .semibold))
              }
              Text(slot.label)
                .font(.system(size: 14, weight: .medium))
            }
            .foregroundStyle(slot.isAvailable ? AppColors.textPrimary : AppColors.textSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .background(AppColors.card)
            .overlay(
              RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                .stroke(
                  selectedTime == slot.label ? AppColors.accent : AppColors.border,
                  lineWidth: 1
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
            .opacity(slot.isAvailable ? 1 : 0.35)
          }
          .buttonStyle(.plain)
          .disabled(!slot.isAvailable)
        }
      }
    }
  }

  private var guestsSection: some View {
    VStack(alignment: .leading, spacing: AppSpacing.md) {
      AppTypography.sectionLabel("Number of guests")
      QuantityStepper(value: $guests, range: BookingAvailability.guestRange, expands: true)
    }
  }

  private var areaSection: some View {
    VStack(alignment: .leading, spacing: AppSpacing.md) {
      AppTypography.sectionLabel("Restaurant area")
      HStack(spacing: AppSpacing.sm) {
        ForEach(RestaurantArea.allCases) { option in
          Button {
            area = option
          } label: {
            Text(option.title)
              .font(.system(size: 15, weight: .semibold))
              .foregroundStyle(AppColors.textPrimary)
              .multilineTextAlignment(.center)
              .frame(maxWidth: .infinity)
              .frame(height: 72)
              .background(AppColors.card)
              .overlay(
                RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                  .stroke(area == option ? AppColors.accent : AppColors.border, lineWidth: 1)
              )
              .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
          }
          .buttonStyle(.plain)
        }
      }
    }
  }

  private var dietarySection: some View {
    VStack(alignment: .leading, spacing: AppSpacing.md) {
      AppTypography.sectionLabel("Dietary preference")
      HStack(spacing: AppSpacing.sm) {
        ForEach(DietaryPreference.allCases) { option in
          selectChip(title: option.title, selected: dietary == option) {
            dietary = option
          }
        }
      }
    }
  }

  private var allergenSection: some View {
    VStack(alignment: .leading, spacing: AppSpacing.md) {
      AppTypography.sectionLabel("Allergens to exclude")
      let columns = [GridItem(.adaptive(minimum: 110), spacing: 8)]
      LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
        ForEach(AllergenOption.allCases) { option in
          selectChip(
            title: option.bookingTitle,
            selected: allergens.contains(option)
          ) {
            toggleAllergen(option)
          }
        }
      }
    }
  }

  private var commentSection: some View {
    VStack(alignment: .leading, spacing: AppSpacing.md) {
      AppTypography.sectionLabel("Comment (optional)")
      TextField("Occasion, seating wishes, anything else", text: $comment, axis: .vertical)
        .font(.system(size: 16, weight: .regular))
        .foregroundStyle(AppColors.textPrimary)
        .lineLimit(3...6)
        .padding(AppSpacing.lg)
        .frame(minHeight: 96, alignment: .topLeading)
        .background(AppColors.card)
        .overlay(
          RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
            .stroke(AppColors.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
    }
  }

  private var tastingSection: some View {
    VStack(alignment: .leading, spacing: AppSpacing.md) {
      AppTypography.sectionLabel("Tasting set (optional)")
      VStack(alignment: .leading, spacing: 0) {
        Toggle(isOn: $attachTastingSet) {
          Text("Attach my tasting set")
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(AppColors.textPrimary)
        }
        .tint(AppColors.accent)
        .disabled(booking.draftTastingSet == nil)

        if attachTastingSet, let set = booking.draftTastingSet {
          VStack(spacing: AppSpacing.xs) {
            ForEach(set.items) { item in
              HStack {
                Text(item.title)
                  .font(.system(size: 14, weight: .regular))
                  .foregroundStyle(AppColors.textPrimary)
                Spacer()
                Text(item.priceLabel)
                  .font(.system(size: 14, weight: .regular))
                  .foregroundStyle(AppColors.textSecondary)
              }
            }
            HStack {
              Text("One tasting set")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)
              Spacer()
              Text(set.totalLabel)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)
            }
            .padding(.top, AppSpacing.sm)

            Text("Quantities and price are for one tasting set only. They are separate from the \(guests) guests at your table.")
              .font(.system(size: 13, weight: .regular))
              .foregroundStyle(AppColors.textSecondary)
              .padding(.top, AppSpacing.sm)
          }
          .padding(.top, AppSpacing.lg)
        } else if booking.draftTastingSet == nil {
          Text("Build a tasting set first to attach it to your reservation.")
            .font(.system(size: 13, weight: .regular))
            .foregroundStyle(AppColors.textSecondary)
            .padding(.top, AppSpacing.md)
        }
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

  private var footer: some View {
    VStack(spacing: 0) {
      Rectangle().fill(AppColors.border).frame(height: 1)
      PrimaryButton(title: "Confirm Reservation", disabled: !canConfirm) {
        confirm()
      }
      .padding(.horizontal, AppLayout.screenPadding)
      .padding(.vertical, AppSpacing.md)
    }
    .background(AppColors.tabBar)
  }

  private func confirm() {
    guard let selectedDate, let selectedTime, let area else { return }
    let reservation = booking.confirm(
      date: selectedDate,
      time: selectedTime,
      guests: guests,
      area: area,
      dietary: dietary,
      allergens: allergens,
      comment: comment,
      attachTastingSet: attachTastingSet
    )
    path.append(BookingRoute.confirmed(reservation.id))
  }

  private func toggleAllergen(_ option: AllergenOption) {
    if option == .none {
      allergens = [.none]
      return
    }
    allergens.remove(.none)
    if allergens.contains(option) {
      allergens.remove(option)
      if allergens.isEmpty { allergens = [.none] }
    } else {
      allergens.insert(option)
    }
  }

  private func selectChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      HStack(spacing: AppSpacing.sm) {
        if selected {
          Image(systemName: "checkmark")
            .font(.system(size: 12, weight: .semibold))
        }
        Text(title)
          .font(.system(size: 14, weight: .medium))
          .lineLimit(1)
          .minimumScaleFactor(0.85)
      }
      .foregroundStyle(selected ? AppColors.textPrimary : AppColors.textSecondary)
      .padding(.horizontal, AppSpacing.lg)
      .frame(height: 44)
      .frame(maxWidth: .infinity)
      .background(selected ? AppColors.cardElevated : AppColors.card)
      .overlay(
        RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
          .stroke(selected ? AppColors.accent : AppColors.border, lineWidth: 1)
      )
      .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
    }
    .buttonStyle(.plain)
  }
}
