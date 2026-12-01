// The stats segment's weak spots, worded from the figures, and why Drill these now is off.

import Foundation
import SarfQuiz

extension StatsModel.Figures {
    /// One bar per weak spot, weakest first.
    ///
    ///     voice · VII, 12 of 31   Voice · Form VII   12 of 31 right   39%
    ///
    /// Used by: the weak spots section; StatsWordingTests.
    var weakSpotBars: [AccuracyBar] {
        weakSpots.rows.map { spot in
            let cell = spot.judgementCategoryInForm
            return AccuracyBar(id: "\(cell.judgementCategory.rawValue)-\(cell.form.rawValue)",
                               label: StatsWording.weakSpotLabel(cell), fraction: Self.fraction(spot.accuracy),
                               percentText: HomeWording.percent(spot.accuracy),
                               detail: StatsWording.rightOutOf(spot.accuracy))
        }
    }

    /// How weak spots appear, while there are none; nil while there are some.
    ///
    /// Used by: the weak spots section; StatsWordingTests.
    var weakSpotsEmptyLine: String? {
        weakSpots.rows.isEmpty ? StatsWording.noWeakSpots : nil
    }

    /// The line saying how many answers were left out of the weak spots for
    /// holding a row or form this version doesn't know; nil when none was.
    ///
    /// Used by: the weak spots section.
    var weakSpotsUnknownLine: String? {
        weakSpots.answersWithUnknownValue > 0 ? StatsWording.unknownValueLine(weakSpots.answersWithUnknownValue) : nil
    }

    /// The line saying weak spots count from a reset; nil when they were never reset.
    ///
    ///     Counting answers since 3 Nov at 21:40.
    ///
    /// Used by: the weak spots section; StatsWordingTests.
    var weakSpotsCountingLine: String? {
        weakSpotsCountFrom.map { StatsWording.countingSince($0, calendar: calendar) }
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
    func explanation(drilling spot: JudgementCategoryInForm) -> String? {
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
                return "\(rule.judgementCategory.label) can't be drilled in \(spot.form.name): \(reason)."
            case .noWordFitsEveryRow:
                // CHOICE: a stop. Only a quiz run drops a row, and a drill's words are checked before any run.
                preconditionFailure("a weak spot's words retire no row for the session")
            }
        }
    }
}
