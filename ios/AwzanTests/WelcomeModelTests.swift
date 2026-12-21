// The welcome screen's example (كَتَبُوا, its parse card labels, the pick beside it), its intro's beats, and its Start, which lands on Home.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards, a store of history
/// in memory, and the guides' facts in memory.
@MainActor
final class WelcomeModelTests {
    private let storageName = "WelcomeModelTests-\(UUID().uuidString)"
    private let app: AppModel

    init() throws {
        app = try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                                historyStore: ModelConfiguration(isStoredInMemoryOnly: true),
                                guidesSeenStore: GuidesSeenStoreInMemory())
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    @Test func theExampleIsKatabuWithTheQuizsOwnLabels() {
        let example = app.makeWelcomeModel().example
        #expect(example.word == "كَتَبُوا")
        #expect(example.factLabels == ["past", "masculine", "3rd", "plural"])
    }

    /// The third step's columns: feminine picked beside masculine, labelled as the Explain card
    /// labels them, with the two words made as the Explain card makes them.
    @Test func theThirdStepSetsThePickBesideTheWord() throws {
        let example = app.makeWelcomeModel().example
        #expect(example.pickedLabel == ChipLabel(english: "feminine", arabic: "مُؤَنَّث"))
        #expect(example.rightLabel == ChipLabel(english: "masculine", arabic: "مُذَكَّر"))
        #expect(example.pickedLabel == QuizModel.chipLabel(.grammaticalGender(.feminine)))
        #expect(example.rightLabel == QuizModel.chipLabel(.grammaticalGender(.masculine)))
        let root = try #require(app.lexicon.root(forKey: GenderPickExample.katabu.rootKey))
        let pair = try #require(GenderPickExample.katabu.pickedWordPair(root: root, conjugation: app.conjugation))
        #expect(example.words == WhyCardWords(pair))
        #expect(example.words?.picked == .made(WhyCardWord(particle: nil, word: "كَتَبْنَ",
                                                           differingLetters: pair.pickedWordDiffering)))
        #expect(example.words?.right == WhyCardWord(particle: nil, word: "كَتَبُوا",
                                                    differingLetters: pair.cardWordDiffering))
    }

    /// A new model starts its intro on the wordmark and moves on one beat at a time to the
    /// last, where it stays.
    @Test func theIntroPlaysThroughAndStays() {
        let model = app.makeWelcomeModel()
        #expect(model.introPhase == .logo)
        var seen = [model.introPhase]
        for _ in 1..<WelcomeIntroPhase.allCases.count {
            model.advanceIntro()
            seen.append(model.introPhase)
        }
        #expect(seen == WelcomeIntroPhase.allCases)
        model.advanceIntro()
        #expect(model.introPhase == .learnFromEveryMistake)
    }

    /// Start takes the welcome down onto Home, saved as left, and opens no quiz.
    @Test func startLandsOnHome() {
        app.selectedTab = .tables
        app.makeWelcomeModel().start()
        #expect(app.welcome == nil)
        #expect(app.selectedTab == .home)
        #expect(app.quizCover == nil)
        #expect(app.guidesSeen.welcomeExit == .started)
    }
}
