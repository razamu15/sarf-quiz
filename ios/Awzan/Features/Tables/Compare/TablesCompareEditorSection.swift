// Under the comparison's bar: a row for each part of the right chart, closed until asked for.

import SwiftUI

/// A line that opens a row of chips for each axis of the right chart: verb, form,
/// tense, voice and iʿrāb, each starting at "Same". Another verb is found with the
/// Tables search, under the Verb row.
///
/// Used by: the Tables screen, while comparing.
struct TablesCompareEditorSection: View {
    let model: TablesModel

    var body: some View {
        if let comparison = model.comparison, let rows = model.comparisonEditorRows {
            VStack(alignment: .leading, spacing: Midad.space3) {
                toggle(comparison)
                if comparison.isEditorOpen {
                    ChipGroupStack {
                        verbGroup(rows, comparison)
                        ChipGroup("Form", sentence: nil, hint: nil) {
                            ForEach(rows.forms) { choice in
                                Chip(choice.chipLabel, isSelected: choice.isSelected) { comparison.setRight(form: choice.value?.form) }
                            }
                        }
                        ChipGroup("Tense", sentence: nil, hint: nil) {
                            ForEach(rows.tenses) { choice in
                                Chip(choice.chipLabel, isSelected: choice.isSelected) { comparison.setRight(tense: choice.value) }
                            }
                        }
                        if let voices = rows.voices {
                            ChipGroup("Voice", sentence: nil, hint: nil) {
                                ForEach(voices) { choice in
                                    Chip(choice.chipLabel, isSelected: choice.isSelected) { comparison.setRight(voice: choice.value) }
                                }
                            }
                        }
                        if let moods = rows.moods {
                            ChipGroup("Iʿrāb", sentence: nil, hint: nil) {
                                ForEach(moods) { choice in
                                    Chip(choice.chipLabel, isSelected: choice.isSelected) { comparison.setRight(mood: choice.value) }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    /// The line that opens and closes the rows.
    private func toggle(_ comparison: TablesComparison) -> some View {
        Button(action: comparison.toggleEditor) {
            HStack(spacing: Midad.space2) {
                Text(TablesCompareCopy.editorTitle)
                    .typeStyle(.label)
                    .foregroundStyle(Midad.ink)
                Spacer(minLength: 0)
                Image(systemName: comparison.isEditorOpen ? "chevron.up" : "chevron.down")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Midad.inkMuted)
            }
            .frame(minHeight: Midad.tapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(TablesCompareCopy.editorDisclosure.state(isExpanded: comparison.isEditorOpen))
        .accessibilityHint(TablesCompareCopy.editorDisclosure.hint)
    }

    /// Same, the pattern, the other verb if there is one, and a chip that opens
    /// the search, with the search under them while it is open.
    @ViewBuilder
    private func verbGroup(_ rows: ComparisonEditorRows, _ comparison: TablesComparison) -> some View {
        ChipGroup("Verb", sentence: nil, hint: nil) {
            ForEach(rows.verbs) { choice in
                Chip(choice.chipLabel, isSelected: choice.isSelected) { comparison.setRight(verb: choice.value?.verb) }
            }
            // An action, not a value: the search under the row shows while it is open.
            Chip(ChipLabel(english: TablesCompareCopy.anotherVerb), isSelected: false) {
                comparison.startSearchingRightVerb()
            }
        }
        if let query = comparison.rightVerbQuery, let listing = model.rightVerbListing {
            VStack(alignment: .leading, spacing: Midad.space3) {
                WordBar(
                    state: Binding(get: { .searching(query: query) },
                                   set: { if case .searching(let next) = $0 { comparison.searchRightVerb(next) } }),
                    onCancelSearch: comparison.cancelRightVerbSearch)
                VerbResultsSection(listing: listing, query: query, choose: model.chooseRightVerb)
            }
        }
    }
}

#if DEBUG
#Preview("TablesCompareEditorSection · closed, open on Form II majhūl", traits: .sizeThatFitsLayout) {
    VStack(spacing: Midad.space6) {
        TablesCompareEditorSection(model: .preview(showing: "كتب", comparing: .init(voice: .majhul)))
        TablesCompareEditorSection(model: .preview(showing: "كتب", comparing: .init(form: .ii, voice: .majhul),
                                                   editorOpen: true))
    }
    .padding(Midad.space4)
    .background(Midad.ground)
}
#endif
