// Which Quick practice card Home shows, by what the student has covered.

import SarfCore
import SarfQuiz

/// The card Home's Quick practice is.
///
///     never asked                      threeDrills
///     past                             oneTable(.past)
///     past, present, derived nouns     severalTables([.past, .present])
///     derived nouns                    noTableToAsk
///     everything                       threeDrillsCoveringEverything
///
/// The covered cases name only the tables Quick practice asks: the derived nouns sit in
/// no chart, so they are covered and not asked.
///
/// Used by: HomeModel.quickPracticeCard (decides it), the Home screen (switches on it), the
/// Home covered practice section; HomeQuickPracticeCardTests.
enum HomeQuickPracticeCard: Equatable {
    /// The switch of three drills, for a student who was never asked what they have covered.
    case threeDrills
    /// The same card for a student who has covered everything, with a line that says so.
    case threeDrillsCoveringEverything
    case oneTable(CoveredTable, of: Coverage)
    /// The tables asked, two or more, in teaching order.
    case severalTables([CoveredTable], of: Coverage)
    /// Nothing covered is a chart, so there is no word to ask.
    case noTableToAsk(of: Coverage)

    /// The card for a coverage; nil is a student who was never asked.
    ///
    /// Used by: HomeModel.quickPracticeCard.
    init(coverage: Coverage?, playableTypes: [VerbType]) {
        guard let coverage else {
            self = .threeDrills
            return
        }
        if coverage.coversEverything(playableTypes: playableTypes) {
            self = .threeDrillsCoveringEverything
            return
        }
        let askedTables = coverage.tablesInOrder.filter { $0.chartChoices != nil }
        switch askedTables.count {
        case 0:  self = .noTableToAsk(of: coverage)
        case 1:  self = .oneTable(askedTables[0], of: coverage)
        default: self = .severalTables(askedTables, of: coverage)
        }
    }

    /// The quizzes the card can start, whose words are found while it shows.
    ///
    /// Used by: HomeModel.findWords().
    var quizzes: [HomeQuickQuiz] {
        switch self {
        case .threeDrills, .threeDrillsCoveringEverything: DrillPreset.allCases.map(HomeQuickQuiz.drill)
        case .oneTable, .severalTables:                    [.coveredMix]
        case .noTableToAsk:                                []
        }
    }
}
