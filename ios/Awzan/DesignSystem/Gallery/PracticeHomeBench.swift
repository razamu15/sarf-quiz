// The gallery's pages for the Practice and Home components: chart scope, setup bar, stats, drills, list rows, quote, titles.

import SwiftUI

/// Every Practice and Home component in every state, on five gallery pages, each
/// packed to fit one screen so a screenshot shows all of it. The words and numbers are
/// the design previews' and the spec's; the stats are sample history.
///
/// CHOICE: five pages, not one, because the components fill five screens and a
/// screenshot does not scroll. Their ids are `chart-scope`, `setup-bar`, `stat-strip`,
/// `drill-card` and `list-and-quote`; PracticeHomeBenchTests pins them.
///
/// Used by: DesignSystemGallery, as those five benches; the previews of ChartScope,
/// SetupBar, StatStrip, DrillCard, ListRow, ListGroup and Quote, for their samples.
enum PracticeHomeBench {
    // MARK: - Chart scope

    /// Practice's title, then the chart scope of the default setup and of the amr alone.
    ///
    /// Used by: the chart-scope page.
    @MainActor static var chartScopePage: some View {
        VStack(alignment: .leading, spacing: Midad.space6) {
            ScreenTitle("Practice")
            scopeOfTheDefaultSetup
            scopeOfTheAmrAlone
        }
    }

    /// māḍī and muḍāriʿ, marfūʿ, maʿrūf: two charts, every axis applying.
    ///
    /// Used by: the chart-scope page, and ChartScope's previews.
    @MainActor static var scopeOfTheDefaultSetup: some View {
        ChartScope(
            tense: tenseAxis(madi: true, mudari: true, amr: false),
            mood: ChartScopeAxis("Iʿrāb", note: "of the muḍāriʿ", hint: nil, applies: true, chips: moodChips),
            voice: ChartScopeAxis("Voice", note: nil, hint: nil, applies: true, chips: voiceChips),
            count: "2 of 9", countLabel: "charts in scope"
        )
    }

    /// The amr alone: Iʿrāb and Voice cannot apply, so their chips are disabled in
    /// place with their choices kept, and Voice says why.
    ///
    /// Used by: the chart-scope page, and ChartScope's previews.
    @MainActor static var scopeOfTheAmrAlone: some View {
        ChartScope(
            tense: tenseAxis(madi: false, mudari: false, amr: true),
            mood: ChartScopeAxis("Iʿrāb", note: "needs the muḍāriʿ", hint: nil, applies: false, chips: moodChips),
            voice: ChartScopeAxis("Voice", note: nil,
                                  hint: "The amr has neither voice nor iʿrāb — it is one chart on its own.",
                                  applies: false, chips: voiceChips),
            count: "1 of 9", countLabel: "charts in scope"
        )
    }

    private static func tenseAxis(madi: Bool, mudari: Bool, amr: Bool) -> ChartScopeAxis {
        ChartScopeAxis("Tense", note: nil, hint: nil, applies: true, chips: [
            ChartScopeChip(ChipLabel(english: "māḍī", arabic: "مَاضٍ"), isSelected: madi) {},
            ChartScopeChip(ChipLabel(english: "muḍāriʿ", arabic: "مُضَارِع"), isSelected: mudari) {},
            ChartScopeChip(ChipLabel(english: "amr", arabic: "أَمْر"), isSelected: amr) {},
        ])
    }

    private static var moodChips: [ChartScopeChip] {
        [
            ChartScopeChip(ChipLabel(english: "marfūʿ"), isSelected: true) {},
            ChartScopeChip(ChipLabel(english: "manṣūb"), isSelected: false) {},
            ChartScopeChip(ChipLabel(english: "majzūm"), isSelected: false) {},
        ]
    }

    private static var voiceChips: [ChartScopeChip] {
        [
            ChartScopeChip(ChipLabel(english: "maʿrūf"), isSelected: true) {},
            ChartScopeChip(ChipLabel(english: "majhūl"), isSelected: false) {},
        ]
    }
}
