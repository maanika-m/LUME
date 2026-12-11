import Foundation
import SwiftData

@Model
final class Category {
    var name: String
    var symbolName: String
    var colorKey: CategoryColor
    var sortOrder: Int
    /// Seeded categories can be renamed and restyled but not deleted.
    var isDefault: Bool
    /// Marks the category new events start in. Names are editable, so it can't be found by name.
    var isEventDefault: Bool

    @Relationship(deleteRule: .nullify, inverse: \ParentTask.category)
    var tasks: [ParentTask] = []

    @Relationship(deleteRule: .nullify, inverse: \CalendarEvent.category)
    var events: [CalendarEvent] = []

    @Relationship(deleteRule: .nullify, inverse: \Suggestion.category)
    var suggestions: [Suggestion] = []

    init(
        name: String,
        symbolName: String,
        colorKey: CategoryColor,
        sortOrder: Int,
        isDefault: Bool = false,
        isEventDefault: Bool = false
    ) {
        self.name = name
        self.symbolName = symbolName
        self.colorKey = colorKey
        self.sortOrder = sortOrder
        self.isDefault = isDefault
        self.isEventDefault = isEventDefault
    }
}

extension Category {
    /// The four starting categories, in display order.
    static func makeDefaults() -> [Category] {
        [
            Category(
                name: String(localized: "Payments"),
                symbolName: "indianrupeesign.circle",
                colorKey: .lime,
                sortOrder: 0,
                isDefault: true
            ),
            Category(
                name: String(localized: "Events"),
                symbolName: "calendar",
                colorKey: .rose,
                sortOrder: 1,
                isDefault: true,
                isEventDefault: true
            ),
            Category(
                name: String(localized: "Forms"),
                symbolName: "doc.text",
                colorKey: .lavender,
                sortOrder: 2,
                isDefault: true
            ),
            Category(
                name: String(localized: "Prepare"),
                symbolName: "backpack",
                colorKey: .aqua,
                sortOrder: 3,
                isDefault: true
            ),
        ]
    }

    /// Inserts the default categories only when the store has none.
    static func seedDefaults(in context: ModelContext) throws {
        let existing = try context.fetchCount(FetchDescriptor<Category>())
        guard existing == 0 else { return }
        makeDefaults().forEach(context.insert)
        try context.save()
    }
}
