// The comparison's five presets: the delta each writes from each kind of left
// chart, when each is greyed out and why, which is on, and what a tap does.

import SarfCore
import Testing
@testable import Awzan

@MainActor
struct TablesComparePresetTests {
    let rig: TablesRig
    var model: TablesModel { rig.model }

    init() throws {
        rig = try TablesRig()
    }

    private func preset(_ kind: ComparisonPresetKind) throws -> ComparisonPresetOption {
        try #require(model.comparisonPresets.first { $0.kind == kind })
    }

    /// Opens a comparison on the shown chart, taps a preset, and gives the delta.
    private func delta(after kind: ComparisonPresetKind) throws -> ChartDelta {
        if model.comparison == nil { model.startComparing() }
        model.choose(preset: kind)
        return try #require(model.comparison?.delta)
    }

    @Test func theFivePresetsInOrder() throws {
        try rig.show("كتب")
        model.startComparing()
        #expect(model.comparisonPresets.map(\.kind) == [.voice, .irab, .tense, .nextForm, .wazn])
        #expect(model.comparisonPresets.map(\.kind.label) == ["Voice", "Iʿrāb", "Tense", "Next form", "Wazn"])
    }

    // MARK: Voice

    @Test func voiceIsTheOtherVoice() throws {
        try rig.show("كتب")
        #expect(try delta(after: .voice) == ChartDelta(voice: .majhul))
        model.stopComparing()
        try rig.show("كتب", tense: .mudari, voice: .majhul)
        #expect(try delta(after: .voice) == ChartDelta(voice: .malum))
    }

    @Test func voiceIsGreyedOutForTheCommand() throws {
        try rig.show("كتب", tense: .amr)
        model.startComparing()
        #expect(try preset(.voice).gap == .commandHasNoVoice)
        #expect(try delta(after: .voice) == ChartDelta())
    }

    @Test func voiceIsGreyedOutForAVerbWithNoPassive() throws {
        try rig.show("خرج")
        model.startComparing()
        #expect(try preset(.voice).gap == .missingChart(.noMajhul(.intransitive(pastWord: "خَرَجَ"))))
        #expect(try preset(.voice).gap?.sentence == "خَرَجَ has no majhūl. It is intransitive.")
    }

    /// A greyed-out chip carries its gap's sentence for VoiceOver; an available one carries none.
    @Test func aGreyedOutChipCarriesItsReason() throws {
        try rig.show("كتب", tense: .amr)
        model.startComparing()
        #expect(try preset(.voice).chip.unavailableReason == "The amr has no majhūl to compare.")
        #expect(try preset(.irab).chip.unavailableReason == "Pick the muḍāriʿ to compare iʿrāb.")
    }

    @Test func anAvailableChipCarriesNoReason() throws {
        try rig.show("كتب")
        model.startComparing()
        #expect(try preset(.voice).chip.unavailableReason == nil)
    }

    // MARK: Iʿrāb

    @Test func irabIsTheNextMoodRoundTheCircle() throws {
        for (mood, next) in [(Mood.raf, Mood.nasb), (.nasb, .jazm), (.jazm, .raf)] {
            try rig.show("كتب", tense: .mudari, mood: mood)
            #expect(try delta(after: .irab) == ChartDelta(mood: next), "\(mood)")
            model.stopComparing()
        }
    }

    @Test func irabIsGreyedOutOutsideThePresent() throws {
        for tense in [Tense.madi, .amr] {
            try rig.show("كتب", tense: tense)
            model.startComparing()
            #expect(try preset(.irab).gap == .noMoodOnTheLeft, "\(tense)")
            model.stopComparing()
        }
    }

    // MARK: Tense

    @Test func tensePairsThePastAndThePresentAndTheCommandWithThePresent() throws {
        for (tense, other) in [(Tense.madi, Tense.mudari), (.mudari, .madi), (.amr, .mudari)] {
            try rig.show("كتب", tense: tense)
            #expect(try delta(after: .tense) == ChartDelta(tense: other), "\(tense)")
            model.stopComparing()
        }
    }

    /// The command's present is the maʿrūf, and the marfūʿ.
    @Test func theCommandsPresentIsMarufMarfu() throws {
        try rig.show("كتب", tense: .amr)
        _ = try delta(after: .tense)
        #expect(try rig.rightWords() == rig.words("كتب", .i, rig.shape(.mudari, .malum, .raf)))
        #expect(try rig.compared().rightSideName == "muḍāriʿ · marfūʿ")
    }

    // MARK: Next form

    @Test func nextFormIsTheVerbsNextFormRoundTheList() throws {
        try rig.show("كتب")
        #expect(try delta(after: .nextForm) == ChartDelta(form: .ii))
        model.stopComparing()
        try rig.show("كتب", form: .x)
        #expect(try delta(after: .nextForm) == ChartDelta(form: .i))
    }

    /// كتب has no majhūl in VI or VIII, so Form IV majhūl skips to X.
    @Test func nextFormSkipsAFormWithoutTheChart() throws {
        try rig.show("كتب", form: .iv, tense: .madi, voice: .majhul)
        #expect(try delta(after: .nextForm) == ChartDelta(form: .x))
    }

    @Test func nextFormIsGreyedOutWithNoOtherFormThatHasTheChart() throws {
        // صوم has only Form I; حمر has II and IX, and IX has no chart.
        for (key, form) in [("صوم", VerbForm.i), ("حمر", .ii)] {
            try rig.show(key, form: form)
            model.startComparing()
            #expect(try preset(.nextForm).gap == .noOtherForm, "\(key)")
            model.stopComparing()
        }
    }

    // MARK: Wazn

    @Test func waznIsThePatternInTheSameChart() throws {
        try rig.show("كتب", form: .ii, tense: .mudari, voice: .majhul, mood: .nasb)
        #expect(try delta(after: .wazn) == ChartDelta(verb: .wazn))
        let shape = try rig.shape(.mudari, .majhul, .nasb)
        let pattern = Dictionary(uniqueKeysWithValues: PronounSlot.allCases.compactMap { slot in
            rig.conjugation.waznOf(form: .ii, shape: shape, slot: slot, bab: nil).map { (slot, $0) }
        })
        #expect(try rig.rightWords() == pattern)
        #expect(try rig.compared().rightSideName == "Form II · فَعَّلَ")
    }

    /// Form I takes the left verb's bāb: نصر is nasara yansuru, so فَعَلَ يَفْعُلُ.
    @Test func waznInFormIFollowsTheBab() throws {
        try rig.show("نصر", tense: .mudari)
        _ = try delta(after: .wazn)
        #expect(try rig.rightWords()?[.p3ms] == "يَفْعُلُ")
    }

    // MARK: On, and taps

    @Test func thePresetWhoseDeltaIsShownIsOn() throws {
        try rig.show("كتب")
        _ = try delta(after: .voice)
        #expect(model.comparisonPresets.filter(\.isOn).map(\.kind) == [.voice])
        model.comparison?.setRight(form: .ii)
        #expect(model.comparisonPresets.filter(\.isOn).isEmpty)
    }

    @Test func noPresetIsOnForTheSameChart() throws {
        try rig.show("كتب")
        model.startComparing()
        #expect(model.comparisonPresets.filter(\.isOn).isEmpty)
    }

    @Test func aPresetReplacesTheWholeDelta() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(form: .ii, voice: .majhul))
        #expect(try delta(after: .tense) == ChartDelta(tense: .mudari))
    }

    @Test func aPresetThatIsOnStaysOnWhenTappedAgain() throws {
        try rig.show("كتب")
        _ = try delta(after: .nextForm)
        #expect(try delta(after: .nextForm) == ChartDelta(form: .ii))
    }

    @Test func aGreyedOutPresetDoesNothing() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(form: .ii))
        #expect(try delta(after: .irab) == ChartDelta(form: .ii))
    }

    @Test func theGapsSayWhatToDo() {
        #expect(PresetGap.commandHasNoVoice.sentence == "The amr has no majhūl to compare.")
        #expect(PresetGap.noMoodOnTheLeft.sentence == "Pick the muḍāriʿ to compare iʿrāb.")
        #expect(PresetGap.noOtherForm.sentence == "This verb has this chart in no other form.")
    }
}
