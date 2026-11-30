// The three grammatical numbers: one, two, three or more.

/// How many the doer is, in the order a parse card offers them.
///
///     singular   مُفْرَد    هُوَ · أَنْتِ · أَنَا
///     dual       مُثَنًّى   هُمَا · أَنْتُمَا
///     plural     جَمْع     هُمْ · أَنْتُنَّ
///
/// The raw values are saved with every answer that picks one.
///
/// Used by: PronounNumber, which says which of these a slot is said in; the
/// parse card's Number row, in SarfQuiz.
public enum GrammaticalNumber: String, CaseIterable, Codable, Sendable {
    case singular, dual, plural
}
