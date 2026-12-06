// The Who the doer can be row's lookup: the two tips checked before any grid, then the grid of the pronoun it was.

import SarfCore

extension Tip {
    // CHOICE: the Gender, Person and Number rows ask the doer another way, and
    // show this tip too when their chips come from two tenses.
    /// The row's chips come from readings in two tenses.
    static let doerTwoTenses = Tip(
        id: "doer-two-tenses",
        english: "These letters also spell a word in another tense, so the row takes the doer of both readings.",
        arabicExample: "تَكَاتَبُوا")
}

/// The doer row's lookup. A row whose chips span two tenses gets its own tip.
/// A row with several right pronouns, some left out and nothing wrong picked,
/// gets the written-the-same tip for those pronouns. Every other miss gets the
/// sign of the pronoun it was, from the grid for the word's tense.
///
///     تَكَاتَبُوا, هُمْ picked alone          doerTwoTenses
///     تَكْتُبُ, هِيَ picked alone             writtenTheSame[.salim][[.p3fs, .p2ms]]
///     تَكْتُبِينَ, أَنْتَ picked              itWasInMudari[.p2fs][.salim]
///
/// Used by: Tip.cell(for:); the cell check (writtenTheSameCell, itWasCell).
enum DoerTips {
    /// The cell a doer mistake lands on. Nil when the table has no cell for the
    /// word: a hole.
    ///
    /// Used by: Tip.cell(for:).
    static func cell(for mistake: TipMistake) -> TipCell? {
        // A row that spans two tenses gets its own tip and no other: تَكَاتَبُوا.
        if mistake.spellsAnotherTenseToo { return .tip(.doerTwoTenses) }
        let rightSlots = PronounSlot.allCases.filter { mistake.wasRight(.pronounSlot($0)) }
        let pickedAWrongSlot = PronounSlot.allCases.contains { mistake.pickedWrongly(.pronounSlot($0)) }
        // Several right and only some picked, nothing wrong: تَكْتُبُ answered هِيَ alone.
        if mistake.severalRight && !pickedAWrongSlot {
            return writtenTheSameCell(for: Set(rightSlots), on: mistake.wordSpec)
        }
        // CHOICE: the sign shown is the first right pronoun, in chart order, that
        // was left out, or the first right one when none was (a wrong one picked
        // beside them all).
        let leftOutSlots = rightSlots.filter { mistake.leftOut(.pronounSlot($0)) }
        guard let itWas = leftOutSlots.first ?? rightSlots.first else {
            preconditionFailure("the doer row of \(mistake.wordSpec.rootKey) has no right pronoun")
        }
        return itWasCell(itWas, on: mistake.wordSpec)
    }

    /// The written-the-same cell for this set of right pronouns and the word's
    /// verb type. Nil when none is written: a hole.
    ///
    ///     تَرْمِينَ, أَنْتِ and أَنْتُنَّ    writtenTheSame[.naqisYa][[.p2fs, .p2fp]]
    ///
    /// Used by: cell(for:); DoerTipGridTests and DoerTipReport, which walk every real word.
    static func writtenTheSameCell(for rightSlots: Set<PronounSlot>, on word: WordSpec) -> TipCell? {
        writtenTheSame[word.verbType]?[rightSlots]
    }

    /// The cell of the it-was grid for this pronoun, in the word's tense and verb
    /// type. Nil when none is written: a hole.
    ///
    ///     يَكْتُبُونَ, it was هُمْ    itWasInMudari[.p3mp][.salim]
    ///
    /// Used by: cell(for:); DoerTipGridTests and DoerTipReport, which walk every real word.
    static func itWasCell(_ slot: PronounSlot, on word: WordSpec) -> TipCell? {
        guard let tense = word.tense else {
            preconditionFailure("the doer row is asked of a chart word, and \(word.rootKey)'s is a derived noun")
        }
        switch tense {
        case .madi:   return itWasInMadi[slot]?[word.verbType]
        case .mudari: return itWasInMudari[slot]?[word.verbType]
        case .amr:    return itWasInAmr[slot]?[word.verbType]
        }
    }
}
