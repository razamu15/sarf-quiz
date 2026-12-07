// What the student has seen of the app's guides: the welcome screen, and each quiz type's callouts.

import Foundation
import Observation
import SarfQuiz

// CHOICE: kept beside the settings and not among them: no screen offers them as a
// choice, and they are not saved history. They sit in the same UserDefaults, under
// names of their own.
// CHOICE: a stored name that is no case's reads as never seen, as a setting's does.
/// Whether the welcome screen and each quiz type's callouts have been seen, and how
/// each was left. Nil means not yet: the guide shows.
///
///     seen.welcomeExit                     nil            the welcome shows at launch
///     seen.leaveWelcome(.lookedAroundFirst)
///     seen.quizGuideEnding(for: .identify) nil            Break down the word's callouts show
///     seen.endQuizGuide(for: .identify, .skipped)
///
/// Used by: AppModel (holds the one; decides the welcome at launch), the welcome
/// screen's model, QuizGuide (records how it ended), the debug row that forgets them;
/// GuidesSeenTests.
@MainActor @Observable
final class GuidesSeen {
    /// The name the welcome's exit is kept under. A stored name: never rename it.
    ///
    /// Used by: welcomeExit, leaveWelcome(_:), forgetAll(); GuidesSeenTests, which pin it.
    static let welcomeKey = "guides.welcome"

    /// The name a quiz type's callout ending is kept under, from the type's saved id.
    /// A stored name: never rename it.
    ///
    ///     .identify   guides.quiz.identify
    ///
    /// Used by: quizGuideEnding(for:), endQuizGuide(for:_:), forgetAll(); GuidesSeenTests.
    static func quizGuideKey(for quizType: QuizType) -> String {
        "guides.quiz.\(quizType.rawValue)"
    }

    /// How the welcome screen was last left; nil until it has been.
    private(set) var welcomeExit: WelcomeExit?
    /// How each quiz type's callouts ended; a type missing here has not ended them.
    private var quizGuideEndings: [QuizType: QuizGuideEnding]

    @ObservationIgnored private let store: any GuidesSeenStore

    init(store: any GuidesSeenStore) {
        self.store = store
        welcomeExit = store.storedName(forKey: Self.welcomeKey).flatMap(WelcomeExit.init(rawValue:))
        quizGuideEndings = Dictionary(uniqueKeysWithValues: QuizType.allCases.compactMap { quizType in
            store.storedName(forKey: Self.quizGuideKey(for: quizType))
                .flatMap(QuizGuideEnding.init(rawValue:))
                .map { (quizType, $0) }
        })
    }

    /// How a quiz type's callouts ended; nil when they have not.
    ///
    /// Used by: QuizGuide.starting(for:seen:inThisLaunch:).
    func quizGuideEnding(for quizType: QuizType) -> QuizGuideEnding? {
        quizGuideEndings[quizType]
    }

    /// Saves how the welcome screen was left, so it does not show at the next launch.
    ///
    /// Used by: AppModel.leaveWelcome(_:).
    func leaveWelcome(_ exit: WelcomeExit) {
        welcomeExit = exit
        store.setStoredName(exit.rawValue, forKey: Self.welcomeKey)
    }

    /// Saves how a quiz type's callouts ended, so they do not show again.
    ///
    /// Used by: QuizGuide, at its last step's Next or at Skip.
    func endQuizGuide(for quizType: QuizType, _ ending: QuizGuideEnding) {
        quizGuideEndings[quizType] = ending
        store.setStoredName(ending.rawValue, forKey: Self.quizGuideKey(for: quizType))
    }

    /// Forgets every guide, so the welcome shows at the next launch and each quiz
    /// type's callouts at its next quiz.
    ///
    /// Used by: More's debug row; GuidesSeenTests.
    func forgetAll() {
        welcomeExit = nil
        store.setStoredName(nil, forKey: Self.welcomeKey)
        quizGuideEndings = [:]
        for quizType in QuizType.allCases {
            store.setStoredName(nil, forKey: Self.quizGuideKey(for: quizType))
        }
    }
}
