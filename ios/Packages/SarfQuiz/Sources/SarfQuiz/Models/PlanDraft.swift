// The Practice screen's choices before Start: what each control changes, and the one call that makes them a plan.

import SarfCore

// CHOICE: the draft lives in SarfQuiz, not the app. It needs two things from the
// app, the default length and the playable types, and is handed both as values.
/// The Practice screen's choices before Start, kept while the app is open. Each
/// control changes it, and `plan(playableTypes:)` is the one call that makes it a `QuizPlan`.
///
///     PlanDraft.firstOpen(length: .fixed(10))
///     identify · madi, mudari · malum · raf · I, II, X · salim · 10
///
/// Used by: the Practice screen's model (holds one; each control calls one method,
/// the setup bar and Start call `plan(playableTypes:)`).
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

    // CHOICE: the first-open choices are the only way to make a draft. Every other
    // draft is reached by the controls, so `verbTypes` only ever holds types that
    // a group put there, and sālim.
    private init(quizType: QuizType, tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>,
                 forms: Set<VerbForm>, verbTypes: Set<VerbType>, derivedNounTypes: Set<DerivedNounType>,
                 length: QuizPlan.Length) {
        self.quizType = quizType
        self.tenses = tenses
        self.voices = voices
        self.moods = moods
        self.forms = forms
        self.verbTypes = verbTypes
        self.derivedNounTypes = derivedNounTypes
        self.length = length
    }

    /// The choices on first open: Break down the word, sound verbs, forms I, II and X,
    /// māḍī and muḍāriʿ, marfūʿ, maʿrūf, all three derived noun types, and the student's
    /// default length.
    ///
    /// Used by: the Practice screen's model, once while the app is open.
    public static func firstOpen(length: QuizPlan.Length) -> PlanDraft {
        PlanDraft(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                  forms: [.i, .ii, .x], verbTypes: [.salim],
                  derivedNounTypes: Set(DerivedNounType.allCases), length: length)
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
    /// The plan these choices make, leaving out any verb type that is no longer
    /// playable. No Practice screen builds a plan any other way.
    ///
    /// Used by: the Practice screen's model, for the setup bar's count and for Start;
    /// AppRoot's debug quiz launch, from the draft at launch.
    public func plan(playableTypes: [VerbType]) -> QuizPlan {
        QuizPlan(quizType: quizType, tenses: tenses, voices: voices, moods: moods, forms: forms,
                 verbTypes: verbTypes.intersection(playableTypes), derivedNounTypes: derivedNounTypes,
                 length: length)
    }
}

private extension Set {
    /// Takes the value out if it is in, and puts it in if not, as a chip does.
    ///
    /// Used by: the draft's tense, voice, mood and form toggles.
    mutating func toggle(_ value: Element) {
        if remove(value) == nil { insert(value) }
    }
}
