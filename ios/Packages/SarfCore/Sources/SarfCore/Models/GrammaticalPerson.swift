// The three grammatical persons: the one speaking, the one spoken to, the one spoken of.

/// Who the doer is to the speaker, in the order a parse card offers them.
///
///     first    مُتَكَلِّم   أَنَا · نَحْنُ
///     second   مُخَاطَب    أَنْتَ · أَنْتُمَا · …
///     third    غَائِب     هُوَ · هِيَ · …
///
/// The raw values are saved with every answer that picks one.
///
/// Used by: PronounSlot.person; the parse card's Person row, in SarfQuiz.
public enum GrammaticalPerson: String, CaseIterable, Codable, Sendable {
    case first, second, third
}
