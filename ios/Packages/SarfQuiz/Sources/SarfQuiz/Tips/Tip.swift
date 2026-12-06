// One recognition tip: the rule behind a wrong answer, in a sentence or two, and the confusion it answers.

/// A rule the answer sheet shows under a wrong answer, and the confusion that
/// calls for it.
///
///     taa-serves-hiya-and-anta   doer   confused(she, you (m))
///       "The تـ prefix serves هِيَ and أَنْتَ alike — …"   تَكْتُبُ
///
/// A tip is about the confusion, never the word: the sheet's facts
/// already say what is true of this word, and the tip says the rule behind
/// the miss. It never follows a right answer.
///
/// Used by: Tip.all (the table), the answer sheet (through the quiz model),
/// Results' miss cards (ResultsModel.Miss.tip).
public struct Tip: Hashable, Sendable {
    // CHOICE: a name in a string, not an enum of every tip: nothing saves it, and
    // the table is the one list of tips.
    /// The tip's name, unique in the table: `taa-serves-hiya-and-anta`.
    public let id: String

    /// The verdicts the tip can follow: a parse row's axis, or a kind of
    /// question. It is declared here and never tested by the trigger, because
    /// which verdict a tip is about and which confusion it answers are two
    /// facts.
    public let category: JudgementCategory

    // CHOICE: internal, with the table, so only SarfQuiz makes a tip and a screen
    // reads only its text.
    /// What must be true of the wrong verdict for the tip to be shown.
    let trigger: TipTrigger

    /// The rule, the same sentence for every word it follows.
    public let english: String

    /// The Arabic example printed after the rule. Nil when the tip has none.
    public let arabicExample: String?
}

extension Tip {
    /// The tips that answer one wrong verdict: those of its category whose
    /// trigger fires, in the table's order. Empty when none does, and the sheet
    /// then shows none.
    ///
    ///     the doer row of تَنْصُرُ, هِيَ picked where هِيَ and أَنْتَ were right
    ///       →  taa-serves-hiya-and-anta · select-every-matching-pronoun · read-both-ends-of-the-word
    ///
    /// Used by: shown(for:), TipParityTests, TipTests.
    static func fitting(_ confusion: Confusion, in question: Question) -> [Tip] {
        all.filter { $0.category == confusion.category && $0.trigger.fires(on: confusion, in: question) }
    }

    // CHOICE: whole tips, not the sheet's lines: the English and its example stay
    // apart, and the quiz model writes the line the sheet draws.
    /// The tips the answer sheet shows under an answer: each wrong verdict's
    /// tips in turn, in card order, and the first two of them. None for a right
    /// answer.
    ///
    ///     a parse card wrong on Form and Tense
    ///       →  form-is-the-pattern-not-the-root · mudari-prefix-letters
    ///
    /// A card wrong on three rows still shows two tips: the rows themselves say
    /// which three were missed.
    ///
    /// Used by: the quiz model, for the answer sheet's tips; ResultsModel.Miss.init,
    /// for a miss card's tip.
    public static func shown(for answer: Answer) -> [Tip] {
        Array(Confusion.all(in: answer).flatMap { fitting($0, in: answer.question) }.prefix(2))
    }

    /// The first tip that answers one wrong verdict: the one the answer sheet puts
    /// first for it. Nil when no tip does.
    ///
    ///     the doer row of تَنْصُرُ, هِيَ picked where هِيَ and أَنْتَ were right   →   taa-serves-hiya-and-anta
    ///
    /// Used by: the app's confusion pairs, for the tip on a Stats mistake card; TipTests.
    public static func first(answering confusion: Confusion, in question: Question) -> Tip? {
        fitting(confusion, in: question).first
    }
}
