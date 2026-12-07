// The English pieces a reading is built from, read off one form's quiz meaning and its English verb parts.

import Foundation
import SarfCore

/// A form's verb in English: a quality to be, or an action with its parts.
///
///     "to be safe"                stative(quality: "safe")
///     "to write"                  action(write, wrote, written, writes, writing)
///     "to slaughter / massacre"   action(slaughter, …)   only the first sense
///
/// Used by: MeaningService (every reading), GoverningParticle's readings.
enum EnglishVerb: Equatable {
    /// A "to be …" gloss. The reading supplies was, is or are.
    case stative(quality: String)
    case action(Action)

    /// An action verb's parts, as a reading uses them.
    ///
    /// Used by: MeaningService.verbMeaning and .derivedNounMeaning,
    /// GoverningParticle's readings.
    struct Action: Equatable {
        /// "write": the gloss's first sense, without its "to".
        let base: String
        let past: String
        let pastParticiple: String
        let thirdPersonPresent: String
        let gerund: String
    }

    /// Nil when an action gloss has no English parts.
    ///
    /// Used by: MeaningService.verbMeaning and .derivedNounMeaning (each reading
    /// starts here).
    init?(_ rootForm: RootForm) {
        let meaning = rootForm.quizMeaning
        let gloss = meaning.hasPrefix("to ") ? String(meaning.dropFirst(3)) : meaning
        // FUTURE FIX, stative flag: a form counts as stative because its meaning
        // starts "to be ". The lexicon should say so on the form instead.
        // A stative with several senses repeats its "to be" on each, and the
        // reading's was, is or are only covers the first: "he was empty / free of".
        if gloss.hasPrefix("be ") {
            let senses = String(gloss.dropFirst(3)).components(separatedBy: " / ")
            let quality = senses.map { $0.hasPrefix("to be ") ? String($0.dropFirst(6)) : $0 }.joined(separator: " / ")
            self = .stative(quality: quality)
            return
        }
        // An action takes one verb where a reading puts it: "will <base>", "<base>! (you)".
        let base = gloss.components(separatedBy: " / ")[0]
        // CHOICE: an action gloss with no English parts has no reading, rather than
        // a guessed "<base>ed". The lexicon has none today.
        guard let english = rootForm.english else { return nil }
        // ACCEPTED TRADE-OFF: a missing past participle reads as the past. Right for
        // a regular verb (helped), wrong for the four transitive forms that lack one
        // today (ظهر I: "he was appeared").
        self = .action(Action(
            base: base,
            past: english.past,
            pastParticiple: english.pastParticiple ?? english.past,
            thirdPersonPresent: english.thirdPersonPresent,
            gerund: english.gerund))
    }
}
