import Foundation
import SwiftData

@Model
final class Child {
    var name: String
    /// Bundled image asset. `nil` shows the child's initials instead.
    var avatarName: String?
    var school: School?
    /// What the family calls them. `name` is the short name used everywhere; this is the full legal name.
    var fullName: String?
    var classSection: String?
    var house: String?
    var studentID: String?
    var teacherName: String?
    var teacherPhone: String?
    var busRoute: String?

    @Relationship(deleteRule: .cascade, inverse: \ParentTask.child)
    var tasks: [ParentTask] = []

    @Relationship(deleteRule: .cascade, inverse: \CalendarEvent.child)
    var events: [CalendarEvent] = []

    @Relationship(deleteRule: .cascade, inverse: \Suggestion.child)
    var suggestions: [Suggestion] = []

    init(name: String, avatarName: String? = nil, school: School? = nil) {
        self.name = name
        self.avatarName = avatarName
        self.school = school
    }
}
