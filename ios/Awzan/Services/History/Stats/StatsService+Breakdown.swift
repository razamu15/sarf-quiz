// The breakdowns: accuracy grouped by one fact of the saved answers, inside one quiz type, and accuracy per quiz type.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData

extension StatsService {
    // CHOICE: the quiz type is required, so no bar mixes reading a word with
    // writing one.
    /// Right rows out of answered in each group of `dimension`, over one quiz
    /// type's rows. Groups come in their type's case order, roots by their key.
    /// A row whose column doesn't apply is in no group: a derived noun has no
    /// slot, Form X no bāb. A row holding a value this version doesn't know is in
    /// no group either, and is counted in `answersWithUnknownValue`.
    ///
    ///     by form, in identify   →   I 40 of 52 · II 12 of 30
    ///
    /// Used by: the stats tests, which check the stats segment's bars against it.
    func accuracy(by dimension: BreakdownDimension, in quizType: QuizType) throws -> GroupedAccuracy<BreakdownRow> {
        let quizTypeID = quizType.rawValue
        let rows = try context.fetch(FetchDescriptor<SavedVerdict>(predicate: #Predicate { $0.quizType == quizTypeID }))
        return Self.accuracy(by: dimension, in: quizType, of: rows.map(VerdictRow.init))
    }

    /// The accuracy per group over rows already read. Rows of another quiz type are left out.
    ///
    /// Used by: accuracy(by:in:); the stats segment's breakdown bars, over a snapshot's rows.
    nonisolated static func accuracy(by dimension: BreakdownDimension, in quizType: QuizType,
                                     of rows: [VerdictRow]) -> GroupedAccuracy<BreakdownRow> {
        var tallies: [BreakdownGroup: (correct: Int, answered: Int)] = [:]
        var answersWithUnknownValue = 0
        for row in rows where row.quizType == quizType.rawValue {
            switch breakdownGroup(of: row, by: dimension) {
            case .group(let group):
                tallies[group, default: (correct: 0, answered: 0)].answered += 1
                if row.isCorrect {
                    tallies[group, default: (correct: 0, answered: 0)].correct += 1
                }
            case .doesNotApply:
                break
            case .unknownValue:
                answersWithUnknownValue += 1
            }
        }
        let breakdownRows = tallies.map { group, tally in
            BreakdownRow(breakdownGroup: group, accuracy: Accuracy(correct: tally.correct, answered: tally.answered))
        }.sorted { Self.isOrderedBefore($0.breakdownGroup, $1.breakdownGroup) }
        return GroupedAccuracy(rows: breakdownRows, answersWithUnknownValue: answersWithUnknownValue)
    }

    // CHOICE: no row for every quiz type together: one number would move with the
    // mix of what was drilled, not with skill.
    /// Right rows out of answered for each quiz type, in `QuizType`'s order. A quiz
    /// type with no answers has no row. A row saved under a quiz type this version
    /// doesn't know is counted in `answersWithUnknownValue`.
    ///
    ///     identify 61 of 86 · produce 12 of 30
    ///
    /// Used by: the stats tests, which check the stats segment's default scope against it.
    func accuracyByQuizType() throws -> GroupedAccuracy<QuizTypeAccuracy> {
        Self.accuracyByQuizType(of: try context.fetch(FetchDescriptor<SavedVerdict>()).map(VerdictRow.init))
    }

    /// The accuracy per quiz type over rows already read.
    ///
    /// Used by: accuracyByQuizType(); the stats segment's default scope, over a snapshot's rows.
    nonisolated static func accuracyByQuizType(of rows: [VerdictRow]) -> GroupedAccuracy<QuizTypeAccuracy> {
        var tallies: [QuizType: (correct: Int, answered: Int)] = [:]
        var answersWithUnknownValue = 0
        for row in rows {
            guard let quizType = QuizType(rawValue: row.quizType) else {
                answersWithUnknownValue += 1
                continue
            }
            tallies[quizType, default: (correct: 0, answered: 0)].answered += 1
            if row.isCorrect {
                tallies[quizType, default: (correct: 0, answered: 0)].correct += 1
            }
        }
        let quizTypeRows = QuizType.allCases.compactMap { quizType -> QuizTypeAccuracy? in
            guard let tally = tallies[quizType] else { return nil }
            return QuizTypeAccuracy(quizType: quizType, accuracy: Accuracy(correct: tally.correct, answered: tally.answered))
        }
        return GroupedAccuracy(rows: quizTypeRows, answersWithUnknownValue: answersWithUnknownValue)
    }

    /// The group one saved row falls in, read from the column `dimension` names.
    ///
    /// Used by: accuracy(by:in:of:).
    private nonisolated static func breakdownGroup(of row: VerdictRow,
                                                   by dimension: BreakdownDimension) -> BreakdownGroupReading {
        switch dimension {
        case .judgementCategory:
            guard let category = JudgementCategory(rawValue: row.judgementCategory) else { return .unknownValue }
            return .group(.judgementCategory(category))
        case .form:
            guard let form = VerbForm(rawValue: row.form) else { return .unknownValue }
            return .group(.form(form))
        case .verbType:
            guard let verbType = VerbType(rawValue: row.verbType) else { return .unknownValue }
            return .group(.verbType(verbType))
        case .voice:
            guard let savedVoice = row.voice else { return .doesNotApply }
            guard let voice = Voice(rawValue: savedVoice) else { return .unknownValue }
            return .group(.voice(voice))
        case .tense:
            guard let savedTense = row.tense else { return .doesNotApply }
            guard let tense = Tense(rawValue: savedTense) else { return .unknownValue }
            return .group(.tense(tense))
        case .mood:
            guard let savedMood = row.mood else { return .doesNotApply }
            guard let mood = Mood(rawValue: savedMood) else { return .unknownValue }
            return .group(.mood(mood))
        case .pronounSlot:
            guard let savedSlot = row.slot else { return .doesNotApply }
            guard let slot = PronounSlot(rawValue: savedSlot) else { return .unknownValue }
            return .group(.pronounSlot(slot))
        case .bab:
            guard let savedBab = row.bab else { return .doesNotApply }
            guard let bab = Bab(rawValue: savedBab) else { return .unknownValue }
            return .group(.bab(bab))
        case .root:
            return .group(.root(row.rootKey))
        }
    }

    /// Whether `one` comes before `other` in a breakdown: in their type's case
    /// order, Form I before Form II; roots by their key.
    ///
    /// Used by: accuracy(by:in:of:).
    private nonisolated static func isOrderedBefore(_ one: BreakdownGroup, _ other: BreakdownGroup) -> Bool {
        switch (one, other) {
        case (.judgementCategory(let one), .judgementCategory(let other)):
            return JudgementCategory.allCases.firstIndex(of: one)! < JudgementCategory.allCases.firstIndex(of: other)!
        case (.form(let one), .form(let other)):
            return VerbForm.allCases.firstIndex(of: one)! < VerbForm.allCases.firstIndex(of: other)!
        case (.verbType(let one), .verbType(let other)):
            return VerbType.allCases.firstIndex(of: one)! < VerbType.allCases.firstIndex(of: other)!
        case (.voice(let one), .voice(let other)):
            return Voice.allCases.firstIndex(of: one)! < Voice.allCases.firstIndex(of: other)!
        case (.tense(let one), .tense(let other)):
            return Tense.allCases.firstIndex(of: one)! < Tense.allCases.firstIndex(of: other)!
        case (.mood(let one), .mood(let other)):
            return Mood.allCases.firstIndex(of: one)! < Mood.allCases.firstIndex(of: other)!
        case (.pronounSlot(let one), .pronounSlot(let other)):
            return PronounSlot.allCases.firstIndex(of: one)! < PronounSlot.allCases.firstIndex(of: other)!
        case (.bab(let one), .bab(let other)):
            return Bab.allCases.firstIndex(of: one)! < Bab.allCases.firstIndex(of: other)!
        case (.root(let one), .root(let other)):
            return one < other
        case (.judgementCategory, _), (.form, _), (.verbType, _), (.voice, _), (.tense, _), (.mood, _),
             (.pronounSlot, _), (.bab, _), (.root, _):
            preconditionFailure("one breakdown holds groups of two dimensions: \(one) and \(other)")
        }
    }
}
