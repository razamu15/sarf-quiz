// One row of the trigger table: a tip, the verdicts it can follow, and the test that shows it.

/// A tip with the category it belongs to and the trigger that shows it: one row
/// of the trigger table the screens read today.
///
///     taa-serves-hiya-and-anta   doer   confused(she, you (m))
///       "The تـ prefix serves هِيَ and أَنْتَ alike — …"   تَكْتُبُ
///
/// Used by: TriggeredTip.all (the table), Tip.fitting(_:in:), Tip.shown(for:),
/// Tip.first(answering:in:), Tip.all.
struct TriggeredTip: Hashable, Sendable {
    /// The tip shown when the trigger fires.
    let tip: Tip

    /// The verdicts the tip can follow: a parse row's axis, or a kind of
    /// question. It is declared here and never tested by the trigger, because
    /// which verdict a tip is about and which confusion it answers are two
    /// facts.
    let category: JudgementCategory

    /// What must be true of the wrong verdict for the tip to be shown.
    let trigger: TipTrigger

    /// A row as the table writes it, the tip's own fields beside the category
    /// and trigger.
    ///
    /// Used by: TriggeredTip.all.
    init(id: String, category: JudgementCategory, trigger: TipTrigger, english: String, arabicExample: String?) {
        tip = Tip(id: id, english: english, arabicExample: arabicExample)
        self.category = category
        self.trigger = trigger
    }
}

extension Tip {
    /// Every tip of the trigger table, in its order.
    ///
    /// Used by: the app's tests, to look a tip up by its id.
    static var all: [Tip] { TriggeredTip.all.map(\.tip) }

    /// The tips that answer one wrong verdict: those of its category whose
    /// trigger fires, in the table's order. Empty when none does, and the sheet
    /// then shows none.
    ///
    ///     the doer row of تَنْصُرُ, هِيَ picked where هِيَ and أَنْتَ were right
    ///       →  taa-serves-hiya-and-anta · select-every-matching-pronoun · read-both-ends-of-the-word
    ///
    /// Used by: shown(for:), first(answering:in:), TipParityTests, TipTests.
    static func fitting(_ confusion: Confusion, in question: Question) -> [Tip] {
        TriggeredTip.all
            .filter { $0.category == confusion.category && $0.trigger.fires(on: confusion, in: question) }
            .map(\.tip)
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
    /// for a miss card's tip; History's question screen.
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
