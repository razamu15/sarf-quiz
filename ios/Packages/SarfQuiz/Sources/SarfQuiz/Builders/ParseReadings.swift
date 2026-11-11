// The readings a parse card's sheet lists: the English of every cell its right chips name that is spelt as the word.

import SarfCore

/// The English of every cell the card's right chips name together that is
/// spelt as the word: the drawn cell's first, then the others in chart order,
/// each reading once.
///
///     تَنْصُرُ, doer she ✓ you (m) ✓          →   she helps / will help · you (m) help / will help
///     يَكْتُبَا, iʿrāb manṣūb ✓ majzūm ✓      →   they two (m) will not write · they two (m) did not write
///     يَنْصُرْنَ from the manṣūb chart, mabnī ✓  →   they (f, 3+) help / will help · … will not help · … did not help
///     تَكَاتَبُوا, tense past ✓ command ✓       →   they (m, 3+) wrote to one another · write to one another! (you (m, 3+))
///     أُكْتِبَ, drawn as present manṣūb أَنَا      →   I will not dictate to · he was dictated to
///
/// A mabnī present's chip names every mood its row offers, so the chart it was
/// drawn from is no fact about it: it leads in the first of those moods.
///
/// A row the card doesn't ask keeps the drawn word's value, so a pool with one
/// voice never adds a reading by voice. Empty when the word has no English
/// reading.
///
/// Used by: parseQuestion(asking:about:in:using:), for the sheet's readings.
func parseReadings(of drawn: DrawnWord, rows: [AxisRow], in pool: WordPool) -> [String] {
    let spec = drawn.conjugationSpec
    var forms = [spec.form]
    var tenses = [spec.tense]
    // CHOICE: with no iʿrāb row no chip names the other moods, so a mabnī present
    // keeps its drawn chart's: يَنْصُرْنَ in a naṣb-only quiz is "will not help".
    var moods: [Mood?] = [spec.mood]
    var voices = [spec.voice]
    var slots = [drawn.slot]
    // The chart of the reading that leads: the drawn one, but for a mabnī present's.
    var leadingShape = spec.shape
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
            moods = []
            for key in row.correctKeys {
                guard case .irabState(let state) = key else { preconditionFailure("the mood row has a \(key) chip") }
                switch state {
                case .raf:   moods.append(.raf)
                case .nasb:  moods.append(.nasb)
                case .jazm:  moods.append(.jazm)
                case .mabni:
                    switch (spec.tense, drawn.slot.mudariEndingClass) {
                    // A past or a command has no mood. Nor has another tense's reading of a muʿrab
                    // present, which the loop below reads by its chart: أُكْتِبَ, manṣūb, is a past too.
                    case (.madi, _), (.amr, _), (.mudari, .murab):
                        moods.append(nil)
                    // Nūn al-niswa spells every mood alike, so the chip names each the row offers.
                    case (.mudari, .mabni):
                        let offered = Mood.allCases.filter { mood in
                            row.options.contains { $0.key == .irabState(IrabState(mood)) }
                        }
                        // CHOICE: the first mood the row offers leads, in case order: with naṣb
                        // and jazm alone, يَنْصُرْنَ reads "will not help" first.
                        // CHOICE: a row offering no mood stops, rather than read the drawn chart's.
                        // It is asked only of a pool with two moods or more, and every mood has a present.
                        guard let first = offered.first,
                              let firstShape = ChartShape(tense: .mudari, voice: spec.voice, mood: first) else {
                            preconditionFailure("\(drawn.word) is a mabnī present on an iʿrāb row that offers no mood")
                        }
                        moods.append(contentsOf: offered)
                        leadingShape = firstShape
                    }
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
    let leadingSpec = ConjugationSpec(root: spec.root, form: spec.form, shape: leadingShape)
    if let leadingReading = MeaningService.verbMeaning(leadingSpec, slot: drawn.slot) {
        readings.append(leadingReading)
    }
    // Chart order: form, then chart as Tables shows them, then slot.
    for form in VerbForm.allCases where forms.contains(form) {
        for shape in ChartShape.all where tenses.contains(shape.tense) {
            // CHOICE: another tense the Tense row marks is read in every chart of it the pool
            // holds, whichever rows the card asks: in a quiz of naṣb alone, which asks no iʿrāb,
            // أُكْتِبَ, past passive, reads as the present active manṣūb too.
            let chipsNameTheChart = shape.tense == spec.tense
                ? moods.contains(shape.mood) && voices.contains(shape.voice)
                : pool.charts.contains(shape)
            guard chipsNameTheChart else { continue }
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
