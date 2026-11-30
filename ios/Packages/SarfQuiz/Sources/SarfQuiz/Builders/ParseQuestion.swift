// The parse card: one drawn word, every live parse row asked of it at once, and the sheet's sentence about it.

import SarfCore

/// A parse card asking these rows of a word drawn from the pool. Nil only when
/// no word meets every row's draw requirement.
///
///     first-open pool, asking form · tense · doer   →   تَنْصُرُ, drawn meeting [.anotherSlotIsSpeltDifferently]
///
/// Every live row is asked of the one word, so the word must meet all of their
/// requirements together: a row the pool asks never drops off one card.
///
/// Used by: dispatch, the quiz run (again, after it drops a row).
func parseQuestion(asking live: [ParseAxisRule], from pool: WordPool,
                   using random: inout some RandomSource) -> Question? {
    // Relevance with no live row counts no question, so Start is off: a call
    // with none is a mistake in the code, and nil means only that the draw failed.
    precondition(!live.isEmpty, "a parse card was asked with no rows")
    let requirements = live.compactMap(\.drawRequirement)
    guard let drawn = pool.draw(meeting: requirements, using: &random) else { return nil }
    return parseQuestion(asking: live, about: drawn, in: pool, using: &random)
}

/// A parse card asking these rows of this word, one row each, in the order given.
///
///     تَنْصُرُ, asking form · tense · doer
///       prompt     word(تَنْصُرُ, "to help")
///       rows       form I ✓ II X · tense madi mudari ✓ · doer she ✓ you (m) ✓ and two others
///       readings   she helps / will help · you (m) help / will help
///
/// Used by: parseQuestion(asking:from:using:), its tests.
func parseQuestion(asking live: [ParseAxisRule], about drawn: DrawnWord, in pool: WordPool,
                   using random: inout some RandomSource) -> Question {
    let spec = drawn.conjugationSpec
    let rows = live.map { $0.row(for: drawn, in: pool, using: &random) }
    // A word is drawn only from a form its root is used in, and every such form has a gloss.
    guard let rootForm = spec.root.forms[spec.form] else {
        preconditionFailure("\(spec.root.key) was drawn in \(spec.form.name), which it isn't used in")
    }
    return Question(
        category: .parse,
        wordSpec: drawn.wordSpec,
        prompt: .word(text: drawn.word, gloss: rootForm.gloss),
        response: .parse(rows: rows),
        feedback: Feedback(readings: parseReadings(of: drawn, rows: rows, in: pool),
                           explanation: parseExplanation(of: drawn, rows: rows, in: pool)))
}

/// The answer sheet's sentence: the whole parse, the verb's citation, its bāb,
/// and the rows whose spelling admits more than one answer.
///
///     تَنْصُرُ — Form I · فِعْل مُضَارِع · مَعْرُوف · مَرْفُوع · هِيَ, from نَصَرَ يَنْصُرُ.
///     It follows نَصَرَ يَنْصُرُ — fatḥa / ḍamma. One written form, several readings: who the doer can be.
///
/// Asked by gender, person and number, the last line names "gender and person";
/// أَنْصُرُ's names none, though its Gender row takes both.
///
/// The bāb is taught here and never asked: one word doesn't show it, its citation does.
///
/// Used by: parseQuestion(asking:about:in:using:).
private func parseExplanation(of drawn: DrawnWord, rows: [AxisRow], in pool: WordPool) -> String {
    let spec = drawn.conjugationSpec
    // FUTURE FIX, tense phrase: the glossary has the tense's name, not the whole
    // phrase فِعْل مُضَارِع, so it is put together here; the meaning card says it too.
    var parse = [spec.form.name, "فِعْل \(spec.tense.term.arabic)"]
    switch spec.tense {
    case .madi, .mudari: parse.append(spec.voice.term.arabic)
    // The command has one voice, so it isn't named.
    case .amr:           break
    }
    // Only the present has a mood. Nūn al-niswa fixes its ending, so يَنْصُرْنَ is
    // مَبْنِيّ whichever mood's chart it was drawn from, as its iʿrāb row grades it.
    // CHOICE: it says مَبْنِيّ on a card that doesn't ask the iʿrāb too, so
    // تَنْصُرْنَ in a rafʿ-only quiz is مَبْنِيّ, not مَرْفُوع.
    if let mood = spec.mood {
        switch drawn.slot.mudariEndingClass {
        case .murab: parse.append(mood.term.arabic)
        case .mabni: parse.append(IrabState.mabni.term.arabic)
        }
    }
    parse.append(drawn.slot.term.arabic)

    // CHOICE: the bāb line is chosen by the form, not by whether a bāb is
    // recorded: only Form I has one, and a Form I word can't be written without it.
    let babSentence: String
    switch spec.form {
    case .i:
        guard let bab = spec.root.bab(for: .i) else {
            preconditionFailure("\(spec.root.key) has a Form I word but no bāb")
        }
        babSentence = "It follows \(bab.term.arabic) — \(bab.term.english)."
    case .ii, .iii, .iv, .v, .vi, .vii, .viii, .ix, .x:
        babSentence = "\(spec.form.fullName.english) takes no bāb."
    }

    // Every verb the pool draws has a citation: its past and present he-forms.
    guard let citation = pool.conjugation.citation(spec.root, form: spec.form) else {
        preconditionFailure("\(spec.root.key) has no citation in \(spec.form.name)")
    }
    var explanation = "\(drawn.word) — \(parse.joined(separator: " · ")), from \(citation). \(babSentence)"

    // A row with several right chips is the card's lesson: تَنْصُرُ is she and you (m).
    let collapsed = rows.filter { row in
        switch row.axis {
        case .form, .tense, .mood, .voice, .doer, .person:
            return row.correctKeys.count > 1
        // One reading can take two chips here: أَنَا is both genders.
        // So the row is named only when the readings differ in it.
        case .gender:
            return Set(readingSlots(of: drawn, in: pool).map(\.gender)).count > 1
        case .number:
            return Set(readingSlots(of: drawn, in: pool).map(\.number)).count > 1
        }
    }.map { $0.axis.label.lowercased() }
    if !collapsed.isEmpty {
        explanation += " One written form, several readings: \(collapsed.joined(separator: " and "))."
    }
    return explanation
}
