// What the seeded history is made of: each session's setup and how it ends, written out as data. Only in a debug build.

#if DEBUG
import SarfCore
import SarfQuiz

/// How a seeded session stops.
///
///     playedToTheEnd           every question of a set length is answered
///     stoppedAfter(answers: 30)   the student ends it, as End quiz or Quit does
///
/// Used by: SeedSession (each custom session's), HistorySeeder (plays to it).
enum SeedEnding: Hashable {
    case playedToTheEnd
    case stoppedAfter(answers: Int)
}

/// The Practice choices of one seeded session, written out in full. They go
/// through the Practice draft, as the screen's chips do, so the plan is the
/// one Practice would make.
///
///     identify · madi, mudari · malum · raf · I, II · salim, mudaaf · fixed(10)
///
/// Used by: SeedSession.custom, DebugHistorySeeder (makes the plan).
struct SeedPlanChoices {
    let quizType: QuizType
    let tenses: Set<Tense>
    let voices: Set<Voice>
    let moods: Set<Mood>
    let forms: Set<VerbForm>
    let verbTypeGroups: Set<VerbTypeGroup>
    let length: QuizPlan.Length

    /// The plan Practice makes from these choices, leaving out any verb type
    /// that is not playable.
    ///
    ///     groups [salim, mudaaf] with sālim and muḍāʿaf playable   →   verbTypes salim, mudaaf
    ///
    /// Used by: DebugHistorySeeder, for each custom session.
    func plan(playableTypes: [VerbType]) -> QuizPlan {
        var draft = PlanDraft.firstOpen(length: length)
        draft.quizType = quizType
        // A chip is tapped only where the draft differs from what is wanted.
        for tense in Tense.allCases where draft.tenses.contains(tense) != tenses.contains(tense) {
            draft.toggle(tense)
        }
        for voice in Voice.allCases where draft.voices.contains(voice) != voices.contains(voice) {
            draft.toggle(voice)
        }
        for mood in Mood.allCases where draft.moods.contains(mood) != moods.contains(mood) {
            draft.toggle(mood)
        }
        for form in VerbForm.allCases where draft.forms.contains(form) != forms.contains(form) {
            draft.toggle(form)
        }
        for group in VerbTypeGroup.allCases where draft.isPicked(group) != verbTypeGroups.contains(group) {
            draft.toggle(group, playableTypes: playableTypes)
        }
        return draft.plan(playableTypes: playableTypes, covered: nil)
    }
}

/// One session of the seeded history, and how a student started it.
///
///     drill(.salim, .pronoun)              Home's Sound verbs drill
///     custom(choices, .genderPersonNumber, .playedToTheEnd)   Practice's Start
///     sameSetupAgain                       Results' Same setup again, on the session before
///     drillTheMisses                       the misses of the session before, asked again as they were
///
/// Used by: SeedSitting, DebugHistorySeeder (plays each one).
enum SeedSession {
    case drill(DrillPreset, DoerQuestionStyle)
    case custom(SeedPlanChoices, DoerQuestionStyle, SeedEnding)
    case sameSetupAgain
    case drillTheMisses
}

/// Sessions played one after another on one day: a session, then the replays
/// and drills of its misses that follow it.
///
/// Used by: SeedScript, SeedSchedule (puts each on a day), DebugHistorySeeder.
struct SeedSitting {
    let sessions: [SeedSession]
}

/// Every session a batch seeds, as data: 40 sessions in 37 sittings.
///
/// Used by: SeedSchedule (spreads the sittings over the days), DebugHistorySeeder.
enum SeedScript {
    /// The sitting that goes on today, kept short so it ends before the moment of seeding.
    static let todaysSitting = SeedSitting(sessions: [.drill(.salim, .pronoun)])

    /// The sittings for the earlier days, in no particular order.
    static let otherSittings: [SeedSitting] = homeDrills + identifySittings + otherQuizTypeSittings + endingSittings

    /// How many sessions one batch plays, from the data above.
    static var sessionCount: Int {
        ([todaysSitting] + otherSittings).reduce(0) { $0 + $1.sessions.count }
    }

    private static let pastAndPresent: Set<Tense> = [.madi, .mudari]
    private static let active: Set<Voice> = [.malum]
    private static let activeAndPassive: Set<Voice> = [.malum, .majhul]
    private static let marfu: Set<Mood> = [.raf]
    private static let soundAndDoubled: Set<VerbTypeGroup> = [.salim, .mudaaf]

    /// Home's three drills, seven sittings.
    private static let homeDrills: [SeedSitting] = [
        .init(sessions: [.drill(.salim, .genderPersonNumber)]),
        .init(sessions: [.drill(.salim, .pronoun)]),
        .init(sessions: [.drill(.mutall, .pronoun)]),
        .init(sessions: [.drill(.mutall, .genderPersonNumber)]),
        .init(sessions: [.drill(.mutall, .pronoun)]),
        .init(sessions: [.drill(.mazeed, .genderPersonNumber)]),
        .init(sessions: [.drill(.mazeed, .pronoun)]),
    ]

    /// Break down the word, nine Practice setups. Two are drilled again on their misses and one is replayed.
    private static let identifySittings: [SeedSitting] = [
        identify([.i], soundAndDoubled, pastAndPresent, active, marfu, 10, .pronoun, then: [.drillTheMisses]),
        identify([.i, .ii, .iii], [.salim, .mithal], pastAndPresent, activeAndPassive, marfu, 12,
                 .genderPersonNumber, then: [.drillTheMisses]),
        identify([.vii], [.salim, .mudaaf, .naqis, .ajwaf], pastAndPresent, activeAndPassive,
                 [.raf, .nasb], 15, .pronoun),
        identify([.iv, .v, .vi], [.salim, .mudaaf, .naqis], pastAndPresent, active, marfu, 10,
                 .genderPersonNumber, then: [.sameSetupAgain]),
        identify([.x], [.salim, .ajwaf, .naqis], pastAndPresent, activeAndPassive, marfu, 8, .pronoun),
        identify([.i], [.naqis, .lafif, .ajwaf], [.mudari], active, [.raf, .nasb, .jazm], 15, .genderPersonNumber),
        identify([.ii, .iv, .x], Set(VerbTypeGroup.allCases), [.madi, .mudari, .amr], active, marfu, 10, .pronoun),
        identify([.vii, .viii], soundAndDoubled, pastAndPresent, activeAndPassive, marfu, 10, .genderPersonNumber),
        identify([.viii, .x], [.salim, .mithal], [.mudari], activeAndPassive, [.raf, .nasb], 10, .pronoun),
    ]

    /// Write the word, derived nouns and Match the meaning, six Practice setups each.
    private static let otherQuizTypeSittings: [SeedSitting] = [
        other(.produce, [.i], soundAndDoubled, pastAndPresent, active, marfu),
        other(.produce, [.i, .ii], [.mithal, .ajwaf], [.madi], active, marfu),
        other(.produce, [.vii], soundAndDoubled, [.mudari], active, [.raf, .nasb]),
        other(.produce, [.viii, .x], [.salim], pastAndPresent, activeAndPassive, marfu, length: 8),
        other(.produce, [.i], [.naqis], [.mudari, .amr], active, marfu),
        other(.produce, [.ii, .iii, .v], [.salim, .ajwaf], pastAndPresent, active, marfu),
        other(.derived, [.i], soundAndDoubled, pastAndPresent, active, marfu),
        other(.derived, [.ii, .iii], [.salim, .mithal], pastAndPresent, active, marfu),
        other(.derived, [.vii], [.salim, .mudaaf, .naqis, .ajwaf], pastAndPresent, active, marfu),
        other(.derived, [.viii, .x], [.salim, .ajwaf], pastAndPresent, active, marfu),
        other(.derived, [.i, .v, .vi], [.naqis, .ajwaf], pastAndPresent, active, marfu),
        other(.derived, [.i, .x], [.mithal, .salim], pastAndPresent, active, marfu),
        other(.fromMeaning, [.i], soundAndDoubled, pastAndPresent, active, marfu),
        other(.fromMeaning, [.ii, .iii], [.salim, .ajwaf], pastAndPresent, active, marfu),
        other(.fromMeaning, [.vii], soundAndDoubled, pastAndPresent, active, marfu),
        other(.fromMeaning, [.viii, .x], [.salim, .mithal], [.mudari], activeAndPassive, [.raf, .nasb]),
        other(.fromMeaning, [.i, .v], [.naqis, .mithal], pastAndPresent, active, marfu),
        other(.fromMeaning, [.i, .vi, .x], [.salim, .naqis], pastAndPresent, active, marfu),
    ]

    /// An endless session stopped after 30 answers, and one quit after 2.
    private static let endingSittings: [SeedSitting] = [
        .init(sessions: [.custom(
            SeedPlanChoices(quizType: .identify, tenses: pastAndPresent, voices: active, moods: marfu,
                            forms: [.i, .ii, .iv], verbTypeGroups: soundAndDoubled, length: .endless),
            .genderPersonNumber, .stoppedAfter(answers: 30))]),
        .init(sessions: [.custom(
            SeedPlanChoices(quizType: .identify, tenses: pastAndPresent, voices: active, moods: marfu,
                            forms: [.i], verbTypeGroups: [.salim], length: .fixed(10)),
            .pronoun, .stoppedAfter(answers: 2))]),
    ]

    /// A Break down the word session of ten or so cards, with the sessions that follow it.
    private static func identify(
        _ forms: Set<VerbForm>, _ groups: Set<VerbTypeGroup>, _ tenses: Set<Tense>, _ voices: Set<Voice>,
        _ moods: Set<Mood>, _ questions: Int, _ doerQuestionStyle: DoerQuestionStyle, then followUps: [SeedSession] = []
    ) -> SeedSitting {
        let choices = SeedPlanChoices(quizType: .identify, tenses: tenses, voices: voices, moods: moods,
                                      forms: forms, verbTypeGroups: groups, length: .fixed(questions))
        return SeedSitting(sessions: [.custom(choices, doerQuestionStyle, .playedToTheEnd)] + followUps)
    }

    /// A ten-question session of one of the other three quiz types. Its doer style is
    /// kept only because every session has one; none of these asks the doer.
    private static func other(
        _ quizType: QuizType, _ forms: Set<VerbForm>, _ groups: Set<VerbTypeGroup>, _ tenses: Set<Tense>,
        _ voices: Set<Voice>, _ moods: Set<Mood>, length questions: Int = 10
    ) -> SeedSitting {
        let choices = SeedPlanChoices(quizType: quizType, tenses: tenses, voices: voices, moods: moods,
                                      forms: forms, verbTypeGroups: groups, length: .fixed(questions))
        return SeedSitting(sessions: [.custom(choices, .pronoun, .playedToTheEnd)])
    }
}
#endif
