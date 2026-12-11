import Foundation
import SwiftData

/// Child and category filters shared by the Inbox and the Calendar. `nil` means "All".
struct ItemFilter {
    var child: Child?
    var category: Category?

    func matches(child itemChild: Child?, category itemCategory: Category?) -> Bool {
        (child == nil || itemChild === child) && (category == nil || itemCategory === category)
    }

    /// Items still waiting for review that match both filters, newest first.
    func queue(from suggestions: [Suggestion]) -> [Suggestion] {
        suggestions
            .filter { $0.status == .suggested && matches(child: $0.child, category: $0.category) }
            .sorted { $0.createdAt > $1.createdAt }
    }
}
