// The chart scope's three axes from the draft: labels, notes and the amr's hint, which axes apply, chips in each axis's order keeping their choice, each tapping its own value; the chart count read off the draft; each axis drawn in its place, its chips tapping through to the draft; and no scope for Derived nouns.

import SarfCore
import SarfQuiz
import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct PracticeChartScopeSectionTests {
    @Test func theTenseAxisAlwaysAppliesAndCarriesTheArabic() {
        let axis = PracticeChartScopeSection.tenseAxis(.firstOpen(length: .fixed(10))) { _ in }
        #expect(axis.label == "Tense")
        #expect(axis.note == nil)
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

    @Test func onFirstOpenIrabIsOfTheMudari() {
        let axis = PracticeChartScopeSection.moodAxis(.firstOpen(length: .fixed(10))) { _ in }
        #expect(axis.label == "Iʿrāb")
        #expect(axis.note == "of the muḍāriʿ")
        #expect(axis.hint == nil)
        #expect(axis.applies)
        #expect(axis.chips.map(\.label) == [
            ChipLabel(english: "marfūʿ"), ChipLabel(english: "manṣūb"), ChipLabel(english: "majzūm"),
        ])
        #expect(axis.chips.map(\.isSelected) == [true, false, false])
    }

    @Test func onFirstOpenVoiceAppliesWithNothingToSay() {
        let axis = PracticeChartScopeSection.voiceAxis(.firstOpen(length: .fixed(10))) { _ in }
        #expect(axis.label == "Voice")
        #expect(axis.note == nil)
        #expect(axis.hint == nil)
        #expect(axis.applies)
        #expect(axis.chips.map(\.label) == [ChipLabel(english: "maʿrūf"), ChipLabel(english: "majhūl")])
        #expect(axis.chips.map(\.isSelected) == [true, false])
    }

    /// The amr alone: Iʿrāb needs the muḍāriʿ, Voice says the amr is one chart (the
    /// hint is under Voice only), and both keep their chips' choice, disabled in place.
    @Test func theAmrAloneDisablesIrabAndVoiceAndSaysWhy() {
        let amr = PlanDraft.firstOpen(ticking: [.amr])
        #expect(PracticeChartScopeSection.tenseAxis(amr) { _ in }.hint == nil)
        let mood = PracticeChartScopeSection.moodAxis(amr) { _ in }
        let voice = PracticeChartScopeSection.voiceAxis(amr) { _ in }
        #expect(!mood.applies)
        #expect(mood.note == "needs the muḍāriʿ")
        #expect(mood.hint == nil)
        #expect(mood.chips.map(\.isSelected) == [true, false, false])
        #expect(!voice.applies)
        #expect(voice.note == nil)
        #expect(voice.hint == "The amr has neither voice nor iʿrāb — it is one chart on its own.")
        #expect(voice.chips.map(\.isSelected) == [true, false])
    }

    /// With no tense ticked, Voice can't apply either, and says what it needs.
    @Test func noTenseDisablesVoiceAndSaysWhatItNeeds() {
        let none = PlanDraft.firstOpen(ticking: [])
        let voice = PracticeChartScopeSection.voiceAxis(none) { _ in }
        #expect(!voice.applies)
        #expect(voice.note == "needs the māḍī or the muḍāriʿ")
        #expect(voice.hint == nil)
        let mood = PracticeChartScopeSection.moodAxis(none) { _ in }
        #expect(mood.note == "needs the muḍāriʿ")
        #expect(mood.hint == nil)
    }

    /// The māḍī with the amr: Voice applies, with no hint, while Iʿrāb still can't and
    /// says it needs the muḍāriʿ.
    @Test func theMadiWithTheAmrKeepsVoice() {
        let madiAndAmr = PlanDraft.firstOpen(ticking: [.madi, .amr])
        let voice = PracticeChartScopeSection.voiceAxis(madiAndAmr) { _ in }
        #expect(voice.applies)
        #expect(voice.note == nil)
        #expect(voice.hint == nil)
        let mood = PracticeChartScopeSection.moodAxis(madiAndAmr) { _ in }
        #expect(!mood.applies)
        #expect(mood.note == "needs the muḍāriʿ")
    }

    @Test func eachChipTapsItsOwnValue() {
        let draft = PlanDraft.firstOpen(length: .fixed(10))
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

    /// Each chip shows its own value's choice: majhūl, manṣūb and the amr ticked
    /// alone on their rows.
    @Test func eachChipShowsItsOwnValuesChoice() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.toggle(Voice.malum)
        draft.toggle(Voice.majhul)
        draft.toggle(Mood.raf)
        draft.toggle(Mood.nasb)
        draft.toggle(Tense.madi)
        draft.toggle(Tense.mudari)
        draft.toggle(Tense.amr)
        #expect(PracticeChartScopeSection.tenseAxis(draft) { _ in }.chips.map(\.isSelected) == [false, false, true])
        #expect(PracticeChartScopeSection.moodAxis(draft) { _ in }.chips.map(\.isSelected) == [false, true, false])
        #expect(PracticeChartScopeSection.voiceAxis(draft) { _ in }.chips.map(\.isSelected) == [false, true])
    }

    /// The count under the axes is the draft's: the amr alone reads 1 of 9 while the
    /// count shown is still the first-open one, of two charts.
    @Test func theChartCountMovesBeforeTheRecountLands() async throws {
        let rig = try PracticeRig()
        let model = rig.model(recount: rig.counter.recount)
        #expect(PracticeChartScopeSection.chartCount(of: model) == "2 of 9")
        model.toggle(Tense.madi)
        model.toggle(Tense.mudari)
        model.toggle(Tense.amr)
        #expect(PracticeChartScopeSection.chartCount(of: model) == "1 of 9")
        #expect(model.counted.plan.charts.count == 2)
        #expect(await HeldRecount.ended(model.runningRecount))
    }

    // CHOICE: the section is checked against a ChartScope drawn from axes and words
    // given here, pixel for pixel, not read through Mirror, which would lean on the
    // component's private field names.
    /// The section draws each axis in its own place, Iʿrāb under Tense and Voice last,
    /// and the draft's chart count: the amr alone reads 1 of 9 before its recount lands.
    @Test func theSectionDrawsEachAxisInItsPlaceAndTheDraftsCount() async throws {
        let rig = try PracticeRig()
        let model = rig.model(recount: rig.counter.recount)
        model.toggle(Tense.madi)
        model.toggle(Tense.mudari)
        model.toggle(Tense.amr)
        let draft = model.draft
        func scope(count: String) -> some View {
            ChartScope(tense: PracticeChartScopeSection.tenseAxis(draft) { _ in },
                       mood: PracticeChartScopeSection.moodAxis(draft) { _ in },
                       voice: PracticeChartScopeSection.voiceAxis(draft) { _ in },
                       count: count, countLabel: "charts in scope")
                .frame(width: 358)
        }
        let drawn = try RenderedView(PracticeChartScopeSection(model: model).frame(width: 358))
        #expect(model.counted.plan.charts.count == 2)
        #expect(try drawn.difference(from: RenderedView(scope(count: "1 of 9"))).area == 0)
        // The comparison sees the count shown's charts, so a match above means something.
        #expect(try drawn.difference(from: RenderedView(scope(count: "2 of 9"))).area > 0)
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
