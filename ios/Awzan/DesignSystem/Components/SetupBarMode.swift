// The setup bar's two layouts: the count on Start, or the line saying what the setup asks.

/// Which layout the setup bar draws. A setting picks it.
///
///     .countOnStart       [ 5 | 15 | ∞ ]   [ Start · ≈ 1,400 words ]
///     .asksLine(line)     ≈ 1,400 words · Form · Tense · Doer · 2 not asked     ⌃
///                         [ 5 | 15 | ∞ ]   [ Start ]
///
/// Used by: SetupBar; PracticeSetupBarSection, which picks one from the setting; the
/// gallery's PracticeHomeBench; SetupBarTests.
public enum SetupBarMode {
    /// One row, the count as Start's second line. A setup that gives no question says
    /// why above the row, and Start shows no count.
    case countOnStart
    /// The line with the count and what the setup asks above the row, opening to each
    /// kind and why some are not asked. Start is one label.
    case asksLine(SetupBarAsksLine)

    /// The count Start carries as its second line: with the count on Start, while the
    /// setup can start. Nil otherwise, so the count is never shown twice.
    ///
    ///     countOnStart, asking      ≈ 1,400 words
    ///     countOnStart, nothing     nil
    ///     asksLine                  nil
    ///
    /// Used by: SetupBar's Start; SetupBarTests.
    func startCount(count: String, countLabel: String, asks: SetupBarAsks) -> String? {
        guard case .countOnStart = self, asks.canStart else { return nil }
        return "\(count) \(countLabel)"
    }

    /// The line above the row saying why Start is off, with the count on Start. The
    /// asks line says it in its own place.
    ///
    ///     countOnStart, nothing("Nothing — widen the selection")   Nothing — widen the selection
    ///     countOnStart, asking                                      nil
    ///
    /// Used by: SetupBar; SetupBarTests.
    func reasonAboveTheRow(asks: SetupBarAsks) -> String? {
        guard case .countOnStart = self, case .nothing(let line) = asks else { return nil }
        return line
    }
}
