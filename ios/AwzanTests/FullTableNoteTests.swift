// The note over the Full table's grid: which words have one, and what it names.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@Suite("The Full table's note") @MainActor
struct FullTableNoteTests {
    private let everyMood: Set<IrabState> = [.raf, .nasb, .jazm]

    /// The pronouns outlined in a question's peek, right to left as the grid reads.
    private func outlined(_ peek: QuizPeekModel) -> [String] {
        peek.cells.filter { $0.mark == .met }.map(\.pronoun)
    }

    // MARK: A mabnī present

    /// تُحَلَّيْنَ drawn as أَنْتُنَّ from the majzūm chart, marfūʿ and mabnī both right: the marfūʿ
    /// chart, أَنْتِ and أَنْتُنَّ outlined, and the note names أَنْتُنَّ.
    @Test(arguments: Mood.allCases)
    func aMabniWordsNoteNamesItsPronoun(mood: Mood) throws {
        let peek = try FullTableCards.peek(try FullTableCards.card(
            "حلو", .ii, mood, .p2fp, voice: .majhul, irab: [.raf, .mabni], doer: [.p2fs, .p2fp]))
        #expect(peek.chartLabel == "Form II · muḍāriʿ · majhūl · marfūʿ")
        #expect(outlined(peek) == ["أَنْتِ", "أَنْتُنَّ"])
        #expect(peek.note == .mabniPresent(slot: .p2fp, word: "تُحَلَّيْنَ"))
    }

    /// The same letters drawn as أَنْتِ: أَنْتُنَّ is right too, so the note is the same.
    @Test func aMurabWordThatIsMabniTooHasTheNote() throws {
        let peek = try FullTableCards.peek(try FullTableCards.card(
            "حلو", .ii, .raf, .p2fs, voice: .majhul, irab: [.raf, .mabni], doer: [.p2fs, .p2fp]))
        #expect(peek.note == .mabniPresent(slot: .p2fp, word: "تُحَلَّيْنَ"))
    }

    /// هُنَّ, on a card that grades her alone right and on a word to write.
    @Test func hunnaHasTheNote() throws {
        let nasb = try #require(ChartShape(tense: .mudari, voice: .malum, mood: .nasb))
        for question in [try FullTableCards.card("نصر", .i, .nasb, .p3fp, irab: [.mabni], doer: [.p3fp]),
                         try FullTableCards.write("نصر", .i, nasb, .p3fp)] {
            let peek = try FullTableCards.peek(question)
            #expect(outlined(peek) == ["هُنَّ"])
            #expect(peek.note == .mabniPresent(slot: .p3fp, word: "يَنْصُرْنَ"))
        }
    }

    /// A past هُنَّ and a command أَنْتُنَّ are mabnī with nothing to explain.
    @Test func aPastAndACommandHaveNone() throws {
        let command = try #require(ChartShape(tense: .amr, voice: .malum, mood: nil))
        #expect(try FullTableCards.peek(FullTableCards.write("نصر", .i, .madiMalum, .p3fp)).note == nil)
        #expect(try FullTableCards.peek(FullTableCards.write("نصر", .i, command, .p2fp)).note == nil)
    }

    // MARK: A reading in another mood's chart

    /// تُسَامِي from the marfūʿ chart: هِيَ and أَنْتَ outlined, and أَنْتِ is in the other two.
    @Test func theMarfuChartNamesTheOtherTwoMoods() throws {
        let peek = try FullTableCards.peek(try FullTableCards.card(
            "سمو", .iii, .raf, .p3fs, irab: everyMood, doer: [.p3fs, .p2ms, .p2fs]))
        #expect(peek.chartLabel == "Form III · muḍāriʿ · maʿrūf · marfūʿ")
        #expect(outlined(peek) == ["هِيَ", "أَنْتَ"])
        #expect(peek.note == .sameWordInOtherMoods(slots: [.p2fs], word: "تُسَامِي", moods: [.nasb, .jazm]))
    }

    /// The same word from the manṣūb or majzūm chart keeps it, and names the marfūʿ two.
    /// أَنْتِ, outlined here, is not named for the third mood.
    @Test(arguments: [Mood.nasb, .jazm])
    func aMansubOrMajzumChartNamesMarfu(mood: Mood) throws {
        let peek = try FullTableCards.peek(try FullTableCards.card(
            "سمو", .iii, mood, .p2fs, irab: everyMood, doer: [.p3fs, .p2ms, .p2fs]))
        #expect(peek.chartLabel == "Form III · muḍāriʿ · maʿrūf · \(mood.term.english)")
        #expect(outlined(peek) == ["أَنْتِ"])
        #expect(peek.note == .sameWordInOtherMoods(slots: [.p3fs, .p2ms], word: "تُسَامِي", moods: [.raf]))
    }

    /// In a quiz of marfūʿ and manṣūb the Iʿrāb row names no majzūm, so neither does the note.
    @Test func onlyTheMoodsTheRowNamesCount() throws {
        let twoMoods = try FullTableCards.card("سمو", .iii, .raf, .p3fs, irab: [.raf, .nasb], doer: [.p3fs, .p2ms, .p2fs])
        #expect(try FullTableCards.peek(twoMoods).note
                == .sameWordInOtherMoods(slots: [.p2fs], word: "تُسَامِي", moods: [.nasb]))
        let marfuAlone = try FullTableCards.card("سمو", .iii, .raf, .p3fs, irab: [.raf], doer: [.p3fs, .p2ms])
        #expect(try FullTableCards.peek(marfuAlone).note == nil)
    }

    /// With no Iʿrāb row, a right pronoun the chart doesn't spell so is told with every mood that does.
    @Test func withNoIrabRowEveryMoodCounts() throws {
        let question = try FullTableCards.card("سمو", .iii, .raf, .p3fs, irab: nil, doer: [.p3fs, .p2ms, .p2fs])
        #expect(try FullTableCards.peek(question).note
                == .sameWordInOtherMoods(slots: [.p2fs], word: "تُسَامِي", moods: [.nasb, .jazm]))
    }

    /// Asked by gender, person and number, the same readings give the same note. With no Iʿrāb
    /// row the marfūʿ chart has none: هِيَ and أَنْتَ alone mark all the same chips.
    @Test func theSplitDoerRowsGiveTheSameNote() throws {
        let split = FullTableCards.DoerRows.genderPersonNumber([.masculine, .feminine], [.second, .third], [.singular])
        func note(_ mood: Mood, _ slot: PronounSlot, irab: Set<IrabState>?) throws -> FullTableNote? {
            let shape = try #require(ChartShape(tense: .mudari, voice: .malum, mood: mood))
            return try FullTableCards.peek(FullTableCards.card("سمو", .iii, shape, slot, irab: irab, doerRows: split)).note
        }
        let inTheOthers = FullTableNote.sameWordInOtherMoods(slots: [.p2fs], word: "تُسَامِي", moods: [.nasb, .jazm])
        let inMarfu = FullTableNote.sameWordInOtherMoods(slots: [.p3fs, .p2ms], word: "تُسَامِي", moods: [.raf])
        #expect(try note(.raf, .p3fs, irab: everyMood) == inTheOthers)
        #expect(try note(.nasb, .p2fs, irab: everyMood) == inMarfu)
        #expect(try note(.nasb, .p2fs, irab: nil) == inMarfu)
        #expect(try note(.raf, .p3fs, irab: nil) == nil)
    }

    /// تَنْصُرُ, both its pronouns in the chart, has none; nor has يَنْصُرُوا, one pronoun's
    /// word in two moods.
    @Test func aChartThatSaysEverythingHasNone() throws {
        let taNsuru = try FullTableCards.card("نصر", .i, .raf, .p3fs, irab: [.raf], doer: [.p3fs, .p2ms])
        #expect(try FullTableCards.peek(taNsuru).note == nil)
        let yansuru = try FullTableCards.card("نصر", .i, .nasb, .p3mp, irab: [.nasb, .jazm], doer: [.p3mp])
        #expect(try FullTableCards.peek(yansuru).note == nil)
    }

    /// A reading in another tense has none: أُسْمِيَ, present أَنَا, is the past's هُوَ too.
    @Test func anotherTensesReadingHasNone() throws {
        let question = try FullTableCards.card("سمو", .iv, .nasb, .p1s, irab: [.nasb, .mabni], doer: [.p1s, .p3ms])
        let peek = try FullTableCards.peek(question)
        #expect(outlined(peek) == ["أَنَا"])
        #expect(peek.note == nil)
    }

    /// Every present of every nāqiṣ verb, the only type with these words, with every mood and
    /// pronoun marked right: each chart draws, and no note names a word's own outlined pronoun.
    @Test func everyNaqisPresentHasAtMostOneNote() throws {
        let (lexicon, conjugation) = try FullTableCards.bundled.get()
        var notes = 0
        for root in lexicon.roots where root.verbType.group == .naqis {
            for form in root.recordedForms {
                for shape in ChartShape.all where shape.tense == .mudari {
                    guard let mood = shape.mood,
                          let words = conjugation.fullTable(ConjugationSpec(root: root, form: form, shape: shape)) else { continue }
                    for slot in [PronounSlot.p3fs, .p2fs, .p3mp, .p3fp, .p2fp] where words[slot] != nil {
                        let question = try FullTableCards.card(root.key, form, mood, slot, voice: shape.voice,
                                                               irab: Set(IrabState.allCases), doer: Set(PronounSlot.allCases))
                        let peek = try FullTableCards.peek(question)
                        guard case .sameWordInOtherMoods(let slots, _, let moods) = peek.note else { continue }
                        notes += 1
                        #expect(Set(outlined(peek)).isDisjoint(with: slots.map(\.term.arabic)))
                        #expect((slots == [.p2fs] && moods == [.nasb, .jazm]) || (slots == [.p3fs, .p2ms] && moods == [.raf]))
                    }
                }
            }
        }
        #expect(notes > 0)
    }
}
