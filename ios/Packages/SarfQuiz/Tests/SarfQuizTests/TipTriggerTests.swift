// Each kind of trigger, firing and silent, on a wrong verdict of a real word.
//
// What each case tests is the JS's `when` of the tips that use it
// (web-prototype/js/tips/tips.js).

import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = QuestionSamples

@Suite("Tip triggers")
struct TipTriggerTests {
    /// The parse sample, تَنْصُرُ: present active marfūʿ, she.
    private let card: Question

    init() throws {
        card = try Samples.parseCard()
    }

    @Test func alwaysFiresOnAnyMiss() {
        #expect(TipTrigger.always.fires(on: Self.keys(.form, picked: [.form(.iii)], wanted: [.form(.i)]), in: card))
    }

    @Test func missedNeedsTheKeyRightAndUnpicked() {
        let trigger = TipTrigger.missed(.tense(.mudari))
        #expect(trigger.fires(on: Self.keys(.tense, picked: [.tense(.madi)], wanted: [.tense(.mudari)]), in: card))
        #expect(!trigger.fires(on: Self.keys(.tense, picked: [.tense(.mudari)], wanted: [.tense(.madi)]), in: card))
        #expect(!trigger.fires(on: Self.keys(.tense, picked: [.tense(.amr)], wanted: [.tense(.madi)]), in: card))
    }

    @Test func wantedNeedsTheKeyRightPickedOrNot() {
        let trigger = TipTrigger.wanted(.irabState(.jazm))
        let nasbForJazm = Self.keys(.mood, picked: [.irabState(.nasb)], wanted: [.irabState(.jazm)])
        #expect(trigger.fires(on: nasbForJazm, in: card))
        let halfOfBoth = Self.keys(.mood, picked: [.irabState(.jazm)], wanted: [.irabState(.nasb), .irabState(.jazm)])
        #expect(trigger.fires(on: halfOfBoth, in: card))
        #expect(!trigger.fires(on: Self.keys(.mood, picked: [.irabState(.jazm)], wanted: [.irabState(.raf)]), in: card))
    }

    @Test func pickedWronglyNeedsTheKeyPickedAndNotRight() {
        let trigger = TipTrigger.pickedWrongly(.irabState(.raf))
        #expect(trigger.fires(on: Self.keys(.mood, picked: [.irabState(.raf)], wanted: [.irabState(.nasb)]), in: card))
        let rafWasRight = Self.keys(.mood, picked: [.irabState(.raf), .irabState(.nasb)], wanted: [.irabState(.raf)])
        #expect(!trigger.fires(on: rafWasRight, in: card))
        #expect(!trigger.fires(on: Self.keys(.mood, picked: [.irabState(.jazm)], wanted: [.irabState(.nasb)]), in: card))
    }

    /// هِيَ for أَنْتَ and أَنْتَ for هِيَ both fire; هُوَ for either does not.
    @Test func confusedFiresEitherWayRound() {
        let trigger = TipTrigger.confused(.pronounSlot(.p3fs), .pronounSlot(.p2ms))
        #expect(trigger.fires(on: Self.keys(.doer, picked: [.pronounSlot(.p3fs)], wanted: [.pronounSlot(.p2ms)]), in: card))
        #expect(trigger.fires(on: Self.keys(.doer, picked: [.pronounSlot(.p2ms)], wanted: [.pronounSlot(.p3fs)]), in: card))
        #expect(!trigger.fires(on: Self.keys(.doer, picked: [.pronounSlot(.p3ms)], wanted: [.pronounSlot(.p3fs)]), in: card))
    }

    @Test func touchesFiresOnAKeyPickedOrRight() {
        let trigger = TipTrigger.touches([.pronounSlot(.p3fp), .pronounSlot(.p2fp)])
        #expect(trigger.fires(on: Self.keys(.doer, picked: [.pronounSlot(.p3fp)], wanted: [.pronounSlot(.p3ms)]), in: card))
        #expect(trigger.fires(on: Self.keys(.doer, picked: [.pronounSlot(.p3ms)], wanted: [.pronounSlot(.p2fp)]), in: card))
        #expect(!trigger.fires(on: Self.keys(.doer, picked: [.pronounSlot(.p3ms)], wanted: [.pronounSlot(.p3fs)]), in: card))
    }

    /// On تَنْصُرُ, a muḍāriʿ: maʿrūf picked for majhūl fires only the muḍāriʿ's
    /// trigger, and the opposite pick neither. A derived noun has no tense.
    @Test func pickedOnTenseReadsTheWordsTense() throws {
        let malumForMajhul = Self.keys(.voice, picked: [.voice(.malum)], wanted: [.voice(.majhul)])
        let onMudari = TipTrigger.pickedOnTense(.mudari, picked: .voice(.malum), wanted: .voice(.majhul))
        let onMadi = TipTrigger.pickedOnTense(.madi, picked: .voice(.malum), wanted: .voice(.majhul))
        #expect(onMudari.fires(on: malumForMajhul, in: card))
        #expect(!onMadi.fires(on: malumForMajhul, in: card))
        #expect(!onMudari.fires(on: malumForMajhul, in: try Samples.derivedPick()))
        let majhulForMalum = Self.keys(.voice, picked: [.voice(.majhul)], wanted: [.voice(.malum)])
        #expect(!onMudari.fires(on: majhulForMalum, in: card))
    }

    /// On تَنْصُرُ, a muḍāriʿ: majhūl picked for maʿrūf and maʿrūf for majhūl both
    /// fire; on the past, neither does; nor maʿrūf picked for maʿrūf beside majhūl.
    @Test func confusedOnTenseFiresEitherWayRoundOnTheWordsTense() {
        let onMudari = TipTrigger.confusedOnTense(.mudari, .voice(.malum), .voice(.majhul))
        let onMadi = TipTrigger.confusedOnTense(.madi, .voice(.malum), .voice(.majhul))
        let majhulForMalum = Self.keys(.voice, picked: [.voice(.majhul)], wanted: [.voice(.malum)])
        let malumForMajhul = Self.keys(.voice, picked: [.voice(.malum)], wanted: [.voice(.majhul)])
        #expect(onMudari.fires(on: majhulForMalum, in: card))
        #expect(onMudari.fires(on: malumForMajhul, in: card))
        #expect(!onMadi.fires(on: majhulForMalum, in: card))
        let malumLeftAlone = Self.keys(.voice, picked: [.voice(.malum)], wanted: [.voice(.malum)])
        #expect(!onMudari.fires(on: malumLeftAlone, in: card))
    }

    @Test func severalRightCountsTheRightKeys() {
        let both = Self.keys(.voice, picked: [.voice(.malum)], wanted: [.voice(.malum), .voice(.majhul)])
        #expect(TipTrigger.severalRight.fires(on: both, in: card))
        #expect(!TipTrigger.severalRight.fires(on: Self.keys(.voice, picked: [], wanted: [.voice(.malum)]), in: card))
    }

    /// One of هِيَ and أَنْتَ fires; هِيَ and هُوَ, as many picks as right ones,
    /// does not, nor both and a wrong one, nor a miss with one right answer.
    @Test func severalRightFewerPickedNeedsFewerPicksThanRightKeys() {
        let trigger = TipTrigger.severalRightFewerPicked
        let wanted: [OptionKey] = [.pronounSlot(.p3fs), .pronounSlot(.p2ms)]
        #expect(trigger.fires(on: Self.keys(.doer, picked: [.pronounSlot(.p3fs)], wanted: wanted), in: card))
        let asMany: [OptionKey] = [.pronounSlot(.p3fs), .pronounSlot(.p3ms)]
        #expect(!trigger.fires(on: Self.keys(.doer, picked: asMany, wanted: wanted), in: card))
        let tooMany: [OptionKey] = [.pronounSlot(.p3fs), .pronounSlot(.p2ms), .pronounSlot(.p3ms)]
        #expect(!trigger.fires(on: Self.keys(.doer, picked: tooMany, wanted: wanted), in: card))
        #expect(!trigger.fires(on: Self.keys(.doer, picked: [], wanted: [.pronounSlot(.p3fs)]), in: card))
    }

    /// Marfūʿ and manṣūb picked for a marfūʿ word fires, and so does يَكْتُبَا's
    /// pair with marfūʿ beside it. A right state left out does not, whichever of
    /// the pair it is, with a wrong one picked or without, nor wrong states alone,
    /// nor the right one alone.
    @Test func everyRightPickedAndMoreNeedsEveryRightKeyAndAnother() {
        let trigger = TipTrigger.everyRightPickedAndMore
        let raf = OptionKey.irabState(.raf), nasb = OptionKey.irabState(.nasb)
        let jazm = OptionKey.irabState(.jazm), mabni = OptionKey.irabState(.mabni)
        #expect(trigger.fires(on: Self.keys(.mood, picked: [raf, nasb], wanted: [raf]), in: card))
        #expect(trigger.fires(on: Self.keys(.mood, picked: [nasb, jazm, raf], wanted: [nasb, jazm]), in: card))
        #expect(!trigger.fires(on: Self.keys(.mood, picked: [nasb, raf, mabni], wanted: [nasb, jazm]), in: card))
        #expect(!trigger.fires(on: Self.keys(.mood, picked: [jazm, raf, mabni], wanted: [nasb, jazm]), in: card))
        #expect(!trigger.fires(on: Self.keys(.mood, picked: [nasb, jazm], wanted: [raf]), in: card))
        #expect(!trigger.fires(on: Self.keys(.mood, picked: [nasb], wanted: [nasb, jazm]), in: card))
        #expect(!trigger.fires(on: Self.keys(.mood, picked: [nasb], wanted: [raf]), in: card))
        #expect(!trigger.fires(on: Self.keys(.mood, picked: [raf], wanted: [raf]), in: card))
    }

    /// يَنْصُرْنَ, 3fp, wants mabnī; تَنْصُرُ, 3fs, is not on the slots; a
    /// derived noun has no slot.
    @Test func wantedOnSlotsReadsTheWordsSlot() throws {
        let trigger = TipTrigger.wantedOnSlots(.irabState(.mabni), [.p3fp, .p2fp])
        let mabniMissed = Self.keys(.mood, picked: [.irabState(.raf)], wanted: [.irabState(.mabni)])
        #expect(trigger.fires(on: mabniMissed, in: try Self.card(drawnAt: .p3fp)))
        #expect(!trigger.fires(on: mabniMissed, in: card))
        #expect(!trigger.fires(on: mabniMissed, in: try Samples.derivedPick()))
        let rafMissed = Self.keys(.mood, picked: [.irabState(.mabni)], wanted: [.irabState(.raf)])
        #expect(!trigger.fires(on: rafMissed, in: try Self.card(drawnAt: .p3fp)))
    }

    /// The meaning sample's word is manṣūb; the parse sample's is marfūʿ; a
    /// derived noun has no mood.
    @Test func drawnInMoodsReadsTheWordsMood() throws {
        let trigger = TipTrigger.drawnInMoods([.nasb, .jazm])
        let miss = Self.keys(.fromMeaning, picked: [.word("تَنْصُرْ")], wanted: [.word("تُنْصَرَ")])
        #expect(trigger.fires(on: miss, in: try Samples.fromMeaning()))
        #expect(!trigger.fires(on: miss, in: card))
        #expect(!trigger.fires(on: miss, in: try Samples.derivedPick()))
    }

    /// A row with two right keys, on a card whose Tense row takes another tense
    /// besides the word's own, fires. One right key does not, nor a Tense row of
    /// the word's tense alone, as on the sample, nor a card with no Tense row.
    @Test func readingsSpanTwoTensesReadsTheRowAndTheCardsTenseRow() throws {
        let trigger = TipTrigger.readingsSpanTwoTenses
        let twoTenses = try Self.card(tenseRowRight: [.madi, .mudari])
        #expect(trigger.fires(on: Self.bothVoices, in: twoTenses))
        #expect(!trigger.fires(on: Self.malumAlone, in: twoTenses))
        #expect(!trigger.fires(on: Self.bothVoices, in: card))
        #expect(!trigger.fires(on: Self.bothVoices, in: try Self.cardWithNoTenseRow()))
    }

    /// The trigger inside fires, except on a row whose readings span two tenses.
    @Test func readingsInOneTenseKeepsItsTriggerOffATwoTenseRow() throws {
        let trigger = TipTrigger.readingsInOneTense(.severalRight)
        #expect(trigger.fires(on: Self.bothVoices, in: card))
        #expect(!trigger.fires(on: Self.bothVoices, in: try Self.card(tenseRowRight: [.madi, .mudari])))
        #expect(!trigger.fires(on: Self.malumAlone, in: card))
    }

    /// The sample is Form I: a trigger inside fires in a list naming Form I, and
    /// not in one that leaves it out, nor where the trigger inside is silent.
    @Test func drawnInFormsReadsTheWordsForm() {
        let inner = TipTrigger.pickedOnTense(.mudari, picked: .voice(.majhul), wanted: .voice(.malum))
        let majhulForMalum = Self.keys(.voice, picked: [.voice(.majhul)], wanted: [.voice(.malum)])
        #expect(TipTrigger.drawnInForms([.i, .v], inner).fires(on: majhulForMalum, in: card))
        #expect(!TipTrigger.drawnInForms([.ii, .iii, .iv], inner).fires(on: majhulForMalum, in: card))
        #expect(!TipTrigger.drawnInForms([.i], inner).fires(on: Self.bothVoices, in: card))
    }

    /// قُلْتُ, a Form I hollow past, fires the hollow signs; نَصَرْتُ and the sample,
    /// a present, don't.
    @Test func drawnWithPastVoiceSignsReadsTheWordsSigns() throws {
        let hollow = TipTrigger.drawnWithPastVoiceSigns([.hollowFirstVowel],
                                                        .confused(.voice(.malum), .voice(.majhul)))
        #expect(hollow.fires(on: Self.malumAlone, in: try Self.card(pastOf: "قول", .p1s)))
        #expect(!hollow.fires(on: Self.malumAlone, in: try Self.card(pastOf: "نصر", .p1s)))
        #expect(!hollow.fires(on: Self.malumAlone, in: card))
    }

    /// One right key fires; two, as on a Voice row spelled alike in both voices, don't.
    @Test func oneKeyRightNeedsOneRightKey() {
        let trigger = TipTrigger.oneKeyRight(.confused(.voice(.malum), .voice(.majhul)))
        #expect(trigger.fires(on: Self.malumAlone, in: card))
        #expect(!trigger.fires(on: Self.bothVoices, in: card))
    }

    @Test func sameLettersOtherVowelsComparesTheWordPickedOrTyped() throws {
        let trigger = TipTrigger.sameLettersOtherVowels
        let pick = try Samples.derivedPick()
        let nearMiss = Self.keys(.derivedPick, picked: [.word("مُسْتَخْرِج")], wanted: [.word("مُسْتَخْرَج")])
        #expect(trigger.fires(on: nearMiss, in: pick))
        let farMiss = Self.keys(.derivedPick, picked: [.word("مُخْرَج")], wanted: [.word("مُسْتَخْرَج")])
        #expect(!trigger.fires(on: farMiss, in: pick))
        #expect(!trigger.fires(on: Self.keys(.derivedPick, picked: [], wanted: [.word("مُسْتَخْرَج")]), in: pick))
        // The right word itself, picked first beside another, is no near miss.
        let rightAndAnother = Self.keys(.derivedPick, picked: [.word("مُسْتَخْرَج"), .word("مُخْرَج")],
                                        wanted: [.word("مُسْتَخْرَج")])
        #expect(!trigger.fires(on: rightAndAnother, in: pick))
        let produce = try Samples.produce()
        #expect(trigger.fires(on: Self.typed("يَنْصُرُ", divergeAt: 3), in: produce))
        #expect(!trigger.fires(on: Self.typed("يَكْتُبَ", divergeAt: 1), in: produce))
        // Every mark off is still the same letters.
        #expect(trigger.fires(on: Self.typed("ينصر", divergeAt: 0), in: produce))
        // Two runs of marks alone share no letters.
        let marksAlone = Self.keys(.derivedPick, picked: [.word("\u{064E}")], wanted: [.word("\u{064F}")])
        #expect(!trigger.fires(on: marksAlone, in: pick))
    }

    /// The tanwīns, the vowels, the shadda, the sukūn and the superscript alif are
    /// all marks, so words that differ only in them have the same letters.
    @Test func everyTashkeelMarkIsTakenOff() throws {
        let pick = try Samples.derivedPick()
        let pairs = [("كِتَابً", "كِتَابٌ"), ("كِتَابٍ", "كِتَابُ"), ("مُدَّ", "مُدْ"), ("عَلَىٰ", "عَلَى")]
        for (picked, wanted) in pairs {
            let miss = Self.keys(.derivedPick, picked: [.word(picked)], wanted: [.word(wanted)])
            #expect(TipTrigger.sameLettersOtherVowels.fires(on: miss, in: pick), "\(picked) · \(wanted)")
        }
    }

    @Test func otherLettersIsTheTypedWordsLettersDiffering() throws {
        let produce = try Samples.produce()
        #expect(TipTrigger.otherLetters.fires(on: Self.typed("يَكْتُبَ", divergeAt: 1), in: produce))
        #expect(TipTrigger.otherLetters.fires(on: Self.typed("يَنْصُ", divergeAt: 3), in: produce))
        #expect(!TipTrigger.otherLetters.fires(on: Self.typed("يُنْصُرَ", divergeAt: 0), in: produce))
    }

    /// يَنْصُرَ has four letters, so the last is at 3. يَنْصُرَا runs one past it,
    /// to 4, and is silent.
    @Test func divergesAtLastLetterCountsLettersWithTheirMarks() throws {
        let produce = try Samples.produce()
        #expect(TipTrigger.divergesAtLastLetter.fires(on: Self.typed("يَنْصُرُ", divergeAt: 3), in: produce))
        #expect(!TipTrigger.divergesAtLastLetter.fires(on: Self.typed("يَنْصَرَ", divergeAt: 2), in: produce))
        #expect(!TipTrigger.divergesAtLastLetter.fires(on: Self.typed("يَنْصُرَ", divergeAt: nil), in: produce))
        #expect(ArabicText.firstDifferingCluster("يَنْصُرَا", "يَنْصُرَ") == 4)
        #expect(!TipTrigger.divergesAtLastLetter.fires(on: Self.typed("يَنْصُرَا", divergeAt: 4), in: produce))
    }

    // The iOS simulator has no exit tests, so these run only under `swift test` on the Mac.
    #if os(macOS)
    /// A trigger on keys read against a typed word is a mistake in the table,
    /// and stops.
    @Test func aKeyTriggerOnATypedWordStops() async {
        await #expect(processExitsWith: .failure) {
            _ = TipTrigger.missed(.tense(.mudari)).fires(on: Self.typed("يَنْصُرُ", divergeAt: 3), in: try Samples.produce())
        }
    }

    @Test func everyRightPickedAndMoreOnATypedWordStops() async {
        await #expect(processExitsWith: .failure) {
            let miss = Self.typed("يَنْصُرُ", divergeAt: 3)
            _ = TipTrigger.everyRightPickedAndMore.fires(on: miss, in: try Samples.produce())
        }
    }

    @Test func aTypedTriggerOnKeysStops() async {
        await #expect(processExitsWith: .failure) {
            let miss = Self.keys(.tense, picked: [.tense(.madi)], wanted: [.tense(.mudari)])
            _ = TipTrigger.divergesAtLastLetter.fires(on: miss, in: try Samples.parseCard())
        }
    }

    @Test func comparingTheLettersOfChipsStops() async {
        await #expect(processExitsWith: .failure) {
            let miss = Self.keys(.tense, picked: [.tense(.madi)], wanted: [.tense(.mudari)])
            _ = TipTrigger.sameLettersOtherVowels.fires(on: miss, in: try Samples.parseCard())
        }
    }

    /// A choice question has no Tense row to read.
    @Test func readingTheTenseRowOfAChoiceQuestionStops() async {
        await #expect(processExitsWith: .failure) {
            let miss = Self.keys(.derivedKind, picked: [.derivedNounType(.ismMaful), .derivedNounType(.masdar)],
                                 wanted: [.derivedNounType(.ismFail), .derivedNounType(.ismMaful)])
            _ = TipTrigger.readingsSpanTwoTenses.fires(on: miss, in: try Samples.derivedKind())
        }
    }
    #endif

    // MARK: Building the verdicts

    /// Used by: the tests above.
    private static func keys(_ category: JudgementCategory, picked: [OptionKey], wanted: [OptionKey]) -> Confusion {
        .keys(category: category, picked: picked, wanted: wanted)
    }

    /// A typed miss of the produce sample's يَنْصُرَ.
    ///
    /// Used by: the tests above.
    private static func typed(_ text: String, divergeAt: Int?) -> Confusion {
        .typed(category: .produce, text: text, acceptedWord: "يَنْصُرَ", divergeAt: divergeAt)
    }

    /// A Voice row wanting both voices, picked maʿrūf; and one wanting maʿrūf, picked majhūl.
    ///
    /// Used by: the two-tense, form, past-sign and one-key trigger tests above.
    private static let bothVoices = keys(.voice, picked: [.voice(.malum)], wanted: [.voice(.malum), .voice(.majhul)])
    private static let malumAlone = keys(.voice, picked: [.voice(.majhul)], wanted: [.voice(.malum)])

    /// The parse sample with its Tense row's right chips these tenses. A trigger
    /// reads only the rows and the word drawn.
    ///
    /// Used by: the two-tense trigger tests above.
    private static func card(tenseRowRight right: [Tense]) throws -> Question {
        let sample = try Samples.parseCard()
        let tenseRow = AxisRow(axis: .tense, selectionRule: .one, options: Tense.allCases.map {
            AnswerOption(key: .tense($0), wordSpec: nil, isCorrect: right.contains($0), governingParticle: nil)
        })
        return Question(category: sample.category, wordSpec: sample.wordSpec, prompt: sample.prompt,
                        response: .parse(rows: [tenseRow] + otherRowsThanTense(of: sample)), feedback: sample.feedback)
    }

    /// The parse sample without its Tense row, as a card drawn from one tense.
    ///
    /// Used by: readingsSpanTwoTensesReadsTheRowAndTheCardsTenseRow().
    private static func cardWithNoTenseRow() throws -> Question {
        let sample = try Samples.parseCard()
        return Question(category: sample.category, wordSpec: sample.wordSpec, prompt: sample.prompt,
                        response: .parse(rows: otherRowsThanTense(of: sample)), feedback: sample.feedback)
    }

    /// Used by: card(tenseRowRight:), cardWithNoTenseRow().
    private static func otherRowsThanTense(of card: Question) -> [AxisRow] {
        guard case .parse(let rows) = card.response else {
            Issue.record("the parse sample is a parse card")
            return []
        }
        return rows.filter { $0.axis != .tense }
    }

    /// The parse sample as if drawn as this root's Form I past maʿrūf, at this
    /// slot. A trigger reads only the rows and the word drawn.
    ///
    /// Used by: drawnWithPastVoiceSignsReadsTheWordsSigns().
    private static func card(pastOf key: String, _ slot: PronounSlot) throws -> Question {
        let sample = try Samples.parseCard()
        let root = try #require(try LexiconService.load().root(forKey: key))
        let shape = try #require(ChartShape(tense: .madi, voice: .malum, mood: nil))
        return Question(category: sample.category,
                        wordSpec: WordSpec(root: root, form: .i, position: .chartCell(shape: shape, slot: slot)),
                        prompt: sample.prompt, response: sample.response, feedback: sample.feedback)
    }

    /// The parse sample as if drawn at another slot of the same chart. A trigger
    /// reads only the word drawn.
    ///
    /// Used by: wantedOnSlotsReadsTheWordsSlot().
    private static func card(drawnAt slot: PronounSlot) throws -> Question {
        let sample = try Samples.parseCard()
        let root = try #require(try LexiconService.load().root(forKey: sample.wordSpec.rootKey))
        let shape = try #require(sample.wordSpec.shape)
        return Question(category: sample.category,
                        wordSpec: WordSpec(root: root, form: sample.wordSpec.form,
                                           position: .chartCell(shape: shape, slot: slot)),
                        prompt: sample.prompt, response: sample.response, feedback: sample.feedback)
    }
}
