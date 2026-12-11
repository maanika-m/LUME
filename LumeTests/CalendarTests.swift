import Foundation
@testable import Lume
import SwiftData
import Testing

@MainActor
struct CalendarTests {
    /// A fixed Sunday-first calendar, so week maths doesn't depend on the device's region.
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 1
        calendar.timeZone = .current
        return calendar
    }

    private func date(_ day: Int, month: Int = 11, hour: Int = 12) throws -> Date {
        try #require(calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour)))
    }

    // MARK: Modes

    @Test func dayModeShowsOnlyThatDay() throws {
        let days = try CalendarMode.day.days(around: date(11), calendar: calendar)

        #expect(try days == [calendar.startOfDay(for: date(11))])
    }

    @Test func weekModeShowsTheSevenDaysOfThatWeek() throws {
        let days = try CalendarMode.week.days(around: date(11), calendar: calendar)

        #expect(days.count == 7)
        #expect(try days.first == calendar.startOfDay(for: date(8)))
        #expect(try days.last == calendar.startOfDay(for: date(14)))
    }

    @Test func monthModeShowsWholeWeeksCoveringTheMonth() throws {
        let days = try CalendarMode.month.days(around: date(11), calendar: calendar)

        #expect(days.count == 35)
        #expect(try days.first == calendar.startOfDay(for: date(1)))
        #expect(try days.last == calendar.startOfDay(for: date(5, month: 12)))
    }

    @Test func monthThatStartsMidWeekIncludesThePreviousMonthsDays() throws {
        let days = try CalendarMode.month.days(around: date(15, month: 10), calendar: calendar)

        #expect(try days.first == calendar.startOfDay(for: date(27, month: 9)))
        #expect(days.count.isMultiple(of: 7))
    }

    @Test func shiftMovesByADayAWeekOrAMonth() throws {
        let anchor = try date(11)

        #expect(try CalendarMode.day.shift(anchor, by: 1, calendar: calendar) == date(12))
        #expect(try CalendarMode.week.shift(anchor, by: -1, calendar: calendar) == date(4))
        #expect(try CalendarMode.month.shift(anchor, by: 1, calendar: calendar) == date(11, month: 12))
    }

    // MARK: Entries

    @Test func taskBecomesAnAllDayEntryOnItsDueDay() throws {
        let category = Lume.Category(
            name: "Payments",
            symbolName: "indianrupeesign.circle",
            colorKey: .lime,
            sortOrder: 0
        )
        let task = try ParentTask(
            title: "Fee",
            detail: "School fee payment",
            dueDate: date(12, hour: 15),
            amountPaise: 850_000,
            category: category
        )
        let amount = Decimal(8500).formatted(.currency(code: "INR").precision(.fractionLength(0 ... 2)))

        let entry = try #require(CalendarEntry(task: task, calendar: calendar))

        #expect(entry.isAllDay)
        #expect(try entry.date == calendar.startOfDay(for: date(12)))
        #expect(entry.color == .lime)
        #expect(entry.detail == "School fee payment · \(amount)")
    }

    @Test func eventKeepsItsTimeAndUndatedItemsAreLeftOut() throws {
        let event = try CalendarEvent(title: "Sports Day", startDate: date(12, hour: 10))

        let entry = try #require(CalendarEntry(event: event))

        #expect(!entry.isAllDay)
        #expect(try entry.date == date(12, hour: 10))
        #expect(entry.detail == nil)
        #expect(CalendarEntry(task: ParentTask(title: "Undated"), calendar: calendar) == nil)
        #expect(CalendarEntry(event: CalendarEvent(title: "Undated")) == nil)
    }

    // MARK: Schedule

    private struct Family {
        let aarav = Child(name: "Aarav")
        let diya = Child(name: "Diya")
        let payments = Lume.Category(
            name: "Payments",
            symbolName: "indianrupeesign.circle",
            colorKey: .lime,
            sortOrder: 0
        )
        let events = Lume.Category(name: "Events", symbolName: "calendar", colorKey: .rose, sortOrder: 1)
    }

    private func makeSchedule(_ family: Family, filter: ItemFilter) throws -> CalendarSchedule {
        let tasks = try [
            ParentTask(title: "Fee", dueDate: date(12), category: family.payments, child: family.diya),
            ParentTask(title: "Bus fee", dueDate: date(18), category: family.payments, child: family.aarav),
            ParentTask(title: "Undated", category: family.payments, child: family.aarav),
        ]
        let events = try [
            CalendarEvent(
                title: "Sports Day",
                startDate: date(12, hour: 10),
                category: family.events,
                child: family.aarav
            ),
            CalendarEvent(title: "Meeting", startDate: date(12, hour: 9), category: family.events, child: family.diya),
        ]
        return CalendarSchedule(tasks: tasks, events: events, filter: filter, calendar: calendar)
    }

    @Test func dayListsAllDayItemsFirstThenByTime() throws {
        let schedule = try makeSchedule(Family(), filter: ItemFilter())

        #expect(try schedule.entries(on: date(12, hour: 23)).map(\.title) == ["Fee", "Meeting", "Sports Day"])
        #expect(try schedule.entries(on: date(13)).isEmpty)
    }

    @Test func dayMarkersListEachCategoryColourAndChildOnce() throws {
        let schedule = try makeSchedule(Family(), filter: ItemFilter())

        #expect(try schedule.colors(on: date(12)) == [.lime, .rose])
        #expect(try schedule.children(on: date(12)).compactMap(\.childName) == ["Diya", "Aarav"])
        #expect(try schedule.colors(on: date(13)).isEmpty)
    }

    @Test func childFilterKeepsOnlyThatChildsItems() throws {
        let family = Family()
        let schedule = try makeSchedule(family, filter: ItemFilter(child: family.aarav))

        #expect(try schedule.entries(on: date(12)).map(\.title) == ["Sports Day"])
        #expect(try schedule.entries(on: date(18)).map(\.title) == ["Bus fee"])
    }

    @Test func categoryFilterKeepsOnlyThatCategory() throws {
        let family = Family()
        let schedule = try makeSchedule(family, filter: ItemFilter(category: family.payments))

        #expect(try schedule.entries(on: date(12)).map(\.title) == ["Fee"])
        #expect(try schedule.colors(on: date(12)) == [.lime])
    }
}
