// The right chips of a missed row with nothing picked wrong, on real cards through the real conjugation service: each with a cell that spells the card's word, and what is read beside it.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = SplitDoerSamples

@Suite("The right chips of a row with nothing picked wrong")
struct AnswerPartlyFoundRowTests {
    /// Made once for the suite: it is large.
    private static let everythingPool = Result { try Samples.pool(Samples.everything) }

    private let pool: WordPool
    private let lexicon: LexiconService

    init() throws {
        pool = try Self.everythingPool.get()
        lexicon = try LexiconService.load()
    }

    // MARK: The Iʿrāb row

    /// تُسَامِي is marfūʿ هِيَ, and manṣūb and majzūm أَنْتِ, whichever it was drawn as.
    @Test func tusamiNamesThePronounOfEachIʿrāb() throws {
        for (mood, slot) in [(Mood.raf, PronounSlot.p3fs), (.nasb, .p2fs), (.jazm, .p2fs)] {
            let drawn = try Samples.drawn("سمو", .iii, .mudari, .malum, mood, slot)
            #expect(try read(drawn, .mood, picking: [.irabState(.nasb)]) == [
                "marfūʿ · missed · هِيَ تُسَامِي", "manṣūb · picked · أَنْتِ لَنْ تُسَامِي", "majzūm · missed · أَنْتِ لَمْ تُسَامِي",
            ])
        }
    }

    /// Drawn as أَنْتَ, its marfūʿ is read as أَنْتَ.
    @Test func theDrawnPronounIsReadWhereItFits() throws {
        let drawn = try Samples.drawn("سمو", .iii, .mudari, .malum, .raf, .p2ms)
        #expect(try read(drawn, .mood, picking: [.irabState(.raf), .irabState(.nasb)]) == [
            "marfūʿ · picked · أَنْتَ تُسَامِي", "manṣūb · picked · أَنْتِ لَنْ تُسَامِي", "majzūm · missed · أَنْتِ لَمْ تُسَامِي",
        ])
    }

    /// One pronoun holds both, so only the particle goes before the word.
    @Test func iʿrābsOfOnePronounLeaveItOut() throws {
        for mood in [Mood.raf, .nasb] {
            let drawn = try Samples.drawn("سمو", .ii, .mudari, .majhul, mood, .p3ms)
            #expect(drawn.word == "يُسَمَّى")
            #expect(try read(drawn, .mood, picking: [.irabState(.nasb)])
                == ["marfūʿ · missed · يُسَمَّى", "manṣūb · picked · لَنْ يُسَمَّى"])
        }
        let yaktubu = try Samples.drawn("كتب", .i, .mudari, .malum, .nasb, .p3mp)
        #expect(try read(yaktubu, .mood, picking: [.irabState(.jazm)])
            == ["manṣūb · missed · لَنْ يَكْتُبُوا", "majzūm · picked · لَمْ يَكْتُبُوا"])
    }

    /// تَرْمِينَ is marfūʿ أَنْتِ and mabnī أَنْتُنَّ, who takes no particle from whichever mood's chart.
    @Test func marfūʿAndMabnīNameTheirPronouns() throws {
        for (mood, slot) in [(Mood.raf, PronounSlot.p2fs), (.nasb, .p2fp), (.jazm, .p2fp)] {
            let drawn = try Samples.drawn("رمي", .i, .mudari, .malum, mood, slot)
            #expect(try read(drawn, .mood, picking: [.irabState(.raf)])
                == ["marfūʿ · picked · أَنْتِ تَرْمِينَ", "mabnī — no iʿrāb · missed · أَنْتُنَّ تَرْمِينَ"])
        }
    }

    // MARK: The doer's rows

    @Test func eachPronounGoesBeforeTheWord() throws {
        let drawn = try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p2ms)
        #expect(Set(try read(drawn, .doer, picking: [.pronounSlot(.p3fs)]))
            == ["she · picked · هِيَ تَنْصُرُ", "you (m) · missed · أَنْتَ تَنْصُرُ"])
    }

    /// تَرْمِي is أَنْتِ's only behind a particle.
    @Test func aPronounOfAnotherMoodKeepsItsParticle() throws {
        let drawn = try Samples.drawn("رمي", .i, .mudari, .malum, .raf, .p3fs)
        #expect(Set(try read(drawn, .doer, picking: [.pronounSlot(.p3fs), .pronounSlot(.p2ms)])) == [
            "she · picked · هِيَ تَرْمِي", "you (m) · picked · أَنْتَ تَرْمِي", "you (f) · missed · أَنْتِ لَنْ تَرْمِي",
        ])
    }

    @Test func genderPersonAndNumberReadThePronounOfTheirCell() throws {
        let tansuru = try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p2ms)
        #expect(try read(tansuru, .gender, picking: [.grammaticalGender(.masculine)])
            == ["masculine · picked · أَنْتَ تَنْصُرُ", "feminine · missed · هِيَ تَنْصُرُ"])
        #expect(try read(tansuru, .person, picking: [.grammaticalPerson(.third)])
            == ["2nd · missed · أَنْتَ تَنْصُرُ", "3rd · picked · هِيَ تَنْصُرُ"])
        let tarmina = try Samples.drawn("رمي", .i, .mudari, .malum, .raf, .p2fs)
        #expect(try read(tarmina, .number, picking: [.grammaticalNumber(.plural)])
            == ["singular · missed · أَنْتِ تَرْمِينَ", "plural · picked · أَنْتُنَّ تَرْمِينَ"])
    }

    /// أَنَا is either gender, so both chips read the same.
    @Test func aPronounOfBothGendersIsReadForEach() throws {
        let drawn = try Samples.drawn("نصر", .i, .madi, .malum, nil, .p1s)
        #expect(try read(drawn, .gender, picking: [.grammaticalGender(.feminine)])
            == ["masculine · missed · أَنَا نَصَرْتُ", "feminine · picked · أَنَا نَصَرْتُ"])
    }

    // MARK: The Voice row

    /// خِفْتَ is written and read the same in both voices, so each carries its English.
    @Test func voicesNothingElseTellsApartCarryTheirEnglish() throws {
        let drawn = try Samples.drawn("خوف", .i, .madi, .malum, nil, .p2ms)
        #expect(try read(drawn, .voice, picking: [.voice(.malum)])
            == ["maʿrūf · picked · خِفْتَ “you (m) feared”", "majhūl · missed · خِفْتَ “you (m) were feared”"])
    }

    /// لَنْ goes before both, since the English is of that reading.
    @Test func aGovernedWordInBothVoicesKeepsItsParticle() throws {
        let drawn = try Samples.drawn("حجج", .iii, .mudari, .majhul, .nasb, .p3ms)
        #expect(try read(drawn, .voice, picking: [.voice(.malum)]) == [
            "maʿrūf · picked · لَنْ يُحَاجَّ “he will not dispute with”",
            "majhūl · missed · لَنْ يُحَاجَّ “he will not be disputed with”",
        ])
    }

    /// The app's own word list has no English for خوف Form I, so there خِفْتَ stands bare.
    @Test func voicesWithNoEnglishHaveNone() throws {
        let lexicon = try LexiconService.load(.importedLexicon)
        let conjugation = try ConjugationService.load(for: .importedLexicon)
        let plan = QuizPlan(quizType: .identify, tenses: [.madi], voices: [.malum, .majhul], moods: [.raf], forms: [.i],
                            verbTypes: [.ajwafWaw], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
        let root = try #require(lexicon.root(forKey: "خوف"))
        let drawn = DrawnWord(conjugationSpec: ConjugationSpec(root: root, form: .i, shape: .madiMalum), slot: .p2ms,
                              word: "خِفْتَ")
        let card = try Samples.card(for: drawn, in: pool, .pronoun)
        let row = try #require(try answer(card, .voice, picking: [.voice(.malum)])
            .partlyFoundRow(in: .voice, root: root, conjugation: conjugation))
        let majhul = try #require(ChartShape(tense: .madi, voice: .majhul, mood: nil))
        #expect(row.rightChips.map(\.place) == [
            .cell(ChartCell(shape: .madiMalum, slot: .p2ms), pronoun: nil, particle: nil, meaning: nil),
            .cell(ChartCell(shape: majhul, slot: .p2ms), pronoun: nil, particle: nil, meaning: nil),
        ])
    }

    // MARK: Readings in two tenses

    /// تَكَاتَبُوا is past هُمْ and command أَنْتُمْ.
    @Test func aPastAndACommandNameTheirPronouns() throws {
        let drawn = try Samples.drawn("كتب", .vi, .madi, .malum, nil, .p3mp)
        #expect(Set(try read(drawn, .doer, picking: [.pronounSlot(.p3mp)]))
            == ["they (m, 3+) · picked · هُمْ تَكَاتَبُوا", "you (m, 3+) · missed · أَنْتُمْ تَكَاتَبُوا"])
        #expect(try read(drawn, .person, picking: [.grammaticalPerson(.third)])
            == ["2nd · missed · أَنْتُمْ تَكَاتَبُوا", "3rd · picked · هُمْ تَكَاتَبُوا"])
    }

    /// أُكْتِبَ is past majhūl هُوَ and present manṣūb maʿrūf أَنَا, on every row.
    @Test func aPastAndAPresentNameTheirPronounsAndParticle() throws {
        for (tense, voice, mood, slot) in [(Tense.madi, Voice.majhul, Mood?.none, PronounSlot.p3ms),
                                           (.mudari, .malum, .nasb, .p1s)] {
            let drawn = try Samples.drawn("كتب", .iv, tense, voice, mood, slot)
            #expect(drawn.word == "أُكْتِبَ")
            #expect(try read(drawn, .mood, picking: [.irabState(.nasb)])
                == ["manṣūb · picked · أَنَا لَنْ أُكْتِبَ", "mabnī — no iʿrāb · missed · هُوَ أُكْتِبَ"])
            #expect(try read(drawn, .voice, picking: [.voice(.majhul)])
                == ["maʿrūf · missed · أَنَا لَنْ أُكْتِبَ", "majhūl · picked · هُوَ أُكْتِبَ"])
            #expect(Set(try read(drawn, .doer, picking: [.pronounSlot(.p1s)]))
                == ["I · picked · أَنَا لَنْ أُكْتِبَ", "he · missed · هُوَ أُكْتِبَ"])
        }
    }

    // MARK: Cards that ask fewer rows

    /// A quiz of the past and the manṣūb alone asks no iʿrāb, and أُكْتِبَ's أَنَا is still found.
    @Test func aPresentIsFoundOnACardWithNoIʿrābRow() throws {
        let plan = QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.nasb],
                            forms: [.i, .iv], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases),
                            length: .fixed(10))
        let pool = try Samples.pool(plan)
        let drawn = try Samples.drawn("كتب", .iv, .madi, .majhul, nil, .p3ms)
        let card = try Samples.card(for: drawn, in: pool, .pronoun)
        #expect(try Samples.rows(of: card).map(\.axis) == [.form, .tense, .voice, .doer])
        #expect(Set(try read(card, .doer, picking: [.pronounSlot(.p3ms)]))
            == ["he · picked · هُوَ أُكْتِبَ", "I · missed · أَنَا لَنْ أُكْتِبَ"])
    }

    /// The charts of a card that asks no tense, voice or iʿrāb are the drawn word's alone.
    @Test func aCardsRowsNameItsCharts() throws {
        let defective = try Samples.drawn("رمي", .i, .mudari, .malum, .raf, .p2fs)
        let oneChart = try Samples.card(for: defective, in: try Samples.pool(Samples.defectivePresent), .pronoun)
        #expect(oneChart.chartsNamed == [.mudariMalumRaf])
        let everyChart = try Samples.card(for: defective, in: pool, .pronoun)
        #expect(everyChart.chartsNamed == ChartShape.all)
    }

    // MARK: No list

    @Test func aRightRowAndARowWithAWrongPickHaveNone() throws {
        let drawn = try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        let card = try Samples.card(for: drawn, in: pool, .genderPersonNumber)
        let root = drawn.conjugationSpec.root
        let right = try answer(card, .gender, picking: [.grammaticalGender(.masculine), .grammaticalGender(.feminine)])
        #expect(right.partlyFoundRow(in: .gender, root: root, conjugation: pool.conjugation) == nil)
        let wrong = try answer(card, .person, picking: [.grammaticalPerson(.third), .grammaticalPerson(.first)])
        #expect(wrong.partlyFoundRow(in: .person, root: root, conjugation: pool.conjugation) == nil)
        #expect(wrong.wrongPickWords(in: .person, root: root, conjugation: pool.conjugation) != nil)
    }

    /// A saved question whose word the app now spells another way keeps its chips, with no cell.
    @Test func aWordNoCellSpellsAnyMoreHasNoCell() throws {
        let drawn = try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        let card = try Samples.card(for: drawn, in: pool, .pronoun)
        let feedback = card.feedback
        let saved = Question(category: card.category, wordSpec: card.wordSpec, prompt: card.prompt, response: card.response,
                             feedback: Feedback(readings: feedback.readings, word: "تَنْصِرُ", citation: feedback.citation,
                                                facts: feedback.facts, notes: feedback.notes))
        let row = try #require(try answer(saved, .doer, picking: [.pronounSlot(.p3fs)])
            .partlyFoundRow(in: .doer, root: drawn.conjugationSpec.root, conjugation: pool.conjugation))
        #expect(row.cardWord == "تَنْصِرُ")
        #expect(row.rightChips.map(\.place) == [.noCell, .noCell])
    }

    // MARK: Every way of leaving chips out

    /// Every word of a few verbs, on every row, with each right chip left out in turn: every
    /// chip has a cell that spells the word.
    @Test(arguments: [("كتب", VerbForm.iv), ("كتب", .vi), ("رمي", .i), ("سمو", .ii), ("خوف", .i), ("حجج", .iii)])
    func everyRightChipHasACell(_ key: String, _ form: VerbForm) throws {
        let root = try #require(lexicon.root(forKey: key))
        var seen = Set<String>()
        var rowsRead = 0
        for shape in ChartShape.all {
            let spec = ConjugationSpec(root: root, form: form, shape: shape)
            for slot in shape.tense.slots {
                guard let word = pool.conjugation.conjugate(spec, slot: slot), seen.insert(word).inserted else { continue }
                let drawn = DrawnWord(conjugationSpec: spec, slot: slot, word: word)
                for rules in [ParseAxisRule.all, ParseAxisRule.allSplittingTheDoer] {
                    var random = SeededRandomSource(seed: 0)
                    let card = parseQuestion(asking: rules, about: drawn, in: pool, using: &random)
                    for row in try Samples.rows(of: card) where row.selectionRule == .many && row.correctKeys.count > 1 {
                        for leftOut in row.correctKeys {
                            let found = try #require(try answer(card, row.axis, picking: Set(row.correctKeys).subtracting([leftOut]))
                                .partlyFoundRow(in: row.axis, root: root, conjugation: pool.conjugation))
                            #expect(found.rightChips.map(\.key) == row.correctKeys)
                            #expect(found.rightChips.filter { !$0.isPicked }.map(\.key) == [leftOut])
                            for chip in found.rightChips {
                                guard case .cell(let cell, _, _, _) = chip.place else {
                                    Issue.record("\(word) \(shape) \(slot): no cell for \(chip.key)")
                                    continue
                                }
                                #expect(pool.conjugation.conjugate(
                                    ConjugationSpec(root: root, form: form, shape: cell.shape), slot: cell.slot) == word)
                            }
                            rowsRead += 1
                        }
                    }
                }
            }
        }
        #expect(rowsRead > 0)
    }

    // MARK: - Cards

    /// The row as its card reads it, one line a chip: name · picked or missed · what is read.
    /// Used by: the tests above.
    private func read(_ drawn: DrawnWord, _ axis: ParseAxis, picking picked: Set<OptionKey>) throws -> [String] {
        let splitAxes: Set<ParseAxis> = [.gender, .person, .number]
        let card = try Samples.card(for: drawn, in: pool, splitAxes.contains(axis) ? .genderPersonNumber : .pronoun)
        return try read(card, axis, picking: picked)
    }

    private func read(_ card: Question, _ axis: ParseAxis, picking picked: Set<OptionKey>) throws -> [String] {
        let root = try #require(lexicon.root(forKey: card.wordSpec.rootKey))
        let row = try #require(try answer(card, axis, picking: picked)
            .partlyFoundRow(in: axis, root: root, conjugation: pool.conjugation))
        return try row.rightChips.map { chip in
            guard case .cell(let cell, let pronoun, let particle, let meaning) = chip.place else {
                Issue.record("no cell for \(chip.key)")
                throw CancellationError()
            }
            #expect(pool.conjugation.conjugate(
                ConjugationSpec(root: root, form: card.wordSpec.form, shape: cell.shape), slot: cell.slot) == row.cardWord)
            let phrase = [pronoun?.term.arabic, particle?.arabic, row.cardWord, meaning.map { "“\($0)”" }].compactMap { $0 }
            return "\(try name(chip.key)) · \(chip.isPicked ? "picked" : "missed") · \(phrase.joined(separator: " "))"
        }
    }

    private func name(_ key: OptionKey) throws -> String {
        switch key {
        case .irabState(let state):          return state.term.englishWithNote
        case .voice(let voice):              return voice.term.english
        case .pronounSlot(let slot):         return slot.term.english
        case .grammaticalGender(let gender): return gender.term.english
        case .grammaticalPerson(let person): return person.term.english
        case .grammaticalNumber(let number): return number.term.english
        case .form, .tense, .derivedNounType, .word:
            Issue.record("not a chip of a many-pick row: \(key)")
            throw CancellationError()
        }
    }

    /// The card answered right on every row but this one, where these are picked.
    private func answer(_ card: Question, _ axis: ParseAxis, picking picked: Set<OptionKey>) throws -> Answer {
        grade(card, .parse(picked: rightPicks(for: try Samples.rows(of: card)).merging([axis: picked]) { _, new in new }),
              answeredAt: Date(timeIntervalSince1970: 0))
    }
}
