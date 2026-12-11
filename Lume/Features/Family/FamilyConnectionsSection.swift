import SwiftUI

/// Figma "Connections". Nothing can be connected yet, so each row says so and opens a coming-soon page.
struct FamilyConnectionsSection: View {
    var body: some View {
        FamilySection("Connections", separatorInset: FamilySection<EmptyView>.symbolRowInset) {
            NavigationLink(value: FamilyRoute.whatsApp) {
                FamilyListRow(systemImage: "bubble.left", title: "WhatsApp", subtitle: "School group forwarding") {
                    FamilyDisclosure(status: "Not connected")
                }
            }
            NavigationLink(value: FamilyRoute.email) {
                FamilyListRow(systemImage: "envelope", title: "Email", subtitle: "School circulars & messages") {
                    FamilyDisclosure(status: "Not connected")
                }
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        FamilyConnectionsSection()
            .padding()
            .background(Color.lumeBackground)
    }
}
