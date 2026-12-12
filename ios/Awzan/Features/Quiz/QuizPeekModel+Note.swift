// Which note the Full table peek shows above its grid, read off the words of the verb's charts.

import SarfCore

extension QuizPeekModel {
    // CHOICE: the mabnī note comes first. No verb has a word that needs both.
    /// The note for a chart, nil when the chart says everything.
    ///
    ///     تُحَلَّيْنَ, أَنْتِ and أَنْتُنَّ outlined          mabniPresent(أَنْتُنَّ, تُحَلَّيْنَ)
    ///     تُسَامِي, هِيَ and أَنْتَ outlined, أَنْتِ right    sameWordInOtherMoods([أَنْتِ], تُسَامِي, [nasb, jazm])
    ///
    /// Used by: init.
    static func note(for chart: QuizModel.FullTableChart, root: Root, word: String, hitSlots: [PronounSlot],
                     conjugation: ConjugationService) -> FullTableNote? {
        switch chart.shape.tense {
        case .madi, .amr: return nil
        case .mudari:     break
        }
        if let mabniSlot = hitSlots.first(where: { $0.mudariEndingClass == .mabni }) {
            return .mabniPresent(slot: mabniSlot, word: word)
        }

        var moodsBySlot: [(slot: PronounSlot, moods: [Mood])] = []
        for slot in chart.shape.tense.slots where chart.outlinedSlots.contains(slot) && !hitSlots.contains(slot) {
            let moods = Mood.allCases.filter { mood in
                guard chart.otherMoods.contains(mood),
                      let shape = ChartShape(tense: .mudari, voice: chart.shape.voice, mood: mood) else { return false }
                let spec = ConjugationSpec(root: root, form: chart.wordSpec.form, shape: shape)
                return conjugation.conjugate(spec, slot: slot) == word
            }
            // A pronoun no present chart spells so is another tense's reading, or none at all.
            if !moods.isEmpty { moodsBySlot.append((slot, moods)) }
        }
        guard let moods = moodsBySlot.first?.moods else { return nil }
        precondition(moodsBySlot.allSatisfy { $0.moods == moods },
                     "the pronouns that spell \(word) in other moods do so in the same ones")
        return .sameWordInOtherMoods(slots: moodsBySlot.map(\.slot), word: word, moods: moods)
    }
}
