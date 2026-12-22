// The Practice screen's choices before Start: what each control changes, and the one call that makes them a plan.

import SarfCore

// CHOICE: the draft lives in SarfQuiz, not the app. It needs two things from the
// app, the default length and the playable types, and is handed both as values.
/// The Practice screen's choices before Start, kept while the app is open. Each
/// control changes it, and `plan(playableTypes:covered:)` is the one call that makes it a `QuizPlan`.
///
///     PlanDraft.firstOpen(length: .fixed(10))
///     identify · madi, mudari · malum · raf · I, II, X · salim · 10
///
/// Used by: the Practice screen's model (holds one; each control calls one method,
/// the setup bar and Start call `plan(playableTypes:covered:)`).
public struct PlanDraft: Hashable, Sendable {
    // CHOICE: the axes change only through the toggles, and the verb types only by
    // picking a group. The quiz type and the length are single-selects, so they are set.
    /// One per session.
    public var quizType: QuizType
    public private(set) var tenses: Set<Tense>
    public private(set) var voices: Set<Voice>
    public private(set) var moods: Set<Mood>
    public private(set) var forms: Set<VerbForm>
    /// Engine types (`ajwafWaw`), changed only by picking a group.
    public private(set) var verbTypes: Set<VerbType>
    /// Only the derived-noun quiz reads it; kept as ticked whatever the quiz type.
    public private(set) var derivedNounTypes: Set<DerivedNounType>
    // CHOICE: the length is a `QuizPlan.Length`, handed in on first open. The draft
    // doesn't hold the Settings' choice of length.
    public var length: QuizPlan.Length
    /// Every verb, or the common ones while those are all the student has covered. No
    /// control changes it; `follow(_:after:playableTypes:)` does.
    public private(set) var verbRange: VerbRange

    // CHOICE: the first-open choices are the only way to make a draft. Every other
    // draft is reached by the controls, so `verbTypes` only ever holds types that
    // a group put there, and sālim.
    private init(quizType: QuizType, tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>,
                 forms: Set<VerbForm>, verbTypes: Set<VerbType>, derivedNounTypes: Set<DerivedNounType>,
                 length: QuizPlan.Length, verbRange: VerbRange) {
        self.quizType = quizType
        self.tenses = tenses
        self.voices = voices
        self.moods = moods
        self.forms = forms
        self.verbTypes = verbTypes
        self.derivedNounTypes = derivedNounTypes
        self.length = length
        self.verbRange = verbRange
    }

    /// The choices on first open: Break down the word, sound verbs, forms I, II and X,
    /// māḍī and muḍāriʿ, marfūʿ, maʿrūf, every derived noun type, the student's
    /// default length, and every verb.
    ///
    /// Used by: the Practice screen's model, once while the app is open.
    public static func firstOpen(length: QuizPlan.Length) -> PlanDraft {
        PlanDraft(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                  forms: [.i, .ii, .x], verbTypes: [.salim],
                  derivedNounTypes: Set(DerivedNounType.allCases), length: length, verbRange: .everyVerb)
    }

    // A row that stops applying keeps its choices, as the moods do while the muḍāriʿ is off.
    // CHOICE: a tap on such a row still changes it. The screen disables those chips;
    // the draft doesn't refuse.

    /// Ticks a tense, or unticks it.
    ///
    /// Used by: the Practice screen's tense chips.
    public mutating func toggle(_ tense: Tense) { tenses.toggle(tense) }

    /// Ticks a voice, or unticks it.
    ///
    /// Used by: the Practice screen's voice chips.
    public mutating func toggle(_ voice: Voice) { voices.toggle(voice) }

    /// Ticks a mood, or unticks it.
    ///
    /// Used by: the Practice screen's iʿrāb chips.
    public mutating func toggle(_ mood: Mood) { moods.toggle(mood) }

    /// Ticks a form, or unticks it.
    ///
    /// Used by: the Practice screen's form chips.
    public mutating func toggle(_ form: VerbForm) { forms.toggle(form) }

    /// Ticks a derived noun type, or unticks it.
    ///
    /// Used by: the Practice screen's derived noun chips.
    public mutating func toggle(_ derivedNounType: DerivedNounType) { derivedNounTypes.toggle(derivedNounType) }

    // CHOICE: a group with no playable type changes nothing, as the screen offers
    // no chip for one.
    /// Picks a group of verb types, or drops it. If any of its playable types is
    /// picked, they all come out; if none is, they all go in.
    ///
    ///     verbTypes before:  salim
    ///     toggle(.ajwaf, playableTypes: [.salim, .ajwafWaw, .ajwafYa])
    ///     verbTypes after:   salim, ajwafWaw, ajwafYa
    ///
    /// Used by: the Practice screen's verb-type chips.
    public mutating func toggle(_ group: VerbTypeGroup, playableTypes: [VerbType]) {
        let playableMembers = group.verbTypes.filter { playableTypes.contains($0) }
        if playableMembers.contains(where: { verbTypes.contains($0) }) {
            verbTypes.subtract(playableMembers)
        } else {
            verbTypes.formUnion(playableMembers)
        }
    }

    // FUTURE FIX, picked look of a held-back type: a type held back after it was picked
    // keeps its chip looking picked, and a tap then puts the group in. v1 holds back
    // only whole groups, and those get no chip.
    /// Whether a group's chip shows as picked: any of its types is in the draft.
    ///
    /// Used by: the Practice screen's verb-type chips.
    public func isPicked(_ group: VerbTypeGroup) -> Bool {
        group.verbTypes.contains { verbTypes.contains($0) }
    }

    // CHOICE: a type picked before a setting held it back stays in the draft and
    // out of the plan, so releasing it again brings it back.
    // CHOICE: a derived-noun quiz whose nouns are not covered keeps its type and loses its
    // kinds, so it has no words; no other quiz type stands in for it.
    /// The plan these choices make, leaving out any verb type that is no longer
    /// playable and anything the student has not covered. A nil `covered`, for a student
    /// who was never asked, leaves nothing more out. No Practice screen builds a plan any other way.
    ///
    ///     first open, covered the past on common verbs   madi · malum · no mood · I · salim · commonVerbs
    ///     first open, covered nil                        madi, mudari · malum · raf · I, II, X · salim
    ///
    /// Used by: the Practice screen's model, for the setup bar's count and for Start;
    /// AppRoot's debug quiz launch, from the draft at launch.
    public func plan(playableTypes: [VerbType], covered: CoveredChoices?) -> QuizPlan {
        let playable = verbTypes.intersection(playableTypes)
        guard let covered else {
            return QuizPlan(quizType: quizType, tenses: tenses, voices: voices, moods: moods, forms: forms,
                            verbTypes: playable, derivedNounTypes: derivedNounTypes, length: length,
                            verbRange: verbRange)
        }
        return QuizPlan(quizType: quizType, tenses: tenses.intersection(covered.tenses),
                        voices: voices.intersection(covered.voices), moods: moods.intersection(covered.moods),
                        forms: forms.intersection(covered.forms), verbTypes: playable.intersection(covered.verbTypes),
                        derivedNounTypes: covered.offersDerivedNouns ? derivedNounTypes : [], length: length,
                        verbRange: covered.verbRange == .commonVerbs ? .commonVerbs : verbRange)
    }

    // CHOICE: a first coverage that leaves something out ticks all it covers: its few chips
    // are what the student said they know, so they are asked it all. One that covers
    // everything keeps the first-open choices, as every chip ticked is too wide a quiz to
    // open on.
    /// Brings the choices up to date after the coverage changed: ticks what was just
    /// covered, which is all of it the first time unless that is everything on offer, drops what no longer is, and fills an axis that dropping left empty with
    /// all that is covered. An axis the student emptied stays empty while they can still
    /// see its chips; one with a single covered value has none, so it always holds that value.
    ///
    ///     first open, covered the past               māḍī · maʿrūf · I
    ///     first open, covered sālim and muḍāʿaf      both are ticked
    ///     first open, covered everything             the first-open choices
    ///     covered the past, then the present too     muḍāriʿ and marfūʿ are ticked
    ///     covered both, then the present alone       māḍī is dropped
    ///
    /// `previous` is nil the first time, `coverage` when the student was never asked or it
    /// was forgotten; then the choices stay and every verb is drawn from.
    ///
    /// Used by: the Practice screen's model, at launch and after each change of coverage;
    /// PlanDraftCoverageTests.
    public mutating func follow(_ coverage: Coverage?, after previous: Coverage?, playableTypes: [VerbType]) {
        guard let coverage else {
            verbRange = .everyVerb
            return
        }
        if let previous {
            tickWhatIsNew(in: coverage, since: previous)
        } else if !coverage.coversEverything(playableTypes: playableTypes) {
            tickEverythingCovered(in: coverage)
        }
        let covered = coverage.choices
        tenses.keepCovered(covered.tenses)
        voices.keepCovered(covered.voices)
        moods.keepCovered(covered.moods)
        forms.keepCovered(covered.forms)
        verbTypes.keepCovered(covered.verbTypes)
        verbRange = covered.verbRange
        // One table on its own is asked whole: Practice shows the table, not its tense, voice and moods.
        if coverage.tables.compactMap(\.chartChoices).count == 1 {
            tenses = covered.tenses
            voices = covered.voices
            moods = covered.moods
        }
        // One kind of verb on its own has no chip, whichever of its engine types were ticked.
        let playableCovered = covered.verbTypes.intersection(playableTypes)
        if VerbTypeGroup.allCases.filter({ !playableCovered.isDisjoint(with: $0.verbTypes) }).count == 1 {
            verbTypes.formUnion(playableCovered)
        }
        // The quiz type is a single choice, so one with nothing to ask moves to one that has.
        if quizType.wordsSitInCharts {
            if covered.tenses.isEmpty && covered.offersDerivedNouns { quizType = .derived }
        } else if !covered.offersDerivedNouns {
            quizType = .identify
        }
    }

    /// Ticks every tense, voice, mood, form and verb type covered. The derived nouns' kinds
    /// stay as ticked.
    ///
    /// Used by: follow(_:after:playableTypes:), the first time.
    private mutating func tickEverythingCovered(in coverage: Coverage) {
        let covered = coverage.choices
        tenses.formUnion(covered.tenses)
        voices.formUnion(covered.voices)
        moods.formUnion(covered.moods)
        forms.formUnion(covered.forms)
        verbTypes.formUnion(covered.verbTypes)
    }

    /// Ticks every choice of a table, verb type or form that `previous` lacked, so a table
    /// just added is asked even where the student had unticked its tense or voice.
    ///
    ///     adds the past passive   māḍī and majhūl are ticked
    ///
    /// Used by: follow(_:after:playableTypes:).
    private mutating func tickWhatIsNew(in coverage: Coverage, since previous: Coverage) {
        for table in coverage.tables.subtracting(previous.tables) {
            // The derived nouns have no chart choices; their kinds stay as ticked.
            guard let choices = table.chartChoices else { continue }
            tenses.insert(choices.tense)
            if let voice = choices.voice { voices.insert(voice) }
            moods.formUnion(choices.moods)
        }
        forms.formUnion(coverage.forms.subtracting(previous.forms))
        verbTypes.formUnion(coverage.choices.verbTypes.subtracting(previous.choices.verbTypes))
    }
}

private extension Set {
    /// Takes the value out if it is in, and puts it in if not, as a chip does.
    ///
    /// Used by: the draft's tense, voice, mood and form toggles.
    mutating func toggle(_ value: Element) {
        if remove(value) == nil { insert(value) }
    }

    /// Takes out what is not covered. It becomes all of `covered` if that emptied it, or if
    /// it is empty with one value covered, which has no chip to tick.
    ///
    ///     I, II, X · covered I           I
    ///     marfūʿ · covered manṣūb, majzūm   manṣūb, majzūm
    ///     nothing · covered I, II        nothing: the student unticked them
    ///
    /// Used by: the draft's follow(_:after:playableTypes:), once for each axis.
    mutating func keepCovered(_ covered: Set) {
        let hadChoices = !isEmpty
        formIntersection(covered)
        if isEmpty && (hadChoices || covered.count == 1) { self = covered }
    }
}
