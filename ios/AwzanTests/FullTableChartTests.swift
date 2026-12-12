// Which chart the Full table opens on: the word's own, but marfūʿ for a هُنَّ or أَنْتُنَّ present.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@Suite("The Full table's chart") @MainActor
struct FullTableChartTests {
    /// هُنَّ and أَنْتُنَّ, from each mood and voice: the marfūʿ chart of the same voice, the question's word unchanged.
    @Test(arguments: [PronounSlot.p3fp, .p2fp], Mood.allCases)
    func aMabniPresentOpensTheMarfuChart(slot: PronounSlot, mood: Mood) throws {
        for voice in Voice.allCases {
            let question = try FullTableCards.card("نصر", .i, mood, slot, voice: voice, irab: [.mabni], doer: [slot])
            let chart = try #require(QuizModel.fullTableChart(of: question))
            #expect(chart.shape == ChartShape(tense: .mudari, voice: voice, mood: .raf))
            #expect(chart.wordSpec == question.wordSpec)
            #expect(chart.wordSpec.mood == mood)
            #expect(chart.outlinedSlots == [slot])
            #expect(chart.otherMoods.isEmpty)
            #expect(chart.label.hasSuffix("marfūʿ"))
        }
    }

    /// The same for a word to write, which has no rows.
    @Test func aMabniPresentToWriteOpensTheMarfuChart() throws {
        let jazm = try #require(ChartShape(tense: .mudari, voice: .malum, mood: .jazm))
        let chart = try #require(QuizModel.fullTableChart(of: try FullTableCards.write("نصر", .i, jazm, .p2fp)))
        #expect(chart.shape == .mudariMalumRaf)
        #expect(chart.outlinedSlots == [.p2fp])
        #expect(chart.otherMoods.isEmpty)
    }

    /// Every other pronoun of the present keeps the chart it was drawn from.
    @Test(arguments: Mood.allCases)
    func aMurabPresentKeepsItsChart(mood: Mood) throws {
        let shape = try #require(ChartShape(tense: .mudari, voice: .malum, mood: mood))
        for slot in PronounSlot.allCases where slot != .p3fp && slot != .p2fp {
            #expect(QuizModel.fullTableChart(of: try FullTableCards.write("نصر", .i, shape, slot))?.shape == shape)
        }
    }

    /// A past هُنَّ and a command أَنْتُنَّ keep their charts: neither has a mood.
    @Test func aPastAndACommandKeepTheirCharts() throws {
        let command = try #require(ChartShape(tense: .amr, voice: .malum, mood: nil))
        for (shape, slot) in [(ChartShape.madiMalum, PronounSlot.p3fp), (.madiMalum, .p2fp), (command, .p2fp)] {
            let question = try FullTableCards.card("نصر", .i, shape, slot, irab: [.mabni], doerRows: .pronoun([slot]))
            let chart = try #require(QuizModel.fullTableChart(of: question))
            #expect(chart.shape == shape)
            #expect(chart.otherMoods.isEmpty)
        }
    }

    /// The other moods are the Iʿrāb row's right ones, less the one shown. With no such row
    /// they are every other mood beside a Pronoun row, and marfūʿ beside Gender, Person and Number.
    @Test func theOtherMoodsAreTheOnesTheRowsName() throws {
        func otherMoods(_ mood: Mood, _ irab: Set<IrabState>?, _ doerRows: FullTableCards.DoerRows) throws -> Set<Mood> {
            let shape = try #require(ChartShape(tense: .mudari, voice: .malum, mood: mood))
            let question = try FullTableCards.card("سمو", .iii, shape, .p2fs, irab: irab, doerRows: doerRows)
            return try #require(QuizModel.fullTableChart(of: question)).otherMoods
        }
        let you = FullTableCards.DoerRows.pronoun([.p2fs])
        let split = FullTableCards.DoerRows.genderPersonNumber([.feminine], [.second], [.singular])
        #expect(try otherMoods(.nasb, [.raf, .nasb, .jazm], you) == [.raf, .jazm])
        #expect(try otherMoods(.nasb, [.raf, .nasb, .mabni], split) == [.raf])
        #expect(try otherMoods(.nasb, [.nasb], you).isEmpty)
        #expect(try otherMoods(.nasb, nil, you) == [.raf, .jazm])
        #expect(try otherMoods(.nasb, nil, split) == [.raf])
        #expect(try otherMoods(.raf, nil, split).isEmpty)
    }
}
