// Words of the bundled lexicon that differ in form, verb type and bāb, for the tests that group saved rows by them.

import SarfCore
import SarfQuiz

/// Words of real roots, each differing from the others in a fact a breakdown
/// groups by.
///
///     wrote(.ii)   كَتَّبَ    كتب · II · salim · no bāb · past active · he
///     said()       قَالَ     قول · I · ajwaf_waw · au · past active · he
///     walked()     سَارَ     سير · I · ajwaf_ya · ai · past active · he
///
/// Used by: the breakdown, verb type fold, weak spot and quiz type tests.
enum SampleWords {
    /// كتب in `form`, past active, he. Form I's bāb is au; the others have none.
    static func wrote(_ form: VerbForm) throws -> WordSpec {
        try HistoryContainer.wordSpec("كتب", form, .chartCell(shape: .madiMalum, slot: .p3ms))
    }

    /// قَالَ: a hollow verb with wāw, Form I, bāb au, past active, he.
    static func said() throws -> WordSpec {
        try HistoryContainer.wordSpec("قول", .i, .chartCell(shape: .madiMalum, slot: .p3ms))
    }

    /// سَارَ: a hollow verb with yāʾ, Form I, bāb ai, past active, he.
    static func walked() throws -> WordSpec {
        try HistoryContainer.wordSpec("سير", .i, .chartCell(shape: .madiMalum, slot: .p3ms))
    }
}
