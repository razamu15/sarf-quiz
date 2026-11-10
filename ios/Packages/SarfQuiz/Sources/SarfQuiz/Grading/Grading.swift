// The one judge of an answer: what the student did, matched to the question's right answers, as a dated Answer.

import Foundation
import SarfCore

/// The one judge of an answer: matches the submission to the question's
/// response, and dates it. It switches on the response mode, never the quiz
/// type.
///
///     choice     one pick: it must be a right option; many: exactly the right options
///     parse row  the same rule, once per row; the card is right only if every row is
///     typed      NFC, trimmed, then equal to the accepted word, final ḥaraka included
///
/// Where many picks are asked, one of two right options is wrong, and so is a
/// right one with a wrong one: تَنْصُرُ's doer row wants هِيَ and أَنْتَ both.
/// Where one is asked, either right option is right: مُشْتَقّ is both the ism
/// fāʿil and the ism mafʿūl, and يُكْتَبُ is Form I and Form IV.
///
/// A submission the screen can't send is a programming error, and stops the
/// app: one in another mode than the question's, a pick it never offered or for
/// a row it doesn't ask, a blank row or choice, two picks where one is asked, or
/// a word that is blank once trimmed.
///
/// Used by: the quiz run.
public func grade(_ question: Question, _ submission: Submission, answeredAt: Date) -> Answer {
    switch question.response {
    case .parse(let rows):
        guard case .parse(let picked) = submission else {
            preconditionFailure("a parse card is answered row by row, not with \(submission)")
        }
        // CHOICE: every pick must be on the card, as in pickedInShownOrder below. A
        // pick for a row the card doesn't ask stops the app.
        let unasked = Set(picked.keys).subtracting(rows.map(\.axis))
        precondition(unasked.isEmpty, "picks for rows the card doesn't ask: \(unasked.map(\.rawValue).sorted())")
        let judgements = rows.map { row in
            // No entry means the row was left blank, the same as an empty pick.
            let rowPicks = picked[row.axis] ?? []
            checkPickCount(rowPicks, by: row.selectionRule, on: "the \(row.axis.rawValue) row")
            return judge(row, picked: rowPicks)
        }
        // ACCEPTED TRADE-OFF: four right rows and one wrong make a wrong card. The
        // session counts cards; each row keeps its own verdict for the stats.
        return Answer(question: question, given: .parse(rows: judgements),
                      isCorrect: judgements.allSatisfy(\.isCorrect), answeredAt: answeredAt)

    case .choice(let selectionRule, let options):
        guard case .choice(let picked) = submission else {
            preconditionFailure("a choice question is answered by picking, not with \(submission)")
        }
        // CHOICE: a choice with nothing picked stops, as a blank row does. Check
        // stays off until something is picked.
        checkPickCount(picked, by: selectionRule, on: "the question")
        let correctKeys = Set(options.filter(\.isCorrect).map(\.key))
        // CHOICE: the set match is written out at its two uses, here and in judge().
        let isCorrect = switch selectionRule {
        // CHOICE: every one-pick choice takes any right option, not only which
        // derivative it is. A tap answers it, so its one pick only has to be right.
        case .one:  picked.isSubset(of: correctKeys)
        case .many: picked == correctKeys
        }
        return Answer(question: question, given: .choice(picked: pickedInShownOrder(picked, of: options)),
                      isCorrect: isCorrect, answeredAt: answeredAt)

    case .typed(let acceptedWord):
        guard case .typed(let text) = submission else {
            preconditionFailure("a typed question is answered by typing, not with \(submission)")
        }
        // Strict, final ḥaraka included: the ending is the lesson. The engine's
        // word is already NFC; what was typed may not be.
        // CHOICE: trimmed of Foundation's spaces and newlines. A byte-order mark,
        // U+FEFF, is not one of them.
        let typed = text.precomposedStringWithCanonicalMapping.trimmingCharacters(in: .whitespacesAndNewlines)
        // Check stays off for a word of only spaces, so one here is the screen's mistake.
        precondition(!typed.isEmpty, "the typed word is blank")
        // CHOICE: Swift's ==, which compares by meaning; between two NFC words it
        // is the same as comparing them scalar by scalar.
        if typed == acceptedWord {
            return Answer(question: question, given: .typed(text: typed, divergeAt: nil),
                          isCorrect: true, answeredAt: answeredAt)
        }
        // Where it first went wrong, counted in letters with their marks, so the
        // sheet marks a letter and never a loose ḥaraka.
        return Answer(question: question,
                      given: .typed(text: typed, divergeAt: ArabicText.firstDifferingCluster(typed, acceptedWord)),
                      isCorrect: false, answeredAt: answeredAt)
    }
}

// CHOICE: one function for both checks, so a choice and each parse row stop on
// the same rule.
/// Stops on picks the screen can't send. Check stays off until something is
/// picked, and a tap on a one-pick row or question replaces its pick.
///
///     tense row, one, picked [madi, mudari]    stops: the tense row takes one pick, not 2
///
/// Used by: grade(), for a choice question and for each parse row.
private func checkPickCount(_ picked: Set<OptionKey>, by rule: SelectionRule, on asked: String) {
    precondition(!picked.isEmpty, "\(asked) was left blank")
    switch rule {
    case .one: precondition(picked.count == 1, "\(asked) takes one pick, not \(picked.count)")
    case .many: break
    }
}

/// One parse row, judged. A many-pick row is right only when the picks are
/// exactly its right chips; a one-pick row when its pick is one of them.
///
///     doer, picked هِيَ       wrong: the row wants هِيَ and أَنْتَ
///     form of يُكْتَبُ, picked IV   right: I and IV both write it
///
/// Used by: grade(), once per row of a parse card.
private func judge(_ row: AxisRow, picked: Set<OptionKey>) -> AxisJudgement {
    let isCorrect: Bool
    switch row.selectionRule {
    // grade() has already stopped on any count but one.
    case .one:  isCorrect = picked.isSubset(of: row.correctKeys)
    case .many: isCorrect = picked == Set(row.correctKeys)
    }
    return AxisJudgement(axis: row.axis, picked: pickedInShownOrder(picked, of: row.options), isCorrect: isCorrect)
}

// CHOICE: a pick the question didn't offer stops the app. The screen can only
// offer what the question holds, and an answer saves its picks in the order
// shown, which an unoffered key doesn't have.
/// The picked keys in the order the options were shown, so one answer always
/// saves the same bytes.
///
/// Used by: grade() for a choice question, and judge() for each parse row.
private func pickedInShownOrder(_ picked: Set<OptionKey>, of options: [AnswerOption]) -> [OptionKey] {
    let offered = options.map(\.key)
    precondition(picked.isSubset(of: offered), "picked keys that were not offered: \(picked.subtracting(offered))")
    return offered.filter(picked.contains)
}
