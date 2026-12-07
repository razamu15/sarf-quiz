// What an open comparison remembers: the delta, the differing-rows filter, the editor and the right verb's search.

import Observation
import SarfCore

/// The state of a comparison on the Tables screen. The left chart is not here:
/// it is whatever the Tables pickers show, so changing them changes both sides.
///
///     comparison.replaceDelta(ChartDelta(voice: .majhul))   // a preset
///     comparison.setRight(form: .ii)                        // the editor, on top
///     comparison.setRight(form: nil)                        // back to "Same"
///
/// Opened fresh by the Compare button, with an empty delta; gone when the bar is
/// closed.
///
/// Used by: TablesModel (holds the open one), the comparison's sections.
@MainActor @Observable
final class TablesComparison {
    /// What the right chart changes. Empty until a preset or the editor sets it.
    private(set) var delta = ChartDelta()
    private(set) var showsDifferingRowsOnly = false
    /// Whether the axis editor under the bar is open. It starts closed.
    private(set) var isEditorOpen = false
    /// The text of the right verb's search while it is open; nil when it isn't.
    private(set) var rightVerbQuery: String?

    // MARK: The delta

    /// A preset's delta, in place of the whole delta.
    func replaceDelta(_ next: ChartDelta) {
        delta = next
    }

    /// The editor's rows. Nil is "Same".
    func setRight(verb: ComparisonVerb?) {
        delta.verb = verb
        rightVerbQuery = nil
    }

    func setRight(form: VerbForm?) { delta.form = form }
    func setRight(tense: Tense?) { delta.tense = tense }
    func setRight(voice: Voice?) { delta.voice = voice }
    func setRight(mood: Mood?) { delta.mood = mood }

    // MARK: The view

    func showDifferingRowsOnly(_ differingOnly: Bool) { showsDifferingRowsOnly = differingOnly }

    func toggleEditor() {
        isEditorOpen.toggle()
        if !isEditorOpen { rightVerbQuery = nil }
    }

    // MARK: The right verb's search

    func startSearchingRightVerb() { rightVerbQuery = "" }

    func searchRightVerb(_ query: String) {
        guard rightVerbQuery != nil else { return }
        rightVerbQuery = query
    }

    /// Closes the search and keeps the right verb as it was.
    func cancelRightVerbSearch() { rightVerbQuery = nil }
}
