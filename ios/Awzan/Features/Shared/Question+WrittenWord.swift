// The word a question was about, as Results and History write it beside it: on the card, or the answer when the card describes it.

import SarfQuiz

extension Question {
    /// The word the question was about, as Results and History write it. A
    /// question has no word field: the word is on the card when the card shows
    /// it, and is the answer when the card describes it.
    ///
    ///     parse         تَنْصُرُ          the word on the card
    ///     derivedKind   مُسْتَخْرَج       the noun on the card
    ///     derivedPick   مُسْتَخْرِج       the right option
    ///     fromMeaning   لَمْ يُعَلِّمَا     the right option, behind its particle
    ///     produce       يَنْصُرَ          the accepted spelling
    ///
    /// Used by: ResultsModel.word(of:) (a miss card's word, the vocabulary); the
    /// History session's question rows.
    var writtenWord: String {
        switch (prompt, response) {
        // The card shows the word.
        case (.word(let text, _), _), (.derivedWord(let text, _), _):
            return text
        // The card describes the word, so the word is the answer.
        case (.spec, .typed(let acceptedWord)):
            return acceptedWord
        case (.meaning, .choice(_, let options)), (.derivedRequest, .choice(_, let options)):
            return Self.rightWord(among: options)
        case (.spec, _), (.meaning, _), (.derivedRequest, _):
            preconditionFailure("a \(category) question's prompt and response don't go together")
        }
    }

    // CHOICE: anything but one right word option stops the app.
    /// The one right option of a choice question whose options are words, as
    /// it is written.
    ///
    ///     لَمْ · يُعَلِّمَا   →   لَمْ يُعَلِّمَا
    ///     مُسْتَخْرِج         →   مُسْتَخْرِج
    ///
    /// Used by: writtenWord.
    private static func rightWord(among options: [AnswerOption]) -> String {
        let right = options.filter(\.isCorrect)
        guard right.count == 1, let option = right.first, case .word(let word) = option.key else {
            preconditionFailure("a question that describes its word has one right word option, not \(right.map(\.key))")
        }
        return option.written(word)
    }
}

extension AnswerOption {
    // CHOICE: a particle is joined to its word by one space, as a meaning option
    // prints it.
    /// `word`, this word option's own, as written: behind the particle that
    /// governs it, if one does.
    ///
    ///     يُعَلِّمَا, particle لَمْ   →   لَمْ يُعَلِّمَا
    ///     مُسْتَخْرِج, no particle   →   مُسْتَخْرِج
    ///
    /// Used by: Question.writtenWord (the right word).
    func written(_ word: String) -> String {
        Self.written(word, behind: governingParticle)
    }

    /// `word` behind the particle that governs it, if one does.
    ///
    ///     يُعَلِّمَا, لَمْ   →   لَمْ يُعَلِّمَا
    ///     يَنْصُرُ, nil     →   يَنْصُرُ
    ///
    /// Used by: written(_:), and WhatWasSaid's phrase(naming:behind:) for a word
    /// that a saved mistake keeps without its option.
    static func written(_ word: String, behind particle: String?) -> String {
        guard let particle else { return word }
        return "\(particle) \(word)"
    }
}
