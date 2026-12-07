// Where one of Home's rows under Quick practice leads.

/// A place Home's rows lead to, in the order the rows show them.
///
///     practice   Build your own quiz    the Practice tab
///     tables     Look up a verb         the Tables tab
///     stats      See my weak spots      the Stats page, pushed over Home
///
/// Used by: HomeModel.destinations (which rows show), AppModel.go(to:) (where each
/// lands), the Home destinations section, HomeWording (each row's title).
enum HomeDestination: CaseIterable, Hashable, Sendable {
    case practice
    case tables
    case stats
}
