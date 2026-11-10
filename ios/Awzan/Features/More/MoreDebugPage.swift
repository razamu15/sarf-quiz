// The debug page: the developer levers, and each verb type's engine. Only in a debug build.

#if DEBUG
import SwiftUI

/// "Developer levers", a row each with Off · On; then "Verb types": each
/// group's name, where its words come from, and what is recorded of its
/// engine's read.
///
/// Used by: the More screen's Debug row.
struct MoreDebugPage: View {
    let model: MoreDebugModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Midad.space6) {
                VStack(alignment: .leading, spacing: Midad.space1) {
                    SectionLabel(MoreDebugCopy.leversSection)
                    ListGroup {
                        ForEach(model.leverRows) { row in
                            MoreSettingRow(row: row, selection: Self.selection(of: row, in: model))
                        }
                    }
                }
                VStack(alignment: .leading, spacing: Midad.space1) {
                    SectionLabel(MoreDebugCopy.verbTypesSection, note: MoreDebugCopy.verbTypesNote)
                    ListGroup {
                        ForEach(model.verbTypeRows) { row in
                            VerbTypeLine(row: row)
                        }
                    }
                }
            }
            .padding(.horizontal, Midad.space4)
            .padding(.top, Midad.space4)
            .padding(.bottom, Midad.space10)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Midad.ground)
        .navigationTitle(MoreDebugCopy.pageTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Midad.raised, for: .navigationBar)
    }

    /// A lever's segmented control reads the value the row was drawn with, and
    /// a tap saves through the model.
    ///
    /// Used by: the page's lever rows.
    static func selection(of row: MoreModel.SettingRow, in model: MoreDebugModel) -> Binding<SettingOption> {
        Binding(get: { row.selectedOption }, set: { model.choose($0, for: row) })
    }

    /// The group's name and its Arabic, its backing under them, and its read on the right.
    private struct VerbTypeLine: View {
        let row: MoreDebugModel.VerbTypeRow

        var body: some View {
            HStack(spacing: Midad.space3) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                        Text(row.term.english.bidiIsolated)
                            .typeStyle(.headline)
                            .foregroundStyle(Midad.ink)
                        Text(row.term.arabic.bidiIsolated)
                            .typeStyle(.arabicBody)
                            .foregroundStyle(Midad.inkMuted)
                    }
                    Text(row.engineBacking.label)
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkMuted)
                }
                Spacer(minLength: 0)
                Text(row.engineReadState.label)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.inkMuted)
            }
            .padding(.horizontal, Midad.space4)
            .padding(.vertical, Midad.space2)
            .frame(minHeight: Midad.tapTarget)
            // The name runs English first, Arabic after; the read stays on the right.
            .environment(\.layoutDirection, .leftToRight)
            .accessibilityElement(children: .combine)
        }
    }
}

#Preview("MoreDebugPage") {
    NavigationStack {
        MoreDebugPage(model: MoreDebugModel(settings: Settings()))
    }
}
#endif
