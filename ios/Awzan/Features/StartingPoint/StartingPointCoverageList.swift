// What have you covered? The list in the shape its student needs, and the button that saves it.

import SarfQuiz
import SwiftUI

/// The title, the list's rows, and Start or Done, which is off while nothing would be asked.
///
/// Used by: StartingPointScreen.
struct StartingPointCoverageList: View {
    let list: CoverageList
    let words: StartingPointWords
    /// Changes the list: `change { $0.toggle(CoverageListChart.command) }`.
    let change: ((inout CoverageList) -> Void) -> Void
    let coverMore: () -> Void
    let chooseDifferentStartingPoint: () -> Void
    let finish: () -> Void
    /// What Back does; nil draws no Back.
    let goBack: (() -> Void)?

    var body: some View {
        StartingPointPage(note: list.gap.map(StartingPointWording.line(for:)),
                          button: StartingPointWording.button(for: list.purpose),
                          isButtonOn: list.gap == nil, press: finish, goBack: goBack) {
            VStack(alignment: .leading, spacing: Midad.space2) {
                Text(StartingPointWording.listTitle)
                    .typeStyle(.screenTitle)
                    .foregroundStyle(Midad.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(StartingPointWording.listLine)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.inkMuted)
            }
            .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: Midad.space3) {
                switch list.purpose.shape {
                case .firstTables:
                    StartingPointFirstTables(list: list, tables: words.tables, change: change)
                case .nextCharts, .everySection:
                    StartingPointChartsSection(list: list, tables: words.tables, change: change)
                    StartingPointVerbsSection(list: list, change: change)
                    StartingPointFormsSection(list: list, pattern: words.pattern(of:), change: change)
                }
            }
            footLink
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
    }

    /// The way to another starting point, where the list has one.
    @ViewBuilder private var footLink: some View {
        switch list.purpose {
        case .startingPoint(.beginner):
            Button(StartingPointWording.coveredMore, action: coverMore)
                .buttonStyle(.midadLink)
        case .startingPoint(.intermediate), .startingPoint(.advanced):
            EmptyView()
        case .savedCoverage:
            Button(StartingPointWording.differentStartingPoint, action: chooseDifferentStartingPoint)
                .buttonStyle(.midadLink)
        }
    }
}
