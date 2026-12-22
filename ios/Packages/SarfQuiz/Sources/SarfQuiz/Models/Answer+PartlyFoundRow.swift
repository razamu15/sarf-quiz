// A missed parse row's right chips, when nothing wrong was picked: each with a cell that spells the card's word, and what tells the cells apart.

import SarfCore

extension Answer {
    /// The right chips of a missed row whose every pick was right, each with a cell that
    /// spells the card's word and what to read beside it there.
    ///
    ///     يُدَلَّى, Iʿrāb, manṣūb picked         يُدَلَّى (left out) · لَنْ يُدَلَّى
    ///     تُحَاجَيْنَ, Iʿrāb, marfūʿ picked       أَنْتِ تُحَاجَيْنَ · أَنْتُنَّ تُحَاجَيْنَ (mabnī, left out)
    ///     تَنْصُرُ, Pronoun, she picked         هِيَ تَنْصُرُ · أَنْتَ تَنْصُرُ (left out)
    ///     خِفْتَ, Voice, maʿrūf picked          “you (m) feared” · “you (m) were feared” (left out)
    ///
    /// Nil when the row was right, and when a wrong chip was picked:
    /// wrongPickWords(in:root:conjugation:) says what that one makes.
    ///
    /// `root` is the card's root, looked up by its key.
    ///
    /// Used by: the Quiz screen's Explain card, for each missed row.
    public func partlyFoundRow(in axis: ParseAxis, root: Root, conjugation: ConjugationService) -> PartlyFoundRow? {
        precondition(root.key == question.wordSpec.rootKey,
                     "the root \(root.key) is not the card's, \(question.wordSpec.rootKey)")
        guard let (row, judgement) = missedRow(in: axis) else { return nil }
        guard judgement.picked.allSatisfy(row.correctKeys.contains) else { return nil }

        let cardWord = question.feedback.word
        let form = question.wordSpec.form
        let spelling = conjugation.cells(spelling: cardWord, of: root, in: form, charts: question.chartsNamed)
        // The drawn pronoun's cells come first, so يُدَلَّى's marfūʿ and manṣūb stay on one
        // pronoun. Both parts are in chart order, so a pronoun's marfūʿ comes before its لَنْ.
        let drawnPronounFirst = spelling.filter { $0.slot == question.wordSpec.slot }
            + spelling.filter { $0.slot != question.wordSpec.slot }
        let cells = row.correctKeys.map { key in drawnPronounFirst.first { key.names($0) } }

        let showsPronoun: Bool
        switch axis {
        case .mood, .voice:                      showsPronoun = Set(cells.compactMap { $0?.slot }).count > 1
        case .doer, .gender, .person, .number:   showsPronoun = true
        case .form, .tense:
            preconditionFailure("the \(axis) row takes one pick, so a right pick is never short of another")
        }
        let particles = cells.map { $0.flatMap(Self.particle(readBefore:)) }

        // خِفْتَ is written and read alike in both voices, so only the English says which is which.
        var meanings: [String?] = cells.map { _ in nil }
        if axis == .voice && !showsPronoun && Set(particles).count == 1 {
            let english = cells.map { cell in
                cell.flatMap {
                    MeaningService.verbMeaning(ConjugationSpec(root: root, form: form, shape: $0.shape), slot: $0.slot)
                }
            }
            // A verb of state reads the same in both voices, and then the English tells nothing apart.
            if !english.contains(nil) && Set(english).count == english.count { meanings = english }
        }

        return PartlyFoundRow(cardWord: cardWord, rightChips: row.correctKeys.indices.map { index in
            let place: RightChipPlace
            if let cell = cells[index] {
                place = .cell(cell, pronoun: showsPronoun ? cell.slot : nil, particle: particles[index],
                              meaning: meanings[index])
            } else {
                place = .noCell
            }
            let key = row.correctKeys[index]
            return RightChipReading(key: key, isPicked: judgement.picked.contains(key), place: place)
        })
    }

    /// The particle a cell's word is read behind: لَنْ for a manṣūb, لَمْ for a majzūm.
    /// Nil for a marfūʿ and for a mabnī, which is the same word without one.
    ///
    /// Used by: partlyFoundRow(in:root:conjugation:).
    private static func particle(readBefore cell: ChartCell) -> GoverningParticle? {
        switch cell.irabState {
        case .raf, .mabni: return nil
        case .nasb:        return MeaningService.particle(forcing: .nasb)
        case .jazm:        return MeaningService.particle(forcing: .jazm)
        }
    }
}

extension OptionKey {
    /// Whether this chip is true of a cell: its iʿrāb, its voice, or its pronoun or one
    /// fact of it. A pronoun of both genders is true of each: أَنَا.
    ///
    ///     grammaticalGender(.feminine)   true of she, you (f), I
    ///     irabState(.mabni)              true of a past, a command, هُنَّ and أَنْتُنَّ
    ///
    /// Used by: Answer.partlyFoundRow(in:root:conjugation:), to find a right chip's cell;
    /// PickedCell, for whether a pick is true of the card's own cell.
    func names(_ cell: ChartCell) -> Bool {
        switch self {
        case .irabState(let state):          return cell.irabState == state
        case .voice(let voice):              return cell.shape.voice == voice
        case .pronounSlot(let slot):         return cell.slot == slot
        case .grammaticalGender(let gender): return cell.slot.gender.grammaticalGenders.contains(gender)
        case .grammaticalPerson(let person): return cell.slot.person == person
        case .grammaticalNumber(let number): return cell.slot.number.grammaticalNumbers.contains(number)
        case .form, .tense, .derivedNounType, .word:
            preconditionFailure("a parse row that takes several picks has no \(self) chip")
        }
    }
}
