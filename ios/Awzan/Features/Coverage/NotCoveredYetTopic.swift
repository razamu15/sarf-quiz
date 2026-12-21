// Which list of topics the sheet of what is not covered yet shows: the tables, or the verbs.

/// What the sheet lists: the tables not covered yet, or the kinds of verb and the forms.
///
/// Used by: NotCoveredYetSheet, Practice's closed lines and Home's Add, which open it.
enum NotCoveredYetTopic: String, Identifiable, Sendable {
    case tables
    case verbs

    var id: Self { self }
}
