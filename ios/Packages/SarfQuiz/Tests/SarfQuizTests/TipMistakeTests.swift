// The mistake reading: what was picked against what was right, and the word tests a tip table asks.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Tip mistake")
struct TipMistakeTests {
    private let cards: TipCards
    /// يَكْتُبُ's card, for the tests that read only the verdict.
    private let yaktubu: Question

    init() throws {
        cards = try TipCards()
        yaktubu = try cards.card("كتب", .i, .mudari, .malum, .raf, .p3ms)
    }

    private func voice(picked: [Voice], wanted: [Voice]) -> TipMistake {
        TipMistake(.keys(category: .voice, picked: picked.map { .voice($0) }, wanted: wanted.map { .voice($0) }), in: yaktubu)
    }

    /// Majhūl picked where maʿrūf was right is the pair mixed up, either way it is named.
    @Test func oneSaidForTheOtherIsMixedUp() {
        let mistake = voice(picked: [.majhul], wanted: [.malum])
        #expect(mistake.said(.voice(.majhul), for: .voice(.malum)))
        #expect(!mistake.said(.voice(.malum), for: .voice(.majhul)))
        #expect(mistake.mixedUp(.voice(.malum), .voice(.majhul)))
        #expect(mistake.mixedUp(.voice(.majhul), .voice(.malum)))
        #expect(!mistake.severalRight)
        #expect(mistake.category == .voice)
        #expect(mistake.wordSpec == yaktubu.wordSpec)
    }

    /// A wrong key picked beside the right one still counts as said for it.
    @Test func saidHoldsWhenTheRightKeyWasPickedToo() {
        #expect(voice(picked: [.malum, .majhul], wanted: [.malum]).said(.voice(.majhul), for: .voice(.malum)))
    }

    /// One of two right keys picked: the other is left out, and nothing is mixed up.
    @Test func aRightKeyNotPickedIsLeftOut() {
        let mistake = voice(picked: [.malum], wanted: [.malum, .majhul])
        #expect(mistake.leftOut(.voice(.majhul)))
        #expect(!mistake.leftOut(.voice(.malum)))
        #expect(mistake.severalRight)
        #expect(!mistake.mixedUp(.voice(.malum), .voice(.majhul)))
    }

    /// أُكْتِبَ's Voice row takes both voices because the present spells it too;
    /// بِعْتُ's takes both in the past alone.
    @Test func spellsAnotherTenseTooReadsTheTenseRow() throws {
        let ukhtiba = try cards.card("كتب", .iv, .madi, .majhul, nil, .p3ms)
        let bitu = try cards.card("بيع", .i, .madi, .malum, nil, .p1s)
        #expect(try voiceMistake(ukhtiba).spellsAnotherTenseToo)
        #expect(try !voiceMistake(bitu).spellsAnotherTenseToo)
        #expect(try voiceMistake(bitu).severalRight)
    }

    /// The typed-word tests: the same letters with other vowels, other letters,
    /// and a word that goes wrong only at its last letter.
    @Test func theTypedWordTests() {
        func typed(_ text: String, _ accepted: String, divergeAt: Int?) -> TipMistake {
            TipMistake(.typed(category: .produce, text: text, acceptedWord: accepted, divergeAt: divergeAt), in: yaktubu)
        }
        let vowels = typed("يَكْتَبُ", "يَكْتُبُ", divergeAt: 2)
        #expect(vowels.sameLettersOtherVowels)
        #expect(!vowels.otherLetters)
        #expect(!vowels.divergesAtLastLetter)
        let letters = typed("يَنْصُرُ", "يَكْتُبُ", divergeAt: 1)
        #expect(letters.otherLetters)
        #expect(!letters.sameLettersOtherVowels)
        #expect(typed("يَكْتُبَ", "يَكْتُبُ", divergeAt: 3).divergesAtLastLetter)
    }

    /// Two picked words with the same letters are a near miss; with other letters, not.
    @Test func pickedWordsCompareTheirLetters() {
        func picked(_ word: String, for wanted: String) -> TipMistake {
            TipMistake(.keys(category: .derivedPick, picked: [.word(word)], wanted: [.word(wanted)]), in: yaktubu)
        }
        #expect(picked("مُسْتَخْرَج", for: "مُسْتَخْرِج").sameLettersOtherVowels)
        #expect(!picked("مُخْرَج", for: "مُسْتَخْرِج").sameLettersOtherVowels)
    }

    /// The Voice row's mistake with one voice picked: the card's own.
    private func voiceMistake(_ card: Question) throws -> TipMistake {
        let shape = try #require(card.wordSpec.shape)
        let answer = try cards.answer(card, picking: [.voice: [.voice(shape.voice)]])
        let confusion = try #require(Confusion.all(in: answer).first { $0.category == .voice }, "the Voice row was missed")
        return TipMistake(confusion, in: card)
    }
}
