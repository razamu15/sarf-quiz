// The table: one row for each pronoun.

import SwiftUI

/// The chart's words, in the order of a sarf chart, once "View the table" has
/// been pressed, then a faint line that opens the report form for it. Nothing before that.
///
/// Used by: the Tables screen.
struct ChartTableSection: View {
    let model: TablesModel
    /// The chart the report form is open for; nil while it is down.
    @State private var reporting: ReportedChart?

    var body: some View {
        if case .open(let line, let rows)? = model.chart {
            VStack(spacing: Midad.space2) {
                ParadigmList(rows.map(\.paradigmRow))
                Button { reporting = reported(line) } label: {
                    (Text(ReportWording.chartLine + " ") + Text(ReportWording.chartLink).underline())
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkFaint)
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
            }
            .sheet(item: $reporting) { chart in
                ReportForm(model: ReportModel(subject: .chart(chart),
                                              appVersion: .init(infoDictionary: Bundle.main.infoDictionary))) {
                    reporting = nil
                }
            }
        }
    }

    /// The open chart as a report names it.
    private func reported(_ line: TablesModel.ChartLine) -> ReportedChart? {
        guard let verb = model.chosen else { return nil }
        return ReportedChart(rootLetters: verb.root.key, citation: model.name(of: verb).citation, chartTitle: line.title)
    }
}

extension ReportedChart: Identifiable {
    var id: String { rootLetters + chartTitle }
}

#if DEBUG
#Preview("ChartTableSection · past, command", traits: .sizeThatFitsLayout) {
    VStack(spacing: Midad.space6) {
        ChartTableSection(model: .preview(showing: "نصر", tableOpen: true))
        ChartTableSection(model: .preview(showing: "نصر", tense: .amr, tableOpen: true))
    }
    .padding(Midad.space4)
    .background(Midad.ground)
}
#endif
