import Foundation

extension Child {
    /// The full name when one was added, otherwise the short name.
    var displayFullName: String {
        fullName ?? name
    }

    /// "Class 7-B · Blue House", leaving out whichever part is missing. `nil` when both are.
    var classAndHouse: String? {
        let parts = [classSection, house].compactMap(\.self)
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}
