// A write-the-word question's prompt card: the root's tiles, the gloss quoted, and the cell wanted as pills.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct QuizSpecPromptTests {
    private let formPill = PromptPill("Form I", arabic: nil)
    private let he = PromptPill("he", arabic: "هُوَ")

    // MARK: The card

    /// The design's sample (PromptCard.html), with the glossary's مَعْرُوف for the voice.
    @Test func theRootTheQuotedGlossAndThePills() throws {
        let wordSpec = try QuizPromptWords.wordSpec("ظهر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3ms))
        #expect(QuizSpecPrompt.content(gloss: "to appear", wordSpec: wordSpec) == .spec(
            radicals: ["ظ", "ه", "ر"],
            gloss: "“to appear”",
            pills: [
                formPill,
                PromptPill("present", arabic: "مُضَارِع"),
                PromptPill("maʿrūf", arabic: "مَعْرُوف"),
                PromptPill("marfūʿ", arabic: "مَرْفُوع"),
                he,
            ]))
    }

    /// The pills name the word spec's own form and cell, not a fixed one.
    @Test func thePillsAreTheWordSpecsFormAndCell() throws {
        let wordSpec = try QuizPromptWords.wordSpec("كتب", .x, .chartCell(shape: .madiMalum, slot: .p1p))
        let content = QuizSpecPrompt.content(gloss: "to ask (someone) to write", wordSpec: wordSpec)
        guard case .spec(_, _, let pills) = content
        else { Issue.record("not a spec card"); return }
        #expect(pills == [
            PromptPill("Form X", arabic: nil),
            PromptPill("past", arabic: "مَاضٍ"),
            PromptPill("maʿrūf", arabic: "مَعْرُوف"),
            PromptPill("we", arabic: "نَحْنُ"),
        ])
    }

    // MARK: Which pills, in which order

    /// The past has no mood: four pills.
    @Test func thePastHasNoMoodPill() {
        #expect(QuizSpecPrompt.pills(form: .i, shape: .madiMalum, slot: .p3ms) == [
            formPill,
            PromptPill("past", arabic: "مَاضٍ"),
            PromptPill("maʿrūf", arabic: "مَعْرُوف"),
            he,
        ])
    }

    @Test func thePassiveSaysMajhul() throws {
        let passive = try #require(ChartShape(tense: .madi, voice: .majhul, mood: nil))
        let voicePill = QuizSpecPrompt.pills(form: .i, shape: passive, slot: .p3fs)[2]
        #expect(voicePill == PromptPill("majhūl", arabic: "مَجْهُول"))
    }

    /// The present's pills run form, tense, voice, iʿrāb, pronoun, each mood under its own name.
    @Test func thePresentNamesItsMoodAfterTheVoice() throws {
        let moods: [(Mood, PromptPill)] = [
            (.raf, PromptPill("marfūʿ", arabic: "مَرْفُوع")),
            (.nasb, PromptPill("manṣūb", arabic: "مَنْصُوب")),
            (.jazm, PromptPill("majzūm", arabic: "مَجْزُوم")),
        ]
        for (mood, moodPill) in moods {
            let shape = try #require(ChartShape(tense: .mudari, voice: .majhul, mood: mood))
            #expect(QuizSpecPrompt.pills(form: .i, shape: shape, slot: .p2fd) == [
                formPill,
                PromptPill("present", arabic: "مُضَارِع"),
                PromptPill("majhūl", arabic: "مَجْهُول"),
                moodPill,
                PromptPill("you two (f)", arabic: "أَنْتُمَا"),
            ], "\(mood)")
        }
    }

    /// The command has no passive and no mood, so it shows neither: three pills.
    @Test func theCommandHasNoVoiceOrMoodPill() throws {
        let command = try #require(ChartShape(tense: .amr, voice: .malum, mood: nil))
        #expect(QuizSpecPrompt.pills(form: .i, shape: command, slot: .p2ms) == [
            formPill,
            PromptPill("command", arabic: "أَمْر"),
            PromptPill("you (m)", arabic: "أَنْتَ"),
        ])
    }

    /// On every chart the form comes first, with no Arabic, and the pronoun last; the
    /// count is five for the present, four for the past, three for the command.
    @Test func everyChartStartsWithTheFormAndEndsWithThePronoun() {
        for shape in ChartShape.all {
            let pills = QuizSpecPrompt.pills(form: .vii, shape: shape, slot: .p3fd)
            let count: Int
            switch shape.tense {
            case .madi: count = 4
            case .mudari: count = 5
            case .amr: count = 3
            }
            #expect(pills.count == count, "\(shape)")
            #expect(pills.first == PromptPill("Form VII", arabic: nil), "\(shape)")
            #expect(pills.last == PromptPill("they two (f)", arabic: "هُمَا"), "\(shape)")
        }
    }
}
