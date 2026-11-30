// How a question is saved, one sample per prompt kind, typed out key by key.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = QuestionSamples

/// What is saved is a contract: renaming any of these keys or ids is a migration.
@Suite("Saved questions")
struct QuestionStorageTests {
    @Test func aParseCardIsSavedLikeThis() throws {
        #expect(try SavedJSON.encode(try Samples.parseCard()) == Samples.parseCardJSON)
    }

    @Test func aWriteTheWordQuestionIsSavedLikeThis() throws {
        #expect(try SavedJSON.encode(try Samples.produce()) == Samples.produceJSON)
    }

    /// The particle is saved beside the bare verb, and only where there is one.
    @Test func aMeaningQuestionIsSavedLikeThis() throws {
        #expect(try SavedJSON.encode(try Samples.fromMeaning()) == Samples.fromMeaningJSON)
    }

    @Test func aPickTheDerivativeQuestionIsSavedLikeThis() throws {
        #expect(try SavedJSON.encode(try Samples.derivedPick()) == Samples.derivedPickJSON)
    }

    @Test func aWhichDerivativeQuestionIsSavedLikeThis() throws {
        #expect(try SavedJSON.encode(try Samples.derivedKind()) == Samples.derivedKindJSON)
    }

    /// Each sample, saved and read back, is the same question: options, order
    /// and right answers included.
    @Test func everySampleReadsBackEqual() throws {
        let samples = [try Samples.parseCard(), try Samples.produce(), try Samples.fromMeaning(),
                       try Samples.derivedPick(), try Samples.derivedKind()]
        for question in samples {
            let back = try SavedJSON.decode(Question.self, from: try SavedJSON.encode(question))
            #expect(back == question)
        }
    }

    /// The five prompt kinds and the three response modes are all covered above.
    @Test func theSamplesCoverEveryPromptAndMode() throws {
        let samples = [try Samples.parseCard(), try Samples.produce(), try Samples.fromMeaning(),
                       try Samples.derivedPick(), try Samples.derivedKind()]
        let prompts = Set(samples.map { question -> String in
            switch question.prompt {
            case .word: return "word"
            case .spec: return "spec"
            case .meaning: return "meaning"
            case .derivedRequest: return "derivedRequest"
            case .derivedWord: return "derivedWord"
            }
        })
        let modes = Set(samples.map { question -> String in
            switch question.response {
            case .choice: return "choice"
            case .typed: return "typed"
            case .parse: return "parse"
            }
        })
        #expect(prompts.count == 5)
        #expect(modes.count == 3)
    }

    /// The quiz type is read off the category, so it is not saved twice.
    @Test func theQuizTypeIsTheCategorysAndIsNotSaved() throws {
        let card = try Samples.parseCard()
        #expect(card.quizType == .identify)
        #expect(try Samples.derivedPick().quizType == .derived)
        #expect(!(try SavedJSON.encode(card)).contains("quizType"))
    }

    /// A row's right chips, in the order shown: تَنْصُرُ is هِيَ and أَنْتَ.
    @Test func aRowsRightKeysAreItsCorrectOptions() throws {
        guard case .parse(let rows) = try Samples.parseCard().response else {
            Issue.record("the parse card has a parse response"); return
        }
        #expect(rows.map(\.axis) == ParseAxisRule.all.map(\.axis))
        #expect(rows.last?.correctKeys == [.pronounSlot(.p3fs), .pronounSlot(.p2ms)])
        #expect(rows.first?.correctKeys == [.form(.i)])
    }

    /// A saved question reads without the lexicon: its options are words, not
    /// lookups.
    @Test func aQuestionWhoseRootIsGoneStillReads() throws {
        let saved = Samples.derivedKindJSON.replacingOccurrences(of: "نصر", with: "ززز")
        let question = try SavedJSON.decode(Question.self, from: saved)
        #expect(question.wordSpec.rootKey == "ززز")
        #expect(question.prompt == .derivedWord(text: "نَاصِر", gloss: "to help"))
    }

    /// A prompt kind or response mode that doesn't exist can't be read.
    @Test func anUnknownPromptOrModeIsRefused() {
        let unknownPrompt = Samples.produceJSON.replacingOccurrences(of: #"{"spec":"#, with: #"{"citation":"#)
        let unknownMode = Samples.produceJSON.replacingOccurrences(of: #"{"typed":"#, with: #"{"input":"#)
        for saved in [unknownPrompt, unknownMode] {
            #expect(throws: DecodingError.self) { try SavedJSON.decode(Question.self, from: saved) }
        }
    }
}
