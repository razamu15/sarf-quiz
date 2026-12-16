// The words on every guide card's buttons, and its step count.

/// The words a guide card shows whatever it explains.
///
///     Skip  [ Next ]     Skip  [ Done ]     1 of 4
///
/// Used by: GuideCard; GuideWordingTests.
enum GuideWording {
    static let next = "Next"
    /// The last step's Next.
    static let done = "Done"
    static let skip = "Skip"

    /// Which step this is, of how many: `1 of 4`.
    ///
    /// Used by: GuideCard; GuideWordingTests.
    static func stepCount(_ number: Int, of count: Int) -> String {
        "\(number) of \(count)"
    }
}
