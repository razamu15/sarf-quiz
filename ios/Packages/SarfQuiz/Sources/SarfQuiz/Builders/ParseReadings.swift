// The readings a parse card's sheet lists: the English of every cell its right chips name that is spelt as the word.

import SarfCore

/// The English of every cell the card's right chips name together that is
/// spelt as the word: the drawn cell's first, then the others in chart order,
/// each reading once.
///
///     تَنْصُرُ, doer she ✓ you (m) ✓          →   she helps / will help · you (m) help / will help
///     يَكْتُبَا, iʿrāb manṣūb ✓ majzūm ✓      →   they two (m) will not write · they two (m) did not write
///
/// A row the card doesn't ask keeps the drawn word's value, so a pool with one
/// voice never adds a reading by voice. Empty when the word has no English
/// reading.
///
/// Used by: parseQuestion(asking:about:in:using:), for the sheet's readings.
func parseReadings(of drawn: DrawnWord, rows: [AxisRow], in pool: WordPool) -> [String] {
    let spec = drawn.conjugationSpec
    // CHOICE: every row's right chips are read the same way, Form and Tense too,
    // though each of those has one: the drawn word's own.
    var forms = [spec.form]
    var tenses = [spec.tense]
    var moods: [Mood?] = [spec.mood]
    var voices = [spec.voice]
    var slots = [drawn.slot]
    for row in rows {
        switch row.axis {
        case .form:
            forms = row.correctKeys.map { key in
                guard case .form(let form) = key else { preconditionFailure("the form row has a \(key) chip") }
                return form
            }
        case .tense:
            tenses = row.correctKeys.map { key in
                guard case .tense(let tense) = key else { preconditionFailure("the tense row has a \(key) chip") }
                return tense
            }
        case .mood:
            moods = row.correctKeys.map { key in
                guard case .irabState(let state) = key else { preconditionFailure("the mood row has a \(key) chip") }
                switch state {
                case .raf:   return .raf
                case .nasb:  return .nasb
                case .jazm:  return .jazm
                // FUTURE FIX, mabnī reading: a mabnī word keeps its drawn chart's
                // mood, so يَنْصُرْنَ drawn from the manṣūb chart reads "they (f, 3+)
                // will not help" with no لَنْ on the card.
                case .mabni: return spec.mood
                }
            }
        case .voice:
            voices = row.correctKeys.map { key in
                guard case .voice(let voice) = key else { preconditionFailure("the voice row has a \(key) chip") }
                return voice
            }
        case .doer:
            slots = row.correctKeys.map { key in
                guard case .pronounSlot(let slot) = key else { preconditionFailure("the doer row has a \(key) chip") }
                return slot
            }
        }
    }

    var readings: [String] = []
    if let drawnReading = MeaningService.verbMeaning(spec, slot: drawn.slot) {
        readings.append(drawnReading)
    }
    // Chart order: form, then chart as Tables shows them, then slot.
    for form in VerbForm.allCases where forms.contains(form) {
        for shape in ChartShape.all
        where tenses.contains(shape.tense) && moods.contains(shape.mood) && voices.contains(shape.voice) {
            let cellSpec = ConjugationSpec(root: spec.root, form: form, shape: shape)
            for slot in shape.tense.slots where slots.contains(slot) {
                // A named cell spelt differently is not this word: هِيَ's and أَنْتَ's are, هُوَ's is not.
                guard pool.conjugation.conjugate(cellSpec, slot: slot) == drawn.word,
                      let reading = MeaningService.verbMeaning(cellSpec, slot: slot),
                      !readings.contains(reading)
                else { continue }
                readings.append(reading)
            }
        }
    }
    return readings
}
