// The paradigm grid's label columns: the person labels over their rows, and the m / f marks beside them.

import SwiftUI

extension ParadigmGridLabelColumns.Side {
    /// Where the gender stripe sits on a word cell: the edge nearest the labels. In
    /// right-to-left, leading is the right.
    ///
    /// Used by: ParadigmGrid's cells.
    var stripeAlignment: Alignment {
        switch self {
        case .right: .leading
        case .left: .trailing
        }
    }

    /// The edge of a label cell that faces the words, where a hairline closes it off.
    ///
    /// Used by: ParadigmGrid's label cells.
    fileprivate var wordsAlignment: Alignment {
        switch self {
        case .right: .trailing
        case .left: .leading
        }
    }
}

extension ParadigmGrid {
    /// A label column's cell in the head row: empty, on `ground`, as wide as the column.
    ///
    /// Used by: ParadigmGrid's grid, once for each label column.
    @ViewBuilder
    func labelHead(_ column: ParadigmGridLabelColumns.Column, layer: Layer) -> some View {
        let width = ParadigmGridLabelColumns.width(of: column)
        switch layer {
        case .markOutlines:
            Color.clear.frame(width: width, height: 0)
        case .cells:
            Color.clear
                .frame(width: width)
                .frame(maxHeight: .infinity)
                .background(Midad.ground)
                .overlay(alignment: .bottom) { hairline(Midad.line, height: 1) }
        }
    }

    /// A label column's cell in one row: on `ground`, closed off by a hairline below and on
    /// the side facing the words, with the heavier rule above it where the row opens a
    /// person. A gender mark cell holds `m` or `f`; a person label cell is empty, and
    /// reports its place for the label drawn over it.
    ///
    /// CHOICE: in the person column a hairline falls only where the person changes, so
    /// one person's rows read as one block.
    ///
    /// Used by: ParadigmGrid's grid, for each label column in each row.
    @ViewBuilder
    func labelCell(_ column: ParadigmGridLabelColumns.Column, place: Int, layer: Layer) -> some View {
        let width = ParadigmGridLabelColumns.width(of: column)
        switch layer {
        case .markOutlines:
            // No height of its own, so the outline copy's rows are as tall as the cells' are.
            Color.clear.frame(width: width, height: 0)
        case .cells:
            let isLastRow = place == layout.rows.count - 1
            let hasHairlineBelow = !isLastRow && (column == .genderMarks || layout.opensPerson(rowAt: place + 1))
            labelContent(column, place: place)
                .frame(width: width)
                .frame(maxHeight: .infinity)
                .background(Midad.ground)
                .overlay(alignment: .bottom) {
                    if hasHairlineBelow { hairline(Midad.line, height: 1) }
                }
                .overlay(alignment: .top) {
                    if layout.opensPerson(rowAt: place) { hairline(Midad.lineStrong, height: 1.5) }
                }
                .overlay(alignment: labelColumns.side.wordsAlignment) { Rectangle().fill(Midad.line).frame(width: 1) }
        }
    }

    /// What a label cell holds: the row's mark, or nothing but its place.
    ///
    /// Used by: labelCell(_:place:layer:).
    @ViewBuilder
    private func labelContent(_ column: ParadigmGridLabelColumns.Column, place: Int) -> some View {
        switch column {
        case .genderMarks:
            genderMark(layout.rows[place].gender)
        case .personLabels:
            Color.clear.anchorPreference(key: ParadigmGridPersonLabelRows.self, value: .bounds) { [place: $0] }
        }
    }

    /// Each person's label, centred over the person label cells of its rows.
    ///
    /// Used by: ParadigmGrid's body, over the cells layer.
    func personLabels(_ cellPlaces: [Int: Anchor<CGRect>]) -> some View {
        GeometryReader { proxy in
            ForEach(layout.personSpans, id: \.rows) { span in
                if let first = cellPlaces[span.rows.lowerBound], let last = cellPlaces[span.rows.upperBound - 1] {
                    let top = proxy[first]
                    let bottom = proxy[last]
                    personLabel(span.person)
                        .frame(width: top.width, height: bottom.maxY - top.minY)
                        .position(x: top.midX, y: (top.minY + bottom.maxY) / 2)
                }
            }
        }
        // The anchors are in plain left-to-right coordinates, so `position` must read them so.
        .environment(\.layoutDirection, .leftToRight)
    }

    /// A person's label in the language the labelling chose, read by VoiceOver as one
    /// element: `غَائِب` over `3rd`.
    ///
    /// Used by: personLabels(_:).
    private func personLabel(_ person: ParadigmGridPerson) -> some View {
        let lines = rowHeads.personLabel(for: person).lines(in: labelling.language)
        return VStack(spacing: 0) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                switch line {
                case .arabic(let text):
                    Text(text)
                        // The Arabic is styled as a column head's is.
                        .typeStyle(.arabicLabel)
                        .foregroundStyle(Midad.ink)
                case .english(let text):
                    // Under the Arabic it is muted, as a head's English is; alone it is the label.
                    Text(text)
                        .typeStyle(lines.count == 1 ? .label : .caption)
                        .foregroundStyle(lines.count == 1 ? Midad.ink : Midad.inkMuted)
                }
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .padding(.horizontal, Midad.space1)
        .accessibilityElement(children: .combine)
    }

    /// `m` or `f` for a row, in English whatever the label language; an empty cell for a row
    /// with no gender, which still holds its column.
    ///
    /// Used by: labelContent(_:place:).
    @ViewBuilder
    private func genderMark(_ gender: ParadigmGridGender?) -> some View {
        if let gender {
            let label = rowHeads.genderLabel(for: gender)
            Text(label.mark)
                .typeStyle(.label)
                .foregroundStyle(Midad.inkMuted)
                .accessibilityLabel(label.spoken)
        } else {
            Color.clear
        }
    }
}
