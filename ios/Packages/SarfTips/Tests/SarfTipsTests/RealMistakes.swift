// Every mistake a real word's question can be answered with, for the checks that walk the tip book.

import Foundation
import SarfCore
@testable import SarfQuiz

/// The mistakes of the bundled lexicons' words: each wrong pick or wrong typed
/// word of each kind of question, handed to `visit` with its question.
///
///     تَكْتُبُ on a parse card   the doer row with هُوَ alone, with هِيَ alone, with هُوَ and هِيَ, …
///
/// Two words alike in everything a tip is looked up by, such as يَكْتُبُ and
/// يَنْصُرُ, are visited once.
///
/// Used by: TipWalkTests.
final class RealMistakes {
    private let visit: (Confusion, Question) -> Void
    private var visitedCards: Set<CardKind> = []
    private var visitedVerbs: Set<VerbKind> = []

    private let conjugation: ConjugationService

    init(visit: @escaping (Confusion, Question) -> Void) throws {
        // Both lexicons are conjugated by the same engines.
        conjugation = try ConjugationService.load()
        self.visit = visit
    }

    /// One chart cell and the word the engine writes in it.
    private struct CellWord {
        let cell: ChartCell
        let word: String
    }

    /// Everything about a parse card's word that a tip is looked up by.
    private struct CardKind: Hashable {
        let verbType: VerbType
        let form: VerbForm
        let cell: ChartCell
        let readings: [ChartCell]
        let rightForms: Set<VerbForm>
        let endsInABareYa: Bool
        let asksTheTense: Bool
    }

    /// Verbs that make the same cells, so one of them stands for all on the other
    /// question types. `otherForm` is the form a wrong word is taken from.
    private struct VerbKind: Hashable {
        let verbType: VerbType
        let bab: Bab?
        let form: VerbForm
        let otherForm: VerbForm
        let nounTypes: [DerivedNounType]?
        let nounType: DerivedNounType?
    }

    /// Visits every mistake of every word of a lexicon, but those visited before.
    func walk(_ lexicon: LexiconService) {
        for root in lexicon.roots {
            // A quiz draws from no other form: Form IX has no words.
            let forms = root.recordedForms.filter(conjugation.conjugates)
            var words: [VerbForm: [CellWord]] = [:]
            for form in forms {
                words[form] = ChartShape.all.flatMap { shape in
                    shape.tense.slots.compactMap { slot in
                        conjugation.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot)
                            .map { CellWord(cell: ChartCell(shape: shape, slot: slot), word: $0) }
                    }
                }
            }
            for form in forms {
                walkParseCards(of: root, in: form, words: words)
                walkWordsWrittenAndPicked(of: root, in: form, words: words)
                walkDerivedNouns(of: root, in: form)
            }
        }
    }

    /// True the first time verbs of this kind are asked about.
    private func isFirst(_ root: Root, _ form: VerbForm, wrongWordFrom otherForm: VerbForm,
                         nounType: DerivedNounType? = nil, nounTypes: [DerivedNounType]? = nil) -> Bool {
        visitedVerbs.insert(VerbKind(verbType: root.verbType, bab: root.bab(for: form), form: form, otherForm: otherForm,
                                     nounTypes: nounTypes, nounType: nounType)).inserted
    }

    // MARK: Chart words

    /// Every choice of tenses, voices and moods a quiz can be set to, as its charts.
    private static let everyQuizsCharts: [Set<ChartShape>] = {
        func everyChoice<Value>(of values: [Value]) -> [[Value]] {
            values.reduce([[]]) { choices, value in choices + choices.map { $0 + [value] } }.filter { !$0.isEmpty }
        }
        return Array(Set(everyChoice(of: Tense.allCases).flatMap { tenses in
            everyChoice(of: Voice.allCases).flatMap { voices in
                everyChoice(of: Mood.allCases).map { moods in
                    Set(ChartShape.all.filter { shape in
                        tenses.contains(shape.tense) && voices.contains(shape.voice)
                            && shape.mood.map(moods.contains) != false
                    })
                }
            }
        }))
    }()

    /// The parse card of every word of one verb, in every quiz that can ask it. The
    /// quiz's charts decide which readings of the word are right: تَرْمِي is أَنْتِ alone
    /// in a quiz of manṣūb and majzūm.
    private func walkParseCards(of root: Root, in form: VerbForm, words: [VerbForm: [CellWord]]) {
        let ownWords = words[form] ?? []
        let cellsByWord = Dictionary(grouping: ownWords, by: \.word).mapValues { $0.map(\.cell) }
        let otherForms = words.filter { $0.key != form }.mapValues { others in
            Dictionary(uniqueKeysWithValues: others.map { ($0.cell, $0.word) })
        }
        for own in ownWords {
            let readings = cellsByWord[own.word] ?? []
            let rightForms = [form] + otherForms.filter { $0.value[own.cell] == own.word }.map(\.key)
            func kind(_ readings: [ChartCell], asksTheTense: Bool) -> CardKind {
                CardKind(verbType: root.verbType, form: form, cell: own.cell, readings: readings,
                         rightForms: Set(rightForms), endsInABareYa: own.word.unicodeScalars.last == "\u{064A}",
                         asksTheTense: asksTheTense)
            }
            // A quiz of every chart finds every reading, so a word seen there before is done.
            guard !visitedCards.contains(kind(readings, asksTheTense: true)) else { continue }
            for charts in Self.everyQuizsCharts where charts.contains(own.cell.shape) {
                let readingsInQuiz = readings.filter { charts.contains($0.shape) }
                let asksTheTense = Set(charts.map(\.tense)).count > 1
                guard visitedCards.insert(kind(readingsInQuiz, asksTheTense: asksTheTense)).inserted else { continue }
                visitMistakes(on: parseCard(asking: spec(of: root, form, own.cell), spelled: own.word,
                                            readings: readingsInQuiz, rightForms: rightForms, asksTheTense: asksTheTense))
            }
        }
    }

    /// Write the word and Pick the verb from its meaning, on every word of one verb.
    private func walkWordsWrittenAndPicked(of root: Root, in form: VerbForm, words: [VerbForm: [CellWord]]) {
        let ownWords = words[form] ?? []
        if isFirst(root, form, wrongWordFrom: form) {
            for own in ownWords {
                visitTypedMistakes(for: spec(of: root, form, own.cell), accepting: own.word)
                // The same pronoun in another chart, or another pronoun in the same chart.
                for other in ownWords where other.word != own.word
                    && (other.cell.slot == own.cell.slot || other.cell.shape == own.cell.shape) {
                    visitMeaning(root, wanted: form, own, picked: form, other)
                }
            }
        }
        for (otherForm, others) in words where otherForm != form && isFirst(root, form, wrongWordFrom: otherForm) {
            for own in ownWords {
                // The same pronoun in the other form, or one written the same as it: تُكَاتِبُ, أَنْتَ, for تَكْتُبُ, هِيَ.
                let slots = ownWords.filter { $0.cell.shape == own.cell.shape && $0.word == own.word }.map(\.cell.slot)
                for other in others where other.cell.shape == own.cell.shape && slots.contains(other.cell.slot)
                    && other.word != own.word {
                    visitMeaning(root, wanted: form, own, picked: otherForm, other)
                }
            }
        }
    }

    private func spec(of root: Root, _ form: VerbForm, _ cell: ChartCell) -> WordSpec {
        WordSpec(root: root, form: form, position: .chartCell(shape: cell.shape, slot: cell.slot))
    }

    /// The parse card of this word with every row on it, each offering every chip.
    private func parseCard(asking spec: WordSpec, spelled word: String, readings: [ChartCell], rightForms: [VerbForm],
                           asksTheTense: Bool) -> Question {
        func row<Value>(_ axis: ParseAxis, _ rule: SelectionRule, _ offered: [Value], right: [Value],
                        _ key: (Value) -> OptionKey) -> AxisRow where Value: Hashable {
            AxisRow(axis: axis, selectionRule: rule, options: offered.map {
                AnswerOption(key: key($0), wordSpec: nil, isCorrect: right.contains($0), governingParticle: nil)
            })
        }
        let slots = readings.map(\.slot)
        var rows = [row(.form, .one, VerbForm.allCases.filter(conjugation.conjugates), right: rightForms, OptionKey.form)]
        if asksTheTense {
            rows.append(row(.tense, .one, Tense.allCases, right: readings.map(\.shape.tense), OptionKey.tense))
        }
        rows += [
            row(.mood, .many, IrabState.allCases, right: readings.map(\.irabState), OptionKey.irabState),
            row(.voice, .many, Voice.allCases, right: readings.map(\.shape.voice), OptionKey.voice),
            row(.doer, .many, PronounSlot.allCases.filter { spec.tense!.slots.contains($0) || slots.contains($0) },
                right: slots, OptionKey.pronounSlot),
            row(.gender, .many, GrammaticalGender.allCases, right: slots.flatMap(\.gender.grammaticalGenders),
                OptionKey.grammaticalGender),
            row(.person, .many, GrammaticalPerson.allCases, right: slots.map(\.person), OptionKey.grammaticalPerson),
            row(.number, .many, GrammaticalNumber.allCases, right: slots.flatMap(\.number.grammaticalNumbers),
                OptionKey.grammaticalNumber),
        ]
        return question(.parse, spec, .word(text: word, gloss: "to do"), .parse(rows: rows), word: word)
    }

    /// Each wrong chip of a one-pick row; every wrong set of chips of a short
    /// many-pick row; and on the doer row no wrong pronoun, each one, or all of
    /// them, beside none, all but one or all of the right ones.
    private func visitMistakes(on card: Question) {
        guard case .parse(let rows) = card.response else { return }
        for row in rows {
            let right = row.correctKeys
            let wrong = row.options.map(\.key).filter { !right.contains($0) }
            let pickedSets: [[OptionKey]]
            switch (row.axis, row.selectionRule) {
            case (.doer, _):
                let wrongSets = [[]] + wrong.map { [$0] } + [wrong]
                let rightSets = Set([[], right] + right.map { left in right.filter { $0 != left } })
                pickedSets = wrongSets.flatMap { wrongSet in rightSets.map { $0 + wrongSet } }
            case (_, .one):
                pickedSets = wrong.map { [$0] }
            case (_, .many):
                pickedSets = row.options.map(\.key).reduce([[]]) { sets, key in sets + sets.map { $0 + [key] } }
            }
            for picked in pickedSets where !picked.isEmpty && Set(picked) != Set(right) {
                let shown = row.options.map(\.key).filter(picked.contains)
                visit(.keys(category: JudgementCategory(row.axis), picked: shown, wanted: right), card)
            }
        }
    }

    /// The word typed with its last vowel wrong, with its last letter left off,
    /// with every vowel wrong, and another word typed.
    private func visitTypedMistakes(for spec: WordSpec, accepting word: String) {
        let card = question(.produce, spec, .spec(gloss: "to do"), .typed(acceptedWord: word), word: word)
        let kasra = "\u{0650}"
        let lastVowelWrong = word + kasra
        let lastLetterLeftOff = String(ArabicText.clusters(word).dropLast())
        let letters = word.unicodeScalars.filter { !(0x064B...0x0652).contains($0.value) && $0.value != 0x0670 }
        let everyVowelWrong = letters.map { String($0) + kasra }.joined()
        let typed: [String] = [lastVowelWrong, lastLetterLeftOff, everyVowelWrong, "خطأ"]
        for text in typed where !text.isEmpty {
            let answer = grade(card, .typed(text: text), answeredAt: Date(timeIntervalSince1970: 0))
            for confusion in Confusion.all(in: answer) { visit(confusion, card) }
        }
    }

    private func visitMeaning(_ root: Root, wanted form: VerbForm, _ own: CellWord,
                              picked otherForm: VerbForm, _ other: CellWord) {
        visitWordPicked(.fromMeaning, .meaning(reading: "he does"), spec(of: root, form, own.cell), own.word,
                        spec(of: root, otherForm, other.cell), other.word)
    }

    // MARK: Derived nouns

    private func walkDerivedNouns(of root: Root, in form: VerbForm) {
        for type in DerivedNounType.allCases {
            guard let word = conjugation.derivedNoun(root, form: form, type: type) else { continue }
            let spec = WordSpec(root: root, form: form, position: .derivedNoun(type: type))
            let sameWordTypes = DerivedNounType.allCases.filter {
                conjugation.derivedNoun(root, form: form, type: $0) == word
            }
            if isFirst(root, form, wrongWordFrom: form, nounType: type, nounTypes: sameWordTypes) {
                let prompt = Prompt.derivedWord(text: word, gloss: "to do")
                let types = DerivedNounType.allCases.filter { $0.isMade(in: form) }.map {
                    AnswerOption(key: .derivedNounType($0), wordSpec: nil, isCorrect: sameWordTypes.contains($0),
                                 governingParticle: nil)
                }
                let kindCard = question(.derivedKind, spec, prompt, .choice(selectionRule: .one, options: types), word: word)
                for option in types where !option.isCorrect { visitPick(of: option, on: kindCard) }
                // "Which form" offers a form only when it makes a noun of this type.
                let forms = VerbForm.allCases.filter { conjugation.conjugates($0) && type.isMade(in: $0) }.map {
                    AnswerOption(key: .form($0), wordSpec: nil, isCorrect: $0 == form, governingParticle: nil)
                }
                let formCard = question(.derivedForm, spec, prompt, .choice(selectionRule: .one, options: forms), word: word)
                for option in forms where !option.isCorrect { visitPick(of: option, on: formCard) }
            }
            let request = Prompt.derivedRequest(verb: word, gloss: "to do")
            for other in DerivedNounType.allCases {
                guard let otherWord = conjugation.derivedNoun(root, form: form, type: other), otherWord != word,
                      isFirst(root, form, wrongWordFrom: form, nounType: type, nounTypes: [other]) else { continue }
                visitWordPicked(.derivedPick, request, spec, word,
                                WordSpec(root: root, form: form, position: .derivedNoun(type: other)), otherWord)
            }
            for other in root.recordedForms where other != form {
                guard let otherWord = conjugation.derivedNoun(root, form: other, type: type), otherWord != word,
                      isFirst(root, form, wrongWordFrom: other, nounType: type) else { continue }
                visitWordPicked(.derivedPick, request, spec, word,
                                WordSpec(root: root, form: other, position: .derivedNoun(type: type)), otherWord)
            }
        }
    }

    // MARK: Questions

    /// A choice of two words, the wrong one picked.
    private func visitWordPicked(_ category: QuestionCategory, _ prompt: Prompt, _ wanted: WordSpec, _ wantedWord: String,
                                 _ picked: WordSpec, _ pickedWord: String) {
        let right = AnswerOption(key: .word(wantedWord), wordSpec: wanted, isCorrect: true, governingParticle: nil)
        let wrong = AnswerOption(key: .word(pickedWord), wordSpec: picked, isCorrect: false, governingParticle: nil)
        visitPick(of: wrong, on: question(category, wanted, prompt, .choice(selectionRule: .one, options: [right, wrong]),
                                          word: wantedWord))
    }

    private func visitPick(of option: AnswerOption, on card: Question) {
        let answer = grade(card, .choice(picked: [option.key]), answeredAt: Date(timeIntervalSince1970: 0))
        for confusion in Confusion.all(in: answer) { visit(confusion, card) }
    }

    private func question(_ category: QuestionCategory, _ spec: WordSpec, _ prompt: Prompt, _ response: Response,
                          word: String) -> Question {
        Question(category: category, wordSpec: spec, prompt: prompt, response: response,
                 feedback: Feedback(readings: [], word: word, citation: word, facts: [], notes: []))
    }
}
