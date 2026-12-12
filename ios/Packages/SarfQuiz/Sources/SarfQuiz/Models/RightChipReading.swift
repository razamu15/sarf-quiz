// One right chip of a missed parse row: whether it was picked, and where the card's word is what it says.

/// One right chip of a row whose right chips were not all picked.
///
///     تَنْصُرُ, she alone picked   pronounSlot(she) · picked · هِيَ تَنْصُرُ
///                               pronounSlot(you (m)) · not picked · أَنْتَ تَنْصُرُ
///
/// Used by: PartlyFoundRow, which lists them; the app's WhyCardRightAnswer, which draws one.
public struct RightChipReading: Hashable, Sendable {
    public let key: OptionKey
    public let isPicked: Bool
    public let place: RightChipPlace
}
