// The pronoun column of a comparison row: the Arabic pronoun over its English hint.

import SwiftUI

/// هُوَ over "he", left-aligned. At accessibility text sizes the hint is dropped, to leave
/// the Arabic room in a narrow column; VoiceOver still reads it from the row.
///
/// Used by: ComparisonTable, for each row's first cell; ComparisonPronounCellTests.
struct ComparisonPronounCell: View {
    private let pronoun: String
    private let hint: String
    private let isDimmed: Bool

    @Environment(\.dynamicTypeSize) private var textSize

    /// - Parameter isDimmed: the row is the same on both sides, so its pronoun is muted.
    init(pronoun: String, hint: String, isDimmed: Bool) {
        self.pronoun = pronoun
        self.hint = hint
        self.isDimmed = isDimmed
    }

    var body: some View {
        // The Arabic line is tall for its marks; draw the hint up under it.
        VStack(alignment: .leading, spacing: -Midad.space1) {
            Text(pronoun.bidiIsolated)
                .typeStyle(.arabicLabel)
                .foregroundStyle(isDimmed ? Midad.inkMuted : Midad.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
            if !hint.isEmpty, !textSize.isAccessibilitySize {
                Text(hint.bidiIsolated)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
