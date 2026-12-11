import SwiftUI

/// Stand-in for a screen that is not built yet.
struct ComingSoonView: View {
    let title: String
    let systemImage: String

    var body: some View {
        ContentUnavailableView(title, systemImage: systemImage, description: Text("This screen is coming soon."))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.lumeBackground)
    }
}

#Preview("Light") {
    ComingSoonView(title: "Calendar", systemImage: "calendar")
}

#Preview("Dark") {
    ComingSoonView(title: "Calendar", systemImage: "calendar")
        .preferredColorScheme(.dark)
}
