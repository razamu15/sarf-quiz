// The charts card's controls: Tense, Iʿrāb under it while the muḍāriʿ is ticked, and Voice; nothing for Derived nouns.

import SarfCore
import SarfQuiz
import SwiftUI

/// The three chart axes of the draft, as chips in each axis's order, each with its
/// Arabic. Iʿrāb shows only while the muḍāriʿ is ticked; until then a line under Tense
/// says how to bring it. Voice, when it can't apply, keeps its chips and their choice,
/// disabled in place, and says how to bring it back. Derived nouns have no chart, so
/// for them the section draws nothing, and the draft keeps its choices for later.
///
///     Tense    māḍī مَاضٍ   muḍāriʿ مُضَارِع   amr أَمْر
///       Iʿrāb   marfūʿ مَرْفُوع   manṣūb مَنْصُوب   majzūm مَجْزُوم
///     Voice    maʿrūf مَعْرُوف   majhūl مَجْهُول
///
/// Used by: PracticeScreen, in the Which charts card; the previews below.
struct PracticeChartScopeSection: View {
    let model: PracticeModel

    var body: some View {
        if let scope = Self.scope(of: model) {
            scope
        }
    }

    // CHOICE: the section decides whether it shows, from the draft's own rule.
    /// The scope of the model's draft, or nil when the chart axes don't apply.
    ///
    /// Used by: the body; PracticeChartScopeSectionTests.
    static func scope(of model: PracticeModel) -> ChartScope? {
        guard model.draft.chartAxesApply else { return nil }
        return ChartScope(
            tense: tenseAxis(model.draft, toggle: model.toggle),
            mood: moodAxis(model.draft, toggle: model.toggle),
            voice: voiceAxis(model.draft, toggle: model.toggle))
    }

    // CHOICE: each axis takes the draft and the intent, not the model, so a test
    // reads it with no model and no recount.
    // CHOICE: every chip on the three rows carries the glossary's Arabic beside its
    // Latin name, as the form chips do.
    /// Tense always applies. While the Iʿrāb row is hidden, a line under it says how
    /// to bring it.
    ///
    ///     māḍī alone   hint: Tick muḍāriʿ to choose iʿrāb.
    ///
    /// Used by: scope(of:); PracticeChartScopeSectionTests.
    static func tenseAxis(_ draft: PlanDraft, toggle: @escaping @MainActor (Tense) -> Void) -> ChartScopeAxis {
        ChartScopeAxis(
            PracticeWording.tenseLabel,
            sentence: PracticeWording.tenseSentence,
            hint: draft.moodApplies ? nil : PracticeWording.tickMudariForMood,
            applies: true,
            chips: Tense.allCases.map { tense in
                ChartScopeChip(ChipLabel(english: tense.term.english, arabic: tense.term.arabic),
                               isSelected: draft.tenses.contains(tense)) {
                    toggle(tense)
                }
            })
    }

    /// Iʿrāb, while the muḍāriʿ is ticked; nil hides the row. The moods stay in the
    /// draft either way, so ticking the muḍāriʿ again brings them back.
    ///
    ///     muḍāriʿ ticked   Iʿrāb   marfūʿ مَرْفُوع …
    ///     no muḍāriʿ       nil
    ///
    /// Used by: scope(of:); PracticeChartScopeSectionTests.
    static func moodAxis(_ draft: PlanDraft, toggle: @escaping @MainActor (Mood) -> Void) -> ChartScopeAxis? {
        guard draft.moodApplies else { return nil }
        return ChartScopeAxis(
            PracticeWording.moodLabel, sentence: PracticeWording.moodSentence, hint: nil, applies: true,
            chips: Mood.allCases.map { mood in
                ChartScopeChip(ChipLabel(english: mood.term.english, arabic: mood.term.arabic),
                               isSelected: draft.moods.contains(mood)) {
                    toggle(mood)
                }
            })
    }

    /// Voice applies while a tense other than the amr is ticked. When it doesn't, its
    /// chips are off in place and a line says how to bring them back.
    ///
    ///     māḍī ticked   Voice
    ///     amr alone     Voice   (disabled)   Tick māḍī or muḍāriʿ to choose a voice.
    ///
    /// Used by: scope(of:); PracticeChartScopeSectionTests.
    static func voiceAxis(_ draft: PlanDraft, toggle: @escaping @MainActor (Voice) -> Void) -> ChartScopeAxis {
        ChartScopeAxis(
            PracticeWording.voiceLabel,
            sentence: PracticeWording.voiceSentence,
            hint: draft.voiceApplies ? nil : PracticeWording.tickMadiOrMudariForVoice,
            applies: draft.voiceApplies,
            chips: Voice.allCases.map { voice in
                ChartScopeChip(ChipLabel(english: voice.term.english, arabic: voice.term.arabic),
                               isSelected: draft.voices.contains(voice)) {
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
