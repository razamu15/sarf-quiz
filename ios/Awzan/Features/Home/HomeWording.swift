// The words Home writes that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

import Foundation
import SarfQuiz

/// Home's own sentences and labels, and how it writes a count or an accuracy.
/// The names of what a question asks (Iʿrāb, Parse the word) are the glossary's.
///
/// Used by: the Home screen and its sections; HomeWordingTests.
enum HomeWording {
    static let screenTitle = "Sarf Quiz"
    static let screenTitleArabic = "الصَّرْف"

    // MARK: The stat strip

    static let noDrillsYet = "No drills yet"
    static let noDrillsYetExplanation = "Your streak, your accuracy and what to work on show up here."
    static let dayStreakLabel = "day streak"
    static let thisWeekLabel = "this week"
    static let accuracyLabel = "accuracy"
    // Sentence case: the design never uses spaced capitals.
    static let weakestHeading = "Weakest question"

    // CHOICE: a number that could not be read is a dash over its label, so the
    // strip keeps its three columns; it is never a 0.
    /// What stands in a number's place when its read failed.
    static let unreadFigure = "—"

    // MARK: The drills

    static let start = "Start"

    // MARK: Counts and accuracy

    /// A count as the strip writes it, with a thousands comma: `1,204`.
    ///
    /// Used by: HistoryRead's figure, weakestAccuracyText(_:).
    static func count(_ count: Int) -> String {
        count.formatted(.number.locale(Locale(identifier: "en_US")))
    }

    /// An accuracy in whole percent, a half rounded up: 24 of 25 is 96, 1 of 8 is 13.
    ///
    /// Used by: percent(_:), weakestAccuracyText(_:).
    static func wholePercent(_ accuracy: Accuracy) -> Int {
        (accuracy.correct * 200 + accuracy.answered) / (accuracy.answered * 2)
    }

    /// An accuracy as the strip's third number: `71%`.
    ///
    /// Used by: HistoryRead's figure.
    static func percent(_ accuracy: Accuracy) -> String {
        "\(wholePercent(accuracy))%"
    }

    /// The weakest question's accuracy in words: `58% of 40 answers`.
    ///
    /// Used by: the Home stats section.
    static func weakestAccuracyText(_ accuracy: Accuracy) -> String {
        "\(percent(accuracy)) of \(count(accuracy.answered)) answers"
    }
}

extension HomeModel.HistoryRead where Value == Int {
    /// The count as a number of the strip: `86`, or a dash when unread.
    ///
    /// Used by: the Home stats section (day streak, this week).
    var figure: String {
        switch self {
        case .read(let count): HomeWording.count(count)
        case .failed:          HomeWording.unreadFigure
        }
    }
}

extension HomeModel.HistoryRead where Value == Accuracy {
    /// The accuracy as a number of the strip: `71%`, or a dash when unread.
    ///
    /// Used by: the Home stats section.
    var figure: String {
        switch self {
        case .read(let accuracy): HomeWording.percent(accuracy)
        case .failed:             HomeWording.unreadFigure
        }
    }
}

extension HomeModel.HeroDrill {
    /// The line above the drill card's title.
    ///
    ///     lastPlayed        Pick up where you left off
    ///     noDrillYet        Start here
    ///     lastDrillUnread   Start a drill
    ///
    /// Used by: the Home hero section.
    var kicker: String {
        switch self {
        case .lastPlayed:      "Pick up where you left off"
        case .noDrillYet:      "Start here"
        case .lastDrillUnread: "Start a drill"
        }
    }
}

extension HomeModel.CannotStartReason {
    /// Why a drill's Start is off, in one line under it.
    ///
    /// Used by: the Home hero section (under Start), the drill list (in a row's line).
    var explanation: String {
        switch self {
        case .noWords:        "None of this drill's verbs can be drawn yet."
        case .gaveNoQuestion: "This drill could not make a question."
        }
    }
}

extension DrillPreset {
    /// The drill's name, in English and in Arabic.
    ///
    ///     salim   Sound verbs   سَالِم
    ///
    /// Used by: the Home hero and drill list sections.
    var term: Term {
        switch self {
        case .salim:  Term("Sound verbs", "سَالِم")
        case .mutall: Term("Weak verbs", "مُعْتَلّ")
        case .mazeed: Term("Mazīd fīhi", "مَزِيد فِيه")
        }
    }

    // Weak verbs names no doubly-weak verb: lafīf is held back, and a line must
    // not promise words the app lacks.
    /// One line saying what the drill holds.
    ///
    /// Used by: the Home hero section, and the drill list's rows.
    var summary: String {
        switch self {
        case .salim:  "No weak letters — the foundation."
        case .mutall: "Hollow, defective and assimilated, mixed."
        case .mazeed: "The derived forms II–X, shuffled."
        }
    }
}

extension HomeQuote.SourceKind {
    /// The kind of source, printed before it.
    ///
    ///     quran   Qurʾān      hadith    Ḥadīth
    ///     athar   Athar       scholar   Said by
    ///
    /// Used by: the Home quote section.
    var label: String {
        switch self {
        case .quran:   "Qurʾān"
        case .hadith:  "Ḥadīth"
        case .athar:   "Athar"
        case .scholar: "Said by"
        }
    }
}

extension QuizPlan.Length {
    /// A drill card's first pill: `5 words`.
    ///
    /// Used by: the Home hero section.
    var drillPill: String {
        switch self {
        case .fixed(1):          "1 word"
        case .fixed(let count):  "\(count) words"
        case .endless:           preconditionFailure("a drill is a set number of words")
        }
    }
}
