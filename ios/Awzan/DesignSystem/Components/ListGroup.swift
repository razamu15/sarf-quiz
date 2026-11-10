// A bordered group of list rows on the raised surface, with a hairline between each row.

import SwiftUI

/// Rows stacked in one rounded, bordered box, a hairline in `line` between each two.
///
///     ListGroup {
///         ListRow("Sound verbs", arabic: "سَالِم", subtitle: "No weak letters — the foundation.") { … }
///         ListRow("Mazīd fīhi", arabic: "مَزِيد فِيه", subtitle: "The derived forms II–X, shuffled.") { … }
///     }
///
/// CHOICE: a group of our own, not SwiftUI's `List`, so it sits in a scrolling screen
/// beside the other cards and draws the design's border, radius and hairlines.
///
/// FUTURE FIX, Tables' result rows: VerbResultsSection draws its own rows and box.
/// Swap them for a ListGroup once ListRow can lead with an Arabic title, as a verb
/// result does.
///
/// Used by: More's sections and its debug page, HomeDrillListSection (Home's
/// other drills), the gallery's PracticeHomeBench, and ListGroupTests.
public struct ListGroup<Rows: View>: View {
    private let rows: Rows

    /// - Parameter rows: the rows top to bottom, usually ListRows.
    public init(@ViewBuilder rows: () -> Rows) {
        self.rows = rows()
    }

    /// The width of the hairline between rows and of the border.
    ///
    /// CHOICE: 1pt, as the design draws it; no token holds a rule's width.
    ///
    /// Used by: ListGroup's body.
    static var ruleWidth: CGFloat { 1 }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        VStack(spacing: 0) {
            Group(subviews: rows) { subviews in
                ForEach(subviews) { row in
                    row
                    // A hairline between two rows, none after the last.
                    // CHOICE: across the row's full width, as the design draws it, not inset
                    // to the text as an iOS list's is.
                    if row.id != subviews.last?.id {
                        Rectangle()
                            .fill(Midad.line)
                            .frame(height: Self.ruleWidth)
                    }
                }
            }
        }
        .background(Midad.raised, in: shape)
        .overlay(shape.strokeBorder(Midad.line, lineWidth: Self.ruleWidth))
        .clipShape(shape)
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Previews

#Preview("ListGroup · two rows, and one alone", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.otherDrills.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("ListGroup · Night", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.otherDrills.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}
