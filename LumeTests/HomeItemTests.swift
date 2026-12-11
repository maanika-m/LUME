import Foundation
@testable import Lume
import SwiftData
import Testing

@MainActor
struct HomeItemTests {
    @Test func undatedTaskAndEventAreNotPlacedOnADay() {
        #expect(HomeItem(task: ParentTask(title: "Passport photos")) == nil)
        #expect(HomeItem(event: CalendarEvent(title: "Annual Day")) == nil)
    }

    @Test func taskDueDateIsDateOnly() throws {
        let due = try TestStore.noon(day: 12)

        let item = try #require(HomeItem(task: ParentTask(title: "Annual school fee", dueDate: due)))

        #expect(item.date == Calendar.current.startOfDay(for: due))
    }

    @Test func eventKeepsItsTime() throws {
        let start = try TestStore.noon(day: 12)

        let item = try #require(HomeItem(event: CalendarEvent(title: "Sports Day", startDate: start)))

        #expect(item.date == start)
    }

    @Test func taskDetailAppendsTheAmount() throws {
        let due = try TestStore.noon(day: 12)
        let task = ParentTask(
            title: "Annual school fee",
            detail: "School fee payment",
            dueDate: due,
            amountPaise: 850_000
        )
        let expectedAmount = Decimal(8500).formatted(.currency(code: "INR").precision(.fractionLength(0 ... 2)))

        let item = try #require(HomeItem(task: task))

        #expect(item.detail == "School fee payment · \(expectedAmount)")
    }

    @Test func taskWithoutDetailOrAmountHasEmptyDetail() throws {
        let item = try #require(try HomeItem(task: ParentTask(title: "Chart paper", dueDate: TestStore.noon(day: 12))))

        #expect(item.detail.isEmpty)
    }

    @Test func allDayEventDetailOmitsTheTime() throws {
        let start = try TestStore.noon(day: 12)
        let event = CalendarEvent(title: "Sports Day", detail: "Sports ground", startDate: start, isAllDay: true)

        let item = try #require(HomeItem(event: event))

        #expect(item.detail == "Sports ground")
    }

    @Test func homeItemsAreOutstandingItemsOnThatDayWithTasksFirst() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let category = Lume.Category(name: "Events", symbolName: "calendar", colorKey: .rose, sortOrder: 0)
        let day = try TestStore.noon(day: 12)
        let done = ParentTask(title: "Already done", dueDate: day, category: category)
        done.completedAt = day
        context.insert(category)
        context.insert(done)
        context.insert(ParentTask(title: "White uniform", dueDate: day, category: category))
        try context.insert(ParentTask(title: "Next week", dueDate: TestStore.noon(day: 19), category: category))
        context.insert(ParentTask(title: "Undated", category: category))
        context.insert(CalendarEvent(title: "Sports Day", startDate: day, category: category))
        try context.insert(CalendarEvent(title: "Yesterday", startDate: TestStore.noon(day: 11), category: category))
        try context.save()

        let items = category.homeItems(on: day)

        #expect(items.map(\.title) == ["White uniform", "Sports Day"])
    }
}
