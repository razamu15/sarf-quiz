// The chart cell a parse card's picks name together, built up one row at a time.

import SarfCore

/// The form and cell a card's picks name together. It starts as the card's own cell, and
/// each row whose pick differs changes one fact of it.
///
///     تَنْصُرُ, she     change(to: voice(majhūl))   →   Form I, present majhūl marfūʿ, she
///                    change(to: tense(command))   →   no cell: a command is only for "you"
///
/// Used by: Answer.wholeAnswerWords(root:conjugation:).
struct PickedCell {
    private(set) var form: VerbForm
    /// The card's own cell.
    private let drawn: ChartCell
    private var tense: Tense
    private var voice: Voice
    /// The iʿrāb picked wrongly; nil while that row is right or not asked.
    private(set) var wrongState: IrabState?
    /// Another right iʿrāb, picked in place of the card's own.
    private var rightState: IrabState?
    private var slot: PronounSlot
    /// What the Gender, Person and Number rows name; the card's own pronoun until one changes.
    private var genders: Set<GrammaticalGender>
    private var person: GrammaticalPerson
    private var numbers: Set<GrammaticalNumber>
    private var changesPronounParts = false

    init(form: VerbForm, drawn: ChartCell) {
        self.form = form
        self.drawn = drawn
        tense = drawn.shape.tense
        voice = drawn.shape.voice
        slot = drawn.slot
        genders = Set(drawn.slot.gender.grammaticalGenders)
        person = drawn.slot.person
        numbers = Set(drawn.slot.number.grammaticalNumbers)
    }

    /// A right pick to read the word by, when the card's own fact wasn't among the picks:
    /// تَنْصُرُ drawn as she, with you (m) alone picked. Nil when nothing needs changing.
    ///
    /// Used by: Answer.wholeAnswerWords(root:conjugation:), for a row with nothing picked wrong.
    func rightPickElsewhere(among picked: [OptionKey], in row: AxisRow) -> OptionKey? {
        switch row.selectionRule {
        // The one right answer is the card's own.
        case .one:  return nil
        case .many: return picked.contains { $0.names(drawn) } ? nil : picked.first
        }
    }

    /// Changes the one fact a pick names.
    ///
    /// Used by: Answer.wholeAnswerWords(root:conjugation:), once per row whose pick differs.
    mutating func change(to key: OptionKey, isWrong: Bool) {
        switch key {
        case .form(let picked):        form = picked
        case .tense(let picked):       tense = picked
        case .voice(let picked):       voice = picked
        case .pronounSlot(let picked): slot = picked
        case .irabState(let picked):
            if isWrong { wrongState = picked } else { rightState = picked }
        case .grammaticalGender(let picked):
            genders = [picked]
            changesPronounParts = true
        case .grammaticalPerson(let picked):
            person = picked
            changesPronounParts = true
        case .grammaticalNumber(let picked):
            numbers = [picked]
            changesPronounParts = true
        case .derivedNounType, .word:
            preconditionFailure("a parse row's chip is a form, tense, iʿrāb state, voice or doer, not \(key)")
        }
    }

    /// The cell the picks name; nil when they can't go together.
    ///
    ///     past and manṣūb          nil: a past has no iʿrāb
    ///     past and mabnī           the past
    ///     command and majhūl       nil: a command is always maʿrūf
    ///
    /// Used by: Answer.wholeAnswerWords(root:conjugation:).
    var cell: ChartCell? {
        guard let pickedSlot, tense.slots.contains(pickedSlot) else { return nil }
        let mood: Mood?
        switch (tense, pickedSlot.mudariEndingClass) {
        case (.madi, _), (.amr, _):
            guard wrongState == nil || wrongState == .mabni else { return nil }
            mood = nil
        case (.mudari, .mabni):
            guard wrongState == nil || wrongState == .mabni else { return nil }
            mood = drawn.shape.mood ?? .raf
        case (.mudari, .murab):
            guard wrongState != .mabni else { return nil }
            mood = (wrongState ?? rightState).flatMap(\.mood) ?? drawn.shape.mood ?? .raf
        }
        // The chart type refuses a majhūl command itself.
        return ChartShape(tense: tense, voice: voice, mood: mood).map { ChartCell(shape: $0, slot: pickedSlot) }
    }

    /// The particle the picked word is read behind: only for a manṣūb or majzūm picked wrongly.
    ///
    /// Used by: Answer.wholeAnswerWords(root:conjugation:).
    var particle: GoverningParticle? {
        wrongState?.mood.flatMap { MeaningService.particle(forcing: $0) }
    }

    /// The pronoun picked, or the one the gender, person and number leave; nil when they
    /// leave none or several.
    ///
    /// Used by: cell.
    private var pickedSlot: PronounSlot? {
        guard changesPronounParts else { return slot }
        let slots = tense.slots.filter {
            $0.person == person && !genders.isDisjoint(with: $0.gender.grammaticalGenders)
                && !numbers.isDisjoint(with: $0.number.grammaticalNumbers)
        }
        return slots.count == 1 ? slots.first : nil
    }
}

extension IrabState {
    /// The chart mood of this state; nil for mabnī, which is not a mood.
    ///
    /// Used by: PickedCell.
    fileprivate var mood: Mood? {
        switch self {
        case .raf:   return .raf
        case .nasb:  return .nasb
        case .jazm:  return .jazm
        case .mabni: return nil
        }
    }
}
