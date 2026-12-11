import Foundation
@testable import Lume
import Testing

@MainActor
struct NotificationPreferenceTests {
    private struct RequestFailed: Error {}

    /// A stand-in for the system: it answers with whatever it is told and counts how often it is asked.
    private final class FakeCenter {
        var status: NotificationPermission
        var grants = true
        var fails = false
        private(set) var requests = 0

        init(status: NotificationPermission) {
            self.status = status
        }

        var client: NotificationCenterClient {
            NotificationCenterClient(
                status: { self.status },
                requestAuthorization: {
                    self.requests += 1
                    if self.fails {
                        throw RequestFailed()
                    }
                    return self.grants
                }
            )
        }
    }

    private func makeDefaults() throws -> UserDefaults {
        try #require(UserDefaults(suiteName: "NotificationPreferenceTests-\(UUID().uuidString)"))
    }

    @Test func startsOffWithoutAskingAnything() throws {
        let center = FakeCenter(status: .notDetermined)
        let preference = try NotificationPreference(center: center.client, defaults: makeDefaults())

        #expect(!preference.isOn)
        #expect(!preference.needsSettings)
        #expect(center.requests == 0)
    }

    @Test func turningOnAsksOnceAndKeepsAGrantedChoice() async throws {
        let center = FakeCenter(status: .notDetermined)
        let defaults = try makeDefaults()
        let preference = NotificationPreference(center: center.client, defaults: defaults)

        await preference.setOn(true)

        #expect(center.requests == 1)
        #expect(preference.isOn)
        #expect(defaults.bool(forKey: NotificationPreference.defaultsKey))
    }

    @Test func aRefusalLeavesTheSwitchOffAndPointsToSettings() async throws {
        let center = FakeCenter(status: .notDetermined)
        center.grants = false
        let defaults = try makeDefaults()
        let preference = NotificationPreference(center: center.client, defaults: defaults)

        await preference.setOn(true)

        #expect(!preference.isOn)
        #expect(preference.needsSettings)
        #expect(!defaults.bool(forKey: NotificationPreference.defaultsKey))
    }

    @Test func alreadyAllowedTurnsOnWithoutAsking() async throws {
        let center = FakeCenter(status: .allowed)
        let preference = try NotificationPreference(center: center.client, defaults: makeDefaults())

        await preference.setOn(true)

        #expect(center.requests == 0)
        #expect(preference.isOn)
    }

    @Test func alreadyDeniedDoesNotAskAgain() async throws {
        let center = FakeCenter(status: .denied)
        let preference = try NotificationPreference(center: center.client, defaults: makeDefaults())

        await preference.setOn(true)

        #expect(center.requests == 0)
        #expect(!preference.isOn)
        #expect(preference.needsSettings)
    }

    @Test func turningOffIsRememberedWithoutTouchingThePermission() async throws {
        let center = FakeCenter(status: .allowed)
        let defaults = try makeDefaults()
        let preference = NotificationPreference(center: center.client, defaults: defaults)
        await preference.setOn(true)

        await preference.setOn(false)

        #expect(!preference.isOn)
        #expect(!preference.needsSettings)
        #expect(!defaults.bool(forKey: NotificationPreference.defaultsKey))
    }

    @Test func theChoiceIsKeptAcrossLaunches() async throws {
        let center = FakeCenter(status: .allowed)
        let defaults = try makeDefaults()
        await NotificationPreference(center: center.client, defaults: defaults).setOn(true)

        let nextLaunch = NotificationPreference(center: center.client, defaults: defaults)
        await nextLaunch.refresh()

        #expect(nextLaunch.isOn)
    }

    @Test func withdrawingPermissionInSettingsTurnsTheSwitchOff() async throws {
        let center = FakeCenter(status: .allowed)
        let preference = try NotificationPreference(center: center.client, defaults: makeDefaults())
        await preference.setOn(true)
        #expect(preference.isOn)

        center.status = .denied
        await preference.refresh()

        #expect(!preference.isOn)
        #expect(preference.needsSettings)
    }

    @Test func aFailedRequestLeavesTheSwitchOffAndCanBeRetried() async throws {
        let center = FakeCenter(status: .notDetermined)
        center.fails = true
        let preference = try NotificationPreference(center: center.client, defaults: makeDefaults())

        await preference.setOn(true)
        #expect(!preference.isOn)
        #expect(!preference.needsSettings)

        center.fails = false
        await preference.setOn(true)
        #expect(preference.isOn)
        #expect(center.requests == 2)
    }
}
