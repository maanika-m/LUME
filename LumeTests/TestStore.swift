import Foundation
@testable import Lume
import SwiftData

/// A fresh in-memory store per test, so tests never share data.
@MainActor
enum TestStore {
    /// Keep the returned container alive for the whole test: its `mainContext` does not retain it,
    /// and using the context after the container is gone crashes inside SwiftData.
    static func makeContainer() throws -> ModelContainer {
        try ModelContainer(
            for: Schema(LumeSchema.models),
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    /// Noon on a fixed day, so day arithmetic in tests never straddles midnight.
    static func noon(day: Int) throws -> Date {
        let components = DateComponents(year: 2026, month: 11, day: day, hour: 12)
        guard let date = Calendar.current.date(from: components) else {
            throw TestStoreError.invalidDate
        }
        return date
    }
}

enum TestStoreError: Error {
    case invalidDate
}
