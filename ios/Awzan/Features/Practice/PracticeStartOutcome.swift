// What a tap on Practice's Start came to.

/// What a tap on Start came to. Only the keyboard needs the screen to act: the
/// cover going up, and the bar saying no question was drawn, show themselves.
///
///     first open, 10                         started
///     Write the word, no Arabic keyboard     needsArabicKeyboard
///
/// Used by: PracticeModel.start(installedKeyboardLanguages:openQuiz:), which answers
/// it; the Practice screen, which asks for the keyboard; PracticeModelStartTests.
enum PracticeStartOutcome: Equatable {
    /// The quiz cover is up.
    case started
    /// Write the word, with no Arabic keyboard added: nothing starts.
    case needsArabicKeyboard
    /// The draft's count gave no question: nothing starts, and the bar says so.
    case gaveNoQuestion
    /// Another Start was still waiting for its count: this tap does nothing.
    case anotherStartUnderWay
    /// Another tab's Start put the quiz cover up while this one waited for its
    /// count: this Start is stale, and does nothing.
    case anotherQuizShowing
}
