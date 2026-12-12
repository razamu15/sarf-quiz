// How History words a session: its title, score and time, its day, how long it ran, its setup and what the setup lost.

import Foundation
import SarfCore
import SarfQuiz

// CHOICE: dates and times are written in English, 24-hour, whatever the phone's
// language, as the rest of History's words are: `Monday 30 November`, `21:30`.
/// History's sentences, worked out from what the reader gives, kept apart from
/// the views so they can be tested without drawing anything.
///
///     title(of: .known(.preset(.salim)))        Sound verbs
///     rowSubtitle(…)                            21:30 · Break down the word
///     score(4 of 5)                             4 of 5
///     dayHeading(yesterday, …)                  Yesterday
///
/// Used by: the History list and session models; HistoryWordingTests.
enum HistoryWording {
    /// What started a session, as its row and header name it: the name Results'
    /// setup label uses, or that this version doesn't know the kind.
    ///
    ///     known(.preset(.salim))      Sound verbs
    ///     known(.replay)              Same setup again
    ///     unknown("classic")          A kind of session this version doesn't know
    ///
    /// Used by: the list's rows, the session header.
    static func title(of sessionKind: SavedSessionKind) -> String {
        switch sessionKind {
        case .known(let known): return known.setupName
        case .unknown:          return HistoryCopy.unknownSessionKind
        }
    }

    /// A session's score in questions: a parse card is one.
    ///
    ///     4 right of 5   →   4 of 5
    ///
    /// Used by: the list's rows, the session header.
    static func score(_ score: QuizScore) -> String {
        "\(score.correct) of \(score.answered)"
    }

    /// The quiz type, as the glossary names it, or that the setup can't be read.
    ///
    ///     success(.identify)    Break down the word
    ///     failure(.unreadable)  setup not readable
    ///
    /// Used by: rowSubtitle(_:calendar:).
    static func quizTypeLabel(_ quizType: Result<QuizType, PlanRestoreError>) -> String {
        switch quizType {
        case .success(let known): return known.term.english
        case .failure:            return HistoryCopy.quizTypeUnreadable
        }
    }

    /// A row's line under its title: when it started, then its quiz type.
    ///
    ///     21:30 · Break down the word
    ///
    /// Used by: the History list model, for each row.
    static func rowSubtitle(_ summary: SessionSummary, calendar: Calendar) -> String {
        "\(time(summary.startedAt, calendar: calendar)) · \(quizTypeLabel(summary.quizType))"
    }

    /// The heading over one local day's sessions.
    ///
    ///     the day `now` is in           Today
    ///     the day before                Yesterday
    ///     earlier this year             Monday 30 November
    ///     another year                  Monday 30 November 2025
    ///
    /// Used by: the History list model, for each day; whenLine(_:now:calendar:).
    static func dayHeading(_ day: Date, now: Date, calendar: Calendar) -> String {
        if calendar.isDate(day, inSameDayAs: now) { return HistoryCopy.today }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now), calendar.isDate(day, inSameDayAs: yesterday) {
            return HistoryCopy.yesterday
        }
        let sameYear = calendar.component(.year, from: day) == calendar.component(.year, from: now)
        let format: Date.FormatString = sameYear
            ? "\(weekday: .wide) \(day: .defaultDigits) \(month: .wide)"
            : "\(weekday: .wide) \(day: .defaultDigits) \(month: .wide) \(year: .defaultDigits)"
        return day.formatted(verbatim(format, calendar: calendar))
    }

    /// A time of day on the 24-hour clock, in the calendar's time zone.
    ///
    ///     21:30
    ///
    /// Used by: rowSubtitle(_:calendar:), whenLine(_:now:calendar:), the session's
    /// unreadable answer rows.
    static func time(_ date: Date, calendar: Calendar) -> String {
        let format: Date.FormatString = "\(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)):\(minute: .twoDigits)"
        return date.formatted(verbatim(format, calendar: calendar))
    }

    /// The header's day and start time.
    ///
    ///     Today · 21:30
    ///     Monday 30 November · 09:05
    ///
    /// Used by: the session model's header.
    static func whenLine(_ startedAt: Date, now: Date, calendar: Calendar) -> String {
        "\(dayHeading(startedAt, now: now, calendar: calendar)) · \(time(startedAt, calendar: calendar))"
    }

    // CHOICE: a session that ended before it started, as when the phone's clock was
    // put back during it, shows no duration rather than a negative one.
    /// How long a session ran, rounded to the minute; nil with no end.
    ///
    ///     40 s          under a minute
    ///     4 min 20 s    4 min
    ///     65 min        1 h 5 min
    ///     no end        nil
    ///
    /// Used by: the session model's header.
    static func duration(from startedAt: Date, to endedAt: Date?) -> String? {
        guard let endedAt else { return nil }
        let seconds = endedAt.timeIntervalSince(startedAt)
        guard seconds >= 0 else { return nil }
        if seconds < 60 { return "under a minute" }
        let minutes = Int((seconds / 60).rounded())
        if minutes < 60 { return "\(minutes) min" }
        let hours = minutes / 60
        let rest = minutes % 60
        return rest == 0 ? "\(hours) h" : "\(hours) h \(rest) min"
    }

    // CHOICE: every axis the plan holds that chooses its words, in the order Practice
    // sets them, each in its glossary name. Tenses, voices and Iʿrāb only when the
    // quiz type's words sit in charts; Iʿrāb only when the muḍāriʿ is asked, the one
    // tense it shapes. Verb types fold to the groups a student picks. An axis left
    // empty is not printed: the left-out line says what emptied it.
    // FUTURE FIX, kinds in the setup line: a derived-noun session's line does not say which
    // kinds of noun it asked about.
    /// The setup a session drew from, on one line.
    ///
    ///     Break down the word · māḍī, muḍāriʿ · maʿrūf · marfūʿ · Form I · Sound, Doubled · 5 questions
    ///     Derived nouns · Forms I, V, VI · Hollow, Defective · 10 questions
    ///
    /// Used by: the session model's header.
    static func setupLine(of plan: QuizPlan) -> String {
        var parts = [plan.quizType.term.english]
        if plan.quizType.wordsSitInCharts {
            parts += chartAxes(of: plan)
        }
        let forms = VerbForm.allCases.filter(plan.forms.contains)
        if !forms.isEmpty {
            let numerals = forms.map(\.term.english).joined(separator: ", ")
            parts.append(forms.count == 1 ? "Form \(numerals)" : "Forms \(numerals)")
        }
        let groups = VerbTypeGroup.allCases.filter { group in plan.verbTypes.contains { $0.group == group } }
        if !groups.isEmpty { parts.append(groups.map(\.term.english).joined(separator: ", ")) }
        parts.append(lengthPhrase(plan.length))
        return parts.joined(separator: " · ")
    }

    /// A plan's tenses, voices and Iʿrāb, each axis on one part; an empty axis has
    /// none. Iʿrāb only when the muḍāriʿ is asked.
    ///
    ///     māḍī, muḍāriʿ · maʿrūf · marfūʿ
    ///
    /// Used by: setupLine(of:), for a quiz type whose words sit in charts.
    private static func chartAxes(of plan: QuizPlan) -> [String] {
        var parts: [String] = []
        let tenses = Tense.allCases.filter(plan.tenses.contains)
        if !tenses.isEmpty { parts.append(tenses.map(\.term.english).joined(separator: ", ")) }
        let voices = Voice.allCases.filter(plan.voices.contains)
        if !voices.isEmpty { parts.append(voices.map(\.term.english).joined(separator: ", ")) }
        let moods = Mood.allCases.filter(plan.moods.contains)
        if plan.tenses.contains(.mudari), !moods.isEmpty {
            parts.append(moods.map(\.term.english).joined(separator: ", "))
        }
        return parts
    }

    /// What the plan lost on its way back, as its restore reported it; nil when it
    /// lost nothing. Each choice is named once.
    ///
    ///     [verbType "mahmuz_fa"]                      Left out now: Hamzated verbs.
    ///     [verbType "naqis_mixed", form "xi"]         Left out now: verb type “naqis_mixed”, form “xi”.
    ///
    /// Used by: the session model's header.
    static func leftOutLine(_ dropped: [DroppedChoice]) -> String? {
        guard !dropped.isEmpty else { return nil }
        var names: [String] = []
        for choice in dropped {
            let name = leftOutName(choice)
            if !names.contains(name) { names.append(name) }
        }
        return HistoryCopy.leftOutLead + names.joined(separator: ", ") + "."
    }

    // CHOICE: a verb type this version still has, but doesn't let the student play,
    // is named by its group, as Practice names it; any other name is the saved one,
    // quoted, since this version has no word for it.
    /// One choice a restore left out, named.
    ///
    ///     verbType "mahmuz_fa"   (held back)   Hamzated verbs
    ///     verbType "naqis_mixed" (unknown)     verb type “naqis_mixed”
    ///     mood "jussive"                       iʿrāb “jussive”
    ///
    /// Used by: leftOutLine(_:).
    private static func leftOutName(_ choice: DroppedChoice) -> String {
        switch choice.axis {
        case .verbType:
            if let known = VerbType(rawValue: choice.value) { return "\(known.group.term.english) verbs" }
            return "verb type “\(choice.value)”"
        case .tense: return "tense “\(choice.value)”"
        case .voice: return "voice “\(choice.value)”"
        case .mood:  return "iʿrāb “\(choice.value)”"
        case .form:  return "form “\(choice.value)”"
        case .derivedNounType: return "derived noun type “\(choice.value)”"
        }
    }

    /// A question's screen title, by its place in its session.
    ///
    ///     3   →   Question 3
    ///
    /// Used by: HistoryQuestionScreen.
    static func questionTitle(_ position: Int) -> String {
        "Question \(position)"
    }

    /// A plan's length, after its setup.
    ///
    ///     fixed(1)    1 question
    ///     fixed(5)    5 questions
    ///     endless     endless
    ///
    /// Used by: setupLine(of:).
    private static func lengthPhrase(_ length: QuizPlan.Length) -> String {
        switch length {
        case .fixed(1):         return "1 question"
        case .fixed(let count): return "\(count) questions"
        case .endless:          return "endless"
        }
    }

    /// A verbatim format in English, read in the calendar's own zone.
    ///
    /// Used by: dayHeading(_:now:calendar:), time(_:calendar:).
    private static func verbatim(_ format: Date.FormatString, calendar: Calendar) -> Date.VerbatimFormatStyle {
        Date.VerbatimFormatStyle(format: format, locale: Locale(identifier: "en_GB"),
                                 timeZone: calendar.timeZone, calendar: calendar)
    }
}
