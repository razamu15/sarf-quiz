// Home's own words: each drill's name and line as the spec writes them, the kicker for each drill in front, a figure or a dash, an accuracy in whole percent, and a quotation's kind.

import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Home's words")
struct HomeWordingTests {
    /// Word for word as `01-home.md` writes them; Weak verbs names no doubly-weak verb.
    @Test func theDrillsNamesAndLines() {
        #expect(DrillPreset.allCases.map(\.term) == [Term("Sound verbs", "سَالِم"), Term("Weak verbs", "مُعْتَلّ"),
                                                     Term("Mazīd fīhi", "مَزِيد فِيه")])
        #expect(DrillPreset.allCases.map(\.summary) == ["No weak letters — the foundation.",
                                                        "Hollow, defective and assimilated, mixed.",
                                                        "The derived forms II–X, shuffled."])
    }

    @Test func theKickers() {
        #expect(HomeModel.HeroDrill.lastPlayed(.mazeed).kicker == "Pick up where you left off")
        #expect(HomeModel.HeroDrill.noDrillYet.kicker == "Start here")
        #expect(HomeModel.HeroDrill.lastDrillUnread.kicker == "Start a drill")
    }

    /// A number read, with its comma, or a dash for one that failed: never a 0.
    @Test func aFigureOrADash() {
        #expect(HomeModel.HistoryRead<Int>.read(1204).figure == "1,204")
        #expect(HomeModel.HistoryRead<Int>.read(0).figure == "0")
        #expect(HomeModel.HistoryRead<Int>.failed.figure == "—")
        #expect(HomeModel.HistoryRead<Accuracy>.read(Accuracy(correct: 71, answered: 100)).figure == "71%")
        #expect(HomeModel.HistoryRead<Accuracy>.failed.figure == "—")
    }

    /// Whole percent, a half rounded up, as the prototype's Math.round.
    @Test func wholePercent() {
        #expect(HomeWording.wholePercent(Accuracy(correct: 24, answered: 25)) == 96)
        #expect(HomeWording.wholePercent(Accuracy(correct: 1, answered: 8)) == 13)
        #expect(HomeWording.wholePercent(Accuracy(correct: 2, answered: 3)) == 67)
        #expect(HomeWording.wholePercent(Accuracy(correct: 0, answered: 3)) == 0)
        #expect(HomeWording.wholePercent(Accuracy(correct: 3, answered: 3)) == 100)
    }

    @Test func theWeakestRowsAccuracy() {
        #expect(HomeWording.weakestAccuracyText(Accuracy(correct: 23, answered: 40)) == "58% of 40 answers")
        #expect(HomeWording.weakestAccuracyText(Accuracy(correct: 700, answered: 1000)) == "70% of 1,000 answers")
    }

    @Test func aDrillsPills() {
        #expect(QuizPlan.Length.fixed(5).drillPill == "5 words")
        #expect(QuizType.identify.term.english == "Parse the word")
    }

    @Test func theQuotationKinds() {
        #expect(HomeQuote.SourceKind.allCases.map(\.label) == ["Qurʾān", "Ḥadīth", "Athar", "Said by"])
    }

    @Test func eachReasonADrillCantStart() {
        #expect(HomeModel.CannotStartReason.noWords.explanation == "None of this drill's verbs can be drawn yet.")
        #expect(HomeModel.CannotStartReason.gaveNoQuestion.explanation == "This drill could not make a question.")
    }
}
