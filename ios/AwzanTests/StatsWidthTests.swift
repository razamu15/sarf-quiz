// The Stats sections at a phone's width: none may ask for more than the screen gives it.

import SarfQuiz
import SwiftUI
import Testing
import UIKit
@testable import Awzan

@MainActor
@Suite("Stats sections fit a phone")
struct StatsWidthTests {
    /// A 402 pt phone less the page's side padding.
    private let width: CGFloat = 362

    /// Whether the view asks for no more than the phone's width, give or take a pixel's rounding.
    private func fits(_ view: some View, at size: DynamicTypeSize = .large) -> Bool {
        let host = UIHostingController(rootView: view.environment(\.dynamicTypeSize, size))
        return host.sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude)).width <= width + 0.5
    }

    /// Every form answered and every kind of question: the widest the map gets.
    private var fullMap: AccuracyMap {
        let columns = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
        let rows = JudgementCategory.allCases.map { category in
            AccuracyMap.Row(label: category.shortLabel(doerRowName: .pronoun), cells: columns.map { _ in
                .measured(fraction: 1, percentText: "100", spoken: "")
            })
        }
        return AccuracyMap(columns: columns, rows: rows, key: StatsSamples.key)
    }

    private var pronounChart: PronounChart {
        PronounChart(numberHeads: StatsSamples.numberHeads, rows: StatsSamples.pronounRows, key: StatsSamples.key)
    }

    @Test(arguments: [DynamicTypeSize.large, .accessibility3])
    func theFullMapFits(at size: DynamicTypeSize) {
        #expect(fits(fullMap, at: size))
    }

    @Test(arguments: [DynamicTypeSize.large, .accessibility3])
    func thePronounChartFits(at size: DynamicTypeSize) {
        #expect(fits(pronounChart, at: size))
    }

    @Test(arguments: [DynamicTypeSize.large, .accessibility3])
    func aMistakeCardFits(at size: DynamicTypeSize) {
        #expect(fits(MistakeCard(StatsSamples.voiceMistake), at: size))
        #expect(fits(MistakeCard(StatsSamples.doerMistake), at: size))
    }

    @Test(arguments: [DynamicTypeSize.large, .accessibility3])
    func theTilesFit(at size: DynamicTypeSize) {
        #expect(fits(StatTileGrid(StatsSamples.overviewTiles), at: size))
    }
}
