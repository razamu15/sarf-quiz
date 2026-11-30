// What the setup bar's one collapsed line says, and the words its expand and collapse state is read in.

/// The bar's collapsed first line, as words: the count and the live kinds, or the one
/// line that says why Start is off. Pure, so a test reads it without drawing the bar.
///
///     asking(countPhrase: "≈ 1,400 words", kinds: [Form, Who the doer can be (Doer)], notAsked: "2 not asked")
///         line        ≈ 1,400 words · Form · Doer
///         noteText    · 2 not asked
///         spoken      This setup asks: ≈ 1,400 words, Form, Who the doer can be, 2 not asked
///     blocked(line: "Nothing — widen the selection")
///         line        Nothing — widen the selection
///
/// CHOICE: a blocked setup shows its line alone, with no count and no not-asked note:
/// the line is why Start is off, and expanding the bar lists every reason.
///
/// Used by: SetupBar, for the collapsed line, its note and its spoken label;
/// SetupBarSummaryTests.
enum SetupBarSummary: Equatable {
    /// A setup that asks something: the count with its unit, the live kinds, and the
    /// note for the kinds not asked (nil when none is). The printed line joins the
    /// kinds' short labels; the spoken one reads their full labels.
    case asking(countPhrase: String, kinds: [SetupBarAsks.Kind], notAsked: String?)
    /// A setup that cannot start: the line printed alone.
    case blocked(line: String)

    static let separator = " · "

    /// - Parameters:
    ///   - count: the count as the screen words it: `≈ 1,400`.
    ///   - countLabel: the words after it: `words`.
    ///   - asks: the live kinds, or the line printed when there are none.
    ///   - notAsked: the screen's note for the retired kinds (`2 not asked`), nil when
    ///     none is retired.
    init(count: String, countLabel: String, asks: SetupBarAsks, notAsked: String?) {
        switch asks {
        case .liveKinds(let kinds):
            self = .asking(countPhrase: "\(count) \(countLabel)", kinds: kinds, notAsked: notAsked)
        case .nothing(let line):
            self = .blocked(line: line)
        }
    }

    /// The text that truncates when the line is too long: the count, then the kinds.
    var line: String {
        switch self {
        case .asking(let countPhrase, _, _): countPhrase + (kindsPhrase ?? "")
        case .blocked(let line): line
        }
    }

    /// The count and its unit, drawn heavier than the kinds. Nil for a blocked line.
    var countPhrase: String? {
        switch self {
        case .asking(let countPhrase, _, _): countPhrase
        case .blocked: nil
        }
    }

    /// The kinds' short labels with their leading separator, drawn lighter than the
    /// count: ` · Form · Doer`. Nil for a blocked line.
    var kindsPhrase: String? {
        switch self {
        case .asking(_, let kinds, _): Self.separator + kinds.map(\.shortLabel).joined(separator: Self.separator)
        case .blocked: nil
        }
    }

    /// The note after the line, which never truncates: `· 2 not asked`. Nil when
    /// nothing is retired, and for a blocked setup.
    var noteText: String? {
        switch self {
        case .asking(_, _, let notAsked?): "·" + " " + notAsked
        case .asking(_, _, nil), .blocked: nil
        }
    }

    /// What a screen reader says for the line, with commas where the eye sees dots.
    ///
    ///     This setup asks: ≈ 1,400 words, Form, Who the doer can be, 2 not asked
    ///
    /// Used by: SetupBar's first-line button.
    func spoken(heading: String) -> String {
        switch self {
        case .asking(let countPhrase, let kinds, let notAsked):
            let parts = [countPhrase] + kinds.map(\.label) + [notAsked].compactMap { $0 }
            return heading + ": " + parts.joined(separator: ", ")
        case .blocked(let line):
            return line
        }
    }
}

/// The words a screen reader hears for the first line's open and closed state.
///
///     SetupBarDisclosureWords(expanded: "Expanded", collapsed: "Collapsed",
///                             hint: "Shows or hides each kind and why some are not asked")
///
/// Used by: SetupBar, for the first-line button's value and hint; PracticeSetupBarSection,
/// which passes Practice's words; the gallery's PracticeHomeBench.
public struct SetupBarDisclosureWords: Equatable, Sendable {
    public let expanded: String
    public let collapsed: String
    public let hint: String

    public init(expanded: String, collapsed: String, hint: String) {
        self.expanded = expanded
        self.collapsed = collapsed
        self.hint = hint
    }
}
