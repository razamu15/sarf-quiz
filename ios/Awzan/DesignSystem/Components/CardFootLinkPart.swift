// One piece of the line at the foot of a card: plain, strong, a dot between two, or the words of the action.

/// A piece of a CardFootLink's line, in the order it is read. The link puts the spaces between.
///
///     [.strong("1 of 7 tables"), .plain("covered"), .dot, .action("Add")]
///     1 of 7 tables covered · Add ›
///
/// Used by: CardFootLink, HomeWording (Home's two lines), the gallery's TopicsStartCardBench.
public enum CardFootLinkPart: Hashable, Sendable {
    case plain(String)
    case strong(String)
    /// A middle dot between two halves of the line.
    case dot
    /// What a tap does, in gold.
    case action(String)
}
