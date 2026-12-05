// Whether a saved word's chart can be drawn by this version, and its Full table peek when it can.

import SarfCore
import SarfQuiz

/// A saved question's Full table: none for a derived noun, the chart when this
/// version can draw it, or the fact that it can't.
///
///     تَنْصُرُ, its verb still in the lexicon   drawable(muḍāriʿ maʿrūf marfūʿ · she, you (m))
///     مُسْتَخْرَج                               noChart
///     a verb taken out of the lexicon since     notDrawableNow
///
/// Used by: HistoryFullTables.fullTable(of:), HistoryQuestionModel, HistoryVerdictSection.
enum HistoryFullTable: Equatable {
    /// The word sits in no chart, as a derived noun doesn't.
    case noChart
    /// The chart, with the cells the quiz's Full table outlines.
    case drawable(QuizModel.FullTableChart)
    /// The word sat in a chart this version can't draw.
    case notDrawableNow
}

// ACCEPTED TRADE-OFF, the peek's checks twice: QuizPeekModel stops on a chart it
// can't draw, which a live question never names. A saved one can, so the same facts
// are checked here first. FUTURE FIX, one peek: a failable QuizPeekModel would hold
// them once.
/// The lexicon and engines a saved word's chart is drawn from, now.
///
/// Used by: the session model (hands it to each question), HistoryQuestionModel,
/// the question screen's peek.
@MainActor
struct HistoryFullTables {
    let lexicon: LexiconService
    let conjugation: ConjugationService
    /// How the peek's grid labels its rows, from the Full table settings.
    let labelling: ParadigmGridLabelling

    /// A question's Full table, as this version can draw it. The cells outlined
    /// are the ones Results' See the table outlines.
    ///
    /// Used by: HistoryQuestionModel.
    func fullTable(of question: Question) -> HistoryFullTable {
        guard let chart = QuizModel.fullTableChart(of: question) else { return .noChart }
        return canDraw(chart) ? .drawable(chart) : .notDrawableNow
    }

    /// The peek over a chart `fullTable(of:)` called drawable.
    ///
    /// Used by: the question screen's Full table.
    func peek(_ chart: QuizModel.FullTableChart) -> QuizPeekModel {
        QuizPeekModel(chart: chart, lexicon: lexicon, conjugation: conjugation)
    }

    /// Whether the peek can draw a chart: its verb is in the lexicon, named by a
    /// past and a present, and the chart has a word in the drawn cell.
    ///
    /// Used by: fullTable(of:).
    private func canDraw(_ chart: QuizModel.FullTableChart) -> Bool {
        guard let root = lexicon.root(forKey: chart.wordSpec.rootKey) else { return false }
        let form = chart.wordSpec.form
        guard let words = conjugation.fullTable(ConjugationSpec(root: root, form: form, shape: chart.shape)),
              conjugation.citation(root, form: form) != nil,
              let drawnSlot = chart.wordSpec.slot else { return false }
        return words[drawnSlot] != nil
    }
}
