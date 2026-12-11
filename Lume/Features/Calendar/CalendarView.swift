import SwiftData
import SwiftUI

/// Calendar: confirmed tasks and events by day, in a daily, weekly or monthly layout.
struct CalendarView: View {
    @Query private var tasks: [ParentTask]
    @Query private var events: [CalendarEvent]
    @State private var mode = CalendarMode.week
    @State private var selectedDay = Calendar.current.startOfDay(for: .now)
    @State private var filter = ItemFilter()

    private let dayFormat = Date.FormatStyle.dateTime.weekday(.wide).day().month(.wide)

    var body: some View {
        let schedule = CalendarSchedule(tasks: tasks, events: events, filter: filter)
        let days = mode.days(around: selectedDay)
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.rowInset) {
                Text("Calendar")
                    .font(.lumeToday)
                    .tracking(Tracking.today)
                    .foregroundStyle(Color.lumeTextPrimary)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, Spacing.screenInset)
                ItemFilterBar(filter: $filter)
                Group {
                    CalendarDateNavigation(mode: mode, selectedDay: $selectedDay)
                    if mode == .day {
                        dailyDateIndicator(in: schedule)
                    } else {
                        CalendarDayGrid(
                            days: days,
                            schedule: schedule,
                            month: mode == .month ? selectedDay : nil,
                            selectedDay: $selectedDay
                        )
                    }
                    agenda(for: mode == .week ? days : [selectedDay], in: schedule)
                }
                .padding(.horizontal, Spacing.screenInset)
            }
            .padding(.bottom, Spacing.screenInset)
        }
        .background(Color.lumeBackground)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                viewMenu
            }
        }
    }

    /// One heading and its rows per day that has something. The week view lists every day of the week.
    @ViewBuilder
    private func agenda(for days: [Date], in schedule: CalendarSchedule) -> some View {
        let busyDays = days.filter { !schedule.entries(on: $0).isEmpty }
        if busyDays.isEmpty {
            ContentUnavailableView(
                "Nothing scheduled",
                systemImage: "calendar",
                description: Text("Confirmed tasks and events appear here on their day.")
            )
        } else {
            ForEach(busyDays, id: \.self) { day in
                VStack(alignment: .leading, spacing: Spacing.gap) {
                    Text(day, format: mode == .day ? .dateTime.weekday(.wide) : dayFormat)
                        .font(.lumeDateGroup)
                        .foregroundStyle(Color.lumeTextPrimary)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(schedule.entries(on: day)) { entry in
                        CalendarEntryRow(entry: entry)
                    }
                }
            }
        }
    }

    /// Figma "Daily date indicator": the selected day alone, in the same cell the week and month views use.
    private func dailyDateIndicator(in schedule: CalendarSchedule) -> some View {
        CalendarDateCell(
            day: selectedDay,
            isSelected: true,
            isToday: Calendar.current.isDateInToday(selectedDay),
            itemCount: schedule.entries(on: selectedDay).count,
            colors: schedule.colors(on: selectedDay),
            children: schedule.children(on: selectedDay)
        ) {}
            // It shows the date; there is nothing to select.
            .allowsHitTesting(false)
            .accessibilityRemoveTraits(.isButton)
    }

    private var viewMenu: some View {
        Menu {
            Picker("Calendar view", selection: $mode) {
                ForEach(CalendarMode.allCases) { mode in
                    Label(mode.title, systemImage: mode.systemImage).tag(mode)
                }
            }
        } label: {
            Image(systemName: "rectangle.3.group")
        }
        .accessibilityLabel("Calendar view")
        .accessibilityValue(mode.title)
    }
}

#if DEBUG
    #Preview("Light") {
        NavigationStack { CalendarView() }
            .modelContainer(PreviewData.container)
    }

    #Preview("Dark") {
        NavigationStack { CalendarView() }
            .modelContainer(PreviewData.container)
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        NavigationStack { CalendarView() }
            .modelContainer(PreviewData.container)
            .dynamicTypeSize(.accessibility2)
    }
#endif
