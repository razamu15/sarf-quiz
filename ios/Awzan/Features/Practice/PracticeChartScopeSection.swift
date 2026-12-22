// The charts card's controls: Tense, Iʿrāb and Voice.

import SarfCore
import SarfQuiz
import SwiftUI

/// The three chart axes of the draft, as chips in each axis's order, each with its
/// Arabic. A row, and a chip, is left out only when the student has not covered it: a row
/// with one covered value has nothing to choose. Iʿrāb, without the muḍāriʿ ticked, and
/// Voice, without a tense other than the amr, keep their chips and their choices,
/// disabled in place, and say how to bring them back where their sentence was.
///
///     Tense    māḍī مَاضٍ   muḍāriʿ مُضَارِع   amr أَمْر
///     Iʿrāb    marfūʿ مَرْفُوع   manṣūb مَنْصُوب   majzūm مَجْزُوم
///     Voice    maʿrūf مَعْرُوف   majhūl مَجْهُول
///
/// Used by: PracticeScreen, in the Which charts card; the previews below.
struct PracticeChartScopeSection: View {
    let model: PracticeModel
    /// What the student has covered; nil when nothing is left out.
    var partial: PracticePartialCoverage? = nil

    var body: some View {
        Self.scope(of: model, partial: partial)
    }

    /// The scope of the model's draft: every axis, or those the coverage leaves a choice on.
    ///
    ///     covered the past and present   Tense alone
    ///
    /// Used by: the body; PracticeChartScopeSectionTests, PracticePartialCoverageTests.
    static func scope(of model: PracticeModel, partial: PracticePartialCoverage? = nil) -> ChartScope {
        let tense = tenseAxis(model.draft, partial: partial, toggle: model.toggle)
        let mood = moodAxis(model.draft, partial: partial, toggle: model.toggle)
        let voice = voiceAxis(model.draft, partial: partial, toggle: model.toggle)
        guard let partial else { return ChartScope(tense: tense, mood: mood, voice: voice) }
        return ChartScope(tense: partial.drawsTenses ? tense : nil,
                          mood: partial.drawsMoods ? mood : nil,
                          voice: partial.drawsVoices ? voice : nil)
    }

    // CHOICE: each axis takes the draft and the intent, not the model, so a test
    // reads it with no model and no recount.
    // CHOICE: every chip on the three rows carries the glossary's Arabic beside its
    // Latin name, as the form chips do.
    /// Tense always applies.
    ///
    /// Used by: scope(of:); PracticeChartScopeSectionTests.
    static func tenseAxis(_ draft: PlanDraft, partial: PracticePartialCoverage? = nil,
                          toggle: @escaping @MainActor (Tense) -> Void) -> ChartScopeAxis {
        ChartScopeAxis(
            PracticeWording.tenseLabel,
            sentence: PracticeWording.tenseSentence,
            reasonWhenOff: nil,
            applies: true,
            chips: Tense.allCases.filter { partial?.choices.tenses.contains($0) ?? true }.map { tense in
                ChartScopeChip(ChipLabel(english: tense.term.english, arabic: tense.term.arabic),
                               isSelected: draft.tenses.contains(tense)) {
                    toggle(tense)
                }
            })
    }

    /// Iʿrāb applies while the muḍāriʿ is ticked. When it doesn't, its chips are off in
    /// place with their choices kept, and a line says how to bring them back.
    ///
    ///     muḍāriʿ ticked   Iʿrāb   marfūʿ مَرْفُوع …
    ///     no muḍāriʿ       Iʿrāb   (disabled)   Tick muḍāriʿ to choose iʿrāb.
    ///
    /// Used by: scope(of:); PracticeChartScopeSectionTests.
    static func moodAxis(_ draft: PlanDraft, partial: PracticePartialCoverage? = nil,
                         toggle: @escaping @MainActor (Mood) -> Void) -> ChartScopeAxis {
        ChartScopeAxis(
            PracticeWording.moodLabel,
            sentence: PracticeWording.moodSentence,
            reasonWhenOff: PracticeWording.tickMudariForMood,
            applies: draft.moodApplies,
            chips: Mood.allCases.filter { partial?.choices.moods.contains($0) ?? true }.map { mood in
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
    static func voiceAxis(_ draft: PlanDraft, partial: PracticePartialCoverage? = nil,
                          toggle: @escaping @MainActor (Voice) -> Void) -> ChartScopeAxis {
        ChartScopeAxis(
            PracticeWording.voiceLabel,
            sentence: PracticeWording.voiceSentence,
            reasonWhenOff: PracticeWording.tickATenseForVoice(partial: partial),
            applies: draft.voiceApplies,
            chips: Voice.allCases.filter { partial?.choices.voices.contains($0) ?? true }.map { voice in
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
