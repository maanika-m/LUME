import Foundation
import SwiftData

@Model
final class School {
    var name: String
    var principalName: String?
    var principalPhone: String?
    var receptionName: String?
    var receptionPhone: String?

    @Relationship(deleteRule: .nullify, inverse: \Child.school)
    var children: [Child] = []

    init(name: String) {
        self.name = name
    }
}
