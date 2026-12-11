import Foundation
@testable import Lume
import SwiftData
import Testing

@MainActor
struct CategorySeedingTests {
    private func categories(in context: ModelContext) throws -> [Lume.Category] {
        try context.fetch(FetchDescriptor<Lume.Category>(sortBy: [SortDescriptor(\.sortOrder)]))
    }

    @Test func seedsFourDefaultsInDisplayOrder() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext

        try Lume.Category.seedDefaults(in: context)

        let seeded = try categories(in: context)
        #expect(seeded.count == 4)
        #expect(seeded.map(\.sortOrder) == [0, 1, 2, 3])
        // Evaluated outside #expect: the macro can't expand a key-path predicate.
        let allAreDefaults = seeded.allSatisfy(\.isDefault)
        #expect(allAreDefaults)
    }

    @Test func seedsExactlyOneEventDefault() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext

        try Lume.Category.seedDefaults(in: context)

        let eventDefaults = try categories(in: context).filter(\.isEventDefault)
        #expect(eventDefaults.count == 1)
        #expect(eventDefaults.first?.symbolName == "calendar")
    }

    @Test func defaultsEachUseADifferentPaletteColor() {
        let colors = Lume.Category.makeDefaults().map(\.colorKey)

        #expect(Set(colors).count == colors.count)
    }

    @Test func seedingTwiceDoesNotDuplicate() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext

        try Lume.Category.seedDefaults(in: context)
        try Lume.Category.seedDefaults(in: context)

        try #expect(categories(in: context).count == 4)
    }

    @Test func doesNotSeedWhenTheParentAlreadyHasCategories() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        context.insert(Lume.Category(name: "Music", symbolName: "music.note", colorKey: .aqua, sortOrder: 0))
        try context.save()

        try Lume.Category.seedDefaults(in: context)

        let existing = try categories(in: context)
        #expect(existing.map(\.name) == ["Music"])
    }
}
