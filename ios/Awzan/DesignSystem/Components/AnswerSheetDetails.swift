// The answer sheet's middle: a typed miss's diff, the word with its facts and notes, and the tips with their one lightbulb.

import SwiftUI

/// The blocks between the answer sheet's head and Continue: a typed miss's diff,
/// the word with its facts and notes, then the tips under a rule, the lightbulb beside
/// the first.
///
///     (a typed answer's diff, on a miss)
///     تَكْتُبُ                              from كَتَبَ يَكْتُبُ · Form I
///     ─────────────────────────────────────
///        هِيَ        مَرْفُوع      مَعْرُوف      مُضَارِع
///        she        marfūʿ       maʿrūf       present
///     ─────────────────────────────────────
///     It follows نَصَرَ يَنْصُرُ, fatḥa / ḍamma.
///     ─────────────
///     💡 The تـ prefix serves both هِيَ and أَنْتَ.
///
/// The fact line runs right to left and wraps to a second line when it is full; the
/// Arabic keeps its size.
///
/// CHOICE: a view of its own, so the sheet can scroll it between the head and
/// Continue, and a test can draw it outside the scroll view, which an offscreen
/// drawing leaves blank.
///
/// Used by: AnswerSheet, inside its scroll view and in the unseen copy it measures;
/// AnswerSheetTests.
struct AnswerSheetDetails: View {
    let diff: AnswerDiff?
    let facts: AnswerSheetFacts
    /// Two at most, as drawn: AnswerSheet.drawnTips(_:).
    let tips: [AnswerSheetTip]

    @ScaledMetric(relativeTo: .body) private var lightbulbSize: CGFloat = 15

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            if let diff { diff }
            headline
            if !facts.line.isEmpty { factLine }
            if !facts.notes.isEmpty { notes }
            if !tips.isEmpty { tipList }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The word, large, and where it is from, beside it; the second under the first when
    /// the two don't fit a line.
    private var headline: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: Midad.space3) {
                word
                Spacer(minLength: Midad.space3)
                source
            }
            VStack(alignment: .leading, spacing: 0) {
                word
                source
            }
        }
    }

    private var word: some View {
        Text(facts.word)
            .typeStyle(.arabicTitle)
            .foregroundStyle(Midad.ink)
    }

    private var source: some View {
        RunningText(facts.source, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
            .foregroundStyle(Midad.inkMuted)
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            ForEach(Array(facts.notes.enumerated()), id: \.offset) { _, note in
                // CHOICE: a note is set like a tip's text, `body` muted, as the design's is 14/20.
                RunningText(note, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
                    .foregroundStyle(Midad.inkMuted)
            }
        }
    }

    /// The facts in one line between two rules, the first on the right.
    private var factLine: some View {
        FlowLayout(spacing: Midad.space5, lineSpacing: Midad.space2, isRightToLeft: true) {
            ForEach(Array(facts.line.enumerated()), id: \.offset) { _, fact in
                AnswerSheetFactCell(fact: fact)
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.vertical, Midad.space2)
        .overlay(alignment: .top) { Rectangle().fill(Midad.line).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(Midad.line).frame(height: 1) }
    }

    private var tipList: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            ForEach(Array(tips.enumerated()), id: \.offset) { _, tip in
                HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                    // The second tip keeps the lightbulb's column, so both line up.
                    Image(systemName: "lightbulb")
                        .font(.system(size: lightbulbSize))
                        .foregroundStyle(Midad.inkMuted)
                        .opacity(tip.hasLightbulb ? 1 : 0)
                        .accessibilityHidden(true)
                    // CHOICE: `body` (15/22); the design's tip is 14/21, which no style holds.
                    RunningText(tip.text, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
                        .foregroundStyle(Midad.inkMuted)
                }
            }
        }
        .padding(.top, Midad.space3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Rectangle().fill(Midad.line).frame(height: 1) }
    }
}
