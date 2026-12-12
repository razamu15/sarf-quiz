// What the table peek rises over: a whole screen it dims, or an Explain card that has dimmed it already.

import CoreGraphics

/// What is behind the peek as it rises.
///
/// Used by: FullTablePeek.
public enum FullTablePeekGround {
    /// The quiz, Results or a saved question, which the peek dims.
    case screen
    /// An Explain card over the dimmed quiz. The peek dims nothing more, keeps room for the
    /// card's strip where both fit, and says what size the card should be.
    ///
    /// - `stripHeight`: the strip's height; nil until it is measured, and the peek waits for it.
    /// - `resize`: shrinks the card as the panel rises and grows it as the panel goes.
    case whyCard(stripHeight: CGFloat?, resize: (WhyCardSize) -> Void)
}
