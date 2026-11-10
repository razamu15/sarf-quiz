// The charts the Practice draft adds up to, read at once from the draft, before the recount of a tap lands.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct PracticeModelChartsInScopeTests {
    let rig: PracticeRig

    init() throws {
        rig = try PracticeRig()
    }

    @Test func onFirstOpenTwoChartsAreInScope() {
        let model = rig.model(recount: rig.counter.recount)
        #expect(model.chartsInScope == [.madiMalum, .mudariMalumRaf])
        #expect(PracticeWording.chartCount(model.chartsInScope.count) == "2 of 9")
    }

    /// The amr alone is one chart, counted in the frame of the taps: the count shown
    /// is still the first-open one.
    @Test func theAmrAloneIsOneChartAtOnce() async {
        let model = rig.model(recount: rig.counter.recount)
        model.toggle(Tense.madi)
        model.toggle(Tense.mudari)
        model.toggle(Tense.amr)
        #expect(model.chartsInScope.map(\.tense) == [.amr])
        #expect(model.counted.plan.tenses == [.madi, .mudari])
        #expect(await HeldRecount.ended(model.runningRecount))
    }

    /// Majhūl doubles the māḍī and muḍāriʿ charts; every tense, voice and mood gives all nine.
    @Test func eachAxisAddsItsCharts() async {
        let model = rig.model(recount: rig.counter.recount)
        model.toggle(Voice.majhul)
        #expect(model.chartsInScope.count == 4)
        model.toggle(Tense.amr)
        model.toggle(Mood.nasb)
        model.toggle(Mood.jazm)
        #expect(model.chartsInScope == ChartShape.all)
        #expect(await HeldRecount.ended(model.runningRecount))
    }

    /// No tense ticked is no chart at all.
    @Test func noTenseIsNoChart() async {
        let model = rig.model(recount: rig.counter.recount)
        model.toggle(Tense.madi)
        model.toggle(Tense.mudari)
        #expect(model.chartsInScope.isEmpty)
        #expect(await HeldRecount.ended(model.runningRecount))
    }
}
