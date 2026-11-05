// The four answers the iʿrāb row offers: the three moods, or mabnī.

/// How a word's ending stands: inflected in one of the three moods, or mabnī,
/// fixed whatever comes before it.
///
///     يَنْصُرُ  raf      يَنْصُرَ  nasb      يَنْصُرْ  jazm
///     نَصَرَ   mabni    also every command, and يَنْصُرْنَ
///
/// It is not `Mood`. A chart's mood is one of three and only the present has
/// one; mabnī is a fourth answer here, never "no mood".
///
/// Used by: OptionKey (the iʿrāb row's chips), the parse builder, the tips, the
/// glossary.
public enum IrabState: String, CaseIterable, Codable, Sendable {
    case raf, nasb, jazm, mabni
}
