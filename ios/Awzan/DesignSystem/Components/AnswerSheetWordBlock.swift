// The top of the answer sheet's details: the word's root and verb on the left, the word large on the right with its pronoun's parts under it.

import SwiftUI

/// The word and where it comes from. Side by side when both fit: the root's tiles over
/// the verb on the left, the word on the right with its pronoun's parts in two lines
/// under it. A word that is several pronouns has one line for each instead. When the
/// sides do not fit, as with a long word or large text, everything stands in one
/// left-aligned column, the word first, each pronoun's parts on one line.
///
///     [ق] [د] [م]                يُقَدِّمَانِ
///     قَدَّمَ يُقَدِّمُ                  masculine
///     Form II             dual · 3rd person
///
///     [ن] [ص] [ر]                              تَنْصُرُ
///     نَصَرَ يَنْصُرُ             feminine · singular · 3rd
///     Form I · bāb …     masculine · singular · 2nd
///
///     يَسْتَغْفِرُونَ
///     masculine · plural · 3rd person
///     [غ] [ف] [ر]
///     اِسْتَغْفَرَ يَسْتَغْفِرُ
///     Form X
///
/// VoiceOver reads the word with its pronoun's parts as one element, then the root,
/// then the verb, each by its name.
///
/// Used by: AnswerSheetDetails, above the grid.
struct AnswerSheetWordBlock: View {
    let facts: AnswerSheetFacts

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: Midad.space4) {
                source.fixedSize()
                Spacer(minLength: 0)
                word(alignment: .trailing, pronounLines: pronounLinesBesideTheVerb).fixedSize()
            }
            VStack(alignment: .leading, spacing: Midad.space3) {
                word(alignment: .leading, pronounLines: oneLineForEachPronoun)
                source
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - The word

    private func word(alignment: HorizontalAlignment, pronounLines: [String]) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(facts.word)
                .typeStyle(.arabicDisplay)
                .foregroundStyle(Midad.ink)
            ForEach(pronounLines, id: \.self) { line in
                Text(verbatim: line)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
            }
        }
        .accessibilityElement(children: .combine)
        // The word leads when VoiceOver reads, though it is drawn on the right.
        .accessibilitySortPriority(1)
    }

    /// One pronoun: its gender on a line of its own, then its number and person.
    /// Several: one line for each.
    private var pronounLinesBesideTheVerb: [String] {
        guard facts.pronounParts.count == 1, let parts = facts.pronounParts.first else { return oneLineForEachPronoun }
        return [parts.gender, Self.joined([parts.number, parts.person])].compactMap { $0 }
    }

    private var oneLineForEachPronoun: [String] {
        facts.pronounParts.map { parts in
            Self.joined([parts.gender, parts.number, parts.person].compactMap { $0 })
        }
    }

    private static func joined(_ parts: [String]) -> String {
        parts.joined(separator: " · ")
    }

    // MARK: - Where it comes from

    private var source: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            if let letters = facts.source.rootLetters {
                RootTiles(letters, size: .small)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(verbatim: "\(facts.source.rootName) \(letters.joined(separator: " "))"))
            }
            if facts.source.verb != nil || facts.source.verbNote != nil {
                VStack(alignment: .leading, spacing: 0) {
                    if let verb = facts.source.verb {
                        Text(verb)
                            .typeStyle(.arabicBody)
                            .foregroundStyle(Midad.ink)
                    }
                    if let note = facts.source.verbNote {
                        RunningText(note, style: .caption, arabicStyle: .arabicLabel, arabicInk: Midad.ink)
                            .foregroundStyle(Midad.inkMuted)
                    }
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel { verbAndNote in
                    Text(verbatim: facts.source.verbName)
                    verbAndNote
                }
            }
        }
    }
}
