// A model on the real verbs, for the Tables previews. Not part of the real app.

#if DEBUG
import SarfCore
import SwiftUI

extension TablesModel {
    /// A model on the real lexicon and the bundled corpus, in the state asked
    /// for. With a `search` it is searching; otherwise a verb is shown.
    ///
    ///     .preview(showing: "نصر", form: .viii, tense: .mudari)
    ///
    /// Used by: the Tables previews.
    @MainActor
    static func preview(
        showing key: String? = nil,
        form: VerbForm? = nil,
        tense: Tense = .madi,
        voice: Voice = .malum,
        mood: Mood = .raf,
        tableOpen: Bool = false,
        search: String? = nil
    ) -> TablesModel {
        do {
            let lexicon = try LexiconService.load()
            let conjugation = try ConjugationService.load()
            let model = TablesModel(lexicon: lexicon, conjugation: conjugation) {
                lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false), conjugation: conjugation)
            }
            if let key {
                guard let row = model.results.first(where: { $0.root.key == key }) else { fatalError("no root \(key)") }
                model.choose(row)
                if let form { model.select(form: form) }
                model.select(tense: tense)
                model.select(voice: voice)
                model.select(mood: mood)
                if tableOpen { model.viewTable() }
            }
            if let search {
                if model.chosen != nil { model.startSearching() }
                model.search(search)
            }
            return model
        } catch {
            fatalError("preview model: \(error)")
        }
    }
}
#endif
