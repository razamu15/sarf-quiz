// The Quiz screen's own words: the bar's count, the rows-missed line, the diff's note, a quoted reading, a tip's line, the chart's label, and the button and alert words.

import SarfCore
import Testing
@testable import Awzan
@testable import SarfQuiz

/// The tip of that name in the table, or the test fails.
///
/// Used by: the tip tests below.
private func tip(_ id: String) throws -> Tip {
    try #require(Tip.all.first { $0.id == id }, "no tip \(id)")
}

struct QuizCopyTests {
    // MARK: The bar

    /// The count reads from 1: the first of five is 1 of 5, the last 5 of 5.
    @Test func theCountReadsFromOne() {
        #expect(QuizCopy.count(now: 0, total: 5) == "1 of 5")
        #expect(QuizCopy.count(now: 2, total: 10) == "3 of 10")
        #expect(QuizCopy.count(now: 4, total: 5) == "5 of 5")
    }

    @Test func aDroppedRowsReason() {
        #expect(QuizCopy.droppedRowReason == "no word fits every row")
    }

    // MARK: The rows missed

    /// The rows right in words, then the rows missed, joined as a list is in English, each
    /// row's name a part of its own so the sheet can set it in semibold.
    @Test(arguments: [
        (4, ["Who the doer can be"],
         [.plain("Four rows right · "), .axisName("Who the doer can be"), .plain(" missed.")]),
        (3, ["Tense", "Who the doer can be"],
         [.plain("Three rows right · "), .axisName("Tense"), .plain(" and "), .axisName("Who the doer can be"),
          .plain(" missed.")]),
        (2, ["Form", "Iʿrāb", "Voice"],
         [.plain("Two rows right · "), .axisName("Form"), .plain(", "), .axisName("Iʿrāb"), .plain(" and "),
          .axisName("Voice"), .plain(" missed.")]),
        (1, ["Tense"], [.plain("One row right · "), .axisName("Tense"), .plain(" missed.")]),
        (0, ["Form", "Tense"], [.plain("No rows right · "), .axisName("Form"), .plain(" and "), .axisName("Tense"),
                                .plain(" missed.")]),
    ] as [(Int, [String], [AnswerSheetNotePart])])
    func theRowsMissedLine(rightCount: Int, missedLabels: [String], line: [AnswerSheetNotePart]) {
        #expect(QuizCopy.rowsMissed(rightCount: rightCount, missedLabels: missedLabels) == line)
    }

    // MARK: The diff

    /// The note counts letters from 1, where divergeAt counts from 0.
    @Test func theDiffNoteCountsFromOne() {
        #expect(QuizCopy.divergesAt(0) == "It diverges at letter 1.")
        #expect(QuizCopy.divergesAt(3) == "It diverges at letter 4.")
    }

    // MARK: The sheet's text

    @Test func aReadingIsInCurlyQuotationMarks() {
        #expect(QuizCopy.quotedReading("she helps / will help") == "\u{201C}she helps / will help\u{201D}")
    }

    /// A tip with an example prints it after a space; one without prints the rule alone.
    @Test func aTipsLine() throws {
        let withExample = try tip("mudari-prefix-letters")
        #expect(QuizCopy.tipLine(withExample) == """
            Every muḍāriʿ opens with one of أ ن ي ت, and the four are remembered as one word. A verb starting \
            with any other letter cannot be a muḍāriʿ, whatever else it looks like. أَنَيْتُ
            """)
        let withoutExample = try tip("madi-carries-its-pronoun-behind")
        #expect(QuizCopy.tipLine(withoutExample) == withoutExample.english)
    }

    // MARK: The Full table peek

    /// The chart in words: the past names its voice, the present its voice and mood, the command neither.
    @Test(arguments: [
        (VerbForm.i, ChartShape(tense: .madi, voice: .malum, mood: nil), "Form I · māḍī · maʿrūf"),
        (VerbForm.i, ChartShape(tense: .madi, voice: .majhul, mood: nil), "Form I · māḍī · majhūl"),
        (VerbForm.i, ChartShape(tense: .mudari, voice: .majhul, mood: .nasb), "Form I · muḍāriʿ · majhūl · manṣūb"),
        (VerbForm.x, ChartShape(tense: .mudari, voice: .malum, mood: .jazm), "Form X · muḍāriʿ · maʿrūf · majzūm"),
        (VerbForm.ii, ChartShape(tense: .amr, voice: .malum, mood: nil), "Form II · amr"),
    ])
    func theChartsLabel(form: VerbForm, shape: ChartShape?, label: String) throws {
        let shape = try #require(shape)
        #expect(QuizCopy.chartLabel(form: form, shape: shape) == label)
    }

    // MARK: The words on the buttons

    /// Each word as the design writes it.
    @Test func theButtonWords() {
        #expect(QuizCopy.endQuiz == "End quiz")
        #expect(QuizCopy.quit == "Quit")
        #expect(QuizCopy.quitAlertTitle == "Quit this quiz?")
        #expect(QuizCopy.cancel == "Cancel")
        #expect(QuizCopy.backToTheQuestion == "Back to the question")
        #expect(QuizCopy.check == "Check")
        #expect(QuizCopy.correct == "Correct")
        #expect(QuizCopy.notQuite == "Not quite")
        #expect(QuizCopy.typedLabel == "You wrote")
        #expect(QuizCopy.expectedLabel == "Correct")
        #expect(QuizCopy.fullTable == "Full table")
        #expect(QuizCopy.continueToNextQuestion == "Continue")
        #expect(QuizCopy.seeResults == "See results")
    }

    /// The headline says which verb the word is from, and its form when it has one.
    @Test func theSourceLine() {
        #expect(QuizCopy.sourceLine(citation: "نَصَرَ يَنْصُرُ", formName: "Form I") == "from نَصَرَ يَنْصُرُ · Form I")
        #expect(QuizCopy.sourceLine(citation: "نَصَرَ يَنْصُرُ", formName: nil) == "from نَصَرَ يَنْصُرُ")
    }

    /// A Form I verb's bāb is named by a verb that has its vowels.
    @Test func theBabNote() {
        #expect(QuizCopy.itFollows(babVerb: "نَصَرَ يَنْصُرُ", vowels: "fatḥa / ḍamma")
                == "It follows نَصَرَ يَنْصُرُ, fatḥa / ḍamma.")
    }

    /// The sheet's handle is a button VoiceOver names for what it does.
    @Test func theHandlesNames() {
        #expect(QuizCopy.showTheExplanation == "Show the explanation")
        #expect(QuizCopy.hideTheExplanation == "Hide the explanation")
    }

    /// The sheet's title, path and buttons, as product-spec/screens/02-quiz.md words them,
    /// and the one line on why.
    @Test func theArabicKeyboardSheetsWords() {
        #expect(QuizCopy.keyboardSheetTitle == "Add the Arabic keyboard")
        #expect(QuizCopy.keyboardSheetReason
            == "Write the word is answered in Arabic, and this phone has no Arabic keyboard yet.")
        #expect(QuizCopy.keyboardSheetPath
            == "Settings → General → Keyboard → Keyboards → Add New Keyboard → Arabic")
        #expect(QuizCopy.openSettings == "Open Settings")
        #expect(QuizCopy.notNow == "Not now")
    }
}
