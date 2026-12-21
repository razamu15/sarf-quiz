// The list of what a student has covered while they tick it: its rows, its sections, and the coverage it would save.

import SarfCore
import SarfQuiz

/// A coverage being ticked. Every tick changes the coverage itself, so whatever the list
/// has no row for stays as it was: the derived nouns, a verb type held back.
///
///     CoverageList(startingAt: .intermediate, playableTypes: types)
///     list.toggle(CoverageListChart.command)       // the command is covered too
///     list.coverage               // what Start saves
///
/// Used by: StartingPointModel (holds the one on screen), the list's views;
/// CoverageListTests.
struct CoverageList: Equatable {
    let purpose: CoverageListPurpose
    private(set) var coverage: Coverage
    /// The sections whose rows show.
    private(set) var openSections: Set<CoverageListSection>
    /// The engine types that can be drilled now, which decide the kinds of verb offered.
    let playableTypes: [VerbType]
    /// Whether the list opened on the common verbs, so unticking every kind goes back to them.
    private let openedOnCommonVerbs: Bool

    /// A list filled with a level's starting point.
    ///
    /// Used by: StartingPointModel's Continue and I've covered more.
    init(startingAt level: StudentLevel, playableTypes: [VerbType]) {
        self.init(purpose: .startingPoint(level), coverage: .startingPoint(for: level), playableTypes: playableTypes)
    }

    /// A list filled with what is saved.
    ///
    /// Used by: StartingPointModel's init, opened from the app.
    init(changing coverage: Coverage, playableTypes: [VerbType]) {
        self.init(purpose: .savedCoverage, coverage: coverage, playableTypes: playableTypes)
    }

    private init(purpose: CoverageListPurpose, coverage: Coverage, playableTypes: [VerbType]) {
        self.purpose = purpose
        self.coverage = coverage
        self.playableTypes = playableTypes
        openSections = purpose.shape.firstOpenSections
        openedOnCommonVerbs = coverage.verbs == .commonVerbs
    }

    // MARK: Its rows

    /// The tables on the beginner's two cards.
    static let firstTables: [CoveredTable] = [.past, .present]

    /// The kinds of verb with a row: Hamzated only once it can be drilled.
    var families: [VerbTypeFamily] { VerbTypeFamily.offered(playableTypes: playableTypes) }

    func isTicked(_ chart: CoverageListChart) -> Bool {
        coverage.tables.isSuperset(of: chart.tables)
    }

    func isTicked(_ family: VerbTypeFamily) -> Bool {
        coverage.covers(family, playableTypes: playableTypes)
    }

    func isTicked(_ form: VerbForm) -> Bool {
        coverage.forms.contains(form)
    }

    /// The groups covered of a family that is not covered whole, as after adding only the
    /// hollow verbs; empty for a family covered whole or not at all.
    ///
    /// Used by: StartingPointWording.detail(of:in:).
    func groupsCoveredInPart(of family: VerbTypeFamily) -> [VerbTypeGroup] {
        isTicked(family) ? [] : family.groups.filter(coverage.covers)
    }

    /// Whether the student is on the common verbs, which are no whole kind of verb.
    var isOnCommonVerbs: Bool { coverage.verbs == .commonVerbs }

    /// Whether every row of a section is ticked.
    ///
    /// Used by: toggleAll(_:), the sections' All ticks.
    func isAllTicked(_ section: CoverageListSection) -> Bool {
        switch section {
        case .charts:      CoverageListChart.allCases.allSatisfy(isTicked)
        case .kindsOfVerb: families.allSatisfy(isTicked)
        case .forms:       VerbForm.offeredForms.allSatisfy(isTicked)
        }
    }

    // MARK: Ticking

    /// Used by: the beginner's two cards.
    mutating func toggle(_ table: CoveredTable) {
        if coverage.tables.contains(table) { coverage.uncover(table) } else { coverage.cover(table) }
    }

    /// Ticks or unticks every table of a row. A row half covered is ticked. A fixed row does
    /// not change.
    ///
    /// Used by: the Charts section, toggleAll(_:).
    mutating func toggle(_ chart: CoverageListChart) {
        guard !purpose.shape.fixedCharts.contains(chart) else { return }
        let wasTicked = isTicked(chart)
        for table in chart.tables {
            if wasTicked { coverage.uncover(table) } else { coverage.cover(table) }
        }
    }

    /// Used by: the Kinds of verb section, toggleAll(_:).
    mutating func toggle(_ family: VerbTypeFamily) {
        if isTicked(family) { coverage.uncover(family) } else { coverage.cover(family) }
        goBackToCommonVerbsIfNoneIsLeft()
    }

    /// Used by: the Forms section, toggleAll(_:).
    mutating func toggle(_ form: VerbForm) {
        if isTicked(form) { coverage.uncover(form) } else { coverage.cover(form) }
    }

    /// Unticks every row of a section when all are ticked, and ticks the rest otherwise.
    ///
    /// Used by: the sections' All ticks.
    mutating func toggleAll(_ section: CoverageListSection) {
        let wasAllTicked = isAllTicked(section)
        switch section {
        case .charts:
            for chart in CoverageListChart.allCases where isTicked(chart) == wasAllTicked { toggle(chart) }
        case .kindsOfVerb:
            for family in families where isTicked(family) == wasAllTicked { toggle(family) }
        case .forms:
            for form in VerbForm.offeredForms where isTicked(form) == wasAllTicked { toggle(form) }
        }
    }

    /// Shows or hides a section's rows.
    ///
    /// Used by: the sections' chevrons, Customize, the Forms row.
    mutating func toggleOpen(_ section: CoverageListSection) {
        openSections.formSymmetricDifference([section])
    }

    // CHOICE: a student on the common verbs who ticks Sound and unticks it is back where
    // they were, not left with no verbs. The common verbs are Form I verbs, so not once
    // another form is ticked.
    private mutating func goBackToCommonVerbsIfNoneIsLeft() {
        guard openedOnCommonVerbs, coverage.verbs == .verbTypes([]), coverage.forms == [.i] else { return }
        coverage = Coverage(tables: coverage.tables, verbs: .commonVerbs, forms: coverage.forms)
    }

    // MARK: Saving it

    /// What must be ticked before a quiz could ask anything; nil once one could.
    ///
    /// Used by: the list's button and the line over it, StartingPointModel.finish().
    var gap: CoverageListGap? {
        guard coverage.asksNothing(playableTypes: playableTypes) else { return nil }
        if coverage.tables.isEmpty { return .chart }
        if coverage.forms.isEmpty { return .form }
        return .kindOfVerb
    }
}
