// The Charts section of the coverage list: four rows, the first two fixed on the intermediate list.

import SarfQuiz
import SwiftUI

/// Charts, each row with its first word. The list with every section folds it to one line
/// behind Customize, with an All tick; the intermediate one shows it open, with no controls.
///
///     Charts                  [✓] All   Customize ›
///     Past · Present · Command · Passive
///
/// Used by: StartingPointCoverageList.
struct StartingPointChartsSection: View {
    let list: CoverageList
    let tables: CoverageExamples
    let change: ((inout CoverageList) -> Void) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let isExpanded = list.openSections.contains(.charts)
        TickSection(StartingPointWording.title(of: .charts), selectAll: selectAll, opener: opener(isExpanded: isExpanded),
                    summary: StartingPointWording.summary(of: .charts, in: list),
                    isExpanded: isExpanded, layout: .list) {
            ForEach(CoverageListChart.allCases, id: \.self) { chart in
                row(chart)
            }
        }
    }

    @ViewBuilder private func row(_ chart: CoverageListChart) -> some View {
        let name = StartingPointWording.name(of: chart)
        let detail = StartingPointWording.detail(of: chart, in: list)
        if list.purpose.shape.fixedCharts.contains(chart) {
            TickRow(included: name, detail: detail, trailing: .note(StartingPointWording.included))
        } else {
            TickRow(name, detail: detail,
                    trailing: tables.words(for: chart.exampleTable).first.map { .arabic($0) },
                    isTicked: list.isTicked(chart)) { change { $0.toggle(chart) } }
        }
    }

    private var selectAll: TickSectionSelectAll? {
        switch list.purpose.shape {
        case .firstTables, .nextCharts: nil
        case .everySection:
            TickSectionSelectAll(StartingPointWording.all, isTicked: list.isAllTicked(.charts)) {
                change { $0.toggleAll(.charts) }
            }
        }
    }

    /// Customize while folded, and a chevron to fold it again once open.
    private func opener(isExpanded: Bool) -> TickSectionOpener? {
        switch list.purpose.shape {
        case .firstTables, .nextCharts:
            return nil
        case .everySection where isExpanded:
            return .fold(words: StartingPointWording.foldWords) { change { $0.toggleOpen(.charts) } }
        case .everySection:
            return .link(label: StartingPointWording.customize) {
                withAnimation(DisclosureCard<EmptyView>.motion(reduceMotion: reduceMotion)) {
                    change { $0.toggleOpen(.charts) }
                }
            }
        }
    }
}
