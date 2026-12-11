// The parse rows answered wrong, on the open answer sheet: one crossed pill for each.

import SwiftUI

/// A crossed pill for each parse row answered wrong, in card order, wrapping onto more
/// lines.
///
///     ✕ Voice   ✕ Pronoun
///
/// Used by: AnswerSheetDetails, under the facts' grid; AnswerSheetTests.
struct AnswerSheetWrongRows: View {
    /// The rows' names as the card labels them: `Voice`, `Pronoun`.
    let rowNames: [String]

    var body: some View {
        FlowLayout(spacing: 6, lineSpacing: 6) {
            ForEach(rowNames, id: \.self) { rowName in
                Pill(rowName, mark: .cross)
            }
        }
    }
}
