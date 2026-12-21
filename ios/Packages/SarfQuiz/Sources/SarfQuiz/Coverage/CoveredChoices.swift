// The quiz choices a student's coverage offers, axis by axis.

import SarfCore

/// The quiz choices a coverage offers: what a plan may hold, and what Practice shows.
///
///     the past, on common verbs   madi · malum · no mood · I · salim · commonVerbs · no derived nouns
///
/// Used by: Coverage.choices (makes it), PlanDraft.plan(playableTypes:covered:) (narrows a
/// plan to it), PlanDraft.follow(_:after:playableTypes:), Practice's cards.
public struct CoveredChoices: Hashable, Sendable {
    public let tenses: Set<Tense>
    public let voices: Set<Voice>
    public let moods: Set<Mood>
    public let forms: Set<VerbForm>
    /// Engine types, whether or not they are playable now. Sālim alone on the common verbs.
    public let verbTypes: Set<VerbType>
    public let verbRange: VerbRange
    /// Whether the derived-noun quiz is offered.
    public let offersDerivedNouns: Bool
}

extension Coverage {
    // ACCEPTED TRADE-OFF: a plan's axes are a cross product, not a list of tables. A
    // student who covered the past passive and not the present one, with both tenses and
    // both voices ticked, can be asked the present passive.
    /// The choices these tables, verbs and forms offer together.
    ///
    ///     past, present   madi mudari · malum · raf
    ///
    /// Used by: quickPracticePlan(playableTypes:), PlanDraft.follow(_:after:playableTypes:),
    /// the Practice model and its cards; CoverageChoicesTests.
    public var choices: CoveredChoices {
        let charts = tables.compactMap(\.chartChoices)
        let verbTypes: Set<VerbType>
        let verbRange: VerbRange
        switch verbs {
        case .commonVerbs:
            verbTypes = [.salim]
            verbRange = .commonVerbs
        case .verbTypes(let types):
            verbTypes = types
            verbRange = .everyVerb
        }
        return CoveredChoices(
            tenses: Set(charts.map(\.tense)), voices: Set(charts.compactMap(\.voice)),
            moods: Set(charts.flatMap(\.moods)), forms: forms, verbTypes: verbTypes, verbRange: verbRange,
            offersDerivedNouns: tables.contains(.derivedNouns))
    }

    /// Home's quick practice: five words to parse, mixed from everything covered, in the
    /// types playable now.
    ///
    ///     the past, on common verbs   identify · madi · malum · I · salim · commonVerbs · fixed(5)
    ///
    /// Its pool has no words when no covered table is a chart: with the derived nouns alone.
    ///
    /// Used by: Home's Start, saved as `coveredMix`; CoverageChoicesTests.
    public func quickPracticePlan(playableTypes: [VerbType]) -> QuizPlan {
        let choices = choices
        return QuizPlan(quizType: .identify, tenses: choices.tenses, voices: choices.voices, moods: choices.moods,
                        forms: choices.forms, verbTypes: choices.verbTypes.intersection(playableTypes),
                        derivedNounTypes: Set(DerivedNounType.allCases),
                        length: .fixed(DrillPreset.wordsPerDrill), verbRange: choices.verbRange)
    }
}
