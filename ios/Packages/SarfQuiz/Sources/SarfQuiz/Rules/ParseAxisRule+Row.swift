// One parse row asked of one drawn word: its chips, in the order shown, and which of them are right.

import SarfCore

extension ParseAxisRule {
    /// This row asked of one drawn word: its chips in order, each right or not.
    /// Every reading the word's spelling admits is right.
    ///
    ///     تَنْصُرُ, from نصر I, in a pool of every chart of forms I, II and X
    ///       form    I ✓ · II · X
    ///       tense   madi · mudari ✓ · amr
    ///       mood    raf ✓ · nasb · jazm · mabni
    ///       voice   malum ✓ · majhul
    ///       doer    she ✓ · you (m) ✓ and two others, shuffled
    ///
    ///     يُكْتَبُ, from كتب I, in a pool of forms I and IV
    ///       form    I ✓ · IV ✓
    ///
    ///     تَكَاتَبُوا, from كتب VI, drawn as past هُمْ, in a pool of the past and the command
    ///       tense   madi ✓ · amr ✓
    ///       doer    they (m, 3+) ✓ · you (m, 3+) ✓ and two others, shuffled
    ///
    ///     أُكْتِبَ, from كتب IV, drawn as past passive هُوَ, in a pool of the past and
    ///     the present, both voices, rafʿ and naṣb
    ///       tense   madi ✓ · mudari ✓
    ///       mood    raf · nasb ✓ · mabni ✓
    ///       voice   malum ✓ · majhul ✓
    ///       doer    he ✓ · I ✓ and two others, shuffled
    ///
    ///     تَرْمِينَ, from رمي I, drawn as present marfūʿ أَنْتِ
    ///       mood    raf ✓ · nasb · jazm · mabni ✓
    ///       doer    you (f) ✓ · you (f, 3+) ✓ and two others, shuffled
    ///
    ///     تَنْصُرُ again, its doer asked by gender, person and number
    ///       gender  masculine ✓ · feminine ✓
    ///       person  1st · 2nd ✓ · 3rd ✓
    ///       number  singular ✓ · dual · plural
    ///
    /// Every row but the doer offers the pool's values in case order. The doer
    /// row offers every slot spelt like the word, and enough others to make four.
    ///
    /// Used by: the parse builder, once for each live row.
    func row(for drawn: DrawnWord, in pool: WordPool, using random: inout some RandomSource) -> AxisRow {
        // A parse card asks about a chart cell, so its pool holds chart cells.
        guard case .chartCells(let cells) = pool.contents else {
            preconditionFailure("the \(axis) row was asked of a pool of derived nouns")
        }
        let spec = drawn.conjugationSpec
        let options: [AnswerOption]

        switch axis {
        case .form:
            // Every form the pool holds, however many: the mazīd drill offers eight.
            options = VerbForm.allCases.filter { cells.forms.contains($0) }.map { form in
                // Every form that writes this cell alike is right, and the row stays one-pick:
                // يُكْتَبُ is Form I's present passive and Form IV's.
                // CHOICE: a form counts only where the service writes the word, not where its
                // pattern would: يُنْصَرُ stays Form I alone, since نصر has no Form IV.
                let formSpec = ConjugationSpec(root: spec.root, form: form, shape: spec.shape)
                return AnswerOption(key: .form(form), wordSpec: nil,
                                    isCorrect: pool.conjugation.conjugate(formSpec, slot: drawn.slot) == drawn.word,
                                    governingParticle: nil)
            }

        case .tense:
            // Every tense that writes this word is right, and the row stays one-pick:
            // تَكَاتَبُوا is past هُمْ and command أَنْتُمْ.
            let otherTenses = cellsOfAnotherTense(spelling: drawn, in: pool).map(\.shape.tense)
            options = Tense.allCases.filter { cells.tenses.contains($0) }.map { tense in
                AnswerOption(key: .tense(tense), wordSpec: nil,
                             isCorrect: tense == spec.tense || otherTenses.contains(tense), governingParticle: nil)
            }

        case .mood:
            let moods = Mood.allCases.filter { cells.moods.contains($0) }
            // The māḍī and the amr take no iʿrāb, and nūn al-niswa fixes a muḍāriʿ's ending: يَنْصُرْنَ.
            func isMabni(_ tense: Tense, _ slot: PronounSlot) -> Bool {
                switch tense {
                case .madi, .amr: return true
                case .mudari:     return slot.mudariEndingClass == .mabni
                }
            }
            // Every pronoun of the drawn chart spelt like the word names its state, as the doer
            // row names the pronoun: تَرْمِينَ is أَنْتِ, marfūʿ, and أَنْتُنَّ, mabnī.
            // FUTURE FIX, a nūn al-niswa word drawn from another mood's chart: يَدْعُونَ drawn as
            // هُنَّ from the manṣūb chart reads that chart alone, so this row and the doer row
            // leave out هُمْ, marfūʿ, though the card shows the same letters.
            var rightStates: [IrabState] = []
            for slot in spec.tense.slots where pool.conjugation.conjugate(spec, slot: slot) == drawn.word {
                if isMabni(spec.tense, slot) {
                    rightStates.append(.mabni)
                } else {
                    // Only the pool's moods: a jazm reading is no answer in a quiz of rafʿ and naṣb.
                    rightStates += moods.filter { mood in
                        guard let shape = ChartShape(tense: spec.tense, voice: spec.voice, mood: mood) else { return false }
                        let moodSpec = ConjugationSpec(root: spec.root, form: spec.form, shape: shape)
                        return pool.conjugation.conjugate(moodSpec, slot: slot) == drawn.word
                    }.map { IrabState($0) }
                }
            }
            // Every reading names its state, another tense's too: أُكْتِبَ is past هُوَ,
            // mabnī, and present manṣūb أَنَا, so the row wants both.
            for cell in cellsOfAnotherTense(spelling: drawn, in: pool) {
                if isMabni(cell.shape.tense, cell.slot) {
                    rightStates.append(.mabni)
                } else {
                    // A muʿrab cell is a present's, and every present chart has a mood.
                    guard let mood = cell.shape.mood else {
                        preconditionFailure("\(drawn.word) is a muʿrab \(cell.shape.tense) with no mood")
                    }
                    rightStates.append(IrabState(mood))
                }
            }
            // Mabnī is always offered: any word of the pool may be one.
            options = (moods.map { IrabState($0) } + [.mabni]).map { state in
                AnswerOption(key: .irabState(state), wordSpec: nil, isCorrect: rightStates.contains(state),
                             governingParticle: nil)
            }

        case .voice:
            // Every voice that writes this word: خِفْتَ is both.
            var rightVoices = Voice.allCases.filter { voice in
                // The command has no passive chart.
                guard let shape = ChartShape(tense: spec.tense, voice: voice, mood: spec.mood) else { return false }
                let voiceSpec = ConjugationSpec(root: spec.root, form: spec.form, shape: shape)
                return pool.conjugation.conjugate(voiceSpec, slot: drawn.slot) == drawn.word
            }
            // Every reading names its voice, another tense's too: أُكْتِبَ is past majhūl هُوَ
            // and present maʿrūf أَنَا, so the row wants both.
            for cell in cellsOfAnotherTense(spelling: drawn, in: pool) where !rightVoices.contains(cell.shape.voice) {
                rightVoices.append(cell.shape.voice)
            }
            // Only the pool's voices are offered, so a voice it lacks is not right.
            options = Voice.allCases.filter { cells.voices.contains($0) }.map { voice in
                AnswerOption(key: .voice(voice), wordSpec: nil, isCorrect: rightVoices.contains(voice),
                             governingParticle: nil)
            }

        case .doer:
            let rightSlots = readingSlots(of: drawn, in: pool)
            // Sampled, not all fourteen: the row is a question, and the whole chart is one tap away.
            let wrongSlots = spec.tense.slots
                .filter { pool.conjugation.conjugate(spec, slot: $0) != nil && !rightSlots.contains($0) }
                .shuffled(using: &random)
                .prefix(max(1, 4 - rightSlots.count))
            options = (rightSlots + wrongSlots).shuffled(using: &random).map { slot in
                AnswerOption(key: .pronounSlot(slot), wordSpec: nil, isCorrect: rightSlots.contains(slot),
                             governingParticle: nil)
            }

        case .gender:
            // A common slot is right for both: أَنَا is said by a man and a woman alike.
            let rightGenders = Set(readingSlots(of: drawn, in: pool).flatMap(\.gender.grammaticalGenders))
            let offered = Set(cells.pronounGenders.flatMap(\.grammaticalGenders))
            options = GrammaticalGender.allCases.filter(offered.contains).map { gender in
                AnswerOption(key: .grammaticalGender(gender), wordSpec: nil, isCorrect: rightGenders.contains(gender),
                             governingParticle: nil)
            }

        case .person:
            let rightPersons = Set(readingSlots(of: drawn, in: pool).map(\.person))
            options = GrammaticalPerson.allCases.filter(cells.pronounPersons.contains).map { person in
                AnswerOption(key: .grammaticalPerson(person), wordSpec: nil, isCorrect: rightPersons.contains(person),
                             governingParticle: nil)
            }

        case .number:
            let rightNumbers = Set(readingSlots(of: drawn, in: pool).flatMap(\.number.grammaticalNumbers))
            let offered = Set(cells.pronounNumbers.flatMap(\.grammaticalNumbers))
            options = GrammaticalNumber.allCases.filter(offered.contains).map { number in
                AnswerOption(key: .grammaticalNumber(number), wordSpec: nil, isCorrect: rightNumbers.contains(number),
                             governingParticle: nil)
            }
        }

        return AxisRow(axis: axis, selectionRule: selectionRule, options: options)
    }
}

// CHOICE: every reading the word admits names its doer, another tense's too, so
// تَكَاتَبُوا is هُمْ (past) and أَنْتُمْ (command), and the doer row wants both.
/// The slots of every reading the word's spelling admits: each slot of the drawn
/// chart spelt like it, in chart order, then each slot of another tense's cells
/// spelt like it, once.
///
///     تَنْصُرُ, present active marfūʿ, drawn as she   →   she, you (m)
///     تَكَاتَبُوا, past, in a pool of the past and the command   →   they (m, 3+), you (m, 3+)
///
/// Used by: row(for:in:using:), for the doer, Gender, Person and Number rows;
/// the parse card's several-readings note (whether the readings differ in gender or number).
func readingSlots(of drawn: DrawnWord, in pool: WordPool) -> [PronounSlot] {
    let spec = drawn.conjugationSpec
    var slots = spec.tense.slots.filter { pool.conjugation.conjugate(spec, slot: $0) == drawn.word }
    for cell in cellsOfAnotherTense(spelling: drawn, in: pool) where !slots.contains(cell.slot) {
        slots.append(cell.slot)
    }
    return slots
}

/// The cells of another tense that write this word, in the charts the pool
/// holds: تَكَاتَبُوا, drawn as past هُمْ, is the command's أَنْتُمْ too. Any chart
/// of that tense counts, whatever its voice or mood: أُكْتِبَ, past passive هُوَ,
/// is the present active manṣūb أَنَا.
///
/// Used by: row(for:in:using:), for the Tense, Iʿrāb and Voice rows; readingSlots(of:in:).
private func cellsOfAnotherTense(spelling drawn: DrawnWord, in pool: WordPool)
    -> [(shape: ChartShape, slot: PronounSlot)] {
    let spec = drawn.conjugationSpec
    var cells: [(shape: ChartShape, slot: PronounSlot)] = []
    for shape in pool.charts where shape.tense != spec.tense {
        let cellSpec = ConjugationSpec(root: spec.root, form: spec.form, shape: shape)
        for slot in shape.tense.slots where pool.conjugation.conjugate(cellSpec, slot: slot) == drawn.word {
            cells.append((shape: shape, slot: slot))
        }
    }
    return cells
}
