// The welcome screen's example (يَكْتُبُونَ, its parse card labels, the pick beside it, the quiz's own tip) and its Start, which lands on Home.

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

    @Test func theExampleIsYaktubunaWithTheQuizsOwnLabelsAndTip() {
        let example = app.makeWelcomeModel().example
        #expect(example.word == "يَكْتُبُونَ")
        #expect(example.factLabels == ["present", "marfūʿ", "they (m, 3+)"])
        #expect(example.tip == TipLine(rule: "The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it. Only the nūn "
                                       + "of هُنَّ and أَنْتُنَّ always stays, because they're mabnī.",
                                       arabicExample: nil))
    }

    /// The third step's columns: manṣūb picked beside marfūʿ, labelled as the Explain card
    /// labels them, with the two words made as the Explain card makes them.
    @Test func theThirdStepSetsThePickBesideTheWord() throws {
        let example = app.makeWelcomeModel().example
        #expect(example.pickedLabel == ChipLabel(english: "manṣūb", arabic: "مَنْصُوب"))
        #expect(example.pickedLabel == QuizModel.chipLabel(.irabState(.nasb)))
        #expect(example.rightLabel == QuizModel.chipLabel(.irabState(.raf)))
        let root = try #require(app.lexicon.root(forKey: IntroductionExample.yaktubuna.rootKey))
        let pair = try #require(IntroductionExample.yaktubuna.pickedWordPair(root: root, conjugation: app.conjugation))
        #expect(example.words == WhyCardWords(pair))
        // Bare, with no particle: the screen introduces the two words alone.
        #expect(example.words?.picked == .made(WhyCardWord(particle: nil, word: "يَكْتُبُوا",
                                                           differingLetters: pair.pickedWordDiffering)))
        #expect(example.words?.right == WhyCardWord(particle: nil, word: "يَكْتُبُونَ",
                                                    differingLetters: pair.cardWordDiffering))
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
