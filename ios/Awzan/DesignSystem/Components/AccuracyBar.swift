// One bar of a breakdown: what it is, how much of it was right, and the words for both.

/// What one accuracy bar says, already worded by the screen: `Form VII` with its Arabic,
/// a fraction for the track, `39%` beside it and `12 of 31` under the label.
///
///     AccuracyBar(id: "form-7", label: "Form VII", arabic: "اِسْتَفْعَلَ", fraction: 0.39,
///                 percentText: "39%", detail: "12 of 31")
///
/// CHOICE: it carries an `id` the screen owns, so a tap on a bar says which one without the
/// component guessing from its position or its words.
///
/// Used by: AccuracyBarRow and AccuracyBarGroup, which draw it; the gallery's
/// StatsComponentsBench; and AccuracyBarTests.
public struct AccuracyBar: Identifiable, Equatable, Sendable {
    /// The screen's key for this bar.
    public let id: String
    /// The English name: `Form`, `Voice`.
    public let label: String
    /// An Arabic word after it, if it has one: `فَعَّلَ`.
    public let arabic: String?
    /// How much of the track is filled, from 0 to 1.
    public let fraction: Double
    /// The percentage as shown: `39%`.
    public let percentText: String
    /// A muted line under the label: `12 of 31`.
    public let detail: String?

    /// - Parameter fraction: from 0 to 1. Anything else stops the app: a share outside it
    ///   is a bug in whatever counted it.
    public init(id: String, label: String, arabic: String? = nil, fraction: Double,
                percentText: String, detail: String? = nil) {
        precondition((0...1).contains(fraction), "A bar's fraction is 0 to 1, not \(fraction)")
        self.id = id
        self.label = label
        self.arabic = arabic
        self.fraction = fraction
        self.percentText = percentText
        self.detail = detail
    }

    /// The label as a screen reader says it: `Form VII اِسْتَفْعَلَ`.
    ///
    /// Used by: AccuracyBarRow's accessibility label.
    var spokenLabel: String {
        [label, arabic].compactMap { $0 }.joined(separator: " ")
    }
}
