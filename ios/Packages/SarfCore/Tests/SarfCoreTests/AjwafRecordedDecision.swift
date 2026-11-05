// The ajwaf cells docs/KNOWN_CONJUGATION_ERRORS.md records as decisions: words that differ from libqutrub on purpose.

@testable import SarfCore

/// A recorded decision the ajwaf engine reproduces. None of these is a bug to
/// fix: each is reopened in docs/KNOWN_CONJUGATION_ERRORS.md, or left alone.
///
///     pureKasra     خِفْتُ بِعْتُ     not خُفْتُ
///     fathaAynAmr   نَمْ نَلْ         not نِمْ نِلْ
///     mergedTaa     مُتُّ بِتُّ       not مُتْتُ بِتْتُ
///
/// Used by: AjwafChartAuditTests (to mark the cells), AjwafEngineTests (to count
/// them against the doc).
enum AjwafRecordedDecision: String, CaseIterable {
    /// The majhūl māḍī takes a pure kasra, where libqutrub writes the ishmām's ḍamma.
    case pureKasra
    /// The command of a fatḥa-ʿayn verb keeps its fatḥa, as its majzūm does.
    case fathaAynAmr
    /// A lām that meets a suffix opening with the same letter merges with it.
    case mergedTaa

    /// What the audit writes after a cell.
    var tag: String { "[\(rawValue)]" }

    /// The roots and forms the doc's merge table names.
    static let mergedTaaForms: [String: Set<VerbForm>] = ["موت": [.i, .iv, .vi, .x], "بيت": [.i, .iv]]

    /// The past slots whose ending opens with a tāʾ (تَ تُمَا تُم تِ تُنَّ تُ).
    static let taaSlots: Set<PronounSlot> = [.p2ms, .p2md, .p2mp, .p2fs, .p2fd, .p2fp, .p1s]

    /// The decision a cell falls under, or nil for a cell the doc doesn't name.
    ///
    /// Used by: AjwafChartAuditTests, AjwafEngineTests.
    static func of(_ root: Root, _ form: VerbForm, _ shape: ChartShape, _ slot: PronounSlot) -> AjwafRecordedDecision? {
        // CHOICE: the whole Form I majhūl past, since the doc names the chart, not
        // only the mutaḥarrik slots of its two examples.
        if form == .i && shape.tense == .madi && shape.voice == .majhul { return .pureKasra }
        if form == .i && root.bab(for: .i) == .aa && shape.tense == .amr && [.p2ms, .p2fp].contains(slot) {
            return .fathaAynAmr
        }
        if mergedTaaForms[root.key]?.contains(form) == true && shape.tense == .madi && taaSlots.contains(slot) {
            return .mergedTaa
        }
        return nil
    }
}
