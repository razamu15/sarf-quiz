// The five rows of a parse card as rules: how each is picked, when it is live, and what it needs of the drawn word.

/// One row of the parse card, as a rule the quiz reads: one pick or many, when
/// it is worth asking, and what the drawn word must have for it to be asked.
///
///     voice   many   live while the cells take two voices   needs the opposite voice to exist
///
/// Its label is the glossary's, by its axis. Its chips and right answers for one
/// word are worked out from the drawn word.
///
/// Used by: relevance (which rows a pool asks), the parse builder (the draw's
/// requirements, then one row each), the setup bar (through relevance).
public struct ParseAxisRule: Hashable, Sendable {
    public let axis: ParseAxis

    /// Declared by the row, never counted from the right answers, so the card
    /// can't show that a word has two.
    public let selectionRule: SelectionRule

    public let liveRule: LiveRule

    /// What the drawn word must have for this row to be asked of it. Nil when
    /// the row can be asked of any word.
    public let drawRequirement: DrawRequirement?

    /// The category this row's verdicts count in. The setup bar, Results and
    /// Home name the row by it.
    ///
    /// Used by: relevance (the setup bar's ticks and retired lines).
    public var judgementCategory: JudgementCategory { JudgementCategory(axis) }
}

extension ParseAxisRule {
    // CHOICE: the rows are values the code reads; how a row builds its chips is
    // written beside the parse builder, one case per axis.
    /// The five rows, in card order, top to bottom.
    ///
    /// Used by: relevance.
    public static let all: [ParseAxisRule] = [
        // One, though يُكْتَبُ is Form I and Form IV alike: either chip answers it.
        ParseAxisRule(
            axis: .form, selectionRule: .one,
            liveRule: .whileChartCellsVary(.forms, reason: "only one form selected"),
            drawRequirement: nil),
        // One, though تَكَاتَبُوا is past and command alike: either chip answers it.
        ParseAxisRule(
            axis: .tense, selectionRule: .one,
            liveRule: .whileChartCellsVary(.tenses, reason: "only one tense selected"),
            drawRequirement: nil),
        // Many: تَنْصُرَا is both manṣūb and majzūm.
        // CHOICE: mabnī is an answer but is not counted, so a pool of one mood
        // leaves the row retired.
        ParseAxisRule(
            axis: .mood, selectionRule: .many,
            liveRule: .whileChartCellsVary(.moods, reason: "iʿrāb needs the muḍāriʿ in more than one state"),
            drawRequirement: nil),
        // Many: خِفْتَ is both maʿrūf and majhūl.
        ParseAxisRule(
            axis: .voice, selectionRule: .many,
            liveRule: .whileChartCellsVary(.voices, reason: "only one voice reachable"),
            drawRequirement: .oppositeVoiceExists),
        // Many: تَنْصُرُ is she and you (m).
        ParseAxisRule(
            axis: .doer, selectionRule: .many,
            liveRule: .whileChartCellsVary(.pronounSlots, reason: "only one pronoun reachable"),
            drawRequirement: .anotherSlotIsSpeltDifferently),
    ]
}
