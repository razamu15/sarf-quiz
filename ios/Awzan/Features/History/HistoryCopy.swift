// The words the History screens print that the glossary doesn't have, in one table.

// CHOICE: where History shows what the quiz or Results showed, it reads their own
// words, not a copy: a session's kind (SessionKind.setupName), what a miss said
// (WhatWasSaid), a reading's quotation marks, the answer sheet's verdict words and
// labels, Full table and the peek's back button (QuizCopy).
/// History's own words, so every word its screens print that the glossary lacks
/// can be read in one place.
///
///     noHistoryTitle       No sessions yet
///     everyQuestion        Every question, as it was asked
///     unreadableAnswer     An answer this version can't show
///
/// Used by: the History list and session screens and their sections;
/// HistoryWording, which words a row, a day, a setup and a duration with them.
enum HistoryCopy {
    // MARK: The list

    /// The empty card's title and line, when no session is saved.
    ///
    /// Used by: HistoryEmptyCard.
    static let noHistoryTitle = "No sessions yet"
    static let noHistoryLine = "Every quiz you play is kept here from its first answer, question by question."

    /// What the list says when the sessions couldn't be read at all.
    ///
    /// Used by: HistorySegment.
    static let listUnreadable = "Your sessions couldn't be read just now."

    /// What the end of the list says when an older page couldn't be read.
    ///
    /// Used by: HistorySegment.
    static let olderUnreadable = "Older sessions couldn't be read just now."

    // CHOICE: a saved kind this version doesn't have is named as unknown, never as
    // the nearest kind it has.
    /// The title of a session whose kind this version doesn't know.
    ///
    /// Used by: HistoryWording.title(of:).
    static let unknownSessionKind = "A kind of session this version doesn't know"

    /// What stands for the quiz type of a session whose setup can't be read.
    ///
    /// Used by: HistoryWording.quizTypeLabel(_:).
    static let quizTypeUnreadable = "setup not readable"

    /// The first two day headings; older days are dated.
    ///
    /// Used by: HistoryWording.dayHeading(_:now:calendar:).
    static let today = "Today"
    static let yesterday = "Yesterday"

    // MARK: A session

    /// The screen's title in the bar.
    ///
    /// Used by: HistorySessionScreen.
    static let sessionTitle = "Session"

    /// The label over the questions.
    ///
    /// Used by: HistoryQuestionListSection.
    static let everyQuestion = "Every question, as it was asked"

    /// The row of an answer this version can't read, which keeps its place.
    ///
    /// Used by: HistoryQuestionListSection.
    static let unreadableAnswer = "An answer this version can't show"

    /// What the end of the questions says when a later page couldn't be read.
    ///
    /// Used by: HistoryQuestionListSection.
    static let laterAnswersUnreadable = "The rest of this session couldn't be read just now."

    /// What the screen says when its session is gone, as after Delete my history.
    ///
    /// Used by: HistorySessionScreen.
    static let sessionGone = "This session is no longer saved."

    /// What the screen says when its session couldn't be read.
    ///
    /// Used by: HistorySessionScreen.
    static let sessionUnreadable = "This session couldn't be read just now."

    /// What the header says in place of the setup when the plan can't be read back.
    ///
    /// Used by: HistoryWording, for the header's setup line.
    static let setupUnreadable = "This session's setup can't be shown in this version."

    /// What starts the list of choices the plan lost on its way back.
    ///
    /// Used by: HistoryWording.leftOutLine(_:).
    static let leftOutLead = "Left out now: "

    /// The header's one button.
    ///
    /// Used by: HistorySessionHeaderSection.
    static let sameSetupAgain = "Same setup again"

    // MARK: Why Same setup again is off

    /// While the setup's words are still being found.
    ///
    /// Used by: HistoryWording, for the line under Same setup again.
    static let findingWords = "Finding this setup's words…"

    /// When the plan comes back but none of its verbs can be drawn now.
    ///
    /// Used by: HistoryWording, for the line under Same setup again.
    static let noWordsNow = "None of this setup's verbs can be drawn now."

    /// When the plan can't be read back, so there is nothing to play again.
    ///
    /// Used by: HistoryWording, for the line under Same setup again.
    static let nothingToReplay = "There is no setup to play again."

    /// When the last tap drew no question, as Results says it.
    ///
    /// Used by: HistoryWording, for the line under Same setup again.
    static let gaveNoQuestion = "This setup gave no question this time."

    // MARK: A question

    /// The line in place of Full table when the word sits in a chart this version
    /// can't draw: its verb is no longer in the lexicon, or its chart has no such cell.
    ///
    /// Used by: HistoryVerdictSection.
    static let fullTableNotDrawable = "This version can't draw the table this word came from."
}
