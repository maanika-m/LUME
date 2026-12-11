import SwiftUI

/// The trailing end of a row that opens another screen: an optional status, then a chevron.
struct FamilyDisclosure: View {
    var status: LocalizedStringKey?

    var body: some View {
        HStack(spacing: Spacing.xs) {
            if let status {
                Text(status)
                    .font(.lumeDetail)
                    .foregroundStyle(Color.lumeTextSecondary)
            }
            Image(systemName: "chevron.forward")
                .font(.lumeDetail)
                .foregroundStyle(Color.lumeTextSecondary)
                .accessibilityHidden(true)
        }
    }
}

#Preview {
    VStack(alignment: .trailing, spacing: Spacing.gap) {
        FamilyDisclosure(status: "Not connected")
        FamilyDisclosure()
    }
    .padding()
    .background(Color.lumeBackground)
}
