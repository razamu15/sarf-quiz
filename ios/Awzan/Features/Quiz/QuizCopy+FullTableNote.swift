// The sentences of the Full table peek's note.

import SarfCore
import SarfQuiz

extension QuizCopy {
    /// The note above the peek's grid.
    ///
    ///     mabniPresent(أَنْتُنَّ, تُحَلَّيْنَ)                        أَنْتُنَّ is mabnī: تُحَلَّيْنَ is the same word in marfūʿ, manṣūb and majzūm.
    ///     sameWordInOtherMoods([أَنْتِ], تُسَامِي, [nasb, jazm])   أَنْتِ is تُسَامِي too, in manṣūb and majzūm.
    ///     sameWordInOtherMoods([هِيَ, أَنْتَ], تُسَامِي, [raf])     هِيَ and أَنْتَ are تُسَامِي too, in marfūʿ.
    ///
    /// Used by: the Quiz, Results and History question screens, for their Full table
    /// peek; QuizCopyFullTableNoteTests.
    static func fullTableNote(_ note: FullTableNote) -> String {
        switch note {
        case .mabniPresent(let slot, let word):
            return "\(slot.term.arabic) is mabnī: \(word) is the same word in \(listed(Mood.allCases.map(\.term.english)))."
        case .sameWordInOtherMoods(let slots, let word, let moods):
            let verb = slots.count == 1 ? "is" : "are"
            return "\(listed(slots.map(\.term.arabic))) \(verb) \(word) too, in \(listed(moods.map(\.term.english)))."
        }
    }

    // FUTURE FIX, one English list: Stats joins names the same way in a private
    // function of its own (StatsWording). One in Features/Shared would serve both.
    /// Names joined as a sentence lists them: `manṣūb and majzūm`, `marfūʿ, manṣūb and majzūm`.
    ///
    /// Used by: fullTableNote(_:).
    private static func listed(_ names: [String]) -> String {
        guard names.count > 1 else { return names[0] }
        return names.dropLast().joined(separator: ", ") + " and " + names[names.count - 1]
    }
}
