// What Practice's cards need to know of a student who has not covered everything: which rows leave a choice, and which don't.

import SarfCore
import SarfQuiz

/// A coverage that leaves something out, as Practice's cards read it. There is none for a
/// student who was never asked, or who has covered everything: every card is then whole.
///
///     the past, on common verbs            no row to choose on: two short cards
///     past, present, manṣūb and majzūm     Tense and Iʿrāb are drawn; Voice is maʿrūf alone
///
/// A row with one covered value is not drawn. The draft still holds that value.
///
/// Used by: PracticeModel.partialCoverage(examples:) (makes it), the Practice screen, its
/// sections, PracticeCardAnswers, PracticeWording, the setup pop-up and the tour;
/// PracticePartialCoverageTests.
struct PracticePartialCoverage {
    let coverage: Coverage
    /// The choices the coverage offers, which its plans are narrowed to.
    let choices: CoveredChoices
    let playableTypes: [VerbType]
    /// The words that show a table, or the common verbs.
    let examples: CoverageExamples

    /// Nil when the student was never asked, and when nothing on offer is left to cover.
    init?(_ coverage: Coverage?, playableTypes: [VerbType], examples: CoverageExamples) {
        guard let coverage, !coverage.coversEverything(playableTypes: playableTypes) else { return nil }
        self.coverage = coverage
        choices = coverage.choices
        self.playableTypes = playableTypes
        self.examples = examples
    }

    // MARK: The rows

    /// Whether the verb-type row is drawn: more than one kind of verb is covered.
    var drawsVerbTypes: Bool {
        PracticeVerbTypeSection.offeredGroups(playableTypes: playableTypes, partial: self).count > 1
    }

    /// Whether the form row is drawn.
    var drawsForms: Bool { PracticeFormSection.offeredForms(partial: self).count > 1 }

    /// The one chart table covered, shown whole in place of the three chart rows; nil when
    /// there are more, or none.
    ///
    ///     past, derived nouns   past: the derived nouns sit in no chart
    var onlyChartTable: CoveredTable? {
        let chartTables = coverage.tablesInOrder.filter { $0.chartChoices != nil }
        return chartTables.count == 1 ? chartTables[0] : nil
    }

    var drawsTenses: Bool { onlyChartTable == nil && choices.tenses.count > 1 }
    var drawsVoices: Bool { onlyChartTable == nil && choices.voices.count > 1 }
    var drawsMoods: Bool { onlyChartTable == nil && choices.moods.count > 1 }

    // MARK: The cards

    /// Whether a card has nothing to choose, so it says what it holds and does not open.
    ///
    ///     .verbs, on common verbs           true
    ///     .charts, the past alone           true
    ///     .charts, for derived nouns        false: their kinds are always a choice
    ///
    /// Used by: the Practice screen, AppModel.startPracticeGuide().
    func isShort(_ card: PracticeCard, for draft: PlanDraft) -> Bool {
        switch card {
        case .quizType: return false
        case .verbs:    return !drawsVerbTypes && !drawsForms
        case .charts:   return draft.chartAxesApply && !drawsTenses && !drawsVoices && !drawsMoods
        }
    }
}
