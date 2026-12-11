import SwiftUI

/// The Inbox toolbar icon, with a count badge when items are waiting for review.
struct InboxToolbarIcon: View {
    private static let badgeOffset = CGSize(width: 8, height: -6)

    let pendingCount: Int

    var body: some View {
        Image(systemName: "tray.and.arrow.down")
            .overlay(alignment: .topTrailing) {
                if pendingCount > 0 {
                    Text(pendingCount, format: .number)
                        .font(.lumeCaptionStrong)
                        // Grows through the standard sizes; beyond that the toolbar would clip it.
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .foregroundStyle(Color.lumeTextOnInk)
                        .padding(.horizontal, Spacing.tight)
                        .padding(.vertical, Spacing.xxs)
                        .background(Color.lumeBadge, in: .capsule)
                        .offset(Self.badgeOffset)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(
                pendingCount > 0 ? Text("Inbox, ^[\(pendingCount) message](inflect: true) to review") : Text("Inbox")
            )
    }
}

#Preview {
    HStack(spacing: Spacing.screenInset) {
        InboxToolbarIcon(pendingCount: 0)
        InboxToolbarIcon(pendingCount: 3)
    }
    .padding()
}
