import SwiftUI

/// Figma "Preferences", plus a Dark mode switch. Notifications and Dark mode are real; the rest are coming soon.
struct FamilyPreferencesSection: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("appearance") private var appearance = AppearanceChoice.system
    @State private var notifications = NotificationPreference()

    var body: some View {
        FamilySection("Preferences", separatorInset: FamilySection<EmptyView>.symbolRowInset) {
            FamilyToggleRow(
                systemImage: "bell",
                title: "Notifications",
                subtitle: "School task reminders and updates",
                isOn: notificationsBinding
            )
            if notifications.needsSettings {
                Button(action: openSettings) {
                    FamilyListRow(
                        systemImage: "gearshape",
                        title: "Open Settings",
                        subtitle: "Notifications are turned off for Lume"
                    ) {
                        FamilyDisclosure()
                    }
                }
            }
            NavigationLink(value: FamilyRoute.calendarSync) {
                FamilyListRow(
                    systemImage: "calendar.badge.clock",
                    title: "Calendar Sync",
                    subtitle: "Apple Calendar synchronisation"
                ) {
                    FamilyDisclosure()
                }
            }
            NavigationLink(value: FamilyRoute.termFees) {
                FamilyListRow(
                    systemImage: "indianrupeesign",
                    title: "Term Fees",
                    subtitle: "Fee summaries for your children"
                ) {
                    FamilyDisclosure()
                }
            }
            FamilyToggleRow(systemImage: "moon", title: "Dark mode", subtitle: darkModeSubtitle, isOn: darkModeBinding)
        }
        .buttonStyle(.plain)
        .task { await notifications.refresh() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await notifications.refresh() }
            }
        }
    }

    private var notificationsBinding: Binding<Bool> {
        Binding {
            notifications.isOn
        } set: { isOn in
            Task { await notifications.setOn(isOn) }
        }
    }

    private var darkModeBinding: Binding<Bool> {
        Binding {
            appearance.isDark(systemScheme: colorScheme)
        } set: { isOn in
            appearance = appearance.settingDark(isOn)
        }
    }

    private var darkModeSubtitle: LocalizedStringKey {
        appearance == .system ? "Follows your device until you change it" : "Used everywhere in Lume"
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            openURL(url)
        }
    }
}

#Preview {
    NavigationStack {
        FamilyPreferencesSection()
            .padding()
            .background(Color.lumeBackground)
    }
}
