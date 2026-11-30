// The two grammatical genders: masculine and feminine.

/// The gender of the doer, in the order a parse card offers them.
///
///     masculine   مُذَكَّر   هُوَ · أَنْتُمْ
///     feminine    مُؤَنَّث   هِيَ · أَنْتُنَّ
///
/// The raw values are saved with every answer that picks one.
///
/// Used by: PronounGender, which says which of these a slot is said in; the
/// parse card's Gender row, in SarfQuiz.
public enum GrammaticalGender: String, CaseIterable, Codable, Sendable {
    case masculine, feminine
}
