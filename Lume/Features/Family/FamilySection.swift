import SwiftUI

/// A heading over an inset grouped list, as on the Family and Child Details screens.
struct FamilySection<Content: View>: View {
    private let title: LocalizedStringKey
    private let accessory: Text?
    private let separatorInset: CGFloat
    private let content: Content

    /// `accessory` is small text at the trailing edge of the heading, like "2 children".
    init(
        _ title: LocalizedStringKey,
        accessory: Text? = nil,
        separatorInset: CGFloat = Spacing.rowInset,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.accessory = accessory
        self.separatorInset = separatorInset
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.lumeDateGroup)
                    .foregroundStyle(Color.lumeTextPrimary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                accessory
                    .font(.lumeDetail)
                    .foregroundStyle(Color.lumeTextSecondary)
            }
            InsetGroup(separatorInset: separatorInset) { content }
        }
    }
}

extension FamilySection {
    /// Separators that start after a leading symbol, as in the Connections and Preferences lists.
    static var symbolRowInset: CGFloat {
        Spacing.rowInset + Spacing.familyIconWidth + Spacing.gap
    }
}

#Preview {
    FamilySection("Connections", accessory: Text("2 items"), separatorInset: FamilySection<EmptyView>.symbolRowInset) {
        FamilyListRow(systemImage: "bubble.left", title: "WhatsApp", subtitle: "School group forwarding") {
            FamilyDisclosure(status: "Not connected")
        }
        FamilyListRow(systemImage: "envelope", title: "Email", subtitle: "School circulars & messages") {
            FamilyDisclosure(status: "Not connected")
        }
    }
    .padding()
    .background(Color.lumeBackground)
}
