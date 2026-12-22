// The answer sheet's Mistakes tab: one missed row explained, or the whole word over a line for each, through the real lexicon and service; and when the mistakes count as seen.

import SarfCore
import Testing
@testable import Awzan
@testable import SarfQuiz

@Suite("The Quiz model's mistakes") @MainActor
struct QuizModelMistakesTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// تَنْصُرُ, checked with these picks; each row's right answers unless a test says otherwise.
    private func checked(form: VerbForm = .i, voice: Voice = .malum,
                         doers: [PronounSlot] = [.p3fs, .p2ms]) throws -> QuizModel {
        let model = QuizModel(run: try QuizModelRuns.asking([try QuizModelQuestions.taNsuru()]), doerRowName: .pronoun)
        model.tapChip(.form(form), in: .form)
        model.tapChip(.tense(.mudari), in: .tense)
        model.tapChip(.irabState(.raf), in: .mood)
        model.tapChip(.voice(voice), in: .voice)
        for doer in doers { model.tapChip(.pronounSlot(doer), in: .doer) }
        model.check()
        return model
    }

    private func mistakes(_ model: QuizModel) -> QuizModel.Mistakes? {
        model.mistakes(lexicon: lexicon, conjugation: conjugation)
    }

    private func several(_ model: QuizModel) throws -> (wholeWords: WhyCardWords?, lines: [QuizModel.MistakeLine]) {
        guard case .several(let wholeWords, let lines) = try #require(mistakes(model)) else {
            Issue.record("not several mistakes"); return (nil, [])
        }
        return (wholeWords, lines)
    }

    @Test func noneBeforeCheckOnARightCardOrOnAWrittenWord() throws {
        let unchecked = QuizModel(run: try QuizModelRuns.asking([try QuizModelQuestions.taNsuru()]), doerRowName: .pronoun)
        #expect(mistakes(unchecked) == nil)
        #expect(mistakes(try checked()) == nil)
        let written = QuizModel(run: try QuizModelRuns.asking([try QuizModelQuestions.yansura()]), doerRowName: .pronoun)
        written.enterText("يَنْصُرُ")
        written.check()
        #expect(written.answerSheet?.isCorrect == false)
        #expect(mistakes(written) == nil)
    }

    /// One mistake is the row's own Explain card, whole.
    @Test func oneMistakeIsItsExplainCard() throws {
        let model = try checked(voice: .majhul)
        let voice = try #require(model.rowExplanations(lexicon: lexicon, conjugation: conjugation)[.voice])
        #expect(mistakes(model) == .one(voice))
        #expect(mistakes(model)?.count == 1)
    }

    /// Form III and majhūl picked for تَنْصُرُ: the whole word is both at once, while each line
    /// changes its own row alone.
    @Test func theWholeWordIsEveryPickAndALineIsOne() throws {
        let (wholeWords, lines) = try several(try checked(form: .iii, voice: .majhul))
        let whole = try #require(wholeWords)
        guard case .made(let made) = whole.picked else { Issue.record("not a listed word: \(whole.picked)"); return }
        #expect(made.word == "تُنَاصَرُ")
        #expect(whole.right.word == "تَنْصُرُ")
        #expect(lines.map(\.explanation.axis) == [.form, .voice])
        #expect(lines.map { $0.words.map(\.word.word) } == [["تُنَاصِرُ", "تَنْصُرُ"], ["تُنْصَرُ", "تَنْصُرُ"]])
        #expect(lines.map { $0.words.map(\.name) } == [["III", "I"], ["majhūl", "maʿrūf"]])
        #expect(lines.allSatisfy { $0.words.map(\.verdict) == [.wrong, .right] && $0.found == nil })
    }

    /// She alone picked: the line shows the found pronoun and the missed one, never a wrong pick.
    @Test func aHalfFoundRowSaysHowManyWereFound() throws {
        let (_, lines) = try several(try checked(form: .iii, doers: [.p3fs]))
        let pronoun = try #require(lines.last)
        #expect(pronoun.explanation.rowName == "Pronoun")
        #expect(pronoun.found == "1 of 2 found")
        #expect(pronoun.words.map(\.verdict) == [.right, .missed])
        #expect(pronoun.words.map(\.word.word) == ["هِيَ", "أَنْتَ"])
        #expect(pronoun.words.map(\.name) == ["she", "you (m)"])
    }

    /// Two wrong picks in a row make no one word, so there is no whole word, and the line
    /// names each answer.
    @Test func twoWrongPicksInARowHaveNoWholeWord() throws {
        let (wholeWords, lines) = try several(try checked(form: .iii, doers: [.p3ms, .p2fs]))
        #expect(wholeWords == nil)
        let pronoun = try #require(lines.last)
        #expect(pronoun.words.map(\.verdict) == [.wrong, .wrong, .right, .right])
    }

    // MARK: Seen

    /// Opening the sheet, or every row's card, counts as looking; some of the cards do not.
    @Test func theMistakesAreSeenOnceTheSheetOrEveryCardWasOpened() {
        let missed: Set<ParseAxis> = [.form, .voice]
        #expect(!QuizSeenMistakes().isEverything(explained: missed))
        #expect(QuizSeenMistakes(hasOpenedTheSheet: true).isEverything(explained: missed))
        #expect(!QuizSeenMistakes(openedRows: [.form]).isEverything(explained: missed))
        #expect(QuizSeenMistakes(openedRows: missed).isEverything(explained: missed))
        // A written word has no rows to open, so only its sheet counts.
        #expect(!QuizSeenMistakes().isEverything(explained: []))
    }

    @Test func theButtonsCountTheMistakes() {
        #expect(QuizCopy.seeMistakes(1) == "See mistake")
        #expect(QuizCopy.seeMistakes(3) == "See 3 mistakes")
        #expect(QuizCopy.seeMistakesAgain(1) == "See mistake")
        #expect(QuizCopy.seeMistakesAgain(3) == "See mistakes")
        #expect(QuizCopy.mistakesTab(3) == "Mistakes (3)")
    }
}
