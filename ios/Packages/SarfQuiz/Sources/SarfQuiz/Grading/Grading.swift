// The one judge of an answer: what the student did, matched to the question's right answers, as a dated Answer.

import Foundation
import SarfCore

/// The one judge of an answer: matches the submission to the question's
/// response, and dates it. It switches on the response mode, never the quiz
/// type.
///
///     choice     the picks must be exactly the right options
///     parse row  the same rule, once per row; the card is right only if every row is
///     typed      NFC, trimmed, then equal to the accepted word, final ḥaraka included
///
/// Picking one of two right options is wrong, and so is a right one with a wrong
/// one: تَنْصُرُ's doer row wants هِيَ and أَنْتَ both. A submission in another
/// mode than the question's is a programming error, and stops the app.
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
        // No entry means the row was left blank: nothing was picked, so it grades wrong.
        let judgements = rows.map { judge($0, picked: picked[$0.axis] ?? []) }
        // ACCEPTED TRADE-OFF: four right rows and one wrong make a wrong card. The
        // session counts cards; each row keeps its own verdict for the stats.
        return Answer(question: question, given: .parse(rows: judgements),
                      isCorrect: judgements.allSatisfy(\.isCorrect), answeredAt: answeredAt)

    case .choice(_, let options):
        guard case .choice(let picked) = submission else {
            preconditionFailure("a choice question is answered by picking, not with \(submission)")
        }
        let correctKeys = Set(options.filter(\.isCorrect).map(\.key))
        // CHOICE: the exact set match is written out at its two uses, here and in judge().
        return Answer(question: question, given: .choice(picked: pickedInShownOrder(picked, of: options)),
                      isCorrect: picked == correctKeys, answeredAt: answeredAt)

    case .typed(let acceptedWord):
        guard case .typed(let text) = submission else {
            preconditionFailure("a typed question is answered by typing, not with \(submission)")
        }
        // Strict, final ḥaraka included: the ending is the lesson. The engine's
        // word is already NFC; what was typed may not be.
        // CHOICE: trimmed of Foundation's spaces and newlines. A byte-order mark,
        // U+FEFF, is not one of them.
        let typed = text.precomposedStringWithCanonicalMapping.trimmingCharacters(in: .whitespacesAndNewlines)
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

/// One parse row, judged: right only when the picks are exactly its right chips.
///
///     doer, picked هِيَ    wrong: the row wants هِيَ and أَنْتَ
///
/// Used by: grade(), once per row of a parse card.
private func judge(_ row: AxisRow, picked: Set<OptionKey>) -> AxisJudgement {
    AxisJudgement(axis: row.axis, picked: pickedInShownOrder(picked, of: row.options),
                  isCorrect: picked == Set(row.correctKeys))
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
