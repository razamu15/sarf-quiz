// The charts card's three axes from the draft: labels, the Arabic on every chip, Iʿrāb only with the muḍāriʿ and the line that says so, Voice's applies rule and its line, chips in each axis's order keeping their choice, each tapping its own value; each axis drawn in its place, its chips tapping through to the draft; and no scope for Derived nouns.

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
        #expect(axis.hint == nil)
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
        let axis = try #require(PracticeChartScopeSection.moodAxis(.firstOpen(length: .fixed(15))) { _ in })
        #expect(axis.label == "Iʿrāb")
        #expect(axis.hint == nil)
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
        #expect(axis.hint == nil)
        #expect(axis.applies)
        #expect(axis.chips.map(\.label) == [
            ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف"),
            ChipLabel(english: "majhūl", arabic: "مَجْهُول"),
        ])
        #expect(axis.chips.map(\.label) == Voice.allCases.map { ChipLabel(english: $0.term.english, arabic: $0.term.arabic) })
        #expect(axis.chips.map(\.isSelected) == [true, false])
    }

    /// Without the muḍāriʿ there is no Iʿrāb row, and the line under Tense says how
    /// to bring it; with it, the row is back and the line goes.
    @Test(arguments: [[Tense.madi], [.amr], [.madi, .amr], []])
    func withoutTheMudariIrabIsHiddenAndTenseSaysHowToBringIt(_ tenses: [Tense]) {
        let draft = PlanDraft.firstOpen(ticking: Set(tenses))
        #expect(PracticeChartScopeSection.moodAxis(draft) { _ in } == nil)
        #expect(PracticeChartScopeSection.tenseAxis(draft) { _ in }.hint == "Tick muḍāriʿ to choose iʿrāb.")
    }

    @Test(arguments: [[Tense.mudari], [.madi, .mudari], [.mudari, .amr]])
    func withTheMudariIrabShowsAndTenseSaysNothing(_ tenses: [Tense]) {
        let draft = PlanDraft.firstOpen(ticking: Set(tenses))
        #expect(PracticeChartScopeSection.moodAxis(draft) { _ in } != nil)
        #expect(PracticeChartScopeSection.tenseAxis(draft) { _ in }.hint == nil)
    }

    /// The amr alone: Voice keeps its chips' choice, disabled in place, and its line
    /// says how to bring it back.
    @Test func theAmrAloneDisablesVoiceAndSaysHowToBringItBack() {
        let amr = PlanDraft.firstOpen(ticking: [.amr])
        let voice = PracticeChartScopeSection.voiceAxis(amr) { _ in }
        #expect(!voice.applies)
        #expect(voice.applies == amr.voiceApplies)
        #expect(voice.hint == "Tick māḍī or muḍāriʿ to choose a voice.")
        #expect(voice.chips.map(\.isSelected) == [true, false])
    }

    /// With no tense ticked, Voice can't apply either, and says the same.
    @Test func noTenseDisablesVoiceAndSaysHowToBringItBack() {
        let voice = PracticeChartScopeSection.voiceAxis(PlanDraft.firstOpen(ticking: [])) { _ in }
        #expect(!voice.applies)
        #expect(voice.hint == "Tick māḍī or muḍāriʿ to choose a voice.")
    }

    /// The māḍī with the amr: Voice applies, with no line.
    @Test func theMadiWithTheAmrKeepsVoice() {
        let voice = PracticeChartScopeSection.voiceAxis(PlanDraft.firstOpen(ticking: [.madi, .amr])) { _ in }
        #expect(voice.applies)
        #expect(voice.hint == nil)
    }

    @Test func eachChipTapsItsOwnValue() throws {
        let draft = PlanDraft.firstOpen(length: .fixed(15))
        let tenses = TapRecorder<Tense>()
        let moods = TapRecorder<Mood>()
        let voices = TapRecorder<Voice>()
        PracticeChartScopeSection.tenseAxis(draft, toggle: tenses.record).chips.forEach { $0.action() }
        try #require(PracticeChartScopeSection.moodAxis(draft, toggle: moods.record)).chips.forEach { $0.action() }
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
        #expect(try #require(PracticeChartScopeSection.moodAxis(draft) { _ in }).chips.map(\.isSelected)
            == [false, true, false])
        #expect(PracticeChartScopeSection.voiceAxis(draft) { _ in }.chips.map(\.isSelected) == [false, true])
    }

    // CHOICE: the section is checked against a ChartScope drawn from axes given here,
    // pixel for pixel, not read through Mirror, which would lean on the component's
    // private field names.
    /// The section draws each axis in its own place: with the māḍī alone, Tense with
    /// its line, no Iʿrāb, and Voice.
    @Test func theSectionDrawsEachAxisInItsPlace() async throws {
        let rig = try PracticeRig()
        let model = rig.model(recount: rig.counter.recount)
        model.toggle(Tense.mudari)
        let draft = model.draft
        let drawn = try RenderedView(PracticeChartScopeSection(model: model).frame(width: 358))
        let expected = try RenderedView(
            ChartScope(tense: PracticeChartScopeSection.tenseAxis(draft) { _ in }, mood: nil,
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
        #expect(drawn.size.height < withIrab.size.height, "\(drawn.size) \(withIrab.size)")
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

    /// Derived nouns have no chart scope; the other three types do. The draft keeps
    /// its chart choices either way.
    @Test(arguments: QuizType.allCases)
    func thereIsAScopeForEveryTypeButDerivedNouns(_ quizType: QuizType) async throws {
        let rig = try PracticeRig()
        let model = rig.model(recount: rig.counter.recount)
        model.choose(quizType)
        #expect((PracticeChartScopeSection.scope(of: model) == nil) == (quizType == .derived))
        #expect(model.draft.tenses == [.madi, .mudari])
        #expect(await HeldRecount.ended(model.runningRecount))
    }
}
