// The charts card's three axes from the draft: labels, the Arabic on every chip, Iʿrāb and Voice's applies rules and the reason each shows in its sentence's place, chips in each axis's order keeping their choice, each tapping its own value; each axis drawn in its place, its chips tapping through to the draft; and the section's height with the muḍāriʿ on and off.

import SarfCore
import SarfQuiz
import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct PracticeChartScopeSectionTests {
    @Test func theTenseAxisAlwaysAppliesAndCarriesTheArabic() {
        let axis = PracticeChartScopeSection.tenseAxis(.firstOpen(length: .fixed(15))) { _ in }
        #expect(axis.label == "Tense")
        #expect(axis.reasonWhenOff == nil)
        #expect(axis.applies)
        #expect(axis.chips.map(\.label) == [
            ChipLabel(english: "māḍī", arabic: "مَاضٍ"),
            ChipLabel(english: "muḍāriʿ", arabic: "مُضَارِع"),
            ChipLabel(english: "amr", arabic: "أَمْر"),
        ])
        #expect(axis.chips.map(\.isSelected) == [true, true, false])
        #expect(PracticeChartScopeSection.tenseAxis(PlanDraft.firstOpen(ticking: [])) { _ in }.applies)
    }

    /// Iʿrāb's chips carry the glossary's Arabic beside the Latin, as Tense's do.
    @Test func onFirstOpenIrabShowsWithItsArabic() throws {
        let axis = PracticeChartScopeSection.moodAxis(.firstOpen(length: .fixed(15))) { _ in }
        #expect(axis.label == "Iʿrāb")
        #expect(axis.shownSentence == "Select which endings of the muḍāriʿ you want to include.")
        #expect(axis.applies)
        #expect(axis.chips.map(\.label) == [
            ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع"),
            ChipLabel(english: "manṣūb", arabic: "مَنْصُوب"),
            ChipLabel(english: "majzūm", arabic: "مَجْزُوم"),
        ])
        #expect(axis.chips.map(\.label) == Mood.allCases.map { ChipLabel(english: $0.term.english, arabic: $0.term.arabic) })
        #expect(axis.chips.map(\.isSelected) == [true, false, false])
    }

    /// Voice's chips carry the glossary's Arabic beside the Latin.
    @Test func onFirstOpenVoiceAppliesWithItsArabicAndNothingToSay() {
        let axis = PracticeChartScopeSection.voiceAxis(.firstOpen(length: .fixed(15))) { _ in }
        #expect(axis.label == "Voice")
        #expect(axis.shownSentence == "Select which voices you want.")
        #expect(axis.applies)
        #expect(axis.chips.map(\.label) == [
            ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف"),
            ChipLabel(english: "majhūl", arabic: "مَجْهُول"),
        ])
        #expect(axis.chips.map(\.label) == Voice.allCases.map { ChipLabel(english: $0.term.english, arabic: $0.term.arabic) })
        #expect(axis.chips.map(\.isSelected) == [true, false])
    }

    /// Without the muḍāriʿ the Iʿrāb row is still there: its chips keep their choice and are off, and the
    /// reason is its sentence. Tense says nothing of it.
    @Test(arguments: [[Tense.madi], [.amr], [.madi, .amr], []])
    func withoutTheMudariIrabIsOffInPlaceAndSaysHowToBringItBack(_ tenses: [Tense]) {
        let draft = PlanDraft.firstOpen(ticking: Set(tenses))
        let mood = PracticeChartScopeSection.moodAxis(draft) { _ in }
        #expect(!mood.applies)
        #expect(mood.applies == draft.moodApplies)
        #expect(mood.shownSentence == "Tick muḍāriʿ to choose iʿrāb.")
        #expect(mood.sentenceNotShown == "Select which endings of the muḍāriʿ you want to include.")
        #expect(mood.chips.map(\.isSelected) == [true, false, false])
        #expect(PracticeChartScopeSection.tenseAxis(draft) { _ in }.reasonWhenOff == nil)
    }

    @Test(arguments: [[Tense.mudari], [.madi, .mudari], [.mudari, .amr]])
    func withTheMudariIrabApplies(_ tenses: [Tense]) {
        let draft = PlanDraft.firstOpen(ticking: Set(tenses))
        let mood = PracticeChartScopeSection.moodAxis(draft) { _ in }
        #expect(mood.applies)
        #expect(mood.shownSentence == "Select which endings of the muḍāriʿ you want to include.")
        #expect(mood.sentenceNotShown == "Tick muḍāriʿ to choose iʿrāb.")
    }

    /// The amr alone: Voice keeps its chips' choice, disabled in place, and its line
    /// says how to bring it back.
    @Test func theAmrAloneDisablesVoiceAndSaysHowToBringItBack() {
        let amr = PlanDraft.firstOpen(ticking: [.amr])
        let voice = PracticeChartScopeSection.voiceAxis(amr) { _ in }
        #expect(!voice.applies)
        #expect(voice.applies == amr.voiceApplies)
        #expect(voice.shownSentence == "Tick māḍī or muḍāriʿ to choose a voice.")
        #expect(voice.chips.map(\.isSelected) == [true, false])
    }

    /// With no tense ticked, Voice can't apply either, and says the same.
    @Test func noTenseDisablesVoiceAndSaysHowToBringItBack() {
        let voice = PracticeChartScopeSection.voiceAxis(PlanDraft.firstOpen(ticking: [])) { _ in }
        #expect(!voice.applies)
        #expect(voice.shownSentence == "Tick māḍī or muḍāriʿ to choose a voice.")
    }

    /// The māḍī with the amr: Voice applies, and shows its own sentence.
    @Test func theMadiWithTheAmrKeepsVoice() {
        let voice = PracticeChartScopeSection.voiceAxis(PlanDraft.firstOpen(ticking: [.madi, .amr])) { _ in }
        #expect(voice.applies)
        #expect(voice.shownSentence == "Select which voices you want.")
    }

    @Test func eachChipTapsItsOwnValue() throws {
        let draft = PlanDraft.firstOpen(length: .fixed(15))
        let tenses = TapRecorder<Tense>()
        let moods = TapRecorder<Mood>()
        let voices = TapRecorder<Voice>()
        PracticeChartScopeSection.tenseAxis(draft, toggle: tenses.record).chips.forEach { $0.action() }
        PracticeChartScopeSection.moodAxis(draft, toggle: moods.record).chips.forEach { $0.action() }
        PracticeChartScopeSection.voiceAxis(draft, toggle: voices.record).chips.forEach { $0.action() }
        #expect(tenses.values == [.madi, .mudari, .amr])
        #expect(moods.values == [.raf, .nasb, .jazm])
        #expect(voices.values == [.malum, .majhul])
    }

    /// Each chip shows its own value's choice: majhūl, manṣūb and the muḍāriʿ ticked
    /// alone on their rows.
    @Test func eachChipShowsItsOwnValuesChoice() throws {
        var draft = PlanDraft.firstOpen(length: .fixed(15))
        draft.toggle(Voice.malum)
        draft.toggle(Voice.majhul)
        draft.toggle(Mood.raf)
        draft.toggle(Mood.nasb)
        draft.toggle(Tense.madi)
        #expect(PracticeChartScopeSection.tenseAxis(draft) { _ in }.chips.map(\.isSelected) == [false, true, false])
        #expect(PracticeChartScopeSection.moodAxis(draft) { _ in }.chips.map(\.isSelected) == [false, true, false])
        #expect(PracticeChartScopeSection.voiceAxis(draft) { _ in }.chips.map(\.isSelected) == [false, true])
    }

    // CHOICE: the section is checked against a ChartScope drawn from axes given here,
    // pixel for pixel, not read through Mirror, which would lean on the component's
    // private field names.
    /// The section draws each axis in its place: with the māḍī alone, Tense, Iʿrāb off with its
    /// reason, and Voice.
    @Test func theSectionDrawsEachAxisInItsPlace() async throws {
        let rig = try PracticeRig()
        let model = rig.model(recount: rig.counter.recount)
        model.toggle(Tense.mudari)
        let draft = model.draft
        let drawn = try RenderedView(PracticeChartScopeSection(model: model).frame(width: 358))
        let expected = try RenderedView(
            ChartScope(tense: PracticeChartScopeSection.tenseAxis(draft) { _ in },
                       mood: PracticeChartScopeSection.moodAxis(draft) { _ in },
                       voice: PracticeChartScopeSection.voiceAxis(draft) { _ in })
                .frame(width: 358))
        #expect(try drawn.difference(from: expected).area == 0)
        // The comparison sees the Iʿrāb row, so a match above means something.
        var withMudari = draft
        withMudari.toggle(Tense.mudari)
        let withIrab = try RenderedView(
            ChartScope(tense: PracticeChartScopeSection.tenseAxis(withMudari) { _ in },
                       mood: PracticeChartScopeSection.moodAxis(withMudari) { _ in },
                       voice: PracticeChartScopeSection.voiceAxis(withMudari) { _ in })
                .frame(width: 358))
        #expect(try drawn.difference(from: withIrab).area > 0)
        #expect(await HeldRecount.ended(model.runningRecount))
    }

    /// The section is as tall with the muḍāriʿ unticked as ticked, at the ordinary text size
    /// and at the largest, so toggling it moves nothing below the card.
    @Test(arguments: [DynamicTypeSize.large, .accessibility5])
    func theSectionIsAsTallWithTheMudariOffAsOn(_ size: DynamicTypeSize) async throws {
        let rig = try PracticeRig()
        let model = rig.model(recount: rig.counter.recount)
        func height() throws -> CGFloat {
            try RenderedView(PracticeChartScopeSection(model: model).frame(width: 358)
                .environment(\.dynamicTypeSize, size)).size.height
        }
        let on = try height()
        model.toggle(Tense.mudari)
        let off = try height()
        #expect(on == off, "muḍāriʿ on \(on), off \(off), at \(size)")
        model.toggle(Tense.madi)
        model.toggle(Tense.amr)
        let amrAlone = try height()
        #expect(on == amrAlone, "muḍāriʿ on \(on), the amr alone \(amrAlone), at \(size)")
        #expect(await HeldRecount.ended(model.runningRecount))
    }

    // CHOICE: a drawing can't see a tap, so the axes the section hands ChartScope are
    // found in its body by their type, never by a private field's name, and tapped.
    /// Each axis the section draws taps through to the model: the amr, manṣūb and
    /// majhūl, one chip on each row, each reach the draft.
    @Test func eachAxisTheSectionDrawsTogglesTheDraft() async throws {
        let rig = try PracticeRig()
        let model = rig.model(recount: rig.counter.recount)
        let axes = StoredValues.all(ChartScopeAxis.self, in: PracticeChartScopeSection(model: model).body)
        try #require(axes.map(\.label) == ["Tense", "Iʿrāb", "Voice"])
        axes[0].chips[2].action()
        axes[1].chips[1].action()
        axes[2].chips[1].action()
        #expect(model.draft.tenses == [.madi, .mudari, .amr])
        #expect(model.draft.moods == [.raf, .nasb])
        #expect(model.draft.voices == [.malum, .majhul])
        #expect(await HeldRecount.ended(model.runningRecount))
    }
}
