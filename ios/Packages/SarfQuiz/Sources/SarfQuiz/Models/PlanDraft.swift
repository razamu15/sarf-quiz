// The Practice screen's choices before Start: what each control changes, and the one call that makes them a plan.

import SarfCore

// CHOICE: the draft lives in SarfQuiz, not the app. It needs two things from the
// app, the default length and the playable types, and is handed both as values.
/// The choices on the Practice screen, as the student has left them. Each control
/// changes the draft, and `plan(playableTypes:)` is the one call that makes a
/// `QuizPlan` of it.
///
///     PlanDraft.firstOpen(length: .fixed(10))
///     identify · madi, mudari · malum · raf · I, II, X · salim · 10
///
/// A row that stops applying keeps its choices: the moods stay as they were while
/// the muḍāriʿ is off, and come back with it. Not saved: it lasts while the app is
/// open.
///
/// Used by: the Practice screen's model (holds one; each control calls one method,
/// the setup bar and Start call `plan(playableTypes:)`).
public struct PlanDraft: Hashable, Sendable {
    /// One per session.
    public var quizType: QuizType
    public private(set) var tenses: Set<Tense>
    public private(set) var voices: Set<Voice>
    public private(set) var moods: Set<Mood>
    public private(set) var forms: Set<VerbForm>
    /// Engine types (`ajwafWaw`), changed only by picking a group.
    public private(set) var verbTypes: Set<VerbType>
    public var length: QuizPlan.Length

    // CHOICE: the first-open choices are the only way to make a draft. Every other
    // draft is reached by the controls, so `verbTypes` only ever holds types that
    // a group put there, and sālim.
    private init(quizType: QuizType, tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>,
                 forms: Set<VerbForm>, verbTypes: Set<VerbType>, length: QuizPlan.Length) {
        self.quizType = quizType
        self.tenses = tenses
        self.voices = voices
        self.moods = moods
        self.forms = forms
        self.verbTypes = verbTypes
        self.length = length
    }

    /// The choices on first open: Parse the word, sound verbs, forms I, II and X,
    /// māḍī and muḍāriʿ, marfūʿ, maʿrūf, and the student's default length.
    ///
    /// Used by: the Practice screen's model, once while the app is open.
    public static func firstOpen(length: QuizPlan.Length) -> PlanDraft {
        PlanDraft(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                  forms: [.i, .ii, .x], verbTypes: [.salim], length: length)
    }

    // CHOICE: a tap on a row that doesn't apply still changes it. The screen
    // disables those chips; the draft doesn't refuse.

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

    // CHOICE: a group with no playable type changes nothing, as the screen offers
    // no chip for one.
    /// Picks a group of verb types, or drops it. If any of its playable types is
    /// picked, they all come out; if none is, they all go in.
    ///
    ///     toggle(.ajwaf, playableTypes: [.salim, .ajwafWaw, .ajwafYa])   →   salim, ajwafWaw, ajwafYa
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
    /// Used by: the Practice screen's model, for the setup bar's count and for Start.
    public func plan(playableTypes: [VerbType]) -> QuizPlan {
        QuizPlan(quizType: quizType, tenses: tenses, voices: voices, moods: moods, forms: forms,
                 verbTypes: verbTypes.intersection(playableTypes), length: length)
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
