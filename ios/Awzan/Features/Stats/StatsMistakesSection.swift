// The stats segment's most common mistakes: what was picked or written against what was wanted, and how often.

import SwiftUI

/// The mistakes made most often, one row each: its sentence, an answer named in
/// ink and an Arabic word in the Arabic face, and how often at the end. A line
/// says when there is none, when some questions couldn't be read, and when only the
/// latest questions were counted.
///
///     Voice: picked maʿrūf, was majhūl          9×
///     Write: wrote يَنْصُرُ, was يَنْصُرَ            2×
///
/// Used by: StatsSegment.
struct StatsMistakesSection: View {
    let lines: [StatsModel.MistakeLine]
    let emptyLine: String?
    let unreadableLine: String?
    let windowLine: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(StatsWording.mistakesHeading)
            if !lines.isEmpty {
                ListGroup {
                    ForEach(lines) { line in
                        HStack(alignment: .firstTextBaseline, spacing: Midad.space3) {
                            SaidSentence(phrases: line.phrases)
                            Text(line.count)
                                .typeStyle(.label)
                                .monospacedDigit()
                                .foregroundStyle(Midad.inkMuted)
                        }
                        .padding(.horizontal, Midad.space4)
                        .padding(.vertical, Midad.space3)
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            VStack(alignment: .leading, spacing: Midad.space1) {
                Hint(emptyLine)
                Hint(unreadableLine)
                Hint(windowLine)
            }
        }
    }
}
