import Foundation
import SwiftData

/// A school message as the parent shared it. Events and tasks link back to it.
@Model
final class Communication {
    var title: String
    var kind: CommunicationKind
    var rawText: String?
    var receivedAt: Date
    /// The picked image or PDF, stored as is. Never processed.
    @Attribute(.externalStorage) var attachmentData: Data?
    var attachmentName: String?

    @Relationship(deleteRule: .cascade, inverse: \Suggestion.source)
    var suggestions: [Suggestion] = []

    @Relationship(deleteRule: .nullify, inverse: \ParentTask.source)
    var tasks: [ParentTask] = []

    @Relationship(deleteRule: .nullify, inverse: \CalendarEvent.source)
    var events: [CalendarEvent] = []

    init(
        title: String,
        kind: CommunicationKind,
        rawText: String? = nil,
        receivedAt: Date,
        attachmentData: Data? = nil,
        attachmentName: String? = nil
    ) {
        self.title = title
        self.kind = kind
        self.rawText = rawText
        self.receivedAt = receivedAt
        self.attachmentData = attachmentData
        self.attachmentName = attachmentName
    }
}
