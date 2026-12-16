// The words the quiz gives its own ids: quiz types, Home's drills, parse rows, iʿrāb chips, verdict categories, asks and hints.

extension QuizType {
    /// A quiz type's name, as Practice's card shows it.
    ///
    ///     identify   Break down the word   تَحْلِيل صَرْفِي
    ///
    /// Used by: Practice's quiz-type cards, its setup bar and its Arabic keyboard sheet,
    /// Home's drill card (its second pill), and Results' setup label
    /// (ResultsModel.setupLabel).
    public var term: Term {
        switch self {
        case .identify:    return Term("Break down the word", "تَحْلِيل صَرْفِي")
        case .produce:     return Term("Write the word", "صِيَاغَة")
        case .derived:     return Term("Derived nouns", "المُشْتَقَّات")
        case .fromMeaning: return Term("Match the meaning", "مِنَ المَعْنَى")
        }
    }

    /// A quiz type's one-word name, for a control with little room.
    ///
    ///     identify   Breakdown
    ///     produce    Write
    ///
    /// Used by: the Stats screen's scope control, which has the four side by side.
    public var shortLabel: String {
        switch self {
        case .identify:    return "Breakdown"
        case .produce:     return "Write"
        case .derived:     return "Derived"
        case .fromMeaning: return "Meaning"
        }
    }

    /// One line saying what a question of this type looks like.
    ///
    /// Used by: Practice's quiz-type cards.
    public var summary: String {
        switch self {
        case .identify:    return "You see a word — name its form, tense, iʿrāb, voice and doer."
        case .produce:     return "You're given the grammar — type the Arabic."
        case .derived:     return "From a verb, pick a noun it makes, such as its ism fāʿil or ism ẓarf."
        case .fromMeaning: return "You read an English meaning — choose the Arabic word that says it."
        }
    }
}

extension DrillPreset {
    /// A Home drill's name, in English and in Arabic.
    ///
    ///     salim   Sound verbs   سَالِم
    ///
    /// Used by: Home's Quick practice switch (what a screen reader says for each
    /// segment), and Results' setup label (ResultsModel.setupLabel).
    public var term: Term {
        switch self {
        case .salim:  return Term("Sound verbs", "سَالِم")
        case .mutall: return Term("Weak verbs", "مُعْتَلّ")
        case .mazeed: return Term("Mazīd fīhi", "مَزِيد فِيه")
        }
    }

    /// A Home drill's one-word name, for a control with little room.
    ///
    ///     salim   Sound
    ///     mazeed  Mazīd
    ///
    /// Used by: Home's Quick practice switch, which has the three side by side.
    public var shortLabel: String {
        switch self {
        case .salim:  return "Sound"
        case .mutall: return "Weak"
        case .mazeed: return "Mazīd"
        }
    }
}

extension DoerRowName {
    /// The word itself, as a label or a heading says it.
    ///
    ///     pronoun   Pronoun
    ///     subject   Subject
    ///
    /// Used by: ParseAxis.label, JudgementCategory.label and shortLabel; the
    /// write-the-word card's doer fact (QuizCopy.specDoerLabel).
    public var word: String {
        switch self {
        case .pronoun: return "Pronoun"
        case .subject: return "Subject"
        }
    }
}

extension ParseAxis {
    // CHOICE: typed out here and again on JudgementCategory, not read from it; a
    // test keeps the two the same.
    /// A parse row's label. The iʿrāb row's id is `mood`; it reads Iʿrāb. Only the
    /// doer row reads `doerRowName`.
    ///
    ///     doer, .pronoun   Pronoun
    ///     doer, .subject   Subject
    ///     mood             Iʿrāb
    ///
    /// Used by: the parse card's rows, the answer sheet's line naming the rows
    /// missed and its tips, the Explain card, Results' miss card, History's saved
    /// question, the write-the-word card's row names (QuizSpecPrompt.facts, all but
    /// the doer's).
    public func label(doerRowName: DoerRowName) -> String {
        switch self {
        case .form:   return "Form"
        case .tense:  return "Tense"
        case .mood:   return "Iʿrāb"
        case .voice:  return "Voice"
        case .doer:   return doerRowName.word
        case .gender: return "Gender"
        case .person: return "Person"
        case .number: return "Number"
        }
    }
}

extension IrabState {
    // CHOICE: mabnī carries the note "no iʿrāb", so it says why it is on the row
    // beside the three moods; the bare "mabnī" would not.
    /// A chip of the iʿrāb row. The three moods read as the moods do; mabnī has a
    /// note saying what it means.
    ///
    ///     raf     marfūʿ   مَرْفُوع
    ///     mabni   mabnī    مَبْنِيّ    note: no iʿrāb
    ///
    /// Used by: the parse card's iʿrāb row (QuizModel.chipLabel), the Explain card's labels,
    /// the answer sheet's iʿrāb fact, Results' and Stats' miss sentences.
    public var term: Term {
        switch self {
        case .raf:   return Term("marfūʿ", "مَرْفُوع")
        case .nasb:  return Term("manṣūb", "مَنْصُوب")
        case .jazm:  return Term("majzūm", "مَجْزُوم")
        case .mabni: return Term("mabnī", "مَبْنِيّ", note: "no iʿrāb")
        }
    }
}

extension SelectionRule {
    /// What a row's label adds to say how to answer it. Nil for `one`, which
    /// needs no saying.
    ///
    ///     many   select all that apply
    ///
    /// Used by: the parse card's row labels, a choice question that takes several picks.
    public var instruction: String? {
        switch self {
        case .one:  return nil
        case .many: return "select all that apply"
        }
    }
}

extension JudgementCategory {
    /// What a verdict counts toward, by name. A parse row's is its row's label. Only
    /// the doer reads `doerRowName`.
    ///
    ///     doer, .subject   Subject
    ///     person           Person
    ///     derivedKind      Which derivative it is
    ///
    /// Used by: Results' By question, Practice's setup bar (each live and retired
    /// kind), the quiz bar's line naming a dropped row (QuizModel.DroppedRow.label),
    /// Stats' line saying a weak spot can't be drilled.
    public func label(doerRowName: DoerRowName) -> String {
        switch self {
        case .form:        return "Form"
        case .tense:       return "Tense"
        case .mood:        return "Iʿrāb"
        case .voice:       return "Voice"
        case .doer:        return doerRowName.word
        case .gender:      return "Gender"
        case .person:      return "Person"
        case .number:      return "Number"
        case .derivedPick: return "Pick the derivative"
        case .derivedKind: return "Which derivative it is"
        case .derivedForm: return "Which form it is from"
        case .produce:     return "Write the word"
        case .fromMeaning: return "Pick the verb from its meaning"
        }
    }

    /// A short name for a kind, for a line with little room. Each reads on its
    /// own in a list of kinds. Only the doer reads `doerRowName`.
    ///
    ///     doer, .pronoun   Pronoun
    ///     derivedForm      Source form
    ///
    /// Used by: Stats' weak spots, its map's rows and its mistake cards.
    public func shortLabel(doerRowName: DoerRowName) -> String {
        switch self {
        case .form:        return "Form"
        case .tense:       return "Tense"
        case .mood:        return "Iʿrāb"
        case .voice:       return "Voice"
        case .doer:        return doerRowName.word
        case .gender:      return "Gender"
        case .person:      return "Person"
        case .number:      return "Number"
        case .derivedPick: return "Derivative"
        case .derivedKind: return "Kind"
        case .derivedForm: return "Source form"
        case .produce:     return "Write"
        case .fromMeaning: return "Meaning"
        }
    }
}

extension Question {
    // CHOICE: the ask and the hint are on Question, not on QuestionCategory, because
    // pick-the-derivative names its noun from the word spec.
    /// The question in one sentence, as the heading above the card.
    ///
    ///     parse         Break down this word
    ///     derivedPick   Which is the doer noun (ism fāʿil) of this verb?
    ///
    /// A pick-the-derivative ask names the noun its word spec is.
    ///
    /// Used by: QuizModel.ask, which the Quiz screen draws above the card.
    public var ask: String {
        switch category {
        case .parse:
            return "Break down this word"
        case .derivedPick:
            guard let nounType = wordSpec.derivedNounType else {
                preconditionFailure("a pick-the-derivative question is about a derived noun")
            }
            return "Which is the \(nounType.translation) (\(nounType.term.english)) of this verb?"
        case .derivedKind:
            return "Which derivative is this?"
        case .derivedForm:
            return "Which form is this derivative from?"
        case .produce:
            return "Write this verb"
        case .fromMeaning:
            return "Which verb says this?"
        }
    }

    // The four choice kinds all take one pick (ChoiceRule), so a tap answers them and
    // none needs "then tap Check". Only the parse card's rows take several, and its hint
    // says so.
    /// How to answer, in one sentence, under the card.
    ///
    ///     parse         Pick an answer in every row, then tap Check.
    ///     derivedPick   Tap the correct ism fāʿil.
    ///     produce       Put a ḥaraka on every letter:   (hintExample follows it)
    ///
    /// A pick-the-derivative hint names the noun its word spec is, as its ask does.
    ///
    /// Used by: QuizModel.ask, which the Quiz screen draws under the card.
    public var hint: String {
        switch category {
        case .parse:
            return "Pick an answer in every row, then tap Check."
        case .derivedPick:
            guard let nounType = wordSpec.derivedNounType else {
                preconditionFailure("a pick-the-derivative question is about a derived noun")
            }
            return "Tap the correct \(nounType.term.english)."
        case .derivedKind:
            return "Select the type of derived noun that this word is."
        case .derivedForm:
            return "Select the verb form it's built on."
        case .produce:
            return "Put a ḥaraka on every letter:"
        case .fromMeaning:
            return "Tap the Arabic verb that has this meaning."
        }
    }

    /// The two words the hint shows after its sentence, on a question answered by
    /// typing. Nil on every other.
    ///
    ///     produce, root نصر   دَرَسَ ✓   درس ✗
    ///     produce, root درس   ذَهَبَ ✓   ذهب ✗
    ///
    /// Used by: QuizModel.ask, which the Quiz screen draws under the card.
    public var hintExample: VowellingExample? {
        switch category {
        case .produce:
            // The example is never the answer, so a question on د ر س gets another root's word.
            return wordSpec.rootKey == "درس" ? .dhahaba : .darasa
        case .parse, .derivedPick, .derivedKind, .derivedForm, .fromMeaning:
            return nil
        }
    }
}
