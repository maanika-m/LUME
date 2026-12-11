import SwiftData
import SwiftUI

/// Figma "Inbox / Review card": one item waiting for review. Expands to show details and actions.
struct ReviewCard: View {
    private static let unassignedIconSize = ChildAvatar.standardSize

    let suggestion: Suggestion
    let isExpanded: Bool
    let onToggle: () -> Void
    let onConfirm: () -> Void
    let onEdit: () -> Void
    let onReject: () -> Void
    @State private var isConfirmingReject = false

    private var isComplete: Bool {
        ItemDraft(suggestion: suggestion).canSave
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.rowInset) {
            Button(action: onToggle) { header }
                .buttonStyle(.plain)
                .accessibilityValue(isExpanded ? Text("Expanded") : Text("Collapsed"))
            if isExpanded {
                ReviewCardDetails(suggestion: suggestion)
                actions
            }
        }
        .foregroundStyle(Color.lumeTextOnCategory)
        .padding(Spacing.rowInset)
        .background(
            suggestion.category?.colorKey.fill ?? .lumeUncategorisedFill,
            in: .rect(cornerRadius: Radius.group)
        )
        // Keeps the details inside the card while it animates open.
        .clipShape(.rect(cornerRadius: Radius.group))
        .overlay {
            // Without a category the card is near-white, so it needs an edge against the page.
            RoundedRectangle(cornerRadius: Radius.group)
                .strokeBorder(suggestion.category == nil ? Color.lumeFamilySeparator : .clear)
        }
    }

    private var header: some View {
        HStack(spacing: Spacing.gap) {
            avatar
            VStack(alignment: .leading, spacing: Spacing.tight) {
                Text(suggestion.title)
                    .font(.lumeTask)
                Text(subtitle)
                    .font(.lumeDetail)
                    .opacity(Opacity.secondaryOnCategory)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                .font(.lumeDetail)
                .accessibilityHidden(true)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var avatar: some View {
        if let child = suggestion.child {
            ChildAvatar(name: child.name, imageName: child.avatarName)
        } else {
            Image(systemName: "person.crop.circle.badge.questionmark")
                .resizable()
                .scaledToFit()
                .padding(Spacing.xs)
                .frame(width: Self.unassignedIconSize, height: Self.unassignedIconSize)
                .accessibilityLabel("No child chosen")
        }
    }

    /// "Message · Payments", leaving out whichever part is unknown.
    private var subtitle: String {
        [suggestion.sourceLabel, suggestion.category?.name].compactMap(\.self).joined(separator: " · ")
    }

    /// Side by side when they fit, stacked at large text sizes.
    private var actions: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.sm) { actionButtons }
            VStack(spacing: Spacing.sm) { actionButtons }
        }
    }

    @ViewBuilder private var actionButtons: some View {
        if isComplete {
            Button("Confirm", action: onConfirm)
                .buttonStyle(ReviewActionButtonStyle(kind: .primary))
            Button("Edit", action: onEdit)
                .buttonStyle(ReviewActionButtonStyle(kind: .secondary))
        } else {
            Button("Add details", action: onEdit)
                .buttonStyle(ReviewActionButtonStyle(kind: .primary))
        }
        Button("Reject") { isConfirmingReject = true }
            .buttonStyle(ReviewActionButtonStyle(kind: .plain))
            .confirmationDialog("Reject this item?", isPresented: $isConfirmingReject, titleVisibility: .visible) {
                Button("Reject", role: .destructive, action: onReject)
            } message: {
                Text("It leaves your Inbox. The notice it came from is kept.")
            }
    }
}

#if DEBUG
    #Preview("Collapsed and expanded") {
        let suggestions = (try? PreviewData.container.mainContext.fetch(FetchDescriptor<Suggestion>())) ?? []
        ScrollView {
            VStack(spacing: Spacing.rowInset) {
                ForEach(suggestions) { suggestion in
                    ReviewCard(suggestion: suggestion, isExpanded: false) {} onConfirm: {} onEdit: {} onReject: {}
                    ReviewCard(suggestion: suggestion, isExpanded: true) {} onConfirm: {} onEdit: {} onReject: {}
                }
            }
            .padding()
        }
        .background(Color.lumeBackground)
    }

    #Preview("Needs details, dark, large text") {
        let suggestion = Suggestion(title: "Annual Day rehearsal on Friday", createdAt: .now)
        ReviewCard(suggestion: suggestion, isExpanded: true) {} onConfirm: {} onEdit: {} onReject: {}
            .padding()
            .background(Color.lumeBackground)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility2)
    }
#endif
