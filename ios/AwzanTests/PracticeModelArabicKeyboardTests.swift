// The Arabic keyboard gate, with the installed keyboards handed in: only Write the word waits for it, and any keyboard whose language starts with ar lets it through.
//
// The rule is product-spec/screens/02-quiz.md's: an active input mode whose primaryLanguage starts with `ar`.

import SarfQuiz
import Testing
@testable import Awzan

/// Keyboards a phone can have with no Arabic among them, none at all included.
private let noArabic: [[String]] = [[], ["en-US"], ["en-US", "emoji"], ["en-GB", "fr-FR", "dictation"]]

/// Keyboards with an Arabic one among them, whatever else is added.
private let withArabic: [[String]] = [["ar"], ["en-US", "ar"], ["ar-SA", "emoji"]]

@MainActor
struct PracticeModelArabicKeyboardTests {
    @Test(arguments: noArabic)
    func writeTheWordWaitsForTheArabicKeyboard(installed: [String]) {
        #expect(PracticeModel.needsArabicKeyboard(.produce, installedKeyboardLanguages: installed))
    }

    @Test(arguments: withArabic)
    func anArabicKeyboardLetsWriteTheWordStart(installed: [String]) {
        #expect(!PracticeModel.needsArabicKeyboard(.produce, installedKeyboardLanguages: installed))
    }

    /// The other three types are answered by tapping, so no keyboard is needed.
    @Test(arguments: [QuizType.identify, .derived, .fromMeaning])
    func noOtherTypeWaitsForAKeyboard(quizType: QuizType) {
        for installed in noArabic {
            #expect(!PracticeModel.needsArabicKeyboard(quizType, installedKeyboardLanguages: installed))
        }
    }
}
