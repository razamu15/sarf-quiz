// What the card above the answers shows: one of five kinds.

/// What the prompt card shows. A view switches over all five, so a sixth kind
/// can't quietly render as a bare word.
///
///     word            تَنْصُرُ  "to help"                      parse
///     spec            root tiles, gloss, the target's pills   produce
///     meaning         "she will not be helped"                fromMeaning
///     derivedRequest  اِسْتَخْرَجَ  "to extract"  + pills       derivedPick
///     derivedWord     نَاصِر  "to help"                        derivedKind, derivedForm
///
/// The root tiles and the pills are read off the question's WordSpec: its root
/// key, form, chart, slot and derived noun. The sentence above the options is
/// the glossary's, by category.
///
/// Used by: Question, the prompt cards, Results' vocabulary.
public enum Prompt: Hashable, Sendable, Codable {
    /// The conjugated word, and its form's gloss.
    case word(text: String, gloss: String)

    /// The word to write, described. The gloss is here; the tiles and pills come
    /// from the WordSpec.
    case spec(gloss: String)

    /// The English reading alone. There is no field for Arabic: any Arabic on
    /// this card would be the answer.
    case meaning(reading: String)

    /// The verb in this form, as its past he-form, and its gloss. Which derived
    /// noun is asked for is the WordSpec's.
    case derivedRequest(verb: String, gloss: String)

    /// The derived noun, and its form's gloss.
    case derivedWord(text: String, gloss: String)
}
