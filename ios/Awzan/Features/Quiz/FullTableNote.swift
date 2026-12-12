// What the Full table peek says above its grid when the chart alone doesn't tell the whole story of the word.

import SarfCore

/// What the chart shown leaves out about the word met.
///
///     تُحَلَّيْنَ, أَنْتُنَّ outlined             mabniPresent(أَنْتُنَّ, تُحَلَّيْنَ)
///     تُسَامِي, in the marfūʿ chart          sameWordInOtherMoods([أَنْتِ], تُسَامِي, [nasb, jazm])
///     تَنْصُرُ, a past or a command          no note
///
/// Used by: QuizPeekModel.note; QuizCopy.fullTableNote(_:), which words it.
enum FullTableNote: Equatable {
    /// An outlined cell is a هُنَّ or أَنْتُنَّ present, which is one word in all three moods.
    case mabniPresent(slot: PronounSlot, word: String)
    /// Right pronouns that spell the word only in other moods' charts. `slots` and
    /// `moods` are in chart order and never empty; every slot spells it in every mood.
    case sameWordInOtherMoods(slots: [PronounSlot], word: String, moods: [Mood])
}
