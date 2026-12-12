// A missed parse row whose every pick was right: its right chips, picked and left out, and the card's word.

/// A missed row with nothing picked wrong: some of its right chips were picked and the
/// others left out. Each has its place in the verb's charts.
///
///     يُدَلَّى, manṣūb alone picked
///       marfūʿ   left out   يُدَلَّى
///       manṣūb   picked     لَنْ يُدَلَّى
///
/// At least one chip is picked, since a blank row can't be checked, and at least one is
/// left out.
///
/// Used by: Answer.partlyFoundRow(in:root:conjugation:), which makes it; the Quiz screen's
/// Explain card.
public struct PartlyFoundRow: Hashable, Sendable {
    /// The card's word as the question shows it, which every right chip is true of: يُدَلَّى.
    public let cardWord: String
    /// The row's right chips, in the order the row shows them.
    public let rightChips: [RightChipReading]
}
