// The seven tables a student covers one by one, in the order they are taught, and the chart choices each adds.

import SarfCore

/// A table a student is taught, in teaching order.
///
///     past              كَتَبَ
///     present           يَكْتُبُ
///     mansubAndMajzum   يَكْتُبَ  يَكْتُبْ
///     command           اُكْتُبْ
///     passivePast       كُتِبَ
///     passivePresent    يُكْتَبُ
///     derivedNouns      كَاتِب
///
/// The raw values are stored: never rename one.
///
/// Used by: Coverage.tables, CoverageExamples (three words of each), the coverage lists,
/// Home's card, the sheet of what is not covered yet; CoverageTests.
public enum CoveredTable: String, CaseIterable, Codable, Sendable {
    case past, present, mansubAndMajzum, command, passivePast, passivePresent, derivedNouns

    /// The chart choices this table adds to a quiz. Nil for the derived nouns, which sit in
    /// no chart: they offer the derived-noun quiz instead.
    ///
    ///     past          māḍī · maʿrūf
    ///     command       amr, which has no voice to choose
    ///
    /// Used by: Coverage.choices, PlanDraft.follow(_:after:playableTypes:), Home's and Practice's
    /// cards, to tell the tables that are charts; CoverageChoicesTests.
    public var chartChoices: CoveredTableChartChoices? {
        switch self {
        case .past:            return CoveredTableChartChoices(tense: .madi, voice: .malum, moods: [])
        case .present:         return CoveredTableChartChoices(tense: .mudari, voice: .malum, moods: [.raf])
        case .mansubAndMajzum: return CoveredTableChartChoices(tense: .mudari, voice: .malum, moods: [.nasb, .jazm])
        case .command:         return CoveredTableChartChoices(tense: .amr, voice: nil, moods: [])
        case .passivePast:     return CoveredTableChartChoices(tense: .madi, voice: .majhul, moods: [])
        case .passivePresent:  return CoveredTableChartChoices(tense: .mudari, voice: .majhul, moods: [.raf])
        case .derivedNouns:    return nil
        }
    }
}

/// The chart choices one covered table adds: its tense, voice and moods.
///
///     mansubAndMajzum   muḍāriʿ · maʿrūf · manṣūb, majzūm
///
/// Used by: CoveredTable.chartChoices.
public struct CoveredTableChartChoices: Hashable, Sendable {
    public let tense: Tense
    /// Nil for the command, which has no voice to choose.
    public let voice: Voice?
    /// Empty for the past and the command, which have no mood.
    public let moods: Set<Mood>
}
