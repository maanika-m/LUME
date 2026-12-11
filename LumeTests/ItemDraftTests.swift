import Foundation
@testable import Lume
import SwiftData
import Testing

@MainActor
struct ItemDraftTests {
    private func completeDraft(kind: SuggestionKind = .task) -> ItemDraft {
        ItemDraft(
            kind: kind,
            title: "  Annual school fee ",
            child: Child(name: "Diya"),
            category: Lume.Category(
                name: "Payments",
                symbolName: "indianrupeesign.circle",
                colorKey: .lime,
                sortOrder: 0
            )
        )
    }

    @Test func emptyDraftListsEverythingStillNeeded() {
        let draft = ItemDraft()

        #expect(draft.problems == [.missingTitle, .missingChild, .missingCategory])
        #expect(!draft.canSave)
    }

    @Test func taskCanBeSavedWithoutADate() {
        let draft = completeDraft()

        #expect(draft.problems.isEmpty)
        #expect(draft.canSave)
    }

    @Test func eventNeedsADate() throws {
        var draft = completeDraft(kind: .event)
        #expect(draft.problems == [.missingEventDate])

        draft.date = try TestStore.noon(day: 12)
        #expect(draft.canSave)
    }

    @Test func amountIsParsedAsPaise() {
        var draft = completeDraft()

        draft.amountText = "8500"
        #expect(draft.amountPaise == 850_000)

        draft.amountText = " 120.5 "
        #expect(draft.amountPaise == 12050)
    }

    @Test func amountThatIsNotANumberIsAProblemNotAGuess() {
        var draft = completeDraft()
        draft.amountText = "about five hundred"

        #expect(draft.amountPaise == nil)
        #expect(draft.problems == [.invalidAmount])
    }

    @Test(arguments: [
        ("8500", 850_000),
        ("8,500", 850_000),
        ("1,20,000", 12_000_000),
        ("120.5", 12050),
        ("120.50", 12050),
        ("٨٥٠٠", 850_000),
    ])
    func plainAmountsAreReadExactly(text: String, paise: Int) {
        #expect(ItemDraft.paise(from: text, locale: Locale(identifier: "en_IN")) == paise)
    }

    @Test(arguments: [
        "85oo",
        "1.2.3",
        "8500/-",
        "8500rs",
        "₹8500",
        "-50",
        "0",
        "",
        "1.234",
        "12345678901234567890",
        "."
    ])
    func anythingElseIsRejectedRatherThanPartlyRead(text: String) {
        #expect(ItemDraft.paise(from: text, locale: Locale(identifier: "en_IN")) == nil)
    }

    @Test func amountUsesTheLocaleSeparators() {
        #expect(ItemDraft.paise(from: "8.500,50", locale: Locale(identifier: "de_DE")) == 850_050)
    }

    @Test func aSuggestionAmountSurvivesBeingLoadedIntoADraft() throws {
        let suggestion = try Suggestion(title: "Fee", amountPaise: 12_345_650, createdAt: TestStore.noon(day: 10))

        #expect(ItemDraft(suggestion: suggestion).amountPaise == 12_345_650)
    }

    @Test func aReviewItemCanBeKeptUnfinishedButNotUntitledOrWithABadAmount() {
        var draft = ItemDraft(title: "Fee reminder")
        #expect(draft.canKeepInQueue)
        #expect(!draft.canSave)

        draft.amountText = "85oo"
        #expect(!draft.canKeepInQueue)

        draft.amountText = ""
        draft.title = "  "
        #expect(!draft.canKeepInQueue)
    }

    @Test func typingCountsAsAChangeButAPreselectedChildDoesNot() {
        let original = ItemDraft()
        var draft = original
        #expect(!draft.hasChanges(since: original))

        draft.child = Child(name: "Diya")
        #expect(!draft.hasChanges(since: original))

        draft.title = "Bus pass"
        #expect(draft.hasChanges(since: original))
    }

    @Test func eventsIgnoreTheAmount() throws {
        var draft = completeDraft(kind: .event)
        draft.date = try TestStore.noon(day: 12)
        draft.amountText = "8500"

        #expect(draft.amountPaise == nil)
        #expect(draft.canSave)
    }

    @Test func switchingToEventPicksTheEventDefaultOnlyWhenNoCategoryIsChosen() {
        let events = Lume.Category(name: "Events", symbolName: "calendar", colorKey: .rose, sortOrder: 1)
        var blank = ItemDraft()
        blank.setKind(.event, eventDefault: events)
        #expect(blank.category === events)

        var chosen = completeDraft()
        let original = chosen.category
        chosen.setKind(.event, eventDefault: events)
        #expect(chosen.category === original)
    }

    @Test func savingATaskStoresADateOnlyDueDateAndNoSource() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        var draft = completeDraft()
        let due = try TestStore.noon(day: 12)
        draft.date = due
        draft.amountText = "8500"

        try draft.insertItem(in: context, source: nil)
        try context.save()

        let task = try #require(try context.fetch(FetchDescriptor<ParentTask>()).first)
        #expect(task.title == "Annual school fee")
        #expect(task.dueDate == Calendar.current.startOfDay(for: due))
        #expect(task.amountPaise == 850_000)
        #expect(task.child?.name == "Diya")
        #expect(task.source == nil)
        try #expect(context.fetchCount(FetchDescriptor<CalendarEvent>()) == 0)
    }

    @Test func savingAnEventKeepsItsTime() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        var draft = completeDraft(kind: .event)
        let start = try TestStore.noon(day: 12)
        draft.date = start

        try draft.insertItem(in: context, source: nil)
        try context.save()

        let event = try #require(try context.fetch(FetchDescriptor<CalendarEvent>()).first)
        #expect(event.startDate == start)
        try #expect(context.fetchCount(FetchDescriptor<ParentTask>()) == 0)
    }

    @Test func incompleteDraftCreatesNothing() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext

        #expect(throws: ItemDraft.Problem.missingTitle) {
            try ItemDraft().insertItem(in: context, source: nil)
        }
        try #expect(context.fetchCount(FetchDescriptor<ParentTask>()) == 0)
    }

    @Test func draftRoundTripsThroughASuggestion() throws {
        let suggestion = try Suggestion(
            kind: .event,
            title: "Sports Day",
            detail: "Sports ground",
            date: TestStore.noon(day: 12),
            isAllDay: true,
            createdAt: TestStore.noon(day: 10)
        )

        var draft = ItemDraft(suggestion: suggestion)
        #expect(draft.kind == .event)
        #expect(draft.title == "Sports Day")
        #expect(draft.detail == "Sports ground")
        #expect(draft.isAllDay)

        draft.title = "Annual Sports Day"
        draft.detail = ""
        draft.apply(to: suggestion)
        #expect(suggestion.title == "Annual Sports Day")
        #expect(suggestion.detail == nil)
        #expect(suggestion.status == .suggested)
    }
}
