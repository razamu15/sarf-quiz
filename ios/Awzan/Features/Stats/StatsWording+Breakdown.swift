// The stats segment's breakdown, worded from the figures: the scope's segments, and each group of bars in a quiz type.

import Foundation
import SarfCore
import SarfQuiz

extension StatsModel.Figures {
    // CHOICE: no "All" segment: reading a word and writing one are never one number.
    /// The scope control's segments, one per quiz type, in QuizType's order, by the
    /// glossary's short name so the four fit on one line; a screen reader still
    /// hears the full name.
    ///
    ///     Parse · Write · Derived · Meaning
    ///
    /// Used by: the breakdown section; StatsWordingTests.
    static var scopeSegments: [Segment<QuizType>] {
        QuizType.allCases.map { Segment($0, english: $0.shortLabel, spokenName: $0.term.english) }
    }

    /// How many answers were saved under a quiz type this version doesn't know, so
    /// are in no scope; nil when none was.
    ///
    /// Used by: the breakdown section.
    var scopeUnknownLine: String? {
        let unknown = quizTypeAccuracy.answersWithUnknownValue
        return unknown > 0 ? StatsWording.unknownValueLine(unknown) : nil
    }

    /// What the quiz type's bars say when it has no answer; nil when it has some.
    ///
    /// Used by: the breakdown section; StatsWordingTests.
    func breakdownEmptyLine(in quizType: QuizType) -> String? {
        breakdown(in: quizType).verdictRowCount == 0 ? StatsWording.noAnswers(in: quizType) : nil
    }

    /// The quiz type's groups of bars, in BreakdownDimension's order. A group with
    /// no bar and nothing left out is not drawn: a derived noun has no voice, so the
    /// derived quiz type has no voice group. Verb types are folded to the groups a
    /// student picks, and the verbs are the weakest few.
    ///
    ///     identify   By question · By form · By verb type · By voice · By tense · By iʿrāb · …
    ///
    /// Used by: the breakdown section; StatsWordingTests.
    func barGroups(in quizType: QuizType) -> [StatsModel.BarGroup] {
        let breakdown = breakdown(in: quizType)
        return BreakdownDimension.allCases.compactMap { dimension in
            switch dimension {
            case .root:
                return Self.verbGroup(breakdown)
            case .verbType:
                let folded = breakdown.accuracy(by: .verbType).foldedToVerbTypeGroups()
                let bars = folded.rows.map { row in
                    Self.bar("verbType-\(row.verbTypeGroup.rawValue)", row.verbTypeGroup.term.english,
                             arabic: row.verbTypeGroup.term.arabic, row.accuracy)
                }
                return Self.group(dimension, bars: bars, answersWithUnknownValue: folded.answersWithUnknownValue)
            case .judgementCategory, .form, .voice, .tense, .mood, .pronounSlot, .bab:
                let grouped = breakdown.accuracy(by: dimension)
                return Self.group(dimension, bars: grouped.rows.map(Self.bar),
                                  answersWithUnknownValue: grouped.answersWithUnknownValue)
            }
        }
    }

    /// A group's bars with its heading and its line of answers left out. Nil when it
    /// has neither a bar nor an answer left out.
    ///
    /// Used by: barGroups(in:).
    private static func group(_ dimension: BreakdownDimension, bars: [AccuracyBar],
                              answersWithUnknownValue: Int) -> StatsModel.BarGroup? {
        guard !bars.isEmpty || answersWithUnknownValue > 0 else { return nil }
        return StatsModel.BarGroup(
            id: dimension, heading: heading(dimension), bars: bars, emptyLine: nil,
            unknownValueLine: answersWithUnknownValue > 0 ? StatsWording.unknownValueLine(answersWithUnknownValue) : nil)
    }

    /// The weakest verbs, each by what it means and its root; a line while none has
    /// enough answers; nil when no verb was answered.
    ///
    /// Used by: barGroups(in:).
    private static func verbGroup(_ breakdown: StatsModel.Breakdown) -> StatsModel.BarGroup? {
        guard breakdown.verbsAnswered > 0 else { return nil }
        let bars = breakdown.weakestVerbs.map { verb in
            bar("root-\(verb.rootKey)", verb.meaning ?? StatsWording.verbNoLongerInTheApp, arabic: verb.rootKey,
                verb.accuracy)
        }
        return StatsModel.BarGroup(id: .root, heading: heading(.root), bars: bars,
                                   emptyLine: bars.isEmpty ? StatsWording.noVerbWeighedYet : nil, unknownValueLine: nil)
    }

    // CHOICE: a bar is named as the Practice and parse card chips name the value: a
    // form by its numeral and pattern, a tense by its name and its Arabic, a mood and
    // a voice by their names alone, a pronoun with its Arabic. A bāb is named by its
    // vowels alone: its two-verb citation doesn't fit beside a bar. A question kind is
    // named short, for a line with little room.
    /// One row of a breakdown as a bar.
    ///
    ///     form(.vii), 12 of 31   VII اِنْفَعَلَ   39%
    ///     mood(.nasb), 4 of 5    manṣūb          80%
    ///
    /// Used by: barGroups(in:).
    private static func bar(_ row: BreakdownRow) -> AccuracyBar {
        switch row.breakdownGroup {
        case .judgementCategory(let category):
            return bar("judgementCategory-\(category.rawValue)", category.shortLabel, arabic: nil, row.accuracy)
        case .form(let form):
            return bar("form-\(form.rawValue)", form.term.english, arabic: form.term.arabic, row.accuracy)
        case .verbType(let verbType):
            preconditionFailure("verb types are folded to their groups before they are drawn, not \(verbType)")
        case .voice(let voice):
            return bar("voice-\(voice.rawValue)", voice.term.english, arabic: nil, row.accuracy)
        case .tense(let tense):
            return bar("tense-\(tense.rawValue)", tense.term.english, arabic: tense.term.arabic, row.accuracy)
        case .mood(let mood):
            return bar("mood-\(mood.rawValue)", mood.term.english, arabic: nil, row.accuracy)
        case .pronounSlot(let slot):
            return bar("pronounSlot-\(slot.rawValue)", slot.term.english, arabic: slot.term.arabic, row.accuracy)
        case .bab(let bab):
            return bar("bab-\(bab.rawValue)", bab.term.english, arabic: nil, row.accuracy)
        case .root(let rootKey):
            preconditionFailure("the verbs are drawn from the weakest few, not \(rootKey)'s own bar")
        }
    }

    /// A bar of one group's accuracy: its share, its percentage, no line under it.
    ///
    /// Used by: bar(_:), barGroups(in:), verbGroup(_:).
    private static func bar(_ id: String, _ label: String, arabic: String?, _ accuracy: Accuracy) -> AccuracyBar {
        AccuracyBar(id: id, label: label, arabic: arabic, fraction: fraction(accuracy),
                    percentText: HomeWording.percent(accuracy))
    }

    /// A group's heading. The four a parse card asks are named by the glossary's row labels.
    ///
    ///     judgementCategory   By question
    ///     mood                By iʿrāb
    ///     root                Weakest verbs
    ///
    /// Used by: group(_:bars:answersWithUnknownValue:), verbGroup(_:).
    static func heading(_ dimension: BreakdownDimension) -> String {
        switch dimension {
        case .judgementCategory: return "By question"
        case .form:              return "By \(ParseAxis.form.label.lowercased())"
        case .verbType:          return "By verb type"
        case .voice:             return "By \(ParseAxis.voice.label.lowercased())"
        case .tense:             return "By \(ParseAxis.tense.label.lowercased())"
        case .mood:              return "By \(ParseAxis.mood.label.lowercased())"
        case .pronounSlot:       return "By pronoun"
        case .bab:               return "By bāb"
        case .root:              return StatsWording.weakestVerbsHeading
        }
    }
}
