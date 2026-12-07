// Whether a disclosure card can be used, and if not, the one line saying why.

/// A card's availability: usable, or unavailable for a stated reason. An unavailable
/// card stays where it is, drawn muted and unable to open, and keeps its answer.
///
///     .available
///     .unavailable(reason: "Charts do not apply to derived nouns.")
///
/// CHOICE: a card that is unavailable always carries its reason, so it is never
/// switched off with no word on why.
///
/// Used by: DisclosureCard; PracticeCard, for the charts card; DisclosureCardTests.
public enum DisclosureAvailability: Equatable, Sendable {
    case available
    case unavailable(reason: String)

    /// Whether the card opens and takes taps.
    ///
    /// Used by: DisclosureCard.
    public var isAvailable: Bool {
        switch self {
        case .available:   true
        case .unavailable: false
        }
    }

    /// The line saying why the card is off; nil while it is available.
    ///
    /// Used by: DisclosureCard, in the place of the card's line.
    public var reason: String? {
        switch self {
        case .available:                  nil
        case .unavailable(let reason):    reason
        }
    }
}
