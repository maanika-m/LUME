import Foundation
import SwiftData

extension Child {
    /// How many tasks, events and review items go with this child when they are deleted.
    var dependentItemCount: Int {
        tasks.count + events.count + suggestions.count
    }

    /// Deletes the child and everything linked to them. Their school goes too if nobody else attends it.
    func delete(from context: ModelContext) {
        let school = school
        context.delete(self)
        if let school, school.children.allSatisfy({ $0 === self }) {
            context.delete(school)
        }
    }
}
