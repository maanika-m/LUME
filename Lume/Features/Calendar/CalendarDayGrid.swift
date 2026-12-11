import SwiftUI

/// Weekday labels over rows of date cells: one row for the week view, whole weeks for the month view.
struct CalendarDayGrid: View {
    private static let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    let days: [Date]
    let schedule: CalendarSchedule
    /// In the month view, days outside this month are dimmed. `nil` dims nothing.
    var month: Date?
    @Binding var selectedDay: Date

    private let calendar = Calendar.current

    var body: some View {
        VStack(spacing: Spacing.tight) {
            // Kept outside the grid: labels and cells are both keyed by date and must not share one container.
            HStack(spacing: 0) {
                ForEach(days.prefix(7), id: \.self) { day in
                    Text(day, format: .dateTime.weekday(.narrow))
                        .font(.lumeCaption)
                        .foregroundStyle(Color.lumeTextSecondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
            cells
        }
    }

    private var cells: some View {
        LazyVGrid(columns: Self.columns, spacing: Spacing.tight) {
            ForEach(days, id: \.self) { day in
                CalendarDateCell(
                    day: day,
                    isSelected: calendar.isDate(day, inSameDayAs: selectedDay),
                    isToday: calendar.isDateInToday(day),
                    isInPeriod: month.map { calendar.isDate(day, equalTo: $0, toGranularity: .month) } ?? true,
                    itemCount: schedule.entries(on: day).count,
                    colors: schedule.colors(on: day),
                    children: schedule.children(on: day)
                ) {
                    selectedDay = day
                }
            }
        }
    }
}

#if DEBUG
    #Preview("Week and month") {
        @Previewable @State var selectedDay = Calendar.current.startOfDay(for: .now)
        let schedule = CalendarSchedule(tasks: [], events: [], filter: ItemFilter())
        VStack(spacing: Spacing.cardInset) {
            CalendarDayGrid(days: CalendarMode.week.days(around: .now), schedule: schedule, selectedDay: $selectedDay)
            CalendarDayGrid(
                days: CalendarMode.month.days(around: .now),
                schedule: schedule,
                month: .now,
                selectedDay: $selectedDay
            )
        }
        .padding()
        .background(Color.lumeBackground)
    }
#endif
