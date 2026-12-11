import Foundation
import SwiftData

/// A picked image or PDF, kept as is.
struct NoticeAttachment: Hashable {
    let kind: CommunicationKind
    let data: Data
    let name: String?
}

/// A notice the parent is adding: pasted text or one attachment. Nothing is read out of its content.
struct NoticeDraft: Equatable {
    private static let titleLimit = 60

    var text = ""
    var title = ""
    var attachment: NoticeAttachment?
    var child: Child?
    var category: Category?
}

extension NoticeDraft {
    private var trimmedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The first line of the pasted text, or the file's name. Empty for a photo, which has neither.
    var suggestedTitle: String {
        if let name = attachment?.name {
            return (name as NSString).deletingPathExtension
        }
        let firstLine = trimmedText.split(whereSeparator: \.isNewline).first.map(String.init) ?? ""
        return String(firstLine.prefix(Self.titleLimit))
    }

    /// What the parent typed, falling back to the suggested title.
    var resolvedTitle: String {
        let typed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return typed.isEmpty ? suggestedTitle : typed
    }

    var canSave: Bool {
        !resolvedTitle.isEmpty && (attachment != nil || !trimmedText.isEmpty)
    }

    /// Whether anything was typed or changed since `original`. The child is ignored: it can be
    /// preselected for the parent, and is one tap to choose again.
    func hasChanges(since original: NoticeDraft) -> Bool {
        var comparable = self
        comparable.child = original.child
        return comparable != original
    }

    /// Stores the notice and queues one item for review. The date, amount and type stay unknown.
    @discardableResult
    func save(in context: ModelContext, now: Date) -> Communication {
        let notice = Communication(
            title: resolvedTitle,
            kind: attachment?.kind ?? .text,
            rawText: attachment == nil ? trimmedText : nil,
            receivedAt: now,
            attachmentData: attachment?.data,
            attachmentName: attachment?.name
        )
        context.insert(notice)
        context.insert(Suggestion(
            title: resolvedTitle,
            createdAt: now,
            category: category,
            child: child,
            source: notice
        ))
        return notice
    }
}
