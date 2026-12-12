// The Tables tab.

import SwiftUI

/// Searches the verbs, then shows one verb's chart: this verb, this form, this
/// chart, show it to me. The sections do the drawing and the model does the
/// deciding; this only puts them in order.
///
/// Pressing "View the table" scrolls the table into view, and so does Compare,
/// which puts the comparison in the table's place until its bar is closed.
///
/// Used by: RootView (the Tables tab).
struct TablesScreen: View {
    let model: TablesModel

    /// The line and the table, or the comparison, which scroll to the top when
    /// either opens.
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
                    case .searching(let query, _):
                        VerbResultsSection(listing: model.searchListing(matching: query), query: query, choose: model.choose)
                    case .reading:
                        FormChipsSection(model: model)
                        ChartPickersSection(model: model)
                        Group {
                            if model.comparison != nil {
                                VStack(spacing: Midad.space3) {
                                    TablesCompareBarSection(model: model)
                                    TablesCompareEditorSection(model: model)
                                    TablesCompareTableSection(model: model)
                                }
                            } else {
                                VStack(spacing: Midad.space3) {
                                    ChartLineSection(model: model)
                                    ChartTableSection(model: model)
                                }
                            }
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
            .onChange(of: model.comparison != nil) { _, isComparing in
                if isComparing {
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
