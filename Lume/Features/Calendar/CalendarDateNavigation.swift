import SwiftUI

/// The month title with previous and next controls.
struct CalendarDateNavigation: View {
    private static let buttonSize: CGFloat = 44

    let mode: CalendarMode
    @Binding var selectedDay: Date

    var body: some View {
        HStack(spacing: 0) {
            Text(selectedDay, format: .dateTime.month(.wide).year())
                .font(.lumeSectionTitle)
                .foregroundStyle(Color.lumeTextPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Spacing.sm)
            stepButton("chevron.backward", label: mode.previousLabel, amount: -1)
            stepButton("chevron.forward", label: mode.nextLabel, amount: 1)
        }
    }

    private func stepButton(_ systemImage: String, label: String, amount: Int) -> some View {
        Button {
            selectedDay = mode.shift(selectedDay, by: amount)
        } label: {
            Image(systemName: systemImage)
                .font(.lumeTask)
                .foregroundStyle(Color.lumeTextPrimary)
                .frame(width: Self.buttonSize, height: Self.buttonSize)
                .background(Color.lumeFamilySurface, in: .circle)
        }
        .accessibilityLabel(label)
    }
}

#Preview {
    @Previewable @State var selectedDay = Date.now
    CalendarDateNavigation(mode: .week, selectedDay: $selectedDay)
        .padding()
        .background(Color.lumeBackground)
}
