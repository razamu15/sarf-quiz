// The words of the sheet of what is not covered yet, apart from the views so they can be tested without drawing anything.

import SarfCore
import SarfQuiz

/// The sheet's own words. The names of the tables, the kinds of verb and the forms are the glossary's.
///
/// Used by: NotCoveredYetSheet, NotCoveredYetCard, NotCoveredYetRestRow; NotCoveredYetWordingTests.
enum NotCoveredYetWording {
    /// Takes the sheet down.
    static let done = "Done"
    static let add = "Add"
    static let line = "Add one when you’ve been taught it. It joins your quizzes straight away."
    static let seeWholeList = "See the whole list"
    /// The row's state and what a tap does, for a screen reader.
    static let disclosure = DisclosureWords(expanded: "Expanded", collapsed: "Collapsed",
                                            hint: "Shows or hides the rest")

    static func title(_ topic: NotCoveredYetTopic) -> String {
        switch topic {
        case .tables: return "Not covered yet · tables"
        case .verbs:  return "Not covered yet · verbs"
        }
    }

    /// The one line when nothing is left to add.
    static func nothingLeft(_ topic: NotCoveredYetTopic) -> String {
        switch topic {
        case .tables: return "Nothing left to add. You’ve covered every table."
        case .verbs:  return "Nothing left to add. You’ve covered every kind of verb and every form."
        }
    }

    /// The name on an item's card.
    ///
    ///     table(.present)   The present
    ///     form(.ii)         Form II
    ///
    /// Used by: NotCoveredYetCard, added(_:).
    static func name(_ item: NotCoveredYetItem) -> String {
        switch item {
        case .table(let table):         return table.term.english
        case .allSoundVerbs:            return "All sound verbs"
        case .verbTypeGroup(let group): return group.term.english
        case .form(let form):           return form.name
        }
    }

    /// What a screen reader hears once an item is added: `Added: The present`.
    static func added(_ item: NotCoveredYetItem) -> String {
        "Added: \(name(item))"
    }

    /// The row naming how many more there are. Kinds of verb and forms are counted apart.
    ///
    ///     5 tables              5 more tables
    ///     4 kinds and 8 forms   4 more kinds of verb and 8 forms
    ///     7 forms               7 more forms
    ///
    /// Used by: NotCoveredYetRestRow, for the items behind it.
    static func more(_ rest: [NotCoveredYetItem]) -> String {
        var tables = 0, kinds = 0, forms = 0
        for item in rest {
            switch item {
            case .table:                         tables += 1
            case .allSoundVerbs, .verbTypeGroup: kinds += 1
            case .form:                          forms += 1
            }
        }
        if tables > 0 { return "\(tables) more \(tables == 1 ? "table" : "tables")" }
        let formsCount = "\(forms) \(forms == 1 ? "form" : "forms")"
        guard kinds > 0 else { return "\(forms) more \(forms == 1 ? "form" : "forms")" }
        let kindsCount = "\(kinds) more \(kinds == 1 ? "kind" : "kinds") of verb"
        return forms == 0 ? kindsCount : "\(kindsCount) and \(formsCount)"
    }

    /// The line under it.
    static func tapLine(isUnfolded: Bool) -> String {
        isUnfolded ? "Tap to hide them" : "Tap to see them"
    }
}
