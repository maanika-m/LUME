import Foundation
@testable import Lume
import SwiftData
import Testing

@MainActor
struct InboxFilterTests {
    private let aarav = Child(name: "Aarav")
    private let diya = Child(name: "Diya")
    private let payments = Lume.Category(
        name: "Payments",
        symbolName: "indianrupeesign.circle",
        colorKey: .lime,
        sortOrder: 0
    )
    private let events = Lume.Category(name: "Events", symbolName: "calendar", colorKey: .rose, sortOrder: 1)

    private func makeSuggestions() throws -> [Suggestion] {
        let rejected = try Suggestion(
            title: "Rejected",
            createdAt: TestStore.noon(day: 14),
            category: payments,
            child: aarav
        )
        rejected.reject()
        let confirmed = try Suggestion(
            title: "Confirmed",
            createdAt: TestStore.noon(day: 13),
            category: payments,
            child: aarav
        )
        confirmed.status = .confirmed
        return try [
            Suggestion(title: "Oldest", createdAt: TestStore.noon(day: 10), category: payments, child: aarav),
            Suggestion(title: "Newest", createdAt: TestStore.noon(day: 12), category: events, child: diya),
            Suggestion(title: "Middle", createdAt: TestStore.noon(day: 11), category: events, child: aarav),
            Suggestion(title: "Unassigned", createdAt: TestStore.noon(day: 9)),
            rejected,
            confirmed,
        ]
    }

    @Test func showsOnlyItemsStillWaitingNewestFirst() throws {
        let queue = try ItemFilter().queue(from: makeSuggestions())

        #expect(queue.map(\.title) == ["Newest", "Middle", "Oldest", "Unassigned"])
    }

    @Test func filtersByChild() throws {
        let queue = try ItemFilter(child: aarav).queue(from: makeSuggestions())

        #expect(queue.map(\.title) == ["Middle", "Oldest"])
    }

    @Test func filtersByCategory() throws {
        let queue = try ItemFilter(category: events).queue(from: makeSuggestions())

        #expect(queue.map(\.title) == ["Newest", "Middle"])
    }

    @Test func filtersByChildAndCategoryTogether() throws {
        let queue = try ItemFilter(child: diya, category: payments).queue(from: makeSuggestions())

        #expect(queue.isEmpty)
    }
}
