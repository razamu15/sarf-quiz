// How a tab puts the quiz cover up: a run is started first, so the cover never opens empty.

import SarfQuiz

extension AppModel {
    // CHOICE: the one place a session's doer style is decided, and the one reader of
    // the setting. The setting is a choice, and a style is what it resolves to for a
    // pool, once, when the run starts; the run holds it from then on.
    /// What the student chose for asking the doer.
    ///
    ///     Ask the doer by: Auto    .decidedBySetup
    ///
    /// Used by: doerQuestionStyle(settings:drilling:pool:); AppModel's init, for the
    /// Practice model, whose count resolves it from the pool it walks.
    static func doerQuestionChoice(settings: Settings) -> DoerQuestionChoice {
        settings[.doerQuestionStyle]
    }

    // CHOICE, the doer style follows the weak spot: a Gender, Person or Number spot
    // is asked only by the split card, and a "Pronoun" spot only by the
    // pronoun card, so its drill asks the doer that way whatever the setting says.
    // Every other spot is asked the same either way, and follows the choice.
    /// How a quiz drawn from `pool` asks the doer: as the choice resolves for the
    /// pool, unless it drills a weak spot that is one of the doer's own rows.
    ///
    ///     drilling nil, Auto, a pool of three rows      .pronoun
    ///     drilling nil, Auto, a pool of two rows        .genderPersonNumber
    ///     drilling gender · II                          .genderPersonNumber
    ///     drilling doer · I                             .pronoun
    ///     drilling voice · VII, Pronoun                 .pronoun
    ///
    /// Used by: openQuiz(drawingFrom:as:), openWeakSpotDrill; AppModelWeakSpotDrillTests.
    static func doerQuestionStyle(settings: Settings, drilling weakSpot: JudgementCategoryInForm?,
                                  pool: WordPool) -> DoerQuestionStyle {
        let choice = doerQuestionChoice(settings: settings)
        guard let weakSpot else { return choice.resolved(for: pool) }
        switch weakSpot.judgementCategory {
        case .gender, .person, .number:
            return .genderPersonNumber
        case .doer:
            return .pronoun
        case .form, .tense, .mood, .voice, .derivedPick, .derivedKind, .derivedForm, .produce, .fromMeaning:
            return choice.resolved(for: pool)
        }
    }

    // CHOICE: gaveNoQuestion when the start gives none, and the caller says what
    // the student sees; never a stop, since a pool with words can still give none.
    /// Starts a run drawn from `pool`, its parse cards asking the doer as the
    /// setting's choice resolves for the pool now, and puts the quiz cover up over the tabs.
    /// Nothing is shown when the pool gives no question. With a cover already up
    /// it does nothing: Home's and Practice's Starts wait for their words, and
    /// another tab's Start can put a cover up in the meantime.
    ///
    ///     openQuiz(drawingFrom: counted.pool, as: .custom)              Practice's Start, for 10
    ///     openQuiz(drawingFrom: soundVerbs.pool, as: .preset(.salim))   Home's Sound verbs drill
    ///
    /// A weak spot's drill opens through `openWeakSpotDrill`, which knows its spot.
    ///
    /// Used by: Practice's Start, Home's drills, the debug launch that opens a quiz.
    func openQuiz(drawingFrom pool: WordPool, as sessionKind: SessionKind) -> QuizOpening {
        precondition(sessionKind != .drillTheWeakSpot, "a weak spot's drill opens through openWeakSpotDrill")
        return openCover(drawingFrom: pool, as: sessionKind,
                         doerQuestionStyle: Self.doerQuestionStyle(settings: settings, drilling: nil, pool: pool))
    }

    /// Starts a weak spot's drill from its pool, saved as `drillTheWeakSpot` with
    /// no spot, the doer asked as the spot needs, and puts the cover up as
    /// `openQuiz` does.
    ///
    ///     openWeakSpotDrill(drawingFrom: pool, drilling: gender · II)   split doer rows, whatever the choice
    ///
    /// Used by: the stats segment's Drill these now; AppModelWeakSpotDrillTests.
    func openWeakSpotDrill(drawingFrom pool: WordPool, drilling weakSpot: JudgementCategoryInForm) -> QuizOpening {
        openCover(drawingFrom: pool, as: .drillTheWeakSpot,
                  doerQuestionStyle: Self.doerQuestionStyle(settings: settings, drilling: weakSpot, pool: pool))
    }

    /// Starts the run and puts the cover up over it; nothing when a cover is up or
    /// the pool gives no question.
    ///
    /// Used by: openQuiz(drawingFrom:as:), openWeakSpotDrill(drawingFrom:drilling:).
    private func openCover(drawingFrom pool: WordPool, as sessionKind: SessionKind,
                           doerQuestionStyle: DoerQuestionStyle) -> QuizOpening {
        guard quizCover == nil else { return .anotherQuizShowing }
        guard let run = quizRunStarter.start(drawingFrom: pool, as: sessionKind, doerQuestionStyle: doerQuestionStyle)
        else { return .gaveNoQuestion }
        quizCover = QuizCover(run: run, starter: quizRunStarter, closeCover: { [weak self] in self?.quizCover = nil })
        return .opened
    }
}
