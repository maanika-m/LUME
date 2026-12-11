import SwiftData

enum HomeRoute: Hashable {
    case inbox
    case category(PersistentIdentifier)
}
