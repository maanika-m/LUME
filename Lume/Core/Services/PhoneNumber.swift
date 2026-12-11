import Foundation

enum PhoneNumber {
    /// A `tel:` link for a number as typed. Keeps the digits and a leading plus; `nil` if there are no digits.
    static func dialURL(for text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        // Letters ("1-800-FLOWERS") would be dropped and a wrong number dialled, so they mean "not dialable".
        guard !trimmed.contains(where: \.isLetter) else { return nil }
        let digits = trimmed.compactMap { $0.wholeNumberValue.map(String.init) }.joined()
        guard !digits.isEmpty else { return nil }
        return URL(string: "tel:" + (trimmed.hasPrefix("+") ? "+" : "") + digits)
    }
}
