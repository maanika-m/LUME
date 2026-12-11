import Foundation
import Observation
import os

/// Whether the parent wants notifications. The choice is kept by Lume; permission belongs to the system.
@MainActor
@Observable
final class NotificationPreference {
    static let defaultsKey = "notificationsEnabled"

    private(set) var permission = NotificationPermission.notDetermined
    private var isChosen: Bool
    private var isUpdating = false
    private let center: NotificationCenterClient
    private let defaults: UserDefaults

    init(center: NotificationCenterClient? = nil, defaults: UserDefaults = .standard) {
        self.center = center ?? .live
        self.defaults = defaults
        isChosen = defaults.bool(forKey: Self.defaultsKey)
    }

    /// What the switch shows. Off whenever the system has since withdrawn permission.
    var isOn: Bool {
        isChosen && permission == .allowed
    }

    /// When permission was refused, the only way back is the system Settings app.
    var needsSettings: Bool {
        permission == .denied
    }

    /// Reads the system's current answer. Call it when the screen appears and when the app returns to the front.
    func refresh() async {
        permission = await center.status()
    }

    /// Turning on asks the system the first time. A refusal leaves the switch off and `needsSettings` true.
    func setOn(_ isOn: Bool) async {
        // A second tap while the system prompt is open must not start a second request.
        guard !isUpdating else { return }
        isUpdating = true
        defer { isUpdating = false }
        guard isOn else {
            store(false)
            return
        }
        await refresh()
        if permission == .notDetermined {
            do {
                permission = try await center.requestAuthorization() ? .allowed : .denied
            } catch {
                Logger.persistence.error("Notification request failed: \(Logger.code(of: error), privacy: .public)")
            }
        }
        store(permission == .allowed)
    }

    private func store(_ value: Bool) {
        isChosen = value
        defaults.set(value, forKey: Self.defaultsKey)
    }
}
