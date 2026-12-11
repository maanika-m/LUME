import SwiftUI

/// Protects a form's typed input. While there are unsaved changes the sheet can't be swiped away and
/// the back button becomes Cancel, which asks before discarding.
struct DiscardChangesGuard: ViewModifier {
    let hasChanges: Bool
    /// `true` for a form that has no back button and always needs a Cancel.
    let alwaysShowsCancel: Bool
    let onDiscard: () -> Void
    @State private var isConfirming = false

    func body(content: Content) -> some View {
        content
            .interactiveDismissDisabled(hasChanges)
            .navigationBarBackButtonHidden(hasChanges)
            .toolbar {
                if hasChanges || alwaysShowsCancel {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            if hasChanges {
                                isConfirming = true
                            } else {
                                onDiscard()
                            }
                        }
                        .confirmationDialog("Discard changes?", isPresented: $isConfirming, titleVisibility: .visible) {
                            Button("Discard changes", role: .destructive, action: onDiscard)
                            Button("Keep editing", role: .cancel) {}
                        }
                    }
                }
            }
    }
}

extension View {
    func discardChangesGuard(
        hasChanges: Bool,
        alwaysShowsCancel: Bool = false,
        onDiscard: @escaping () -> Void
    ) -> some View {
        modifier(DiscardChangesGuard(
            hasChanges: hasChanges,
            alwaysShowsCancel: alwaysShowsCancel,
            onDiscard: onDiscard
        ))
    }
}

#Preview("Unsaved changes") {
    NavigationStack {
        Form { Text("Typed something") }
            .navigationTitle("Add manually")
            .discardChangesGuard(hasChanges: true) {}
    }
}
