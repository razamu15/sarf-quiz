// The stats segment's map and pronoun chart, worded from the figures, and why Drill these now is off.

import Foundation
import SarfCore
import SarfQuiz

extension StatsModel.Figures {
    // CHOICE: only the forms and kinds of question with an answer get a column or
    // a row: a student drilling Forms I and II sees a small map, not ten empty columns.
    /// The map's column heads: each form with an answer, in form order.
    ///
    ///     voice · I, voice · VII, tense · II   I · II · VII
    ///
    /// Used by: the weak spots section; StatsWordingTests.
    var mapColumns: [String] {
        mapForms.map(\.term.english)
    }

    /// The map's rows: each kind of question with an answer, in the glossary's
    /// order, a cell per column.
    ///
    ///     Voice   58 · · · 41      58 is 40 of 69, a blank had no answer
    ///
    /// Used by: the weak spots section; StatsWordingTests.
    func mapRows(doerRowName: DoerRowName) -> [AccuracyMap.Row] {
        let categories = JudgementCategory.allCases.filter { category in
            map.cells.keys.contains { $0.judgementCategory == category }
        }
        return categories.map { category in
            AccuracyMap.Row(label: category.shortLabel(doerRowName: doerRowName), cells: mapForms.map { form in
                let spot = JudgementCategoryInForm(judgementCategory: category, form: form)
                guard let accuracy = map.cells[spot] else { return .unanswered }
                return Self.cell(accuracy, figure: String(NumberWording.wholePercent(accuracy)),
                                 spoken: StatsWording.mapCellSpoken(spot, accuracy: accuracy,
                                                                  doerRowName: doerRowName))
            })
        }
    }

    /// The forms with an answer, in form order.
    ///
    /// Used by: mapColumns, mapRows.
    private var mapForms: [VerbForm] {
        VerbForm.allCases.filter { form in map.cells.keys.contains { $0.form == form } }
    }

    /// The pronoun chart's rows, as a conjugation table lays them out: a square for
    /// each pronoun, blank where it has no answer, none for the 1st person's dual.
    ///
    ///     3rd m   هُوَ 88% · هُمَا 71% · هُمْ 83%
    ///
    /// Used by: the pronoun section; StatsWordingTests.
    var pronounRows: [PronounChart.Row] {
        StatsWording.pronounChartLayout.map { row in
            PronounChart.Row(label: row.label, squares: row.slots.map { slot in
                slot.map { slot in
                    let cell: AccuracyCell = doerBySlot.cells[slot].map { accuracy in
                        Self.cell(accuracy, figure: NumberWording.percent(accuracy),
                                  spoken: StatsWording.pronounCellSpoken(slot, accuracy: accuracy))
                    } ?? .unanswered
                    return PronounChart.Square(arabic: slot.term.arabic, cell: cell)
                }
            })
        }
    }

    /// One counted square: too few answers to say a share, or its share.
    ///
    /// Used by: mapRows, pronounRows.
    private static func cell(_ accuracy: Accuracy, figure: String, spoken: String) -> AccuracyCell {
        guard accuracy.answered >= StatsModel.weakSpotMinimumAnswers else { return .tooFew(spoken: spoken) }
        return .measured(fraction: fraction(accuracy), percentText: figure, spoken: spoken)
    }

    /// What stands in for the pronoun chart while no doer row has an answer; nil
    /// while one has.
    ///
    /// Used by: the pronoun section.
    var pronounChartEmptyLine: String? {
        doerBySlot.cells.isEmpty ? StatsWording.noDoerAnswers : nil
    }

    /// The line saying how many doer rows were left out for holding a pronoun this
    /// version doesn't know; nil when none was.
    ///
    /// Used by: the pronoun section.
    var pronounChartUnknownLine: String? {
        doerBySlot.answersWithUnknownValue > 0 ? StatsWording.unknownValueLine(doerBySlot.answersWithUnknownValue) : nil
    }

    /// An accuracy as the share a square is tinted for: 12 of 31 is 0.387.
    ///
    /// Used by: cell(_:figure:spoken:).
    static func fraction(_ accuracy: Accuracy) -> Double {
        Double(accuracy.correct) / Double(accuracy.answered)
    }

    /// How the map fills in, while no square has enough answers; nil once one has.
    ///
    /// Used by: the weak spots section; StatsWordingTests.
    var weakSpotsEmptyLine: String? {
        weakSpots.rows.isEmpty ? StatsWording.noWeakSpots : nil
    }

    /// The line saying how many answers were left out of the map and the weak
    /// spots for holding a row or form this version doesn't know; nil when none was.
    ///
    /// Used by: the weak spots section.
    var weakSpotsUnknownLine: String? {
        map.answersWithUnknownValue > 0 ? StatsWording.unknownValueLine(map.answersWithUnknownValue) : nil
    }

    /// The line saying the mistakes, weak spots, map and pronoun chart count from a
    /// reset; nil when they were never reset.
    ///
    ///     Counting answers since 3 Nov at 21:40.
    ///
    /// Used by: the weak spots section; StatsWordingTests.
    var countingLine: String? {
        countedFrom.map { StatsWording.countingSince($0, calendar: calendar) }
    }
}

extension StatsModel.WorstSpotDrill {
    /// Why Drill these now is off, in one line under it; nil while it can start.
    ///
    ///     needsAnotherForm, form · VII   No other form has been mixed up with Form VII yet, so it can't be drilled yet.
    ///     noWordInForm, tense · IX       None of the verbs you can drill are in Form IX.
    ///     categoryRetired, voice · VII   Voice can't be drilled in Form VII: only one voice reachable.
    ///
    /// Used by: the weak spots section, through StatsModel.drillLine; StatsWordingTests.
    func explanation(drilling spot: JudgementCategoryInForm, doerRowName: DoerRowName) -> String? {
        switch self {
        case .canStart, .starting:
            return nil
        case .gaveNoQuestion:
            return "This drill could not make a question."
        case .cannotDrill(.needsAnotherForm):
            // Only a row that asks which form a word is needs another form beside the spot's.
            return "No other form has been mixed up with \(spot.form.name) yet, so it can't be drilled yet."
        case .cannotDrill(.noWordInForm):
            return "None of the verbs you can drill are in \(spot.form.name)."
        case .cannotDrill(.categoryRetired(let rule)):
            switch rule.reason {
            case .fewerThanTwoAnswers(let reason):
                return "\(rule.judgementCategory.label(doerRowName: doerRowName)) can't be drilled in \(spot.form.name): \(reason)."
            case .noWordFitsEveryRow:
                // CHOICE: a stop. Only a quiz run drops a row, and a drill's words are checked before any run.
                preconditionFailure("a weak spot's words retire no row for the session")
            }
        }
    }
}
