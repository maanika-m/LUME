import UserNotifications

/// The two things Lume asks of the system notification centre. Tests pass their own closures.
struct NotificationCenterClient {
    var status: () async -> NotificationPermission
    var requestAuthorization: () async throws -> Bool
}

extension NotificationCenterClient {
    static let live = NotificationCenterClient(
        status: {
            switch await UNUserNotificationCenter.current().notificationSettings().authorizationStatus {
            case .notDetermined: .notDetermined
            case .denied: .denied
            case .authorized, .provisional, .ephemeral: .allowed
            @unknown default: .denied
            }
        },
        requestAuthorization: {
            try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        }
    )
}
