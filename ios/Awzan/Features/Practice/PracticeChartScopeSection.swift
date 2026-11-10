// The chart scope: Tense, Iʿrāb under it, Voice, and the count of charts they add up to; nothing for Derived nouns.

import SarfCore
import SarfQuiz
import SwiftUI

/// The three chart axes of the draft, as chips in each axis's order, and `2 of 9
/// charts in scope` under them. An axis that can't apply keeps its chips and their
/// choice, disabled in place, and says why. Derived nouns have no chart, so for
/// them the section draws nothing, and the draft keeps its choices for later.
///
///     Tense            māḍī مَاضٍ   muḍāriʿ مُضَارِع   amr أَمْر
///       Iʿrāb of the muḍāriʿ   marfūʿ   manṣūb   majzūm
///     Voice            maʿrūf   majhūl
///     2 of 9 charts in scope
///
/// Used by: the previews below. Built for the Practice screen, which lays out the sections.
struct PracticeChartScopeSection: View {
    let model: PracticeModel

    var body: some View {
        if let scope = Self.scope(of: model) {
            scope
        }
    }

    // CHOICE: the section decides whether it shows, so the screen lays it out for
    // every quiz type.
    /// The scope of the model's draft, or nil when the chart axes don't apply.
    ///
    /// Used by: the body; PracticeChartScopeSectionTests.
    static func scope(of model: PracticeModel) -> ChartScope? {
        guard model.draft.chartAxesApply else { return nil }
        return ChartScope(
            tense: tenseAxis(model.draft, toggle: model.toggle),
            mood: moodAxis(model.draft, toggle: model.toggle),
            voice: voiceAxis(model.draft, toggle: model.toggle),
            count: chartCount(of: model),
            countLabel: PracticeWording.chartCountLabel)
    }

    /// The count under the axes, read off the draft at once and not off the last
    /// count that landed, so it moves in the frame of the tap.
    ///
    ///     amr alone, before its recount lands   1 of 9
    ///
    /// Used by: scope(of:); PracticeChartScopeSectionTests.
    static func chartCount(of model: PracticeModel) -> String {
        PracticeWording.chartCount(model.chartsInScope.count)
    }

    // CHOICE: each axis takes the draft and the intent, not the model, so a test
    // reads it with no model and no recount.
    // CHOICE: the Arabic on the Tense chips only, as the design and Tables draw them.
    /// Tense always applies. Each chip carries the tense's Arabic.
    ///
    /// Used by: scope(of:); PracticeChartScopeSectionTests.
    static func tenseAxis(_ draft: PlanDraft, toggle: @escaping @MainActor (Tense) -> Void) -> ChartScopeAxis {
        ChartScopeAxis(
            PracticeWording.tenseLabel, note: nil, hint: nil, applies: true,
            chips: Tense.allCases.map { tense in
                ChartScopeChip(ChipLabel(english: tense.term.english, arabic: tense.term.arabic),
                               isSelected: draft.tenses.contains(tense)) {
                    toggle(tense)
                }
            })
    }

    /// Iʿrāb belongs to the muḍāriʿ: its note says so, and without the muḍāriʿ it
    /// can't apply and says what it needs.
    ///
    ///     muḍāriʿ ticked   Iʿrāb of the muḍāriʿ
    ///     no muḍāriʿ       Iʿrāb needs the muḍāriʿ    (disabled)
    ///
    /// Used by: scope(of:); PracticeChartScopeSectionTests.
    static func moodAxis(_ draft: PlanDraft, toggle: @escaping @MainActor (Mood) -> Void) -> ChartScopeAxis {
        ChartScopeAxis(
            PracticeWording.moodLabel,
            note: draft.moodApplies ? PracticeWording.moodOfTheMudari : PracticeWording.moodNeedsTheMudari,
            hint: nil,
            applies: draft.moodApplies,
            chips: Mood.allCases.map { mood in
                ChartScopeChip(ChipLabel(english: mood.term.english), isSelected: draft.moods.contains(mood)) {
                    toggle(mood)
                }
            })
    }

    /// Voice applies while a tense other than the amr is ticked. It says why when
    /// it doesn't: the amr alone is one chart, and with no tense there is nothing to voice.
    ///
    ///     māḍī ticked   Voice
    ///     amr alone     Voice     (disabled)   The amr has neither voice nor iʿrāb — …
    ///     no tense      Voice needs the māḍī or the muḍāriʿ    (disabled)
    ///
    /// Used by: scope(of:); PracticeChartScopeSectionTests.
    static func voiceAxis(_ draft: PlanDraft, toggle: @escaping @MainActor (Voice) -> Void) -> ChartScopeAxis {
        ChartScopeAxis(
            PracticeWording.voiceLabel,
            note: draft.tenses.isEmpty ? PracticeWording.voiceNeedsATense : nil,
            hint: draft.tenses == [.amr] ? PracticeWording.amrIsOneChart : nil,
            applies: draft.voiceApplies,
            chips: Voice.allCases.map { voice in
                ChartScopeChip(ChipLabel(english: voice.term.english), isSelected: draft.voices.contains(voice)) {
                    toggle(voice)
                }
            })
    }
}

#if DEBUG
#Preview("PracticeChartScopeSection · first open, Paper", traits: .sizeThatFitsLayout) {
    PracticeChartScopeSection(model: .preview())
        .frame(width: 358)
        .padding(Midad.space4)
        .background(Midad.ground)
}

#Preview("PracticeChartScopeSection · the amr alone, Night", traits: .sizeThatFitsLayout) {
    PracticeChartScopeSection(model: .preview { draft, _ in
        draft.toggle(Tense.madi)
        draft.toggle(Tense.mudari)
        draft.toggle(Tense.amr)
    })
    .frame(width: 358)
    .padding(Midad.space4)
    .background(Midad.ground)
    .preferredColorScheme(.dark)
}
#endif
