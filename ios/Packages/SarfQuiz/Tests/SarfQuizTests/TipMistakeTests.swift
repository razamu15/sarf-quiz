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
    /// بِعْتُ's takes both in the past alone. A row taking one key on أُكْتِبَ's
    /// card, and a card with no Tense row, spell no other tense.
    @Test func spellsAnotherTenseTooReadsTheTenseRow() throws {
        let ukhtiba = try cards.card("كتب", .iv, .madi, .majhul, nil, .p3ms)
        let bitu = try cards.card("بيع", .i, .madi, .malum, nil, .p1s)
        #expect(try voiceMistake(ukhtiba).spellsAnotherTenseToo)
        #expect(try !voiceMistake(bitu).spellsAnotherTenseToo)
        #expect(try voiceMistake(bitu).severalRight)
        let malumAlone = Confusion.keys(category: .voice, picked: [.voice(.majhul)], wanted: [.voice(.malum)])
        #expect(!TipMistake(malumAlone, in: ukhtiba).spellsAnotherTenseToo)
        let bothVoices = Confusion.keys(category: .voice, picked: [.voice(.malum)],
                                        wanted: [.voice(.malum), .voice(.majhul)])
        #expect(!TipMistake(bothVoices, in: try Self.withoutTenseRow(ukhtiba)).spellsAnotherTenseToo)
    }

    /// The typed-word tests: the same letters with other vowels, and a word that
    /// goes wrong only at its last letter, counted with its marks.
    @Test func theTypedWordTests() {
        func typed(_ text: String, _ accepted: String, divergeAt: Int?) -> TipMistake {
            TipMistake(.typed(category: .produce, text: text, acceptedWord: accepted, divergeAt: divergeAt), in: yaktubu)
        }
        let vowels = typed("يَكْتَبُ", "يَكْتُبُ", divergeAt: 2)
        #expect(vowels.sameLettersOtherVowels)
        #expect(!vowels.divergesAtLastLetter)
        #expect(!typed("يَنْصُرُ", "يَكْتُبُ", divergeAt: 1).sameLettersOtherVowels)
        // Every mark off is still the same letters.
        #expect(typed("يكتب", "يَكْتُبُ", divergeAt: 0).sameLettersOtherVowels)
        #expect(typed("يَكْتُبَ", "يَكْتُبُ", divergeAt: 3).divergesAtLastLetter)
        #expect(!typed("يَكْتُبُ", "يَكْتُبُ", divergeAt: nil).divergesAtLastLetter)
        // يَكْتُبَ's last letter is at 3; يَكْتُبَا runs one past it, to 4.
        #expect(ArabicText.firstDifferingCluster("يَكْتُبَا", "يَكْتُبَ") == 4)
        #expect(!typed("يَكْتُبَا", "يَكْتُبَ", divergeAt: 4).divergesAtLastLetter)
    }

    /// Two picked words with the same letters are a near miss; with other letters, not.
    @Test func pickedWordsCompareTheirLetters() {
        func picked(_ words: [String], for wanted: String) -> TipMistake {
            TipMistake(.keys(category: .derivedPick, picked: words.map { .word($0) }, wanted: [.word(wanted)]),
                       in: yaktubu)
        }
        #expect(picked(["مُسْتَخْرَج"], for: "مُسْتَخْرِج").sameLettersOtherVowels)
        #expect(!picked(["مُخْرَج"], for: "مُسْتَخْرِج").sameLettersOtherVowels)
        // Nothing picked is no near miss, nor the right word picked first beside another.
        #expect(!picked([], for: "مُسْتَخْرِج").sameLettersOtherVowels)
        #expect(!picked(["مُسْتَخْرِج", "مُخْرَج"], for: "مُسْتَخْرِج").sameLettersOtherVowels)
        // Two runs of marks alone share no letters.
        #expect(!picked(["\u{064E}"], for: "\u{064F}").sameLettersOtherVowels)
    }

    /// The tanwīns, the vowels, the shadda, the sukūn and the superscript alif are
    /// all marks, so words that differ only in them have the same letters.
    @Test func everyTashkeelMarkIsTakenOff() {
        let pairs = [("كِتَابً", "كِتَابٌ"), ("كِتَابٍ", "كِتَابُ"), ("مُدَّ", "مُدْ"), ("عَلَىٰ", "عَلَى")]
        for (pickedWord, wantedWord) in pairs {
            let miss = TipMistake(.keys(category: .derivedPick, picked: [.word(pickedWord)], wanted: [.word(wantedWord)]),
                                  in: yaktubu)
            #expect(miss.sameLettersOtherVowels, "\(pickedWord) · \(wantedWord)")
        }
    }

    // The iOS simulator has no exit tests, so these run only under `swift test` on the Mac.
    #if os(macOS)
    /// A test of picked keys read on a typed word is a mistake in a row's table, and stops.
    @Test func aKeyTestOnATypedWordStops() async {
        await #expect(processExitsWith: .failure) {
            let typed = Confusion.typed(category: .produce, text: "يَنْصُرُ", acceptedWord: "يَنْصُرَ", divergeAt: 3)
            _ = TipMistake(typed, in: try QuestionSamples.produce()).severalRight
        }
    }

    @Test func aTypedWordTestOnPickedKeysStops() async {
        await #expect(processExitsWith: .failure) {
            let miss = Confusion.keys(category: .tense, picked: [.tense(.madi)], wanted: [.tense(.mudari)])
            _ = TipMistake(miss, in: try QuestionSamples.parseCard()).divergesAtLastLetter
        }
    }

    @Test func comparingTheLettersOfChipsStops() async {
        await #expect(processExitsWith: .failure) {
            let miss = Confusion.keys(category: .tense, picked: [.tense(.madi)], wanted: [.tense(.mudari)])
            _ = TipMistake(miss, in: try QuestionSamples.parseCard()).sameLettersOtherVowels
        }
    }

    /// A choice question has no Tense row to read.
    @Test func readingTheTenseRowOfAChoiceQuestionStops() async {
        await #expect(processExitsWith: .failure) {
            let miss = Confusion.keys(category: .derivedKind,
                                      picked: [.derivedNounType(.ismMaful), .derivedNounType(.masdar)],
                                      wanted: [.derivedNounType(.ismFail), .derivedNounType(.ismMaful)])
            _ = TipMistake(miss, in: try QuestionSamples.derivedKind()).spellsAnotherTenseToo
        }
    }
    #endif

    /// The card with its Tense row taken off, as a card drawn from one tense.
    private static func withoutTenseRow(_ card: Question) throws -> Question {
        let rows = try #require(parseRows(of: card), "a parse card's response is its rows")
        return Question(category: card.category, wordSpec: card.wordSpec, prompt: card.prompt,
                        response: .parse(rows: rows.filter { $0.axis != .tense }), feedback: card.feedback)
    }

    /// The Voice row's mistake with one voice picked: the card's own.
    private func voiceMistake(_ card: Question) throws -> TipMistake {
        let shape = try #require(card.wordSpec.shape)
        let answer = try cards.answer(card, picking: [.voice: [.voice(shape.voice)]])
        let confusion = try #require(Confusion.all(in: answer).first { $0.category == .voice }, "the Voice row was missed")
        return TipMistake(confusion, in: card)
    }
}
