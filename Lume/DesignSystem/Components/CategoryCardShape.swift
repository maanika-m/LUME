import SwiftUI

/// Figma's "Organic Card Shape": a rounded card whose top edge rises into a soft tab at the centre.
struct CategoryCardShape: Shape {
    private let shoulder: CGFloat = 10
    private let tabHalfWidth: CGFloat = 70
    private let tabFlatHalfWidth: CGFloat = 25

    func path(in rect: CGRect) -> Path {
        let radius = Radius.card
        let top = rect.minY + shoulder
        let tabCurve = (tabHalfWidth + tabFlatHalfWidth) / 2
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: top + radius))
        path.addQuadCurve(to: CGPoint(x: rect.minX + radius, y: top), control: CGPoint(x: rect.minX, y: top))
        path.addLine(to: CGPoint(x: rect.midX - tabHalfWidth, y: top))
        path.addCurve(
            to: CGPoint(x: rect.midX - tabFlatHalfWidth, y: rect.minY),
            control1: CGPoint(x: rect.midX - tabCurve, y: top),
            control2: CGPoint(x: rect.midX - tabCurve, y: rect.minY)
        )
        path.addLine(to: CGPoint(x: rect.midX + tabFlatHalfWidth, y: rect.minY))
        path.addCurve(
            to: CGPoint(x: rect.midX + tabHalfWidth, y: top),
            control1: CGPoint(x: rect.midX + tabCurve, y: rect.minY),
            control2: CGPoint(x: rect.midX + tabCurve, y: top)
        )
        path.addLine(to: CGPoint(x: rect.maxX - radius, y: top))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: top + radius), control: CGPoint(x: rect.maxX, y: top))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - radius))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - radius, y: rect.maxY),
            control: CGPoint(x: rect.maxX, y: rect.maxY)
        )
        path.addLine(to: CGPoint(x: rect.minX + radius, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY - radius),
            control: CGPoint(x: rect.minX, y: rect.maxY)
        )
        path.closeSubpath()
        return path
    }
}

#Preview {
    CategoryCardShape()
        .fill(CategoryColor.lime.fill)
        .frame(height: 132)
        .padding()
}
