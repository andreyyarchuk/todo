import SwiftUI

struct ActivityCalendarSheet: View {
    let selectedDate: Date
    let markedDays: Set<Date>
    let onSelectDate: (Date) -> Void
    let onMonthChange: (Date) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var displayedMonth = Calendar.current.startOfDay(for: Date())
    @State private var jumpDate = Date()

    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US")
        calendar.timeZone = .current
        calendar.firstWeekday = 1
        return calendar
    }()

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    private let weekdayNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    private var monthStart: Date {
        calendar.dateInterval(of: .month, for: displayedMonth)?.start ?? displayedMonth
    }

    private var monthDates: [Date?] {
        guard let dayRange = calendar.range(of: .day, in: .month, for: monthStart) else { return [] }
        let firstWeekday = calendar.component(.weekday, from: monthStart)
        let leadingEmptyCells = firstWeekday - 1
        return Array(repeating: nil, count: leadingEmptyCells)
            + dayRange.compactMap { day in
                calendar.date(byAdding: .day, value: day - 1, to: monthStart)
            }.map(Optional.some)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                HStack {
                    Button {
                        moveMonth(by: -1)
                    } label: {
                        Image(systemName: "chevron.left")
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Previous month")

                    Spacer()

                    Text(displayedMonth.formatted(.dateTime.month(.wide).year()))
                        .font(.title3.weight(.semibold))

                    Spacer()

                    Button {
                        moveMonth(by: 1)
                    } label: {
                        Image(systemName: "chevron.right")
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Next month")
                }

                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(weekdayNames, id: \.self) { name in
                        Text(name)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                    }

                    ForEach(Array(monthDates.enumerated()), id: \.offset) { _, date in
                        if let date {
                            dayButton(for: date)
                        } else {
                            Color.clear.frame(height: 44)
                        }
                    }
                }
                .padding(16)
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 20))

                HStack {
                    Text("Jump to date")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    DatePicker(
                        "Jump to date",
                        selection: $jumpDate,
                        in: ...Date(),
                        displayedComponents: .date
                    )
                    .labelsHidden()
                    .datePickerStyle(.compact)
                    Button("Go") {
                        displayedMonth = monthStart(for: jumpDate)
                        onSelectDate(jumpDate)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
                .padding(.horizontal, 4)

                Button {
                    onSelectDate(Date())
                    dismiss()
                } label: {
                    Label("Today", systemImage: "sun.max.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                Spacer(minLength: 0)
            }
            .padding()
            .navigationTitle("Choose a day")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .onAppear {
            displayedMonth = monthStart(for: selectedDate)
            jumpDate = selectedDate
            onMonthChange(displayedMonth)
        }
        .onChange(of: displayedMonth) { _, month in
            onMonthChange(month)
        }
    }

    @ViewBuilder
    private func dayButton(for date: Date) -> some View {
        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
        let isToday = calendar.isDateInToday(date)
        let hasActivity = markedDays.contains(calendar.startOfDay(for: date))

        Button {
            onSelectDate(date)
            dismiss()
        } label: {
            VStack(spacing: 2) {
                Text(date.formatted(.dateTime.day()))
                    .font(.subheadline.weight(isSelected ? .bold : .regular))
                    .foregroundStyle(isSelected ? .white : .primary)
                Circle()
                    .fill(hasActivity ? (isSelected ? .white : .blue) : .clear)
                    .frame(width: 4, height: 4)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background {
                if isSelected {
                    Circle().fill(Color.accentColor)
                } else if isToday {
                    Circle().stroke(Color.accentColor, lineWidth: 1.5)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(calendar.startOfDay(for: date) > calendar.startOfDay(for: Date()))
        .accessibilityLabel(date.formatted(date: .complete, time: .omitted))
    }

    private func moveMonth(by amount: Int) {
        guard let newMonth = calendar.date(byAdding: .month, value: amount, to: monthStart) else { return }
        displayedMonth = newMonth
    }

    private func monthStart(for date: Date) -> Date {
        calendar.dateInterval(of: .month, for: date)?.start ?? date
    }
}
