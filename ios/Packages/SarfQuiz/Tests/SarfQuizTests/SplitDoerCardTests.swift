// A whole card with the doer split: the slots its rows mark right, its readings, and the sheet's sentence.

import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = SplitDoerSamples

@Suite("A card with the doer split")
struct SplitDoerCardTests {
    // MARK: The slots marked right

    /// The doer row names its slots outright.
    @Test func theDoerRowNamesItsOwnSlots() throws {
        let card = try Samples.card(for: try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p3fs),
                                    in: try Samples.pool(Samples.firstOpen), .pronoun)
        #expect(doerSlotsMarkedRight(by: try Samples.rows(of: card), drawnSlot: .p3fs) == [.p3fs, .p2ms])
    }

    /// Both genders, the 2nd and 3rd persons and the singular name four slots; the two spelt تَنْصُرُ are among them.
    @Test func theThreeRowsNameEverySlotTheyAllMark() throws {
        let card = try Samples.card(for: try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p3fs),
                                    in: try Samples.pool(Samples.firstOpen), .genderPersonNumber)
        #expect(doerSlotsMarkedRight(by: try Samples.rows(of: card), drawnSlot: .p3fs)
            == [.p3ms, .p3fs, .p2ms, .p2fs])
    }

    /// نَنْصُرُ's rows name نَحْنُ alone: أَنَا is not plural, and no other slot is first person.
    @Test func weIsNamedAlone() throws {
        let card = try Samples.card(for: try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p1p),
                                    in: try Samples.pool(Samples.firstOpen), .genderPersonNumber)
        #expect(doerSlotsMarkedRight(by: try Samples.rows(of: card), drawnSlot: .p1p) == [.p1p])
    }

    /// A card that asks nothing of the doer names the drawn slot alone, either way.
    @Test func noDoerRowNamesTheDrawnSlot() {
        for slot in PronounSlot.allCases {
            #expect(doerSlotsMarkedRight(by: [], drawnSlot: slot) == [slot], "\(slot)")
        }
    }

    // MARK: Readings

    /// Every word of a wide pool reads the same whichever way its card asks the doer.
    @Test func bothCardsGiveTheSameReadings() throws {
        let pool = try Samples.pool(Samples.everything)
        var random = SeededRandomSource(seed: 11)
        var compared = 0
        for _ in 0..<300 {
            guard let drawn = pool.draw(meeting: [], using: &random) else { continue }
            let pronoun = try Samples.card(for: drawn, in: pool, .pronoun, seed: 5)
            let split = try Samples.card(for: drawn, in: pool, .genderPersonNumber, seed: 5)
            #expect(split.feedback.readings == pronoun.feedback.readings, "\(drawn.word)")
            compared += 1
        }
        #expect(compared > 250)
    }

    /// تَكَاتَبُوا reads as both its tenses.
    @Test func aWordOfTwoTensesReadsAsBoth() throws {
        let pool = try Samples.pool(Samples.pastAndCommandVI)
        let drawn = try Samples.drawn("كتب", .vi, .madi, .malum, nil, .p3mp)
        let split = try Samples.card(for: drawn, in: pool, .genderPersonNumber)
        let pronoun = try Samples.card(for: drawn, in: pool, .pronoun)
        #expect(split.feedback.readings.count == 2)
        #expect(split.feedback.readings == pronoun.feedback.readings)
    }

    // MARK: The sheet's sentence

    /// تَنْصُرُ's readings differ in gender and person.
    @Test func theSentenceNamesTheRowsTheReadingsDifferIn() throws {
        let card = try Samples.card(for: try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p3fs),
                                    in: try Samples.pool(Samples.firstOpen), .genderPersonNumber)
        #expect(card.feedback.explanation.hasSuffix(" One written form, several readings: gender and person."))
    }

    /// أَنْصُرُ and نَنْصُرُ take two chips on a row from one reading, so the sentence names nothing.
    @Test func oneReadingIsNotSeveral() throws {
        let pool = try Samples.pool(Samples.firstOpen)
        for slot in [PronounSlot.p1s, .p1p] {
            let card = try Samples.card(for: try Samples.drawn("نصر", .i, .mudari, .malum, .raf, slot), in: pool,
                                        .genderPersonNumber)
            #expect(!card.feedback.explanation.contains("several readings"), "\(slot)")
        }
    }

    /// تَرْمِينَ's readings differ in number.
    @Test func twoNumbersAreSeveralReadings() throws {
        let card = try Samples.card(for: try Samples.drawn("رمي", .i, .mudari, .malum, .raf, .p2fs),
                                    in: try Samples.pool(Samples.defectivePresent), .genderPersonNumber)
        #expect(card.feedback.explanation.hasSuffix(" One written form, several readings: number."))
    }

    /// تَكَاتَبُوا's readings differ in tense and person.
    @Test func twoTensesAndTwoPersons() throws {
        let card = try Samples.card(for: try Samples.drawn("كتب", .vi, .madi, .malum, nil, .p3mp),
                                    in: try Samples.pool(Samples.pastAndCommandVI), .genderPersonNumber)
        #expect(card.feedback.explanation.hasSuffix(" One written form, several readings: tense and person."))
    }

    /// Up to the last sentence, the sheet says the same of a word either way.
    @Test func theRestOfTheSentenceIsTheSame() throws {
        let pool = try Samples.pool(Samples.firstOpen)
        let drawn = try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        let split = try Samples.card(for: drawn, in: pool, .genderPersonNumber).feedback.explanation
        let pronoun = try Samples.card(for: drawn, in: pool, .pronoun).feedback.explanation
        let lesson = " One written form, several readings"
        #expect(split.components(separatedBy: lesson).first == pronoun.components(separatedBy: lesson).first)
    }
}
