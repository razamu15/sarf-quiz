// The word on the doer's row, Pronoun or Subject: its developer setting, and that the word reaches the quiz card, the answer sheet, the Why? card, the dropped-row line and Results.

import Foundation
import SarfCore
import Testing
@testable import Awzan
@testable import SarfQuiz

@Suite("The doer row's name") @MainActor
final class DoerRowNameTests {
    private let storageName = "DoerRowNameTests-\(UUID().uuidString)"
    private let defaults: UserDefaults

    init() throws {
        defaults = try #require(UserDefaults(suiteName: storageName))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    // MARK: The setting

    /// A developer lever on the debug page that starts on Pronoun and is saved by its raw value.
    @Test func theSettingIsADeveloperLeverThatStartsOnPronoun() {
        let setting = Setting<DoerRowName>.doerRowName
        #expect(setting.audience == .dev)
        #expect(setting.section == .developer)
        #expect(setting.initial == .pronoun)
        #expect(setting.options.map(\.label) == ["Pronoun", "Subject"])
        #expect(SettingID.doerRowName.rawValue == "doerRowName")
        #expect(Settings(defaults: defaults)[.doerRowName] == .pronoun)
    }

    @Test func subjectIsSavedAndReadBack() {
        let settings = Settings(defaults: defaults)
        settings[.doerRowName] = .subject
        #expect(Settings(defaults: defaults)[.doerRowName] == .subject)
        settings[.doerRowName] = .pronoun
        #expect(Settings(defaults: defaults)[.doerRowName] == .pronoun)
    }

    // MARK: The quiz

    private func model(doerRowName: DoerRowName) throws -> QuizModel {
        QuizModel(run: try QuizModelRuns.asking([try QuizModelQuestions.taNsuru()]), doerRowName: doerRowName)
    }

    /// The parse card's doer row carries the word; the other rows do not change.
    @Test func theQuizCardsDoerRowTakesTheWord() throws {
        for (doerRowName, word) in [(DoerRowName.pronoun, "Pronoun"), (.subject, "Subject")] {
            guard case .parse(let rows) = try model(doerRowName: doerRowName).answerArea else {
                Issue.record("not a parse card")
                return
            }
            #expect(rows.map(\.label) == ["Form", "Tense", "Iʿrāb", "Voice", word], "\(doerRowName)")
        }
    }

    /// The answer sheet's line naming the rows missed, and the tip's row name, both say Subject.
    @Test func theAnswerSheetsVerdictLineAndTipsTakeTheWord() throws {
        let model = try model(doerRowName: .subject)
        QuizModelAnswers.taNsuru(model, wrong: [.tense, .doer])
        let sheet = try #require(model.answerSheet)
        #expect(sheet.verdictNote == [.plain("Three rows right · "), .axisName("Tense"), .plain(" and "),
                                      .axisName("Subject"), .plain(" missed.")])
        #expect(sheet.tips.map(\.rowName) == ["Tense", "Subject"])
    }

    /// The Why? card of the doer row is titled with the word.
    @Test func theWhyCardTakesTheWord() throws {
        let model = try model(doerRowName: .subject)
        QuizModelAnswers.taNsuru(model, wrong: [.doer])
        let explanations = model.rowExplanations(lexicon: try LexiconService.load(),
                                                 conjugation: try ConjugationService.load())
        #expect(explanations[.doer]?.rowName == "Subject")
    }

    /// The line under the bar that names a dropped doer row says the word.
    @Test func aDroppedDoerRowTakesTheWord() throws {
        let model = QuizModel(run: try QuizModelRuns.saying(dropped: [.doer, .voice]), doerRowName: .subject)
        #expect(model.droppedRows.map(\.label) == ["Voice", "Subject"])
    }

    // MARK: Results

    private func results(doerRowName: DoerRowName) throws -> ResultsModel {
        let card = try ResultsAnswers.taNsuruCard()
        let run = try ResultsAnswers.finishedRun(of: [ResultsAnswers.parse(card, wrong: [.doer])], quizType: .identify)
        return ResultsModel(finished: run, doerRowName: doerRowName, readDayStreak: { 0 })
    }

    /// By question names the doer row with the word, and every other row as before.
    @Test func resultsByQuestionTakesTheWord() throws {
        for (doerRowName, word) in [(DoerRowName.pronoun, "Pronoun"), (.subject, "Subject")] {
            let model = try results(doerRowName: doerRowName)
            #expect(model.byQuestion.map(model.rowName(of:)).contains(word), "\(doerRowName)")
            #expect(model.byQuestion.map(model.rowName(of:)).contains("Tense"), "\(doerRowName)")
            #expect(model.byQuestion.map(model.rowName(of:)).contains("Subject") == (doerRowName == .subject))
        }
    }

    /// A miss card's sentence for the doer row opens with the word.
    @Test func aMissCardsSentenceTakesTheWord() throws {
        let miss = try #require(try results(doerRowName: .subject).misses.first)
        guard case .plain(let start)? = miss.saidSentences.first?.first else {
            Issue.record("no sentence: \(miss.saidSentences)")
            return
        }
        #expect(start == "Subject — you said ")
    }
}
