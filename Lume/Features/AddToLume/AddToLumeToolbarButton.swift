import SwiftUI

/// The `plus` toolbar button that opens Add to Lume. Owns its sheet, so screens only place it.
struct AddToLumeToolbarButton: View {
    @State private var isPresented = false

    var body: some View {
        Button {
            isPresented = true
        } label: {
            Image(systemName: "plus")
        }
        .accessibilityLabel("Add to Lume")
        .sheet(isPresented: $isPresented) {
            AddToLumeSheet { isPresented = false }
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(Radius.sheet)
                .presentationBackground(Color.lumeBackground)
        }
    }
}

#Preview {
    NavigationStack {
        Color.lumeBackground
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    AddToLumeToolbarButton()
                }
            }
    }
}
