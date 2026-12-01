// Whether a quiz of a type must wait for the Arabic keyboard: Write the word, on a phone with no Arabic keyboard.

import SarfQuiz

extension QuizType {
    // CHOICE: a switch over every quiz type, so a new one has to say whether it is
    // answered by typing Arabic.
    /// Whether a session of this type must wait for the Arabic keyboard: it is Write
    /// the word, and none of the keyboards the student has added types Arabic. iOS
    /// offers only the keyboards added in Settings, and Arabic is not one by default.
    /// Each language is a keyboard's own, as iOS names it: `ar`, `en-US`, `emoji`.
    ///
    ///     produce,   ["en-US", "emoji"]    true
    ///     produce,   ["en-US", "ar"]       false
    ///     identify,  ["en-US"]             false
    ///
    /// Used by: PracticeModel.start(installedKeyboardLanguages:openQuiz:), Practice's
    /// Start; the Results screen, for Same setup again and Drill these again;
    /// HistorySessionModel, for Same setup again; StatsModel, for Drill these now;
    /// QuizTypeArabicKeyboardTests.
    func needsArabicKeyboard(installedKeyboardLanguages: [String]) -> Bool {
        switch self {
        case .produce:
            return !installedKeyboardLanguages.contains { $0.hasPrefix("ar") }
        case .identify, .derived, .fromMeaning:
            return false
        }
    }
}
