// grade() on a typed word: surrounding space and Unicode form don't count, every letter and ḥaraka does, and divergeAt says where.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private let answeredAt = Date(timeIntervalSince1970: 1_793_784_600)   // 2026-11-04 09:30 UTC

/// A write-the-word question whose answer is `word`, the cell `wordSpec`.
///
/// Used by: everyWordToWrite below.
private func writing(_ word: String, _ wordSpec: WordSpec, gloss: String) -> Question {
    Question(category: .produce, wordSpec: wordSpec, prompt: .spec(gloss: gloss),
             response: .typed(acceptedWord: word), feedback: Feedback(readings: [], explanation: word))
}

/// A write-the-word question for every word نصر, ءكل and مدد make, in every
/// form and chart: a sound root, one with hamzas and one with a shadda.
///
/// Used by: the tests below.
private func everyWordToWrite() throws -> [Question] {
    let lexicon = try LexiconService.load()
    let service = try ConjugationService.load()
    var questions: [Question] = []
    for key in ["نصر", "ءكل", "مدد"] {
        let root = try #require(lexicon.root(forKey: key), "\(key) is not in the lexicon")
        for form in VerbForm.allCases {
            guard let rootForm = root.forms[form] else { continue }
            for shape in ChartShape.all {
                guard let table = service.fullTable(ConjugationSpec(root: root, form: form, shape: shape)) else { continue }
                for slot in shape.tense.slots {
                    guard let word = table[slot] else { continue }
                    let wordSpec = WordSpec(root: root, form: form, position: .chartCell(shape: shape, slot: slot))
                    questions.append(writing(word, wordSpec, gloss: rootForm.gloss))
                }
            }
        }
    }
    return questions
}

/// The word a typed question accepts.
///
/// Used by: the tests below.
private func acceptedWord(of question: Question) -> String? {
    guard case .typed(let acceptedWord) = question.response else { return nil }
    return acceptedWord
}

/// The six vowel marks that sort before a shadda: the three tanwīn, fatḥa, ḍamma, kasra.
private let vowelsBeforeShadda: ClosedRange<Unicode.Scalar> = "\u{064B}"..."\u{0650}"

/// The same word with each shadda typed before its vowel, the order the
/// keyboard may give: ـَّ as U+0651 U+064E rather than U+064E U+0651.
///
/// Used by: the Unicode-form test below.
private func shaddaFirst(_ word: String) -> String {
    var scalars: [Unicode.Scalar] = []
    for scalar in word.unicodeScalars {
        if scalar == "\u{0651}", let vowel = scalars.last, vowelsBeforeShadda.contains(vowel) {
            scalars.insert(scalar, at: scalars.count - 1)
        } else {
            scalars.append(scalar)
        }
    }
    return String(String.UnicodeScalarView(scalars))
}

@Suite("Grading a typed word")
struct GradingTypedTests {
    /// Every word, typed with space around it, decomposed, or with its shadda
    /// first: right, with no divergeAt, and saved as the trimmed NFC word, with
    /// its question and the time it was given.
    @Test func aTypedWordIgnoresSurroundingSpaceAndUnicodeForm() throws {
        let questions = try everyWordToWrite()
        #expect(questions.count > 500)
        var changedForm = 0
        for question in questions {
            let word = try #require(acceptedWord(of: question))
            let nfc = word.precomposedStringWithCanonicalMapping
            let decomposed = word.decomposedStringWithCanonicalMapping
            if !decomposed.unicodeScalars.elementsEqual(nfc.unicodeScalars)
                || !shaddaFirst(word).unicodeScalars.elementsEqual(nfc.unicodeScalars) { changedForm += 1 }
            for typed in [word, " \(word)", "\(word)\n", "\t \(decomposed) \n", shaddaFirst(word), "  \(shaddaFirst(decomposed))"] {
                let answer = grade(question, .typed(text: typed), answeredAt: answeredAt)
                #expect(answer.isCorrect, "\(word) typed as \(typed.unicodeScalars.map(\.value))")
                #expect(answer.question == question && answer.answeredAt == answeredAt, "\(word)")
                guard case .typed(let text, let divergeAt) = answer.given else {
                    Issue.record("a typed question gives a typed answer"); continue
                }
                #expect(text.unicodeScalars.elementsEqual(nfc.unicodeScalars), "\(word)")
                #expect(divergeAt == nil)
            }
        }
        // The hamzas decompose and the shaddas reorder, so the test is not vacuous.
        #expect(changedForm > 100)
    }

    /// Every word with one letter changed, its last mark or letter dropped, its
    /// last letter dropped whole, or a letter added: wrong, diverging at that
    /// letter, with its question and time. divergeAt is nil exactly when the
    /// answer is right.
    @Test func divergeAtIsWhereTheWordFirstDiffers() throws {
        for question in try everyWordToWrite() {
            let word = try #require(acceptedWord(of: question))
            let letters = ArabicText.clusters(word)
            var misses: [(typed: String, divergeAt: Int)] = letters.indices.map { index in
                var changed = letters
                changed[index] = changed[index] == "ب" ? "ت" : "ب"
                return (String(changed), index)
            }
            misses.append((String(word.unicodeScalars.dropLast()), letters.count - 1))
            misses.append((word + "ا", letters.count))
            misses.append((String(letters.dropLast()), letters.count - 1))
            for miss in misses {
                let answer = grade(question, .typed(text: miss.typed), answeredAt: answeredAt)
                #expect(!answer.isCorrect, "\(word) typed as \(miss.typed)")
                #expect(answer.given == .typed(text: miss.typed, divergeAt: miss.divergeAt), "\(word)")
                #expect(answer.question == question && answer.answeredAt == answeredAt, "\(word)")
            }
            let right = grade(question, .typed(text: word), answeredAt: answeredAt)
            #expect(right.given == .typed(text: word, divergeAt: nil) && right.isCorrect)
        }
    }

    /// Only the ends are trimmed: a space inside the word is a wrong letter.
    @Test func aSpaceInsideTheWordCounts() throws {
        let question = try QuestionSamples.produce()
        let answer = grade(question, .typed(text: " يَنْ صُرَ "), answeredAt: answeredAt)
        #expect(answer.given == .typed(text: "يَنْ صُرَ", divergeAt: 2))
        #expect(!answer.isCorrect)
    }

    /// يَنْصُرُ for يَنْصُرَ: one ḥaraka off at the last letter, saved trimmed.
    @Test func oneHarakaOffIsWrongAtItsLetter() throws {
        let question = try QuestionSamples.produce()
        let answer = grade(question, .typed(text: "يَنْصُرُ  "), answeredAt: answeredAt)
        #expect(answer.given == .typed(text: "يَنْصُرُ", divergeAt: 3))
        #expect(!answer.isCorrect)
        #expect(answer.question == question && answer.answeredAt == answeredAt)
    }

    /// Nothing but space is an empty answer: wrong at the first letter.
    @Test func onlySpaceIsWrongAtTheFirstLetter() throws {
        let answer = grade(try QuestionSamples.produce(), .typed(text: " \n "), answeredAt: answeredAt)
        #expect(answer.given == .typed(text: "", divergeAt: 0))
        #expect(!answer.isCorrect)
    }
}
