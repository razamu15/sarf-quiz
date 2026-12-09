// A write-the-word question's prompt card: the root's tiles, the gloss quoted, the label, and the cell wanted as a list of facts.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct QuizSpecPromptTests {
    private let formI = PromptFact("Form", english: "I", arabic: nil)
    private let maruf = PromptFact("Voice", english: "maʿrūf", arabic: "مَعْرُوف")
    private let he = PromptFact("Doer", english: "he", arabic: "هُوَ")

    // MARK: The card

    /// The design's sample, with the glossary's مَعْرُوف for the voice.
    @Test func theRootTheQuotedGlossTheLabelAndTheFacts() throws {
        let wordSpec = try LexiconWordSpecs.wordSpec("ظهر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3ms))
        #expect(QuizSpecPrompt.content(gloss: "to appear", wordSpec: wordSpec) == .spec(
            radicals: ["ظ", "ه", "ر"],
            gloss: "“to appear”",
            factsLabel: "Write the word that is all of these",
            facts: [
                formI,
                PromptFact("Tense", english: "present", arabic: "مُضَارِع"),
                maruf,
                PromptFact("Iʿrāb", english: "marfūʿ", arabic: "مَرْفُوع"),
                he,
            ]))
    }

    /// The facts are the word spec's own form and cell, not a fixed one.
    @Test func theFactsAreTheWordSpecsFormAndCell() throws {
        let wordSpec = try LexiconWordSpecs.wordSpec("كتب", .x, .chartCell(shape: .madiMalum, slot: .p1p))
        let content = QuizSpecPrompt.content(gloss: "to ask (someone) to write", wordSpec: wordSpec)
        guard case .spec(_, _, _, let facts) = content
        else { Issue.record("not a spec card"); return }
        #expect(facts == [
            PromptFact("Form", english: "X", arabic: nil),
            PromptFact("Tense", english: "past", arabic: "مَاضٍ"),
            maruf,
            PromptFact("Doer", english: "we", arabic: "نَحْنُ"),
        ])
    }

    // MARK: Which rows, in which order

    /// A present word: five rows, form, tense, voice, iʿrāb, doer, each mood under its own name.
    @Test func aPresentWordHasFiveRows() throws {
        let moods: [(Mood, PromptFact)] = [
            (.raf, PromptFact("Iʿrāb", english: "marfūʿ", arabic: "مَرْفُوع")),
            (.nasb, PromptFact("Iʿrāb", english: "manṣūb", arabic: "مَنْصُوب")),
            (.jazm, PromptFact("Iʿrāb", english: "majzūm", arabic: "مَجْزُوم")),
        ]
        for (mood, moodFact) in moods {
            let shape = try #require(ChartShape(tense: .mudari, voice: .majhul, mood: mood))
            #expect(QuizSpecPrompt.facts(form: .i, shape: shape, slot: .p2fd) == [
                formI,
                PromptFact("Tense", english: "present", arabic: "مُضَارِع"),
                PromptFact("Voice", english: "majhūl", arabic: "مَجْهُول"),
                moodFact,
                PromptFact("Doer", english: "you two (f)", arabic: "أَنْتُمَا"),
            ], "\(mood)")
        }
    }

    /// A past word has no iʿrāb, so it has no Iʿrāb row: four rows.
    @Test func aPastWordHasNoIrabRow() {
        #expect(QuizSpecPrompt.facts(form: .i, shape: .madiMalum, slot: .p3ms) == [
            formI,
            PromptFact("Tense", english: "past", arabic: "مَاضٍ"),
            maruf,
            he,
        ])
    }

    @Test func thePassiveSaysMajhul() throws {
        let passive = try #require(ChartShape(tense: .madi, voice: .majhul, mood: nil))
        let voice = QuizSpecPrompt.facts(form: .i, shape: passive, slot: .p3fs)[2]
        #expect(voice == PromptFact("Voice", english: "majhūl", arabic: "مَجْهُول"))
    }

    /// A command has no passive and no iʿrāb, so it has neither row: three rows.
    @Test func aCommandHasNoVoiceOrIrabRow() throws {
        let command = try #require(ChartShape(tense: .amr, voice: .malum, mood: nil))
        #expect(QuizSpecPrompt.facts(form: .i, shape: command, slot: .p2ms) == [
            formI,
            PromptFact("Tense", english: "command", arabic: "أَمْر"),
            PromptFact("Doer", english: "you (m)", arabic: "أَنْتَ"),
        ])
    }

    /// The rows are named as the parse card names its rows, except the doer's.
    @Test func theRowNamesAreTheParseCardsButDoer() throws {
        let facts = QuizSpecPrompt.facts(form: .i, shape: .mudariMalumRaf, slot: .p3ms)
        #expect(facts.map(\.label) == [ParseAxis.form.label, ParseAxis.tense.label, ParseAxis.voice.label,
                                       ParseAxis.mood.label, "Doer"])
    }

    /// On every chart the form comes first, with no Arabic, and the doer last; the
    /// count is five for the present, four for the past, three for the command.
    @Test func everyChartStartsWithTheFormAndEndsWithTheDoer() {
        for shape in ChartShape.all {
            let facts = QuizSpecPrompt.facts(form: .vii, shape: shape, slot: .p3fd)
            let count: Int
            switch shape.tense {
            case .madi: count = 4
            case .mudari: count = 5
            case .amr: count = 3
            }
            #expect(facts.count == count, "\(shape)")
            #expect(facts.first == PromptFact("Form", english: "VII", arabic: nil), "\(shape)")
            #expect(facts.last == PromptFact("Doer", english: "they two (f)", arabic: "هُمَا"), "\(shape)")
        }
    }
}
