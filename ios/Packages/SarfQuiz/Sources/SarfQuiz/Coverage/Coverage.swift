// What a student has covered in ṣarf: which tables, which verbs and which forms, and how it changes.

import SarfCore

/// What a student has covered. Every screen offers and asks only this. A student who was
/// never asked has no `Coverage` at all, which is not the same as one that covers everything.
///
///     tables   past, present
///     verbs    verbTypes(salim, mudaaf)
///     forms    I
///
/// Used by: the app's CoverageStore (saves the one), the coverage lists, Home, Practice, the
/// sheet of what is not covered yet; CoverageTests, CoverageChoicesTests.
public struct Coverage: Hashable, Sendable {
    public private(set) var tables: Set<CoveredTable>
    public private(set) var verbs: CoveredVerbs
    public private(set) var forms: Set<VerbForm>

    public init(tables: Set<CoveredTable>, verbs: CoveredVerbs, forms: Set<VerbForm>) {
        self.tables = tables
        self.verbs = verbs
        self.forms = forms
    }

    /// What a student who picks this level starts with.
    ///
    ///     beginner       past · common verbs · I
    ///     intermediate   past, present, manṣūb and majzūm · sālim, muḍāʿaf · I
    ///     advanced       every table · every verb type · every offered form
    ///
    /// Used by: the level question, to fill in the list that follows it; CoverageTests.
    public static func startingPoint(for level: StudentLevel) -> Coverage {
        switch level {
        case .beginner:
            return Coverage(tables: [.past], verbs: .commonVerbs, forms: [.i])
        case .intermediate:
            return Coverage(tables: [.past, .present, .mansubAndMajzum], verbs: .verbTypes([.salim, .mudaaf]),
                            forms: [.i])
        case .advanced:
            return Coverage(tables: Set(CoveredTable.allCases), verbs: .verbTypes(Set(VerbType.allCases)),
                            forms: Set(VerbForm.offeredForms))
        }
    }

    // MARK: Changing it

    /// Used by: the coverage lists' ticks, the sheet's Add.
    public mutating func cover(_ table: CoveredTable) { tables.insert(table) }

    /// Used by: the coverage lists' ticks.
    public mutating func uncover(_ table: CoveredTable) { tables.remove(table) }

    /// Adds every engine type of a group. On the common verbs it moves to all sound verbs
    /// and this group.
    ///
    ///     commonVerbs, cover(.mudaaf)   →   verbTypes(salim, mudaaf)
    ///     commonVerbs, cover(.salim)    →   verbTypes(salim)
    ///
    /// Used by: cover(_: VerbTypeFamily), the sheet's Add.
    public mutating func cover(_ group: VerbTypeGroup) {
        switch verbs {
        case .commonVerbs:          verbs = .verbTypes(Set(group.verbTypes).union([.salim]))
        case .verbTypes(let types): verbs = .verbTypes(types.union(group.verbTypes))
        }
    }

    /// Takes out every engine type of a group. The common verbs hold no whole group, so
    /// there it changes nothing.
    ///
    /// Used by: uncover(_: VerbTypeFamily), the coverage lists' ticks.
    public mutating func uncover(_ group: VerbTypeGroup) {
        switch verbs {
        case .commonVerbs:          break
        case .verbTypes(let types): verbs = .verbTypes(types.subtracting(group.verbTypes))
        }
    }

    /// Adds every group of a family: Weak adds mithāl, ajwaf, nāqiṣ and lafīf.
    ///
    /// Used by: the coverage lists' ticks.
    public mutating func cover(_ family: VerbTypeFamily) {
        for group in family.groups { cover(group) }
    }

    /// Takes out every group of a family.
    ///
    /// Used by: the coverage lists' ticks.
    public mutating func uncover(_ family: VerbTypeFamily) {
        for group in family.groups { uncover(group) }
    }

    /// Adds a form. The common verbs are Form I verbs, so a form new to them moves to all
    /// sound verbs.
    ///
    ///     commonVerbs · I, cover(.ii)   →   verbTypes(salim) · I, II
    ///
    /// Used by: the coverage lists' ticks, the sheet's Add.
    public mutating func cover(_ form: VerbForm) {
        guard forms.insert(form).inserted else { return }
        switch verbs {
        case .commonVerbs: verbs = .verbTypes([.salim])
        case .verbTypes:   break
        }
    }

    /// Used by: the coverage lists' ticks.
    public mutating func uncover(_ form: VerbForm) { forms.remove(form) }

    // MARK: What is covered

    /// The tables covered, in teaching order.
    ///
    /// Used by: Home's card, Practice's Which charts card.
    public var tablesInOrder: [CoveredTable] {
        CoveredTable.allCases.filter { tables.contains($0) }
    }

    /// Whether every type of a group is covered. The common verbs are only some of the
    /// sound verbs, so they cover no group.
    ///
    /// Used by: covers(_: VerbTypeFamily), groupsNotCovered(playableTypes:).
    public func covers(_ group: VerbTypeGroup) -> Bool {
        switch verbs {
        case .commonVerbs:          return false
        case .verbTypes(let types): return types.isSuperset(of: group.verbTypes)
        }
    }

    /// Whether every group of a family that has a playable type is covered.
    ///
    ///     weak, with lafīf held back   mithāl, ajwaf and nāqiṣ are enough
    ///
    /// Used by: the coverage lists' ticks, Home's line naming the verbs.
    public func covers(_ family: VerbTypeFamily, playableTypes: [VerbType]) -> Bool {
        let offered = Self.offeredGroups(playableTypes: playableTypes).filter { family.groups.contains($0) }
        return !offered.isEmpty && offered.allSatisfy(covers)
    }

    /// Whether nothing on offer is left to cover: every table, every playable type and
    /// every offered form.
    ///
    /// Used by: Home and Practice, which then show what they show a student who was never
    /// asked; PlanDraft.follow(_:after:playableTypes:).
    public func coversEverything(playableTypes: [VerbType]) -> Bool {
        tablesNotCovered.isEmpty && groupsNotCovered(playableTypes: playableTypes).isEmpty && formsNotCovered.isEmpty
    }

    /// Whether a quiz could ask nothing: no table, no playable verb or no form.
    ///
    /// Used by: the coverage lists, which then hold their Start back.
    public func asksNothing(playableTypes: [VerbType]) -> Bool {
        tables.isEmpty || forms.isEmpty || choices.verbTypes.isDisjoint(with: playableTypes)
    }

    // MARK: What is not covered yet

    /// The tables not covered yet, in teaching order: the first is the next to add.
    ///
    /// Used by: Practice's closed line, Home's line, the sheet of tables to add.
    public var tablesNotCovered: [CoveredTable] {
        CoveredTable.allCases.filter { !tables.contains($0) }
    }

    /// The groups with a playable type that are not covered yet. On the common verbs that
    /// is all of them, sālim first: the rest of the sound verbs.
    ///
    /// Used by: Practice's closed line, the sheet of verbs to add.
    public func groupsNotCovered(playableTypes: [VerbType]) -> [VerbTypeGroup] {
        Self.offeredGroups(playableTypes: playableTypes).filter { !covers($0) }
    }

    /// The offered forms not covered yet, in order.
    ///
    /// Used by: Practice's closed line, the sheet of verbs to add.
    public var formsNotCovered: [VerbForm] {
        VerbForm.offeredForms.filter { !forms.contains($0) }
    }

    /// The groups with at least one playable type, in the order they are taught.
    ///
    /// Used by: covers(_:playableTypes:), groupsNotCovered(playableTypes:).
    private static func offeredGroups(playableTypes: [VerbType]) -> [VerbTypeGroup] {
        VerbTypeFamily.allCases.flatMap(\.groups).filter { group in
            group.verbTypes.contains { playableTypes.contains($0) }
        }
    }
}

// Each set is saved as a list in the order of its cases, so the same coverage is always the
// same bytes. A name this version doesn't know is an error: nothing is dropped in silence.
extension Coverage: Codable {
    private enum CodingKeys: String, CodingKey {
        case tables, verbs, forms
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        tables = Set(try container.decode([CoveredTable].self, forKey: .tables))
        verbs = try container.decode(CoveredVerbs.self, forKey: .verbs)
        forms = Set(try container.decode([VerbForm].self, forKey: .forms))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(tablesInOrder, forKey: .tables)
        try container.encode(verbs, forKey: .verbs)
        try container.encode(VerbForm.allCases.filter { forms.contains($0) }, forKey: .forms)
    }
}
