import Foundation
import os

extension Logger {
    /// Store failures. Never log names, titles or message text.
    static let persistence = Logger(subsystem: Bundle.main.bundleIdentifier ?? "Lume", category: "persistence")

    /// An error's domain and code only. Its description can contain file names or other personal text.
    static func code(of error: any Error) -> String {
        let error = error as NSError
        return "\(error.domain) \(error.code)"
    }
}
