// The Tables tab.

import SwiftUI

/// Searches the verbs, then shows one verb's chart: this verb, this form, this
/// chart, show it to me. The sections do the drawing and the model does the
/// deciding; this only puts them in order.
///
/// Pressing "View the table" scrolls the table into view.
///
/// Used by: RootView (the Tables tab).
struct TablesScreen: View {
    let model: TablesModel

    /// The line and the table, which scroll to the top when the table opens.
    private static let chartAnchor = "chart"

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: Midad.space4) {
                    Text("Tables")
                        .typeStyle(.screenTitle)
                        .foregroundStyle(Midad.ink)
                        .accessibilityAddTraits(.isHeader)
                    WordBarSection(model: model)
                    switch model.stage {
                    case .searching:
                        VerbResultsSection(model: model)
                    case .reading:
                        FormChipsSection(model: model)
                        ChartPickersSection(model: model)
                        VStack(spacing: Midad.space3) {
                            ChartLineSection(model: model)
                            ChartTableSection(model: model)
                        }
                        .id(Self.chartAnchor)
                    }
                }
                .padding(.horizontal, Midad.space4)
                .padding(.top, Midad.space6)
                .padding(.bottom, Midad.space10)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Midad.ground)
            .groundBehindTheStatusBar()
            .onChange(of: model.isTableOpen) { _, isOpen in
                if isOpen {
                    withAnimation { proxy.scrollTo(Self.chartAnchor, anchor: .top) }
                }
            }
        }
    }
}

#if DEBUG
#Preview("TablesScreen · a table open") {
    TablesScreen(model: .preview(showing: "نصر", tense: .mudari, tableOpen: true))
}

#Preview("TablesScreen · first open") {
    TablesScreen(model: .preview())
}
#endif
