import Foundation
import SwiftData

extension Suggestion {
    /// Turns the suggestion into a task or event linked to its source notice.
    /// Throws an `ItemDraft.Problem` and changes nothing if something is still missing.
    /// Does nothing if it was already confirmed or rejected, so a double tap can't create two items.
    func confirm(in context: ModelContext) throws {
        guard status == .suggested else { return }
        try ItemDraft(suggestion: self).insertItem(in: context, source: source)
        status = .confirmed
    }

    /// Takes the suggestion out of the queue. The notice it came from is kept.
    func reject() {
        status = .rejected
    }

    /// What kind of notice this came from. Described by type only: nothing is read from the notice.
    var sourceLabel: String? {
        switch source?.kind {
        case .text: String(localized: "Message")
        case .image: String(localized: "Photo")
        case .pdf: String(localized: "PDF circular")
        case nil: nil
        }
    }
}
