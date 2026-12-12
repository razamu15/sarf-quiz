// What holds for every parse card the entry draws: every live row, a right chip on each, the doer's spelling, every reading.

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

/// The six standard plans, one whose verbs spell both voices alike, one of
/// Form I alone, where no Form row is asked though Form IV spells some words
/// alike, the present in Forms I and IV, whose passive is one word in both, the
/// past and the command in Forms V and VI, where تَكَاتَبُوا is both tenses, and
/// Form IV's past and present, where أُكْتِبَ is past majhūl and present maʿrūf manṣūb.
///
/// Used by: the tests below.
private let plans: [QuizPlan] = [
    soundPlan(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf]),
    soundPlan(tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf]),
    soundPlan(tenses: [.mudari], voices: [.malum], moods: [.raf]),
    soundPlan(tenses: [.mudari], voices: [.malum], moods: [.raf, .nasb, .jazm]),
    soundPlan(tenses: [.amr], voices: [.malum], moods: [.raf]),
    soundPlan(tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm]),
    QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb],
             forms: [.i, .iii], verbTypes: [.salim, .mudaaf, .ajwafWaw, .ajwafYa], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
    QuizPlan(quizType: .identify, tenses: [.mudari], voices: [.malum, .majhul], moods: [.raf], forms: [.i],
             verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
    // CHOICE: sālim, muḍāʿaf and mithāl wāw, the three types with the most roots spelt alike in I and IV.
    QuizPlan(quizType: .identify, tenses: [.mudari], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm],
             forms: [.i, .iv], verbTypes: [.salim, .mudaaf, .mithalWaw], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
    QuizPlan(quizType: .identify, tenses: [.madi, .amr], voices: [.malum], moods: [.raf], forms: [.v, .vi],
             verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
    QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb],
             forms: [.iv], verbTypes: [.salim, .mudaaf], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
]

@Suite("Parse cards for every drawn word")
struct ParseQuestionPropertyTests {
    /// One card the entry drew, with the pool and the rows it was asked.
    ///
    /// Used by: init, which draws them, and every test below.
    private struct DrawnCard {
        let pool: WordPool
        let live: [ParseAxisRule]
        let question: Question
        let drawn: DrawnWord
        let rows: [AxisRow]
    }

    /// Each plan's pool, and 100 cards drawn from it asking its live rows, from a seeded source.
    private let cards: [DrawnCard]
    private let conjugation: ConjugationService

    init() throws {
        let lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
        var cards: [DrawnCard] = []
        for plan in plans {
            let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
            guard case .parseCard(let live, _) = Relevance(of: pool, droppedForSession: []) else {
                throw NotAParseCard()
            }
            var random = SeededRandomSource(seed: 17)
            for _ in 0..<100 {
                let question = try #require(parseQuestion(asking: live, from: pool, using: &random))
                guard case .chartCell(let shape, let slot) = question.wordSpec.position,
                      case .word(let text, _) = question.prompt,
                      case .parse(let rows) = question.response else { throw NotAParseCard() }
                let root = try #require(lexicon.root(forKey: question.wordSpec.rootKey))
                let drawn = DrawnWord(conjugationSpec: ConjugationSpec(root: root, form: question.wordSpec.form,
                                                                       shape: shape),
                                      slot: slot, word: text)
                cards.append(DrawnCard(pool: pool, live: live, question: question, drawn: drawn, rows: rows))
            }
        }
        self.cards = cards
    }

    /// A parse plan made something other than a parse card. Used by: init.
    private struct NotAParseCard: Error {}

    /// A card never ships missing a live row: every one, in card order, each
    /// picked as its rule says.
    @Test func everyCardAsksEveryLiveRowInCardOrder() {
        #expect(cards.count == plans.count * 100)
        for card in cards {
            #expect(card.rows.map(\.axis) == card.live.map(\.axis), "\(card.drawn.word)")
            #expect(card.rows.map(\.selectionRule) == card.live.map(\.selectionRule), "\(card.drawn.word)")
        }
    }

    /// Every row has a right chip.
    @Test func everyRowHasARightChip() {
        for card in cards {
            #expect(card.rows.allSatisfy { !$0.correctKeys.isEmpty }, "\(card.drawn.word)")
        }
    }

    /// The doer's right chips are exactly the slots spelt like the word, in its
    /// chart or in a chart of another tense the pool holds.
    @Test func theDoersRightChipsAreTheSlotsSpeltLikeTheWord() {
        var otherTenses = 0
        for card in cards {
            guard let doer = card.rows.first(where: { $0.axis == .doer }) else { continue }
            let spec = card.drawn.conjugationSpec
            var speltAlike = Set(spec.tense.slots.filter { conjugation.conjugate(spec, slot: $0) == card.drawn.word })
            let ownChart = speltAlike
            for shape in card.pool.charts where shape.tense != spec.tense {
                let cellSpec = ConjugationSpec(root: spec.root, form: spec.form, shape: shape)
                speltAlike.formUnion(shape.tense.slots.filter { conjugation.conjugate(cellSpec, slot: $0) == card.drawn.word })
            }
            #expect(Set(doer.correctKeys) == Set(speltAlike.map(OptionKey.pronounSlot)), "\(card.drawn.word)")
            if speltAlike != ownChart { otherTenses += 1 }
        }
        // تَكَاتَبُوا-shaped words, whose doer is named by another tense too, are among the cards.
        #expect(otherTenses > 0)
    }

    /// The card shows the word the service writes at its word spec, with its
    /// form's gloss, and that word meets every live row's draw requirement.
    @Test func theCardShowsItsDrawnWord() throws {
        for card in cards {
            let spec = card.drawn.conjugationSpec
            let rootForm = try #require(spec.root.forms[spec.form])
            #expect(conjugation.conjugate(spec, slot: card.drawn.slot) == card.drawn.word)
            #expect(card.question.prompt == .word(text: card.drawn.word, gloss: rootForm.quizMeaning))
            #expect(card.question.category == .parse)
            for requirement in card.live.compactMap(\.drawRequirement) {
                #expect(requirement.isMet(by: card.drawn, conjugation: conjugation), "\(card.drawn.word) \(requirement)")
            }
        }
    }

    /// The readings start with the drawn cell's and repeat none. A mabnī
    /// present on a card asking its iʿrāb starts with the first mood the row
    /// offers instead, since its drawn chart is no fact about it.
    @Test func theReadingsStartWithTheDrawnCellsAndRepeatNone() throws {
        var mabniLeads = 0
        for card in cards {
            let readings = card.question.feedback.readings
            let spec = card.drawn.conjugationSpec
            var leading = spec
            if let mood = card.rows.first(where: { $0.axis == .mood }), spec.tense == .mudari,
               card.drawn.slot.mudariEndingClass == .mabni {
                let firstMood = try #require(Mood.allCases.first { mood.options.map(\.key).contains(.irabState(IrabState($0))) })
                let shape = try #require(ChartShape(tense: .mudari, voice: spec.voice, mood: firstMood))
                leading = ConjugationSpec(root: spec.root, form: spec.form, shape: shape)
                if leading != spec { mabniLeads += 1 }
            }
            #expect(readings.first == MeaningService.verbMeaning(leading, slot: card.drawn.slot), "\(card.drawn.word)")
            #expect(Set(readings).count == readings.count, "\(card.drawn.word): \(readings)")
        }
        // Mabnī presents drawn from the manṣūb or majzūm chart are among the cards.
        #expect(mabniLeads > 0)
    }

    /// Every reading is the English of a cell of the same root spelt as the
    /// word, in one of the pool's charts and one of the forms its Form row marks
    /// right (the drawn form, where no Form row is asked).
    @Test func everyReadingIsACellSpeltAsTheWord() {
        for card in cards {
            let spec = card.drawn.conjugationSpec
            let forms = card.rows.first { $0.axis == .form }?.correctKeys.compactMap { key -> VerbForm? in
                guard case .form(let form) = key else { return nil }
                return form
            } ?? [spec.form]
            var speltAlike: Set<String> = []
            for form in forms {
                for shape in card.pool.charts {
                    let cellSpec = ConjugationSpec(root: spec.root, form: form, shape: shape)
                    for slot in shape.tense.slots where conjugation.conjugate(cellSpec, slot: slot) == card.drawn.word {
                        if let reading = MeaningService.verbMeaning(cellSpec, slot: slot) { speltAlike.insert(reading) }
                    }
                }
            }
            #expect(Set(card.question.feedback.readings).isSubset(of: speltAlike), "\(card.drawn.word)")
        }
    }

    /// The Form row's right chips are exactly the forms the card offers that
    /// write this cell alike: the drawn form, and Form IV's يُكْتَبُ beside Form I's.
    @Test func theFormRowsRightChipsAreTheFormsSpeltLikeTheWord() {
        var twoForms = 0
        for card in cards {
            guard let form = card.rows.first(where: { $0.axis == .form }) else { continue }
            let spec = card.drawn.conjugationSpec
            let speltAlike = form.options.map(\.key).filter { key in
                guard case .form(let offered) = key else { return false }
                let cellSpec = ConjugationSpec(root: spec.root, form: offered, shape: spec.shape)
                return conjugation.conjugate(cellSpec, slot: card.drawn.slot) == card.drawn.word
            }
            #expect(form.correctKeys == speltAlike, "\(card.drawn.word)")
            #expect(form.correctKeys.contains(.form(spec.form)), "\(card.drawn.word)")
            if form.correctKeys.count > 1 { twoForms += 1 }
        }
        // يُكْتَبُ-shaped words are among the cards.
        #expect(twoForms > 0)
    }

    /// Every right chip is read: the drawn cell with one row's value changed to
    /// another right chip of that row is on the sheet. A tense, a doer, a voice or
    /// an iʿrāb that only another tense spells is read in some chart of that tense
    /// the pool holds: أُكْتِبَ's maʿrūf and manṣūb are its present.
    @Test func everyRightChipIsRead() throws {
        var namedByAnotherTense = 0
        for card in cards {
            let spec = card.drawn.conjugationSpec
            let readings = card.question.feedback.readings
            // The readings of the cells of another tense spelt as the word, by tense, voice, iʿrāb and slot.
            var otherTenseReadings: [(tense: Tense, voice: Voice, state: IrabState, slot: PronounSlot,
                                      reading: String)] = []
            for shape in card.pool.charts where shape.tense != spec.tense {
                let cellSpec = ConjugationSpec(root: spec.root, form: spec.form, shape: shape)
                for slot in shape.tense.slots where conjugation.conjugate(cellSpec, slot: slot) == card.drawn.word {
                    // A past, a command and nūn al-niswa are mabnī; a muʿrab present takes its chart's mood.
                    var state = IrabState.mabni
                    if shape.tense == .mudari, slot.mudariEndingClass == .murab, let mood = shape.mood {
                        state = IrabState(mood)
                    }
                    if let reading = MeaningService.verbMeaning(cellSpec, slot: slot) {
                        otherTenseReadings.append((shape.tense, shape.voice, state, slot, reading))
                    }
                }
            }
            for row in card.rows {
                for key in row.correctKeys {
                    var cell = (spec: spec, slot: card.drawn.slot)
                    switch key {
                    case .voice(let voice):
                        guard let shape = ChartShape(tense: spec.tense, voice: voice, mood: spec.mood),
                              conjugation.conjugate(ConjugationSpec(root: spec.root, form: spec.form, shape: shape),
                                                    slot: card.drawn.slot) == card.drawn.word else {
                            #expect(otherTenseReadings.contains { $0.voice == voice && readings.contains($0.reading) },
                                    "\(card.drawn.word): \(key) is read in no tense")
                            namedByAnotherTense += 1
                            continue
                        }
                        cell.spec = ConjugationSpec(root: spec.root, form: spec.form, shape: shape)
                    case .irabState(let state):
                        let mood: Mood
                        switch (state, spec.tense, card.drawn.slot.mudariEndingClass) {
                        case (.raf, _, _):   mood = .raf
                        case (.nasb, _, _):  mood = .nasb
                        case (.jazm, _, _):  mood = .jazm
                        // A past or command is mabnī itself, and its own reading leads.
                        case (.mabni, .madi, _), (.mabni, .amr, _):
                            continue
                        // A muʿrab present's mabnī chip is another tense's reading: أُكْتِبَ's past.
                        case (.mabni, .mudari, .murab):
                            #expect(otherTenseReadings.contains { $0.state == .mabni && readings.contains($0.reading) },
                                    "\(card.drawn.word): \(key) is read in no tense")
                            namedByAnotherTense += 1
                            continue
                        // A mabnī present is read in every mood its row offers.
                        case (.mabni, .mudari, .mabni):
                            for offered in Mood.allCases where row.options.map(\.key).contains(.irabState(IrabState(offered))) {
                                let shape = try #require(ChartShape(tense: .mudari, voice: spec.voice, mood: offered))
                                let moodSpec = ConjugationSpec(root: spec.root, form: spec.form, shape: shape)
                                let reading = try #require(MeaningService.verbMeaning(moodSpec, slot: card.drawn.slot))
                                #expect(readings.contains(reading), "\(card.drawn.word): mabnī reads \(reading)")
                            }
                            continue
                        }
                        // A past has no mood, so its manṣūb chip is another tense's: أُكْتِبَ's present.
                        guard let shape = ChartShape(tense: spec.tense, voice: spec.voice, mood: mood) else {
                            #expect(otherTenseReadings.contains { $0.state == state && readings.contains($0.reading) },
                                    "\(card.drawn.word): \(key) is read in no tense")
                            namedByAnotherTense += 1
                            continue
                        }
                        cell.spec = ConjugationSpec(root: spec.root, form: spec.form, shape: shape)
                    case .pronounSlot(let slot):
                        guard conjugation.conjugate(spec, slot: slot) == card.drawn.word else {
                            #expect(otherTenseReadings.contains { $0.slot == slot && readings.contains($0.reading) },
                                    "\(card.drawn.word): \(key) is read in no tense")
                            continue
                        }
                        cell.slot = slot
                    case .form(let form):
                        cell.spec = ConjugationSpec(root: spec.root, form: form, shape: spec.shape)
                    case .tense(let tense):
                        guard tense != spec.tense else { continue }
                        #expect(otherTenseReadings.contains { $0.tense == tense && readings.contains($0.reading) },
                                "\(card.drawn.word): \(key) is not read")
                        continue
                    case .derivedNounType, .word:
                        Issue.record("\(card.drawn.word): a parse row's right chip is \(key)")
                        continue
                    // These cards ask the doer by pronoun.
                    case .grammaticalGender, .grammaticalPerson, .grammaticalNumber:
                        Issue.record("\(card.drawn.word): a pronoun card's right chip is \(key)")
                        continue
                    }
                    let reading = try #require(MeaningService.verbMeaning(cell.spec, slot: cell.slot))
                    #expect(readings.contains(reading), "\(card.drawn.word): \(key) reads \(reading)")
                }
            }
        }
        // أُكْتِبَ-shaped words, whose voice and iʿrāb another tense names, are among the cards.
        #expect(namedByAnotherTense > 0)
    }

    /// The feedback names the word, its citation, and its root and form first.
    @Test func theFeedbackNamesTheWordItsCitationAndItsRootAndFormFirst() throws {
        for card in cards {
            let spec = card.drawn.conjugationSpec
            let citation = try #require(conjugation.citation(spec.root, form: spec.form))
            let feedback = card.question.feedback
            #expect(feedback.word == card.drawn.word)
            #expect(feedback.citation == citation)
            #expect(feedback.facts.first == .root(spec.root.key), "\(card.drawn.word)")
            #expect(feedback.facts.dropFirst().first
                        == FeedbackFact(.form, arabic: spec.form.fullName.arabic, english: spec.form.name),
                    "\(card.drawn.word)")
        }
    }
}
