// What the Tables tab remembers: the verb, its form, the chart's pickers,
// whether the table is showing, and the comparison, if one is open.

import Observation
import SarfCore

/// The state behind the Tables screen, and every way to change it.
///
///     model.choose(result)           // a verb, in its first form
///     model.select(form: .viii)
///     model.select(tense: .mudari)
///     model.viewTable()
///     model.chart                    // .open(line, rows: ...)
///
/// Every change to the verb or to a picker puts the table away, so the table on
/// screen is always the chart that was asked for. An open comparison stays, and
/// follows the change on both sides.
///
/// Used by: AppModel (makes one, so the choice lasts while the app is open), the
/// Tables screen.
@MainActor @Observable
final class TablesModel {
    let lexicon: LexiconService
    let conjugation: ConjugationService
    /// A function and not a list, because a content switch can change it while
    /// the app is open.
    let playableTypes: @MainActor () -> [VerbType]
    /// Every root in Arabic alphabet order, which is the order the search lists.
    let rootsAlphabetically: [Root]
    /// Whether the Compare button is offered: the Compare charts setting. A
    /// function, because the setting can change while the app is open.
    let comparesCharts: @MainActor () -> Bool

    private(set) var stage: Stage = .searching(query: "", returningTo: nil)

    // The pickers. The voice and the mood are kept while their rows are hidden,
    // so going from the command back to the present finds them as they were.
    private(set) var tense: Tense = .madi
    private(set) var voice: Voice = .malum
    private(set) var mood: Mood = .raf

    private(set) var isTableOpen = false

    /// The comparison that the Compare button opened, until its bar is closed.
    /// Read it through `comparison`, which hides it while the setting is off.
    private(set) var openComparison: TablesComparison?

    init(
        lexicon: LexiconService,
        conjugation: ConjugationService,
        comparesCharts: @escaping @MainActor () -> Bool,
        playableTypes: @escaping @MainActor () -> [VerbType]
    ) {
        self.lexicon = lexicon
        self.conjugation = conjugation
        self.comparesCharts = comparesCharts
        self.playableTypes = playableTypes
        // Arabic letters sit in Unicode in alphabet order (ء ب ت ... ي), so comparing
        // letter by letter sorts the roots.
        rootsAlphabetically = lexicon.roots.sorted {
            $0.key.unicodeScalars.lexicographicallyPrecedes($1.key.unicodeScalars) { $0.value < $1.value }
        }
    }

    /// The verb being shown, or nil while searching.
    var chosen: ChosenVerb? {
        if case .reading(let verb) = stage { return verb }
        return nil
    }

    // MARK: The word bar

    /// Opens the search, from the verb that is shown. The ✕ then comes back to it.
    func startSearching() {
        guard let verb = chosen else { return }
        stage = .searching(query: "", returningTo: verb)
    }

    func search(_ query: String) {
        guard case .searching(_, let verb) = stage else { return }
        stage = .searching(query: query, returningTo: verb)
    }

    /// Goes back to the verb that was shown. On the first open there is none, so
    /// nothing happens.
    func cancelSearch() {
        guard case .searching(_, let verb?) = stage else { return }
        stage = .reading(verb)
    }

    // CHOICE: starting over puts back the pickers and closes the comparison too,
    // so the tab is as it was first opened, not only its search.
    /// Puts the tab back as it is when first opened: the empty search over the
    /// full list, no verb to go back to, the pickers at māḍī maʿrūf marfūʿ, no
    /// table and no comparison.
    ///
    /// Used by: AppModel, for a second tap on the Tables tab.
    func startOver() {
        stage = .searching(query: "", returningTo: nil)
        tense = .madi
        voice = .malum
        mood = .raf
        isTableOpen = false
        openComparison = nil
    }

    /// Shows a verb from the search, in the form its row opens in.
    func choose(_ result: SearchResult) {
        guard case .searching = stage else { return }
        guard let verb = ChosenVerb(result.root, result.form) else {
            preconditionFailure("\(result.root.key) is not used in Form \(result.form.rawValue)")
        }
        stage = .reading(verb)
        dropMajhulIfUnavailable(for: verb)
        isTableOpen = false
    }

    // MARK: The pickers

    func select(form: VerbForm) {
        // The root has to use the form, which the chips only offer.
        guard let verb = chosen, form != verb.form, let next = ChosenVerb(verb.root, form) else { return }
        stage = .reading(next)
        dropMajhulIfUnavailable(for: next)
        isTableOpen = false
    }

    func select(tense: Tense) {
        guard chosen != nil, tense != self.tense else { return }
        self.tense = tense
        isTableOpen = false
    }

    func select(voice: Voice) {
        guard chosen != nil, voice != self.voice else { return }
        self.voice = voice
        isTableOpen = false
    }

    func select(mood: Mood) {
        guard chosen != nil, mood != self.mood else { return }
        self.mood = mood
        isTableOpen = false
    }

    /// Shows the chart the pickers name. Nothing happens if there is none.
    func viewTable() {
        guard case .waiting = chart else { return }
        isTableOpen = true
    }

    // MARK: Comparing

    /// Turns the table into a comparison with a copy of itself, which the presets
    /// and the editor then change. Nothing happens without a chart to compare, or
    /// with the Compare charts setting off.
    func startComparing() {
        guard canCompare else { return }
        openComparison = TablesComparison()
    }

    /// Closes the comparison and shows the plain table in its place, if the
    /// pickers still name a chart.
    func stopComparing() {
        guard openComparison != nil else { return }
        openComparison = nil
        isTableOpen = false
        viewTable()
    }

    /// Moving to a verb that has no passive leaves maʿrūf selected. The voice row
    /// says why majhūl is off.
    private func dropMajhulIfUnavailable(for verb: ChosenVerb) {
        if voice == .majhul && !conjugation.hasPassive(verb.root, form: verb.form) {
            voice = .malum
        }
    }

    // FUTURE FIX: a verb stays shown if a content switch holds its type back while
    // it is open. The search stops listing it; the bar and the chart do not notice.
}
