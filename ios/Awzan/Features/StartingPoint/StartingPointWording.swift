// The words the level question and the coverage list write, kept apart from the views so they can be tested without drawing anything.

import SarfCore
import SarfQuiz

/// The coverage questions' own words. The tables, the kinds of verb and the levels take
/// their names from the glossary.
///
/// Used by: the starting point screen and its sections, More's What you've covered row;
/// StartingPointWordingTests.
enum StartingPointWording {
    // MARK: The level question

    static let levelTitle = "Where are you in ṣarf?"
    static let canChangeLater = "You can change this later."
    static let continueButton = "Continue"

    /// What a student of each level would say.
    ///
    /// Used by: the level cards.
    static func sentence(for level: StudentLevel) -> String {
        switch level {
        case .beginner:     "I’m new to ṣarf, or still learning my first verb tables."
        case .intermediate: "I know the past and present tables, and I’m working through the rest."
        case .advanced:     "I know the tables. I want to practise weak verbs and the mazīd fīhi forms."
        }
    }

    // MARK: The list

    static let listTitle = "What have you covered?"
    static let listLine = "You’re only asked what is picked here."
    static let start = "Start"
    static let done = "Done"
    static let back = "Back"
    static let coveredMore = "I’ve covered more"
    static let differentStartingPoint = "Choose a different starting point"

    /// The list's one button.
    ///
    /// Used by: the coverage list.
    static func button(for purpose: CoverageListPurpose) -> String {
        switch purpose {
        case .startingPoint: start
        case .savedCoverage: done
        }
    }

    /// The line over the button while it is off.
    ///
    /// Used by: the coverage list.
    static func line(for gap: CoverageListGap) -> String {
        switch gap {
        case .chart:      "Pick at least one chart."
        case .kindOfVerb: "Pick at least one kind of verb."
        case .form:       "Pick at least one form."
        }
    }

    static let verbsCard = "Verbs"
    static let commonVerbs = "Common verbs"
    static let included = "Included"
    static let all = "All"
    static let customize = "Customize"

    static func title(of section: CoverageListSection) -> String {
        switch section {
        case .charts:      "Charts"
        case .kindsOfVerb: "Kinds of verb"
        case .forms:       "Forms"
        }
    }

    /// What a screen reader hears for a section that folds.
    static let foldWords = DisclosureWords(expanded: "Expanded", collapsed: "Collapsed",
                                           hint: "Shows or hides the rows")

    // MARK: Its rows

    static func name(of chart: CoverageListChart) -> String {
        switch chart {
        case .past:    CoveredTable.past.term.english
        case .present: CoveredTable.present.term.english
        case .command: CoveredTable.command.term.english
        case .passive: "The passive"
        }
    }

    /// The small line under a chart's name. A row of two tables with only one covered says
    /// which one.
    ///
    ///     present, both covered or neither   with iʿrāb
    ///     present, its marfūʿ alone          marfūʿ only
    ///
    /// Used by: the Charts section, summary(of: .charts, in:).
    static func detail(of chart: CoverageListChart, in list: CoverageList) -> String? {
        let tables = list.coverage.tables
        switch chart {
        case .past, .command:
            return nil
        case .present:
            switch (tables.contains(.present), tables.contains(.mansubAndMajzum)) {
            case (true, false):                return "marfūʿ only"
            case (false, true):                return "manṣūb and majzūm only"
            case (true, true), (false, false): return "with iʿrāb"
            }
        case .passive:
            switch (tables.contains(.passivePast), tables.contains(.passivePresent)) {
            case (true, false):                return "past only"
            case (false, true):                return "present only"
            case (true, true), (false, false): return nil
            }
        }
    }

    /// The small line under a kind of verb that is covered in part: `Hollow only`.
    ///
    /// Used by: the Kinds of verb section, summary(of: .kindsOfVerb, in:).
    static func detail(of family: VerbTypeFamily, in list: CoverageList) -> String? {
        let groups = list.groupsCoveredInPart(of: family)
        return groups.isEmpty ? nil : groups.map(\.term.english).joined(separator: ", ") + " only"
    }

    // MARK: A folded section

    static let nonePicked = "None picked"

    /// The one line a folded section shows in its rows' place: what is ticked in it.
    ///
    ///     charts         Past · Present · Command · Passive
    ///     kindsOfVerb    Sound · Weak (Hollow only)
    ///     forms          I · II · X
    ///
    /// Used by: the list's three sections.
    static func summary(of section: CoverageListSection, in list: CoverageList) -> String {
        let picked: [String]
        switch section {
        case .charts:
            picked = CoverageListChart.allCases.compactMap { chart in
                if list.isTicked(chart) { return shortName(of: chart) }
                guard !list.coverage.tables.isDisjoint(with: chart.tables) else { return nil }
                return detail(of: chart, in: list).map { "\(shortName(of: chart)) (\($0))" }
            }
        case .kindsOfVerb:
            picked = (list.isOnCommonVerbs ? [commonVerbs] : []) + list.families.compactMap { family in
                if list.isTicked(family) { return family.term.english }
                return detail(of: family, in: list).map { "\(family.term.english) (\($0))" }
            }
        case .forms:
            picked = VerbForm.offeredForms.filter { list.isTicked($0) }.map(\.term.english)
        }
        return picked.isEmpty ? nonePicked : picked.joined(separator: " · ")
    }

    /// The value on the lone Forms row: `Form I`, or the numerals of several.
    ///
    ///     I        Form I
    ///     I, II    I · II
    ///
    /// Used by: the Forms section, folded with no heading.
    static func formsValue(in list: CoverageList) -> String {
        let forms = VerbForm.offeredForms.filter { list.isTicked($0) }
        if let form = forms.first, forms.count == 1 { return form.name }
        return summary(of: .forms, in: list)
    }

    private static func shortName(of chart: CoverageListChart) -> String {
        switch chart {
        case .past:    "Past"
        case .present: "Present"
        case .command: "Command"
        case .passive: "Passive"
        }
    }

    // MARK: More's row

    static let moreRow = "What you’ve covered"
    static let moreSubtitle = "The charts, verbs and forms you’re asked"
}
