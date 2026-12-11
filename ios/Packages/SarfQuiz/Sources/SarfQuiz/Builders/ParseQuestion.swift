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
    // A word is drawn only from a form its root is used in, and every such form has a meaning.
    guard let rootForm = spec.root.forms[spec.form] else {
        preconditionFailure("\(spec.root.key) was drawn in \(spec.form.name), which it isn't used in")
    }
    return Question(
        category: .parse,
        wordSpec: drawn.wordSpec,
        prompt: .word(text: drawn.word, gloss: rootForm.quizMeaning),
        response: .parse(rows: rows),
        feedback: parseFeedback(of: drawn, rows: rows, in: pool))
}

/// What the answer sheet says about a parse card's word: its facts, its verb's
/// citation, the bāb, and the rows whose spelling admits more than one answer.
///
///     تَنْصُرُ   facts root نصر · Form I · مُضَارِع · مَعْرُوف · مَرْفُوع · هِيَ · bāb نَصَرَ يَنْصُرُ, fatḥa / ḍamma
///                citation نَصَرَ يَنْصُرُ
///                notes One written form, several readings: doer.
///
/// Asked by gender, person and number, the last note names "gender and person";
/// أَنْصُرُ's names none, though its Gender row takes both.
///
/// The bāb is taught here and never asked: one word doesn't show it, its citation does.
///
/// Used by: parseQuestion(asking:about:in:using:).
private func parseFeedback(of drawn: DrawnWord, rows: [AxisRow], in pool: WordPool) -> Feedback {
    let spec = drawn.conjugationSpec
    var facts = rootAndFormFacts(of: spec.root, in: spec.form, conjugation: pool.conjugation)
    facts.append(FeedbackFact(tense: spec.tense))
    switch spec.tense {
    case .madi, .mudari: facts.append(FeedbackFact(voice: spec.voice))
    // The command has one voice, so it isn't named.
    case .amr:           break
    }
    // Only the present has a mood. Nūn al-niswa fixes its ending, so يَنْصُرْنَ is
    // مَبْنِيّ whichever mood's chart it was drawn from, as its iʿrāb row grades it.
    // CHOICE: it says مَبْنِيّ on a card that doesn't ask the iʿrāb too, so
    // تَنْصُرْنَ in a rafʿ-only quiz is مَبْنِيّ, not مَرْفُوع.
    if let mood = spec.mood {
        switch drawn.slot.mudariEndingClass {
        case .murab: facts.append(FeedbackFact(irabState: IrabState(mood)))
        case .mabni: facts.append(FeedbackFact(irabState: .mabni))
        }
    }
    facts.append(FeedbackFact(doer: drawn.slot))

    var notes: [String] = []
    // CHOICE: the bāb is a fact when the form is chosen, not when a bāb is
    // recorded: only Form I has one, and a Form I word can't be written without it.
    switch spec.form {
    case .i:
        guard let bab = spec.root.bab(for: .i) else {
            preconditionFailure("\(spec.root.key) has a Form I word but no bāb")
        }
        facts.append(FeedbackFact(bab: bab))
    case .ii, .iii, .iv, .v, .vi, .vii, .viii, .ix, .x:
        notes.append("\(spec.form.fullName.english) takes no bāb.")
    }

    // Every verb the pool draws has a citation: its past and present he-forms.
    guard let citation = pool.conjugation.citation(spec.root, form: spec.form) else {
        preconditionFailure("\(spec.root.key) has no citation in \(spec.form.name)")
    }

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
    }.map { readingsNoteName(of: $0.axis) }
    if !collapsed.isEmpty {
        notes.append("One written form, several readings: \(collapsed.joined(separator: " and ")).")
    }
    return Feedback(readings: parseReadings(of: drawn, rows: rows, in: pool),
                    word: drawn.word, citation: citation, facts: facts, notes: notes)
}

/// A row's name inside the "several readings" note, in lower case. The note is saved
/// with the question, so the doer's row keeps one fixed name here, not the displayed word. The other rows do not depend on it.
///
///     .doer    who the doer can be
///     .mood    iʿrāb
///
/// Used by: parseFeedback's note.
private func readingsNoteName(of axis: ParseAxis) -> String {
    switch axis {
    case .doer: return "who the doer can be"
    case .form, .tense, .mood, .voice, .gender, .person, .number:
        return axis.label(doerRowName: .pronoun).lowercased()
    }
}
