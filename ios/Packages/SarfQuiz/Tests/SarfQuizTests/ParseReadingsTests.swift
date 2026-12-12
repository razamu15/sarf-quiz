// The readings a parse card's sheet lists, for chosen words: every reading the card grades right, the drawn cell's first.
//
// The reading that leads is what web-prototype/js/quiz/builders/parse.js gives; the others are the English of the
// cells its right chips name, from MeaningService.

import SarfCore
import Testing
@testable import SarfQuiz

/// A parse plan with these chips and verbs.
///
/// Used by: the plans below.
private func parsePlan(tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>, forms: Set<VerbForm>,
                       verbTypes: Set<VerbType>) -> QuizPlan {
    QuizPlan(quizType: .identify, tenses: tenses, voices: voices, moods: moods, forms: forms,
             verbTypes: verbTypes, derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
}

/// Practice's first-open plan. Used by: the tests below.
private let firstOpen = parsePlan(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf], forms: [.i, .ii, .x],
                                  verbTypes: [.salim])
/// Every chart there is, on sound verbs. Used by: the tests below.
private let everyChart = parsePlan(tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul],
                                   moods: [.raf, .nasb, .jazm], forms: [.i, .ii, .x], verbTypes: [.salim])
/// Doubled verbs, both voices. Used by: the tests below.
private let doubledBothVoices = parsePlan(tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf],
                                          forms: [.i, .iii], verbTypes: [.mudaaf])
/// Doubled verbs, maʿrūf alone, so the Voice row is retired. Used by: the tests below.
private let doubledActiveOnly = parsePlan(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                                          forms: [.i, .iii], verbTypes: [.mudaaf])
/// Sound verbs in Form I alone, both voices, so the Form row is retired. Used by: the tests below.
private let formIAloneBothVoices = parsePlan(tenses: [.mudari], voices: [.malum, .majhul], moods: [.raf],
                                             forms: [.i], verbTypes: [.salim])
/// The present in Forms I and IV, both voices, every mood: يُكْتَبُ is both forms' passive. Used by: the tests below.
private let formsIAndIV = parsePlan(tenses: [.mudari], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm],
                                    forms: [.i, .iv], verbTypes: [.salim])
/// The present in naṣb and jazm alone. Used by: the tests below.
private let nasbAndJazm = parsePlan(tenses: [.mudari], voices: [.malum], moods: [.nasb, .jazm], forms: [.i, .ii, .x],
                                    verbTypes: [.salim])
/// The present in naṣb alone, so the Iʿrāb row is retired. Used by: the tests below.
private let nasbOnly = parsePlan(tenses: [.mudari], voices: [.malum], moods: [.nasb], forms: [.i, .ii, .x],
                                 verbTypes: [.salim])
/// The past and the command in Form VI: تَكَاتَبُوا is both. Used by: the tests below.
private let pastAndCommandVI = parsePlan(tenses: [.madi, .amr], voices: [.malum], moods: [.raf], forms: [.vi],
                                         verbTypes: [.salim])
/// The past and the present in Form IV, both voices, rafʿ and naṣb: أُكْتِبَ is both tenses.
/// Used by: the tests below.
private let formIVWithNasb = parsePlan(tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb],
                                       forms: [.iv], verbTypes: [.salim])
/// Doubled verbs' past and command, both voices: مُدَّ is both tenses. Used by: the tests below.
private let doubledPastAndCommand = parsePlan(tenses: [.madi, .amr], voices: [.malum, .majhul], moods: [.raf],
                                              forms: [.i], verbTypes: [.mudaaf])

@Suite("The readings on a parse card's sheet")
struct ParseReadingsTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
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

    /// The readings of the card the plan's live rows make for this word.
    /// Used by: the tests below.
    private func readings(of drawn: DrawnWord, in plan: QuizPlan) throws -> [String] {
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        guard case .parseCard(let live, _) = Relevance(of: pool, droppedForSession: []) else {
            Issue.record("a parse plan's relevance is a parse card's")
            return []
        }
        var random = SeededRandomSource(seed: 0)
        let rows = live.map { $0.row(for: drawn, in: pool, using: &random) }
        return parseReadings(of: drawn, rows: rows, in: pool)
    }

    /// تَنْصُرُ is she and you (m): two readings, by the doer.
    @Test func tansuruReadsAsBothDoers() throws {
        let tansuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        #expect(try readings(of: tansuru, in: firstOpen) == ["she helps / will help", "you (m) help / will help"])
    }

    /// The drawn cell's reading leads, then the others in chart order: drawn as
    /// you (m), تَنْصُرُ reads you first.
    @Test func theDrawnCellsReadingComesFirst() throws {
        let tansuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p2ms)
        #expect(try readings(of: tansuru, in: firstOpen) == ["you (m) help / will help", "she helps / will help"])
    }

    /// يَكْتُبَا is manṣūb and majzūm: two readings, by the iʿrāb.
    @Test func yaktubaReadsAsBothMoods() throws {
        let yaktuba = try drawn("كتب", .i, .mudari, .malum, .nasb, .p3md)
        #expect(try readings(of: yaktuba, in: everyChart)
            == ["they two (m) will not write", "they two (m) did not write"])
    }

    /// يُرَادُّ is both voices: two readings, by the voice.
    @Test func yuradduReadsAsBothVoices() throws {
        let yuraddu = try drawn("ردد", .iii, .mudari, .malum, .raf, .p3ms)
        #expect(try readings(of: yuraddu, in: doubledBothVoices)
            == ["he gives back / will give back", "he is being given back / will be given back"])
    }

    /// A row the card doesn't ask keeps the drawn word's value: with one voice
    /// in the pool, يُرَادُّ reads in its own voice alone.
    @Test func aRowTheCardDoesNotAskAddsNoReading() throws {
        let yuraddu = try drawn("ردد", .iii, .mudari, .malum, .raf, .p3ms)
        #expect(try readings(of: yuraddu, in: doubledActiveOnly) == ["he gives back / will give back"])
    }

    /// A Form row the card doesn't ask keeps the drawn form: يُكْتَبُ is spelt
    /// alike in Forms I and IV, but in a pool of Form I alone it reads as Form I.
    @Test func aFormRowTheCardDoesNotAskAddsNoReading() throws {
        let yuktabu = try drawn("كتب", .i, .mudari, .majhul, .raf, .p3ms)
        #expect(try readings(of: yuktabu, in: formIAloneBothVoices) == ["he is being written / will be written"])
    }

    /// A Tense row the card doesn't ask keeps the drawn tense: تَكَاتَبُوا is past
    /// هُمْ and command أَنْتُمْ, but in a pool of the past alone a doer row of
    /// هُمْ ✓ أَنْتُمْ ✓ reads it as past alone. No row a rule builds does this.
    @Test func aTenseRowTheCardDoesNotAskAddsNoReading() throws {
        let takatabu = try drawn("كتب", .vi, .madi, .malum, nil, .p3mp)
        let pool = WordPool(plan: parsePlan(tenses: [.madi], voices: [.malum], moods: [.raf], forms: [.vi],
                                            verbTypes: [.salim]),
                            lexicon: lexicon, conjugation: conjugation)
        let doer = AxisRow(axis: .doer, selectionRule: .many, options: [
            AnswerOption(key: .pronounSlot(.p3mp), wordSpec: nil, isCorrect: true, governingParticle: nil),
            AnswerOption(key: .pronounSlot(.p2mp), wordSpec: nil, isCorrect: true, governingParticle: nil),
        ])
        #expect(parseReadings(of: takatabu, rows: [doer], in: pool) == ["they (m, 3+) wrote to one another"])
    }

    /// A card with no rows reads the drawn cell alone.
    @Test func noRowsReadTheDrawnCellAlone() throws {
        let tansuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        let pool = WordPool(plan: firstOpen, lexicon: lexicon, conjugation: conjugation)
        #expect(parseReadings(of: tansuru, rows: [], in: pool) == ["she helps / will help"])
    }

    /// A right chip naming a cell spelt differently adds no reading: هُوَ's cell
    /// is يَنْصُرُ, so a doer row with هُوَ ✓ and هِيَ ✓ reads تَنْصُرُ as she alone.
    /// No row a rule builds does this; the readings check the spelling all the same.
    @Test func aChipNamingACellSpeltDifferentlyAddsNoReading() throws {
        let tansuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        let pool = WordPool(plan: firstOpen, lexicon: lexicon, conjugation: conjugation)
        let doer = AxisRow(axis: .doer, selectionRule: .many, options: [
            AnswerOption(key: .pronounSlot(.p3ms), wordSpec: nil, isCorrect: true, governingParticle: nil),
            AnswerOption(key: .pronounSlot(.p3fs), wordSpec: nil, isCorrect: true, governingParticle: nil),
        ])
        #expect(parseReadings(of: tansuru, rows: [doer], in: pool) == ["she helps / will help"])
    }

    /// A right chip naming another form or chart spelt differently adds no
    /// reading: Form III ✓ names تُنَاصِرُ and naṣb ✓ names تَنْصُرَ, so تَنْصُرُ
    /// still reads as itself alone. No row a rule builds does this.
    @Test func aChipNamingAnotherFormOrChartSpeltDifferentlyAddsNoReading() throws {
        let tansuru = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        let pool = WordPool(plan: parsePlan(tenses: [.mudari], voices: [.malum], moods: [.raf, .nasb],
                                            forms: [.i, .iii], verbTypes: [.salim]),
                            lexicon: lexicon, conjugation: conjugation)
        let form = AxisRow(axis: .form, selectionRule: .one, options: [
            AnswerOption(key: .form(.i), wordSpec: nil, isCorrect: true, governingParticle: nil),
            AnswerOption(key: .form(.iii), wordSpec: nil, isCorrect: true, governingParticle: nil),
        ])
        let mood = AxisRow(axis: .mood, selectionRule: .many, options: [
            AnswerOption(key: .irabState(.raf), wordSpec: nil, isCorrect: true, governingParticle: nil),
            AnswerOption(key: .irabState(.nasb), wordSpec: nil, isCorrect: true, governingParticle: nil),
        ])
        #expect(parseReadings(of: tansuru, rows: [form, mood], in: pool) == ["she helps / will help"])
    }

    /// يُكْتَبُ is spelt alike in Forms I and IV, so its Form row marks both and
    /// the sheet reads both, the drawn form first.
    @Test func bothFormsOfYuktabuAreRead() throws {
        let yuktabu = try drawn("كتب", .i, .mudari, .majhul, .raf, .p3ms)
        #expect(try readings(of: yuktabu, in: formsIAndIV)
            == ["he is being written / will be written", "he is being dictated to / will be dictated to"])
        let drawnInIV = try drawn("كتب", .iv, .mudari, .majhul, .raf, .p3ms)
        #expect(drawnInIV.word == yuktabu.word)
        #expect(try readings(of: drawnInIV, in: formsIAndIV)
            == ["he is being dictated to / will be dictated to", "he is being written / will be written"])
    }

    /// Forms are read in case order: يُكْتَبَا with Form I ✓ IV ✓ and naṣb ✓
    /// jazm ✓ reads Form I's two moods, then Form IV's.
    @Test func theFormsAreReadInCaseOrder() throws {
        let yuktaba = try drawn("كتب", .i, .mudari, .majhul, .nasb, .p3md)
        let pool = WordPool(plan: parsePlan(tenses: [.mudari], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm],
                                            forms: [.i, .iv], verbTypes: [.salim]),
                            lexicon: lexicon, conjugation: conjugation)
        let form = AxisRow(axis: .form, selectionRule: .one, options: [
            AnswerOption(key: .form(.i), wordSpec: nil, isCorrect: true, governingParticle: nil),
            AnswerOption(key: .form(.iv), wordSpec: nil, isCorrect: true, governingParticle: nil),
        ])
        let mood = AxisRow(axis: .mood, selectionRule: .many, options: [
            AnswerOption(key: .irabState(.nasb), wordSpec: nil, isCorrect: true, governingParticle: nil),
            AnswerOption(key: .irabState(.jazm), wordSpec: nil, isCorrect: true, governingParticle: nil),
        ])
        #expect(parseReadings(of: yuktaba, rows: [form, mood], in: pool) == [
            "they two (m) will not be written", "they two (m) were not written",
            "they two (m) will not be dictated to", "they two (m) were not dictated to",
        ])
    }

    /// تَكَاتَبُوا is past هُمْ and command أَنْتُمْ, so its Tense and doer rows
    /// mark both and the sheet reads both, the drawn one first.
    @Test func everyRightTenseChipIsRead() throws {
        let past = try drawn("كتب", .vi, .madi, .malum, nil, .p3mp)
        #expect(try readings(of: past, in: pastAndCommandVI)
            == ["they (m, 3+) wrote to one another", "write to one another! (you (m, 3+))"])
        let command = try drawn("كتب", .vi, .amr, .malum, nil, .p2mp)
        #expect(try readings(of: command, in: pastAndCommandVI)
            == ["write to one another! (you (m, 3+))", "they (m, 3+) wrote to one another"])
    }

    /// The other tense is read in whichever chart spells the word: أُكْتِبَ is past
    /// passive and present active manṣūb, and مُدَّ past passive and the command.
    /// Drawn as the present, أُكْتِبَ's mabnī chip names the past, so the present
    /// leads in its own mood.
    @Test func anotherTenseIsReadInWhicheverChartSpellsTheWord() throws {
        let ukItiba = try drawn("كتب", .iv, .madi, .majhul, nil, .p3ms)
        #expect(try readings(of: ukItiba, in: formIVWithNasb) == ["he was dictated to", "I will not dictate to"])
        let ukItibaPresent = try drawn("كتب", .iv, .mudari, .malum, .nasb, .p1s)
        #expect(try readings(of: ukItibaPresent, in: formIVWithNasb) == ["I will not dictate to", "he was dictated to"])
        let mudda = try drawn("مدد", .i, .madi, .majhul, nil, .p3ms)
        #expect(mudda.word == "مُدَّ")
        #expect(try readings(of: mudda, in: doubledPastAndCommand) == ["he was stretched out", "stretch out! (you (m))"])
    }

    /// تَنْصُرَا, manṣūb, collapses the doer three ways and the iʿrāb two: six
    /// readings, each once, the drawn one first.
    @Test func tansuraReadsEveryCellItsChipsName() throws {
        let tansura = try drawn("نصر", .i, .mudari, .malum, .nasb, .p2md)
        #expect(try readings(of: tansura, in: everyChart) == [
            "you two (m) will not help",
            "they two (f) will not help", "you two (f) will not help",
            "they two (f) did not help", "you two (m) did not help", "you two (f) did not help",
        ])
    }

    /// A past dual collapses too: فُتِحْتُمَا is you two (m) and you two (f).
    @Test func aPastDualReadsAsBothDoers() throws {
        let futihtuma = try drawn("فتح", .i, .madi, .majhul, nil, .p2md)
        #expect(try readings(of: futihtuma, in: everyChart) == ["you two (m) were opened", "you two (f) were opened"])
    }

    /// يَنْصُرْنَ, drawn from the manṣūb chart, is mabnī: its chip names every
    /// mood the row offers, so the sheet reads all three, rafʿ first, with no
    /// لَنْ the card never showed leading.
    @Test func aMabniPresentReadsInEveryMoodItsChipNames() throws {
        let yansurna = try drawn("نصر", .i, .mudari, .malum, .nasb, .p3fp)
        #expect(try readings(of: yansurna, in: everyChart) == [
            "they (f, 3+) help / will help", "they (f, 3+) will not help", "they (f, 3+) did not help",
        ])
    }

    /// The chip names the moods its row offers and no others: with naṣb and jazm
    /// alone, تَنْصُرْنَ drawn from the majzūm chart leads in naṣb.
    @Test func aMabniPresentLeadsInTheFirstMoodItsRowOffers() throws {
        let tansurna = try drawn("نصر", .i, .mudari, .malum, .jazm, .p2fp)
        #expect(try readings(of: tansurna, in: nasbAndJazm)
            == ["you (f, 3+) will not help", "you (f, 3+) did not help"])
    }

    /// With one mood in the pool the Iʿrāb row is retired, so no chip names the
    /// others: يَنْصُرْنَ from the manṣūb chart keeps its drawn chart's reading.
    @Test func aMabniPresentWithNoIrabRowKeepsItsChartsReading() throws {
        let yansurna = try drawn("نصر", .i, .mudari, .malum, .nasb, .p3fp)
        #expect(try readings(of: yansurna, in: nasbOnly) == ["they (f, 3+) will not help"])
    }

    /// Nothing changes for the past: نَصَرْنَ's mabnī chip names no mood.
    @Test func aMabniPastReadsAsItself() throws {
        let nasarna = try drawn("نصر", .i, .madi, .malum, nil, .p3fp)
        #expect(try readings(of: nasarna, in: everyChart) == ["they (f, 3+) helped"])
    }

    /// يُكْتَبْنَ, from the manṣūb chart in Forms I and IV, is spelt alike in two
    /// forms and three moods: six readings, the drawn form's rafʿ first.
    @Test func aMabniPresentInTwoFormsReadsEveryFormInEveryMood() throws {
        let yuktabna = try drawn("كتب", .i, .mudari, .majhul, .nasb, .p3fp)
        #expect(try readings(of: yuktabna, in: formsIAndIV) == [
            "they (f, 3+) are being written / will be written",
            "they (f, 3+) will not be written", "they (f, 3+) were not written",
            "they (f, 3+) are being dictated to / will be dictated to",
            "they (f, 3+) will not be dictated to", "they (f, 3+) were not dictated to",
        ])
    }

    // The iOS simulator has no exit tests, so this runs only under `swift test` on the Mac.
    #if os(macOS)
    /// A mabnī present on an iʿrāb row that offers no mood is a mistake in the
    /// code: the row is asked only of a pool with two moods or more.
    @Test func aMabniPresentOnARowOfferingNoMoodStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let lexicon = try LexiconService.load()
            let conjugation = try ConjugationService.load()
            let root = try #require(lexicon.root(forKey: "نصر"))
            let spec = ConjugationSpec(root: root, form: .i, shape: .mudariMalumRaf)
            let yansurna = DrawnWord(conjugationSpec: spec, slot: .p3fp,
                                     word: try #require(conjugation.conjugate(spec, slot: .p3fp)))
            let mabniAlone = AxisRow(axis: .mood, selectionRule: .many, options: [
                AnswerOption(key: .irabState(.mabni), wordSpec: nil, isCorrect: true, governingParticle: nil),
            ])
            _ = parseReadings(of: yansurna, rows: [mabniAlone],
                              in: WordPool(plan: firstOpen, lexicon: lexicon, conjugation: conjugation))
        }
        #expect(standardError(result).contains("is a mabnī present on an iʿrāb row that offers no mood"))
    }
    #endif
}
