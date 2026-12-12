// The charts a parse card's own rows name: what a saved card tells of the quiz it came from.

import SarfCore

extension Question {
    // CHOICE: a saved card keeps no plan, so its charts are read off its rows. A row is asked
    // while its quiz has two values or more, and then it offers every one of them.
    /// The charts this parse card's rows offer, in chart order: every tense, voice and mood
    /// they have a chip for. A row the card doesn't ask keeps the drawn word's value, and
    /// for another tense, whose voice and mood the drawn word doesn't say, leaves it open.
    ///
    ///     Tense past · present, Voice both, Iʿrāb marfūʿ · manṣūb   →   six charts
    ///     no Tense, Voice or Iʿrāb row, تَنْصُرُ                      →   present maʿrūf marfūʿ
    ///     Tense past · present alone, كَتَبَ                        →   past maʿrūf, and all six presents
    ///
    /// Used by: Answer.partlyFoundRow(in:root:conjugation:).
    var chartsNamed: [ChartShape] {
        guard case .parse(let rows) = response, let drawn = wordSpec.shape else {
            preconditionFailure("only a parse card's rows name charts, not a \(category) question's")
        }
        var tenses = [drawn.tense]
        // Nil while no row asks it.
        var voices: [Voice]?
        var moods: [Mood]?
        for row in rows {
            switch row.axis {
            case .tense:
                tenses = row.options.map { option in
                    guard case .tense(let tense) = option.key else { preconditionFailure("the tense row has a \(option.key) chip") }
                    return tense
                }
            case .voice:
                voices = row.options.map { option in
                    guard case .voice(let voice) = option.key else { preconditionFailure("the voice row has a \(option.key) chip") }
                    return voice
                }
            case .mood:
                let states = row.options.map(\.key)
                moods = Mood.allCases.filter { states.contains(.irabState(IrabState($0))) }
            case .form, .doer, .gender, .person, .number:
                continue
            }
        }
        return ChartShape.all.filter { shape in
            let isDrawnTense = shape.tense == drawn.tense
            let voiceFits = voices?.contains(shape.voice) ?? (!isDrawnTense || shape.voice == drawn.voice)
            // A past and a command have no mood to fit.
            guard let mood = shape.mood else { return tenses.contains(shape.tense) && voiceFits }
            let moodFits = moods?.contains(mood) ?? (!isDrawnTense || mood == drawn.mood)
            return tenses.contains(shape.tense) && voiceFits && moodFits
        }
    }
}
