@testable import Lume
import SwiftUI
import Testing

struct AppearanceChoiceTests {
    @Test func untilTheParentChoosesTheDeviceDecides() {
        #expect(AppearanceChoice.system.colorScheme == nil)
        #expect(AppearanceChoice.system.isDark(systemScheme: .dark))
        #expect(!AppearanceChoice.system.isDark(systemScheme: .light))
    }

    @Test func anExplicitChoiceOverridesTheDevice() {
        #expect(AppearanceChoice.dark.colorScheme == .dark)
        #expect(AppearanceChoice.dark.isDark(systemScheme: .light))
        #expect(AppearanceChoice.light.colorScheme == .light)
        #expect(!AppearanceChoice.light.isDark(systemScheme: .dark))
    }

    @Test func flippingTheSwitchAlwaysRecordsAChoice() {
        #expect(AppearanceChoice.system.settingDark(true) == .dark)
        #expect(AppearanceChoice.system.settingDark(false) == .light)
        #expect(AppearanceChoice.dark.settingDark(false) == .light)
    }

    @Test func theChoiceSurvivesBeingStored() {
        #expect(AppearanceChoice(rawValue: AppearanceChoice.dark.rawValue) == .dark)
        #expect(AppearanceChoice(rawValue: "unknown") == nil)
    }
}
