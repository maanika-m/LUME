import SwiftData

/// One list of models, shared by the app store and the in-memory preview store.
enum LumeSchema {
    static let models: [any PersistentModel.Type] = [
        School.self,
        Child.self,
        Communication.self,
        Category.self,
        ParentTask.self,
        CalendarEvent.self,
        Suggestion.self,
    ]
}
