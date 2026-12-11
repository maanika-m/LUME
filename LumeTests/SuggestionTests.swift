import Foundation
@testable import Lume
import SwiftData
import Testing

@MainActor
struct SuggestionTests {
    @MainActor
    private struct Fixture {
        let container: ModelContainer
        let child: Child
        let category: Lume.Category
        let notice: Communication

        var context: ModelContext {
            container.mainContext
        }
    }

    private func makeFixture() throws -> Fixture {
        let container = try TestStore.makeContainer()
        let child = Child(name: "Aarav")
        let category = Lume.Category(
            name: "Payments",
            symbolName: "indianrupeesign.circle",
            colorKey: .lime,
            sortOrder: 0
        )
        let notice = try Communication(title: "Fee reminder", kind: .pdf, receivedAt: TestStore.noon(day: 10))
        container.mainContext.insert(child)
        container.mainContext.insert(category)
        container.mainContext.insert(notice)
        return Fixture(container: container, child: child, category: category, notice: notice)
    }

    @Test func newSuggestionWaitsForReviewAndCreatesNothing() throws {
        let fixture = try makeFixture()
        let suggestion = try Suggestion(
            title: "Annual school fee",
            createdAt: TestStore.noon(day: 10),
            source: fixture.notice
        )
        fixture.context.insert(suggestion)
        try fixture.context.save()

        #expect(suggestion.status == .suggested)
        try #expect(fixture.context.fetchCount(FetchDescriptor<ParentTask>()) == 0)
        try #expect(fixture.context.fetchCount(FetchDescriptor<CalendarEvent>()) == 0)
    }

    @Test func confirmingATaskCreatesItLinkedToItsSourceNotice() throws {
        let fixture = try makeFixture()
        let due = try TestStore.noon(day: 15)
        let suggestion = try Suggestion(
            title: "Annual school fee",
            date: due,
            amountPaise: 850_000,
            createdAt: TestStore.noon(day: 10),
            category: fixture.category,
            child: fixture.child,
            source: fixture.notice
        )
        fixture.context.insert(suggestion)

        try suggestion.confirm(in: fixture.context)
        try fixture.context.save()

        let task = try #require(try fixture.context.fetch(FetchDescriptor<ParentTask>()).first)
        #expect(suggestion.status == .confirmed)
        #expect(task.title == "Annual school fee")
        #expect(task.source === fixture.notice)
        #expect(task.sourceTitle == "Fee reminder")
        #expect(task.child === fixture.child)
        #expect(task.category === fixture.category)
        #expect(task.amountPaise == 850_000)
        #expect(task.dueDate == Calendar.current.startOfDay(for: due))
        try #expect(fixture.context.fetchCount(FetchDescriptor<CalendarEvent>()) == 0)
    }

    @Test func confirmingAnEventCreatesAnEventWithItsTime() throws {
        let fixture = try makeFixture()
        let start = try TestStore.noon(day: 15)
        let suggestion = try Suggestion(
            kind: .event,
            title: "Parent–teacher meeting",
            date: start,
            createdAt: TestStore.noon(day: 10),
            category: fixture.category,
            child: fixture.child,
            source: fixture.notice
        )
        fixture.context.insert(suggestion)

        try suggestion.confirm(in: fixture.context)
        try fixture.context.save()

        let event = try #require(try fixture.context.fetch(FetchDescriptor<CalendarEvent>()).first)
        #expect(event.startDate == start)
        #expect(event.source === fixture.notice)
        try #expect(fixture.context.fetchCount(FetchDescriptor<ParentTask>()) == 0)
    }

    @Test func confirmingTwiceCreatesOnlyOneItem() throws {
        let fixture = try makeFixture()
        let suggestion = try Suggestion(
            title: "Annual school fee",
            createdAt: TestStore.noon(day: 10),
            category: fixture.category,
            child: fixture.child,
            source: fixture.notice
        )
        fixture.context.insert(suggestion)

        try suggestion.confirm(in: fixture.context)
        try suggestion.confirm(in: fixture.context)
        try fixture.context.save()

        try #expect(fixture.context.fetchCount(FetchDescriptor<ParentTask>()) == 1)
    }

    @Test func aRejectedItemCannotBeConfirmed() throws {
        let fixture = try makeFixture()
        let suggestion = try Suggestion(
            title: "Annual school fee",
            createdAt: TestStore.noon(day: 10),
            category: fixture.category,
            child: fixture.child
        )
        fixture.context.insert(suggestion)
        suggestion.reject()

        try suggestion.confirm(in: fixture.context)

        #expect(suggestion.status == .rejected)
        try #expect(fixture.context.fetchCount(FetchDescriptor<ParentTask>()) == 0)
    }

    @Test func confirmingWithoutAChildFailsAndChangesNothing() throws {
        let fixture = try makeFixture()
        let suggestion = try Suggestion(
            title: "Annual school fee",
            createdAt: TestStore.noon(day: 10),
            category: fixture.category,
            source: fixture.notice
        )
        fixture.context.insert(suggestion)

        #expect(throws: ItemDraft.Problem.missingChild) {
            try suggestion.confirm(in: fixture.context)
        }
        #expect(suggestion.status == .suggested)
        try #expect(fixture.context.fetchCount(FetchDescriptor<ParentTask>()) == 0)
    }

    @Test func confirmingAnEventWithoutADateFails() throws {
        let fixture = try makeFixture()
        let suggestion = try Suggestion(
            kind: .event,
            title: "Parent–teacher meeting",
            createdAt: TestStore.noon(day: 10),
            category: fixture.category,
            child: fixture.child
        )
        fixture.context.insert(suggestion)

        #expect(throws: ItemDraft.Problem.missingEventDate) {
            try suggestion.confirm(in: fixture.context)
        }
        #expect(suggestion.status == .suggested)
    }

    @Test func rejectingKeepsTheNoticeAndCreatesNothing() throws {
        let fixture = try makeFixture()
        let suggestion = try Suggestion(
            title: "Annual school fee",
            createdAt: TestStore.noon(day: 10),
            source: fixture.notice
        )
        fixture.context.insert(suggestion)

        suggestion.reject()
        try fixture.context.save()

        #expect(suggestion.status == .rejected)
        try #expect(fixture.context.fetchCount(FetchDescriptor<Communication>()) == 1)
        try #expect(fixture.context.fetchCount(FetchDescriptor<ParentTask>()) == 0)
    }

    @Test func sourceLabelDescribesTheKindOfNotice() throws {
        let fixture = try makeFixture()
        let created = try TestStore.noon(day: 10)

        #expect(Suggestion(title: "From a PDF", createdAt: created, source: fixture.notice)
            .sourceLabel == "PDF circular")
        #expect(Suggestion(title: "No source", createdAt: created).sourceLabel == nil)
    }
}
