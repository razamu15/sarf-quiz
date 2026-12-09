// How the screens write a count and a percentage, the one way whatever the phone's region.

import Foundation

/// A count and an accuracy, as the screens write them.
///
///     count, 1204          1,204
///     percent, 71 of 100   71%
///
/// Used by: the Stats wording, for its tiles, lines, counts and map; NumberWordingTests.
enum NumberWording {
    /// A count with a thousands comma: `1,204`.
    ///
    /// Used by: the Stats wording, for its tiles, lines and counts.
    static func count(_ count: Int) -> String {
        count.formatted(.number.locale(Locale(identifier: "en_US")))
    }

    /// An accuracy in whole percent, a half rounded up: 24 of 25 is 96, 1 of 8 is 13.
    ///
    /// Used by: percent(_:); the Stats map's figures.
    static func wholePercent(_ accuracy: Accuracy) -> Int {
        (accuracy.correct * 200 + accuracy.answered) / (accuracy.answered * 2)
    }

    /// An accuracy in whole percent with its sign: `71%`.
    ///
    /// Used by: the Stats wording, for its accuracy tile, lines and map.
    static func percent(_ accuracy: Accuracy) -> String {
        "\(wholePercent(accuracy))%"
    }
}
