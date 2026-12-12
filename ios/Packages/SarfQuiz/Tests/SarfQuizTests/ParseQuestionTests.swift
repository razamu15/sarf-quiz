// The parse card for chosen words, typed out: its prompt, rows and feedback; and what its entry draws.
//
// Expected values are what web-prototype/js/quiz/builders/parse.js builds for the same cells, with the glossary's
// two words where the JS has its own: مَعْرُوف for مَعْلُوم, and "who the doer can be" for "who the doer is".

import SarfCore
import Testing
@testable import SarfQuiz

/// A parse plan on sound verbs in forms I, II and X, with these chips.
///
/// Used by: the plans below.
private func soundPlan(tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>) -> QuizPlan {
    QuizPlan(quizType: .identify, tenses: tenses, voices: voices, moods: moods, forms: [.i, .ii, .x],
             verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
}

/// Practice's first-open plan: past and present, maʿrūf, marfūʿ. Used by: the tests below.
private let firstOpen = soundPlan(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf])
/// Every chart there is. Used by: the tests below.
private let everyChart = soundPlan(
    tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm])
/// Doubled verbs in forms I and III, both voices, where يُرَادُّ is both. Used by: the tests below.
private let doubledBothVoices = QuizPlan(
    quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf], forms: [.i, .iii],
    verbTypes: [.mudaaf], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
/// The present in Forms I and IV, both voices, where يُكْتَبُ is both forms. Used by: the tests below.
private let formsIAndIV = QuizPlan(
    quizType: .identify, tenses: [.mudari], voices: [.malum, .majhul], moods: [.raf], forms: [.i, .iv],
    verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
/// The past and the command in Form VI, where تَكَاتَبُوا is both tenses. Used by: the tests below.
private let pastAndCommandVI = QuizPlan(
    quizType: .identify, tenses: [.madi, .amr], voices: [.malum], moods: [.raf], forms: [.vi],
    verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
/// Form IV's past and present, both voices, rafʿ and naṣb, where أُكْتِبَ is both
/// tenses. Used by: the tests below.
private let formIVWithNasb = QuizPlan(
    quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb], forms: [.iv],
    verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

@Suite("The parse card for one word")
struct ParseQuestionTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The pool the walk makes for this plan. Used by: the tests below.
    private func pool(_ plan: QuizPlan) -> WordPool {
        WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
    }

    /// The rows relevance says the pool asks. Used by: the tests below.
    private func liveRows(of pool: WordPool) throws -> [ParseAxisRule] {
        guard case .parseCard(let live, _) = Relevance(of: pool, droppedForSession: []) else {
            Issue.record("a parse plan's relevance is a parse card's")
            return []
        }
        return live
    }

    /// The word the service writes for this cell, as a drawn word. Used by: the tests below.
    private func drawn(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                       _ slot: PronounSlot) throws -> DrawnWord {
        let root = try #require(lexicon.root(forKey: key), "\(key) is not in the lexicon")
        let shape = try #require(ChartShape(tense: tense, voice: voice, mood: mood))
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: slot), "\(key) \(form.rawValue) has no such word")
        return DrawnWord(conjugationSpec: spec, slot: slot, word: word)
    }

    /// The card the maker builds for this word, asking the pool's live rows, from a seeded source.
    /// Used by: the tests below.
    private func card(_ drawn: DrawnWord, in pool: WordPool, seed: UInt64 = 0) throws -> Question {
        var random = SeededRandomSource(seed: seed)
        return parseQuestion(asking: try liveRows(of: pool), about: drawn, in: pool, using: &random)
    }

    /// A card's rows. Used by: the tests below.
    private func rows(of question: Question) throws -> [AxisRow] {
        guard case .parse(let rows) = question.response else {
            Issue.record("a parse card's response is its rows")
            return []
        }
        return rows
    }

    // MARK: The maker

    /// تَنْصُرُ, in the first-open pool: Form, Tense and the doer, two of whom are right.
    @Test func theCardForTansuru() throws {
        let firstOpenPool = pool(firstOpen)
        let tansuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        #expect(tansuru.word == "تَنْصُرُ")
        let question = try card(tansuru, in: firstOpenPool)
        #expect(question.category == .parse)
        #expect(question.wordSpec == tansuru.wordSpec)
        #expect(question.prompt == .word(text: "تَنْصُرُ", gloss: "to help"))
        let rows = try rows(of: question)
        try #require(rows.map(\.axis) == [.form, .tense, .doer])
        #expect(rows.map(\.selectionRule) == [.one, .one, .many])
        #expect(rows[0].correctKeys == [.form(.i)])
        #expect(rows[1].correctKeys == [.tense(.mudari)])
        #expect(Set(rows[2].correctKeys) == [.pronounSlot(.p3fs), .pronounSlot(.p2ms)])
        #expect(question.feedback.readings == ["she helps / will help", "you (m) help / will help"])
        expectFeedback(question.feedback, word: "تَنْصُرُ", citation: "نَصَرَ يَنْصُرُ",
                       facts: [.root("نصر"), .formI, .present, .maruf, .marfu, .doer("هِيَ", "she"), .feminine, .singular, .thirdPerson, 
                               .masculine, .singular, .secondPerson, .fathaDamma],
                       notes: [])
    }

    /// Each row is the rule's own row for the word: the maker adds nothing to it.
    @Test func eachRowIsItsRulesRowForTheWord() throws {
        let everyChartPool = pool(everyChart)
        let tansura = try drawn("نصر", .i, .mudari, .malum, .nasb, .p2md)
        let live = try liveRows(of: everyChartPool)
        var forCard = SeededRandomSource(seed: 3)
        let question = parseQuestion(asking: live, about: tansura, in: everyChartPool, using: &forCard)
        var forRows = SeededRandomSource(seed: 3)
        let expected = live.map { $0.row(for: tansura, in: everyChartPool, using: &forRows) }
        #expect(try rows(of: question) == expected)
    }

    /// The rows come in the order they are handed in, one each.
    @Test func theRowsComeInTheOrderGiven() throws {
        let everyChartPool = pool(everyChart)
        let reversed = Array(try liveRows(of: everyChartPool).reversed())
        var random = SeededRandomSource(seed: 0)
        let question = parseQuestion(asking: reversed, about: try drawn("نصر", .i, .madi, .malum, nil, .p3ms),
                                     in: everyChartPool, using: &random)
        #expect(try rows(of: question).map(\.axis) == [.doer, .voice, .mood, .tense, .form])
    }

    // MARK: The feedback

    /// A mazīd form has no bāb, so its card names none and adds no note.
    @Test func aMazidFormNamesNoBab() throws {
        let question = try card(try drawn("كتب", .ii, .madi, .malum, nil, .p3ms), in: pool(firstOpen))
        expectFeedback(question.feedback, word: "كَتَّبَ", citation: "كَتَّبَ يُكَتِّبُ",
                       facts: [.root("كتب"), .formII, .past, .maruf, .doer("هُوَ", "he"), .masculine, .singular, .thirdPerson],
                       notes: [])
    }

    /// A command names no voice and no mood; a past names its voice and no mood.
    @Test func theCommandNamesNoVoiceAndThePastNoMood() throws {
        let everyChartPool = pool(everyChart)
        let unsur = try card(try drawn("نصر", .i, .amr, .malum, nil, .p2ms), in: everyChartPool)
        expectFeedback(unsur.feedback, word: "اُنْصُرْ", citation: "نَصَرَ يَنْصُرُ",
                       facts: [.root("نصر"), .formI, .command, .doer("أَنْتَ", "you (m)"), .masculine, .singular, .secondPerson, .fathaDamma])
        let nusirat = try card(try drawn("نصر", .i, .madi, .majhul, nil, .p3fs), in: everyChartPool)
        expectFeedback(nusirat.feedback, word: "نُصِرَتْ", citation: "نَصَرَ يَنْصُرُ",
                       facts: [.root("نصر"), .formI, .past, .majhul, .doer("هِيَ", "she"), .feminine, .singular, .thirdPerson, .fathaDamma])
    }

    /// تَنْصُرَا collapses two rows, named in card order and joined with "and".
    @Test func twoCollapsedRowsAreNamedTogether() throws {
        let question = try card(try drawn("نصر", .i, .mudari, .malum, .nasb, .p2md), in: pool(everyChart))
        expectFeedback(question.feedback, word: "تَنْصُرَا", citation: "نَصَرَ يَنْصُرُ",
                       facts: [.root("نصر"), .formI, .present, .maruf, .mansub, .doer("أَنْتُمَا", "you two (m)"), 
                               .feminine, .dual, .thirdPerson, .masculine, .dual, .secondPerson, .feminine, .dual, .secondPerson, .fathaDamma],
                       notes: [])
    }

    /// يُرَادُّ is both voices, and the line says so.
    @Test func aWordWrittenAlikeInBothVoicesNamesTheVoiceRow() throws {
        let question = try card(try drawn("ردد", .iii, .mudari, .malum, .raf, .p3ms), in: pool(doubledBothVoices))
        expectFeedback(question.feedback, word: "يُرَادُّ", citation: "رَادَّ يُرَادُّ",
                       facts: [.root("ردد"), .formIII, .present, .maruf, .marfu, .doer("هُوَ", "he"), .masculine, .singular, .thirdPerson],
                       notes: [])
    }

    /// A word no row collapses has no last line.
    @Test func aWordNoRowCollapsesHasNoCollapseLine() throws {
        let question = try card(try drawn("نصر", .i, .madi, .malum, nil, .p3ms), in: pool(firstOpen))
        expectFeedback(question.feedback, word: "نَصَرَ", citation: "نَصَرَ يَنْصُرُ",
                       facts: [.root("نصر"), .formI, .past, .maruf, .doer("هُوَ", "he"), .masculine, .singular, .thirdPerson, .fathaDamma])
    }

    /// يَنْصُرْنَ, drawn from the manṣūb chart, is graded mabnī, and its line says
    /// مَبْنِيّ; its sheet reads every mood the mabnī chip names, rafʿ first.
    @Test func aMabniPresentIsMabniOnItsLineAndReadsInEveryMood() throws {
        let question = try card(try drawn("نصر", .i, .mudari, .malum, .nasb, .p3fp), in: pool(everyChart))
        let mood = try #require(try rows(of: question).first { $0.axis == .mood })
        #expect(mood.correctKeys == [.irabState(.mabni)])
        #expect(question.feedback.readings == [
            "they (f, 3+) help / will help", "they (f, 3+) will not help", "they (f, 3+) did not help",
        ])
        expectFeedback(question.feedback, word: "يَنْصُرْنَ", citation: "نَصَرَ يَنْصُرُ",
                       facts: [.root("نصر"), .formI, .present, .maruf, .mabni, .doer("هُنَّ", "they (f, 3+)"), .feminine, .plural, .thirdPerson, .fathaDamma])
    }

    /// The line says مَبْنِيّ though the card doesn't ask the iʿrāb: with rafʿ
    /// alone the row is retired, and تَنْصُرْنَ is mabnī all the same.
    @Test func aMabniPresentIsMabniOnItsLineWithNoIrabRow() throws {
        let question = try card(try drawn("نصر", .i, .mudari, .malum, .raf, .p2fp), in: pool(firstOpen))
        #expect(try rows(of: question).allSatisfy { $0.axis != .mood })
        expectFeedback(question.feedback, word: "تَنْصُرْنَ", citation: "نَصَرَ يَنْصُرُ",
                       facts: [.root("نصر"), .formI, .present, .maruf, .mabni, .doer("أَنْتُنَّ", "you (f, 3+)"), .feminine, .plural, .secondPerson, .fathaDamma])
    }

    /// يُكْتَبُ is Form I's present passive and Form IV's: the Form row marks
    /// both, the sheet reads both, and the line names the Form row as collapsed.
    @Test func aWordWrittenAlikeInTwoFormsNamesTheFormRow() throws {
        let question = try card(try drawn("كتب", .i, .mudari, .majhul, .raf, .p3ms), in: pool(formsIAndIV))
        let form = try #require(try rows(of: question).first { $0.axis == .form })
        #expect(form.selectionRule == .one)
        #expect(form.correctKeys == [.form(.i), .form(.iv)])
        #expect(question.feedback.readings
            == ["he is being written / will be written", "he is being dictated to / will be dictated to"])
        expectFeedback(question.feedback, word: "يُكْتَبُ", citation: "كَتَبَ يَكْتُبُ",
                       facts: [.root("كتب"), .formI, .present, .majhul, .marfu, .doer("هُوَ", "he"), .masculine, .singular, .thirdPerson, .fathaDamma],
                       notes: [])
    }

    /// تَكَاتَبُوا is past هُمْ and command أَنْتُمْ: the Tense row marks both and
    /// stays one-pick, the doer row wants both pronouns, the sheet reads both,
    /// and the line names the two rows as collapsed.
    @Test func aWordWrittenAlikeInTwoTensesNamesTheTenseRow() throws {
        let question = try card(try drawn("كتب", .vi, .madi, .malum, nil, .p3mp), in: pool(pastAndCommandVI))
        let rows = try rows(of: question)
        try #require(rows.map(\.axis) == [.tense, .doer])
        #expect(rows[0].selectionRule == .one)
        #expect(rows[0].correctKeys == [.tense(.madi), .tense(.amr)])
        #expect(Set(rows[1].correctKeys) == [.pronounSlot(.p3mp), .pronounSlot(.p2mp)])
        #expect(question.feedback.readings
            == ["they (m, 3+) wrote to one another", "write to one another! (you (m, 3+))"])
        expectFeedback(question.feedback, word: "تَكَاتَبُوا", citation: "تَكَاتَبَ يَتَكَاتَبُ",
                       facts: [.root("كتب"), .formVI, .past, .maruf, .doer("هُمْ", "they (m, 3+)"), .masculine, .plural, .thirdPerson],
                       notes: [])
    }

    /// أُكْتِبَ, drawn as present maʿrūf manṣūb أَنَا, is past majhūl هُوَ too: every
    /// row names both readings, the sheet reads both, the drawn one first, and the
    /// line names four rows as collapsed.
    @Test func aWordWhoseTwoTensesDifferInVoiceAndIrabNamesBoth() throws {
        let question = try card(try drawn("كتب", .iv, .mudari, .malum, .nasb, .p1s), in: pool(formIVWithNasb))
        let rows = try rows(of: question)
        try #require(rows.map(\.axis) == [.tense, .mood, .voice, .doer])
        #expect(rows[0].correctKeys == [.tense(.madi), .tense(.mudari)])
        #expect(rows[1].correctKeys == [.irabState(.nasb), .irabState(.mabni)])
        #expect(rows[2].correctKeys == [.voice(.malum), .voice(.majhul)])
        #expect(Set(rows[3].correctKeys) == [.pronounSlot(.p1s), .pronounSlot(.p3ms)])
        #expect(question.feedback.readings == ["I will not dictate to", "he was dictated to"])
        expectFeedback(question.feedback, word: "أُكْتِبَ", citation: "أَكْتَبَ يُكْتِبُ",
                       facts: [.root("كتب"), .formIV, .present, .maruf, .mansub, .doer("أَنَا", "I"), .singular, .firstPerson],
                       notes: [])
    }

    // MARK: The entry

    /// The entry draws a word that meets every row's requirement at once: with
    /// Voice live, every word has its other voice.
    @Test func theEntryDrawsAWordMeetingEveryRow() throws {
        let everyChartPool = pool(everyChart)
        let live = try liveRows(of: everyChartPool)
        #expect(live.contains { $0.axis == .voice } && live.contains { $0.axis == .doer })
        var random = SeededRandomSource(seed: 5)
        for _ in 0..<100 {
            let question = try #require(parseQuestion(asking: live, from: everyChartPool, using: &random))
            guard case .chartCell(let shape, let slot) = question.wordSpec.position,
                  case .word(let text, _) = question.prompt else {
                Issue.record("a parse card is about a chart cell and shows its word")
                continue
            }
            let root = try #require(lexicon.root(forKey: question.wordSpec.rootKey))
            let drawn = DrawnWord(conjugationSpec: ConjugationSpec(root: root, form: question.wordSpec.form, shape: shape),
                                  slot: slot, word: text)
            #expect(DrawRequirement.oppositeVoiceExists.isMet(by: drawn, conjugation: conjugation), "\(text)")
            #expect(DrawRequirement.anotherSlotIsSpeltDifferently.isMet(by: drawn, conjugation: conjugation), "\(text)")
        }
    }

    /// خَرَجَ has no passive, so a pool of it alone can't give the Voice row a word.
    @Test func theEntryIsNilWhenNoWordMeetsEveryRow() throws {
        let walked = pool(soundPlan(tenses: [.madi], voices: [.malum], moods: []))
        let kharaja = walked.candidates.filter { $0.root.key == "خرج" && $0.form == .i }
        try #require(kharaja.count == 1)
        let onlyKharaja = WordPool(plan: walked.plan, candidates: kharaja, contents: walked.contents,
                                   conjugation: conjugation)
        let voice = try #require(ParseAxisRule.all.first { $0.axis == .voice })
        var random = SeededRandomSource(seed: 0)
        #expect(parseQuestion(asking: [voice], from: onlyKharaja, using: &random) == nil)
        // The same pool asked the doer alone has a word.
        let doer = try #require(ParseAxisRule.all.first { $0.axis == .doer })
        #expect(parseQuestion(asking: [doer], from: onlyKharaja, using: &random) != nil)
    }

    /// A pool with no verbs draws nothing: Form IX has no words.
    @Test func theEntryIsNilFromAPoolWithNoVerbs() throws {
        let formIX = pool(QuizPlan(quizType: .identify, tenses: [.madi], voices: [.malum], moods: [], forms: [.ix],
                                   verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)))
        #expect(formIX.candidates.isEmpty)
        let doer = try #require(ParseAxisRule.all.first { $0.axis == .doer })
        var random = SeededRandomSource(seed: 0)
        #expect(parseQuestion(asking: [doer], from: formIX, using: &random) == nil)
    }

    // The iOS simulator has no exit tests, so this runs only under `swift test` on the Mac.
    #if os(macOS)
    /// No rows is a mistake in the code: relevance with none counts no question.
    @Test func noRowsStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let firstOpenPool = WordPool(plan: firstOpen, lexicon: try LexiconService.load(),
                                         conjugation: try ConjugationService.load())
            var random = SeededRandomSource(seed: 0)
            _ = parseQuestion(asking: [], from: firstOpenPool, using: &random)
        }
        #expect(standardError(result).contains("a parse card was asked with no rows"))
    }
    #endif
}
