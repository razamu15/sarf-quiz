// How a seeded student answers: mostly right, weak on the voice row and the higher forms, sometimes wrong by one ḥaraka. Only in a debug build.

#if DEBUG
import Foundation
import SarfCore
import SarfQuiz

/// Answers the question on screen of a run through the run's own picks and
/// typing, so a wrong answer is one a screen could send: a pick that was
/// offered, a wrong subset for a many-pick row, a typed word of the right shape.
///
///     parse card, voice row, chance 0.5   →   picks the right chip, or a wrong one
///     typed نَصَرَ, wrong                    →   typed نَصَرُ (the last ḥaraka changed)
///
/// The chance of a right answer is a row's or question's own, scaled by the
/// word's form, and drifts up over the weeks so a trend shows. Overall it comes to
/// about three right in four.
///
/// Used by: DebugHistorySeeder, for every question of every seeded session.
struct SeedAnswerer {
    var random: SeededRandomSource
    /// How many days before today the session is on. Older sessions are a little worse.
    let daysBack: Int

    /// Picks or types an answer to the question on screen, but does not check it.
    ///
    /// Used by: DebugHistorySeeder.
    @MainActor
    mutating func answerCurrentQuestion(of run: QuizRun) {
        let question = run.currentQuestion
        switch question.response {
        case .parse(let rows):
            for row in rows {
                let category = JudgementCategory(row.axis)
                let isRight = rollsRight(category, form: question.wordSpec.form)
                for key in keysToPick(row.selectionRule, row.options, isRight: isRight) {
                    run.pick(key, in: row.axis)
                }
            }
        case .choice(let selectionRule, let options):
            guard let category = JudgementCategory(question.category) else {
                preconditionFailure("a choice question is never a parse card")
            }
            let isRight = rollsRight(category, form: question.wordSpec.form)
            for key in keysToPick(selectionRule, options, isRight: isRight) { run.pick(key) }
        case .typed(let acceptedWord):
            let isRight = rollsRight(.produce, form: question.wordSpec.form)
            run.enterText(isRight ? acceptedWord : wordWithOneHarakaChanged(acceptedWord))
        }
    }

    /// How long the student takes over the question on screen, in seconds.
    ///
    /// Used by: DebugHistorySeeder, to date the answer after the question came up.
    mutating func secondsToAnswer(_ question: Question) -> TimeInterval {
        switch question.response {
        case .parse:  TimeInterval(Int.random(in: 14..<45, using: &random))
        case .typed:  TimeInterval(Int.random(in: 12..<40, using: &random))
        case .choice: TimeInterval(Int.random(in: 5..<20, using: &random))
        }
    }

    // MARK: The error model

    /// Whether this answer is a right one, by the category's own chance for the
    /// word's form, and the session's day.
    private mutating func rollsRight(_ category: JudgementCategory, form: VerbForm) -> Bool {
        let weeksOfDrift = (0.5 - Double(daysBack) / Double(SeedSchedule.daysCovered)) * 0.2
        let chance = min(0.97, max(0.05, Self.chanceOfRight(category) * Self.formFactor(form) + weeksOfDrift))
        return Double.random(in: 0..<1, using: &random) < chance
    }

    /// How likely a right answer is in each category, before the form and the day.
    /// The voice row is the weak one.
    private static func chanceOfRight(_ category: JudgementCategory) -> Double {
        switch category {
        case .form:        0.88
        case .tense:       0.93
        case .mood:        0.84
        case .voice:       0.50
        case .doer:        0.74
        case .gender:      0.86
        case .person:      0.86
        case .number:      0.88
        case .derivedPick: 0.80
        case .derivedKind: 0.72
        case .derivedForm: 0.68
        case .produce:     0.66
        case .fromMeaning: 0.82
        }
    }

    /// What a form does to the chance: Form VII is the weakest, then VIII and X. The
    /// other forms leave it as it is. Form IX has no words.
    private static func formFactor(_ form: VerbForm) -> Double {
        switch form {
        case .vii:                         0.55
        case .viii:                        0.70
        case .x:                           0.85
        case .i, .ii, .iii, .iv, .v, .vi, .ix: 1.0
        }
    }

    // MARK: What is picked

    /// The keys to pick on one choice or row: the right ones, or a wrong answer.
    /// A one-pick question takes a right option, or a wrong one. A many-pick row
    /// takes all the right chips, or a wrong subset: one right chip left out, one
    /// wrong chip added, or a wrong chip alone. Where no wrong answer can be made
    /// the right one is given.
    ///
    ///     doer row, right هِيَ and أَنْتَ, wrong: either one alone, both and a third, or the third alone
    ///
    /// Used by: answerCurrentQuestion, for a choice question and for each parse row.
    private mutating func keysToPick(_ selectionRule: SelectionRule, _ options: [AnswerOption],
                                     isRight: Bool) -> [OptionKey] {
        let rightKeys = options.filter(\.isCorrect).map(\.key)
        let wrongKeys = options.filter { !$0.isCorrect }.map(\.key)
        guard let oneRightKey = rightKeys.randomElement(using: &random) else {
            preconditionFailure("a question with no right option")
        }
        switch (selectionRule, isRight) {
        case (.one, true):
            return [oneRightKey]
        case (.many, true):
            return rightKeys
        case (.one, false):
            return [wrongKeys.randomElement(using: &random) ?? oneRightKey]
        case (.many, false):
            var wrongAnswers: [[OptionKey]] = []
            if rightKeys.count >= 2 { wrongAnswers.append(rightKeys.filter { $0 != oneRightKey }) }
            if let oneWrongKey = wrongKeys.randomElement(using: &random) {
                wrongAnswers.append(rightKeys + [oneWrongKey])
                wrongAnswers.append([oneWrongKey])
            }
            return wrongAnswers.randomElement(using: &random) ?? rightKeys
        }
    }

    // MARK: What is typed

    /// The word with one short vowel changed to another, the last one half the
    /// time. A word with no short vowel is returned as it is.
    ///
    ///     نَصَرَ   →   نَصَرُ, or نِصَرَ
    private mutating func wordWithOneHarakaChanged(_ word: String) -> String {
        let shortVowels: [Unicode.Scalar] = ["\u{064E}", "\u{064F}", "\u{0650}"]
        let scalars = Array(word.unicodeScalars)
        let positions = scalars.indices.filter { shortVowels.contains(scalars[$0]) }
        guard let last = positions.last else { return word }
        let position = Bool.random(using: &random) ? last : (positions.randomElement(using: &random) ?? last)
        guard let replacement = shortVowels.filter({ $0 != scalars[position] }).randomElement(using: &random) else {
            return word
        }
        var changed = scalars
        changed[position] = replacement
        var text = String.UnicodeScalarView()
        text.append(contentsOf: changed)
        return String(text)
    }
}
#endif
