// The prompt section draws, for each prompt kind at each size, the card that kind maps to, from its own view.

import SarfCore
import SarfQuiz
import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct QuizPromptSectionTests {
    // CHOICE: the section is checked against a PromptCard drawn from content written out
    // here, pixel for pixel, because a view's body can't be read back as a value.

    /// Whether the section draws exactly the card the content makes, at the section's
    /// size and a phone's width.
    ///
    /// Used by: every test here.
    private func drawsTheCard(_ section: QuizPromptSection, _ content: PromptCardContent) throws -> Bool {
        let drawn = try RenderedView(section.frame(width: 360))
        let card = try RenderedView(PromptCard(content, size: section.size).frame(width: 360))
        return try drawn.difference(from: card).area == 0
    }

    // CHOICE: a word and a derived word draw one layout, so no drawing tells their two
    // views apart. Which view the switch picked is read off the section's body instead.

    /// Whether the section's body holds a view of this type, searched for through the
    /// values the body stores.
    ///
    /// Used by: aWordAndADerivedWordAreDrawnByTheirOwnViews.
    private func holds<Card: View>(_ section: QuizPromptSection, _ card: Card.Type) -> Bool {
        func search(_ value: Any) -> Bool {
            value is Card || Mirror(reflecting: value).children.contains { search($0.value) }
        }
        return search(section.body)
    }

    @Test func aWordPromptDrawsTheWordCard() throws {
        let wordSpec = try LexiconWordSpecs.wordSpec("نصر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3fs))
        for size in PromptCardSize.allCases {
            let section = QuizPromptSection(
                prompt: .word(text: "تَنْصُرُ", gloss: "to help"), wordSpec: wordSpec, size: size, doerRowName: .pronoun)
            #expect(try drawsTheCard(section, .word(text: "تَنْصُرُ", gloss: "“to help”")), "\(size)")
        }
    }

    @Test func aSpecPromptDrawsTheSpecCard() throws {
        let wordSpec = try LexiconWordSpecs.wordSpec("ظهر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3ms))
        let facts = [
            PromptFact("Form", english: "I", arabic: nil),
            PromptFact("Tense", english: "present", arabic: "مُضَارِع"),
            PromptFact("Voice", english: "maʿrūf", arabic: "مَعْرُوف"),
            PromptFact("Iʿrāb", english: "marfūʿ", arabic: "مَرْفُوع"),
            PromptFact("Pronoun", english: "he", arabic: "هُوَ"),
        ]
        let content = PromptCardContent.spec(radicals: ["ظ", "ه", "ر"], gloss: "“to appear”",
                                             factsLabel: "Write the word that is all of these", facts: facts)
        for size in PromptCardSize.allCases {
            let section = QuizPromptSection(prompt: .spec(gloss: "to appear"), wordSpec: wordSpec, size: size, doerRowName: .pronoun)
            #expect(try drawsTheCard(section, content), "\(size)")
        }
    }

    /// The write-the-word card names its last fact with the word the section is handed.
    @Test func aSpecPromptNamesTheDoerFactWithTheRowName() throws {
        let wordSpec = try LexiconWordSpecs.wordSpec("ظهر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3ms))
        let facts = [
            PromptFact("Form", english: "I", arabic: nil),
            PromptFact("Tense", english: "present", arabic: "مُضَارِع"),
            PromptFact("Voice", english: "maʿrūf", arabic: "مَعْرُوف"),
            PromptFact("Iʿrāb", english: "marfūʿ", arabic: "مَرْفُوع"),
            PromptFact("Subject", english: "he", arabic: "هُوَ"),
        ]
        let content = PromptCardContent.spec(radicals: ["ظ", "ه", "ر"], gloss: "“to appear”",
                                             factsLabel: "Write the word that is all of these", facts: facts)
        let section = QuizPromptSection(prompt: .spec(gloss: "to appear"), wordSpec: wordSpec, size: .full,
                                        doerRowName: .subject)
        #expect(try drawsTheCard(section, content))
    }

    @Test func aMeaningPromptDrawsTheMeaningCard() throws {
        let jazm = try #require(ChartShape(tense: .mudari, voice: .malum, mood: .jazm))
        let wordSpec = try LexiconWordSpecs.wordSpec("علم", .ii, .chartCell(shape: jazm, slot: .p3md))
        for size in PromptCardSize.allCases {
            let section = QuizPromptSection(
                prompt: .meaning(reading: "they two (m) did not teach"), wordSpec: wordSpec, size: size, doerRowName: .pronoun)
            #expect(try drawsTheCard(
                section, .meaning(reading: "“they two (m) did not teach”", radicals: ["ع", "ل", "م"])), "\(size)")
        }
    }

    @Test func aDerivedRequestPromptDrawsTheDerivedRequestCard() throws {
        let wordSpec = try LexiconWordSpecs.wordSpec("مدد", .x, .derivedNoun(type: .ismFail))
        let pills = [PromptPill("Form X", arabic: nil), PromptPill("doer noun", arabic: "اسْم فَاعِل")]
        for size in PromptCardSize.allCases {
            let section = QuizPromptSection(
                prompt: .derivedRequest(verb: "اِسْتَمَدَّ", gloss: "to seek help / draw from"),
                wordSpec: wordSpec, size: size, doerRowName: .pronoun)
            #expect(try drawsTheCard(
                section, .derivedRequest(verb: "اِسْتَمَدَّ", gloss: "“to seek help / draw from”", pills: pills)),
                    "\(size)")
        }
    }

    @Test func aDerivedWordPromptDrawsTheDerivedWordCard() throws {
        let wordSpec = try LexiconWordSpecs.wordSpec("ظلل", .x, .derivedNoun(type: .masdar))
        for size in PromptCardSize.allCases {
            let section = QuizPromptSection(
                prompt: .derivedWord(text: "اِسْتِظْلَال", gloss: "to seek shade"), wordSpec: wordSpec, size: size, doerRowName: .pronoun)
            #expect(try drawsTheCard(section, .derivedWord(text: "اِسْتِظْلَال", gloss: "“to seek shade”")), "\(size)")
        }
    }

    /// The two look-alike cards each come from their own kind's view.
    @Test func aWordAndADerivedWordAreDrawnByTheirOwnViews() throws {
        let cell = try LexiconWordSpecs.wordSpec("نصر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3fs))
        let noun = try LexiconWordSpecs.wordSpec("ظلل", .x, .derivedNoun(type: .masdar))
        let word = QuizPromptSection(prompt: .word(text: "تَنْصُرُ", gloss: "to help"), wordSpec: cell, size: .full, doerRowName: .pronoun)
        let derivedWord = QuizPromptSection(
            prompt: .derivedWord(text: "اِسْتِظْلَال", gloss: "to seek shade"), wordSpec: noun, size: .full, doerRowName: .pronoun)
        #expect(holds(word, QuizWordPrompt.self))
        #expect(!holds(word, QuizDerivedWordPrompt.self))
        #expect(holds(derivedWord, QuizDerivedWordPrompt.self))
        #expect(!holds(derivedWord, QuizWordPrompt.self))
    }

    /// The comparison sees a one-word change, so a match above means something.
    @Test func aDifferentGlossIsADifferentCard() throws {
        let wordSpec = try LexiconWordSpecs.wordSpec("نصر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3fs))
        let section = QuizPromptSection(
            prompt: .word(text: "تَنْصُرُ", gloss: "to help"), wordSpec: wordSpec, size: .full, doerRowName: .pronoun)
        #expect(try !drawsTheCard(section, .word(text: "تَنْصُرُ", gloss: "“to aid”")))
    }
}
