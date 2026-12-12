// Every cell of a verb's charts that spells one word: the word's readings.

import SarfCore

extension ConjugationService {
    /// Every cell of this verb, in these charts, that spells this word: each chart
    /// in the order given, its pronouns in chart order. Empty when none does.
    ///
    ///     تَرْمِي, رمي I, the three present active charts
    ///       marfūʿ · 3fs,  marfūʿ · 2ms,  manṣūb · 2fs,  majzūm · 2fs
    ///     تَرْمِي, رمي I, the marfūʿ chart alone
    ///       marfūʿ · 3fs,  marfūʿ · 2ms
    ///
    /// Used by: WordPool.cells(spelling:), with the pool's charts;
    /// Answer.partlyFoundRow(in:root:conjugation:), with those a card's rows name.
    public func cells(spelling word: String, of root: Root, in form: VerbForm, charts: [ChartShape]) -> [ChartCell] {
        charts.flatMap { shape in
            let spec = ConjugationSpec(root: root, form: form, shape: shape)
            return shape.tense.slots
                .filter { conjugate(spec, slot: $0) == word }
                .map { ChartCell(shape: shape, slot: $0) }
        }
    }
}
