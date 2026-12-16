// What the full table marks on its cells, and which cells a card's picks mark: filled, hatched or crossed.

import SarfCore
import SarfQuiz

extension QuizModel {
    /// What the full table marks on its cells. A card's picks are split by the grading's
    /// own right answers.
    ///
    ///     cellsTheWordMet   every cell the word could be, outlined in gold: the sheet's
    ///                       Full table, Results' and History's
    ///     pronounPicks      a Pronoun card's: هُمَا (f) ✓ and هُوَ ✕ picked
    ///     genderPicks       a Gender card's: feminine ✓ picked
    ///     personPicks       a Person card's: second ✓ and first ✕ picked
    ///     numberPicks       a Number card's: dual ✕ picked
    ///
    /// Used by: WhyCardTable; QuizPeekModel, which marks the cells by pickedCells(hitSlots:in:).
    enum FullTableMarks: Hashable {
        case cellsTheWordMet
        case pronounPicks(right: Set<PronounSlot>, wrong: Set<PronounSlot>)
        case genderPicks(right: Set<GrammaticalGender>, wrong: Set<GrammaticalGender>)
        case personPicks(right: Set<GrammaticalPerson>, wrong: Set<GrammaticalPerson>)
        case numberPicks(right: Set<GrammaticalNumber>, wrong: Set<GrammaticalNumber>)
    }

    /// The cells a card's picks mark in one chart, by how each is marked.
    ///
    ///     تَنْصُرَانِ, Gender, feminine picked   picked هُمَا (f), أَنْتُمَا (f) · left out أَنْتُمَا (m)
    ///
    /// Used by: FullTableMarks.pickedCells(hitSlots:in:); QuizPeekModel, which marks them.
    struct FullTablePickedCells: Equatable {
        /// Filled, "you picked": a cell the word fills whose value the card's picks name.
        let pickedRight: Set<PronounSlot>
        /// Hatched, "also right" or "right": a cell the word fills that the picks leave out.
        let rightLeftOut: Set<PronounSlot>
        /// Crossed, "you picked": the cell a wrong pick names, where the chart has it.
        let pickedWrong: Set<PronounSlot>
        /// Whether any right chip was picked, which makes a cell left out "also right".
        let aRightChipWasPicked: Bool
    }
}

extension QuizModel.FullTableMarks {
    /// The cells the card's picks mark among `tense`'s slots, given the cells the word fills;
    /// nil for the plain gold outline. A Gender, Person or Number pick names a cell by
    /// changing only that fact of a cell the word fills.
    ///
    ///     تَنْصُرَانِ, Gender, feminine picked       هُمَا (f), أَنْتُمَا (f) filled · أَنْتُمَا (m) hatched
    ///     يَنْصُرُ, Gender, feminine picked          هُوَ hatched · هِيَ crossed
    ///     اُنْصُرْ, Person, third picked             أَنْتَ hatched · nothing crossed: the command has no third
    ///
    /// Used by: QuizPeekModel's init; QuizModelWhyTableTests.
    func pickedCells(hitSlots: Set<PronounSlot>, in tense: Tense) -> QuizModel.FullTablePickedCells? {
        switch self {
        case .cellsTheWordMet:
            return nil
        case .pronounPicks(let right, let wrong):
            return Self.cells(hitSlots: hitSlots, in: tense, aRightChipWasPicked: !right.isEmpty,
                              isPicked: { right.contains($0) }, pickedWrong: wrong)
        case .genderPicks(let right, let wrong):
            // A slot said in both genders is picked only when both are: أَنَا needs feminine too.
            return Self.cells(hitSlots: hitSlots, in: tense, aRightChipWasPicked: !right.isEmpty,
                              isPicked: { Set($0.gender.grammaticalGenders).isSubset(of: right) },
                              pickedWrong: Self.slots(in: tense, madeFrom: hitSlots) { slot, hit in
                                  wrong.contains { slot.gender.grammaticalGenders.contains($0) }
                                      && slot.person == hit.person && slot.number == hit.number
                              })
        case .personPicks(let right, let wrong):
            return Self.cells(hitSlots: hitSlots, in: tense, aRightChipWasPicked: !right.isEmpty,
                              isPicked: { right.contains($0.person) },
                              pickedWrong: Self.slots(in: tense, madeFrom: hitSlots) { slot, hit in
                                  wrong.contains(slot.person)
                                      && slot.number == hit.number && Self.sharesAGender(slot, hit)
                              })
        case .numberPicks(let right, let wrong):
            return Self.cells(hitSlots: hitSlots, in: tense, aRightChipWasPicked: !right.isEmpty,
                              isPicked: { Set($0.number.grammaticalNumbers).isSubset(of: right) },
                              pickedWrong: Self.slots(in: tense, madeFrom: hitSlots) { slot, hit in
                                  wrong.contains { slot.number.grammaticalNumbers.contains($0) }
                                      && slot.person == hit.person && Self.sharesAGender(slot, hit)
                              })
        }
    }

    /// The three sets: the cells the word fills split by whether the row's picks name them,
    /// and the wrong picks' cells that are in the chart.
    ///
    /// Used by: pickedCells(hitSlots:in:).
    private static func cells(hitSlots: Set<PronounSlot>, in tense: Tense, aRightChipWasPicked: Bool,
                              isPicked: (PronounSlot) -> Bool,
                              pickedWrong: Set<PronounSlot>) -> QuizModel.FullTablePickedCells {
        let pickedRight = hitSlots.filter(isPicked)
        return QuizModel.FullTablePickedCells(pickedRight: pickedRight, rightLeftOut: hitSlots.subtracting(pickedRight),
                                              pickedWrong: pickedWrong.intersection(tense.slots),
                                              aRightChipWasPicked: aRightChipWasPicked)
    }

    /// The chart's slots a wrong pick makes: each one that `makes` pairs with a cell the word
    /// fills. A pair it finds no slot for marks nothing.
    ///
    ///     يَنْصُرُ, feminine picked   هُوَ → هِيَ
    ///
    /// Used by: pickedCells(hitSlots:in:), for a Gender, Person or Number card.
    private static func slots(in tense: Tense, madeFrom hitSlots: Set<PronounSlot>,
                              makes: (_ slot: PronounSlot, _ hit: PronounSlot) -> Bool) -> Set<PronounSlot> {
        Set(tense.slots.filter { slot in hitSlots.contains { makes(slot, $0) } })
    }

    // CHOICE: a gender common to both meets either, as the domain says أَنَا is said by a man
    // and a woman. So يَنْصُرُ with first person picked makes أَنْصُرُ, the cell أَنَا, and أَنْصُرُ
    // with third picked makes both يَنْصُرُ and تَنْصُرُ.
    /// Whether two slots are said in a gender in common: هُوَ and أَنَا are, هُوَ and هِيَ aren't.
    ///
    /// Used by: pickedCells(hitSlots:in:), for a wrong Person or Number pick's cell.
    private static func sharesAGender(_ slot: PronounSlot, _ other: PronounSlot) -> Bool {
        !Set(slot.gender.grammaticalGenders).isDisjoint(with: other.gender.grammaticalGenders)
    }
}
