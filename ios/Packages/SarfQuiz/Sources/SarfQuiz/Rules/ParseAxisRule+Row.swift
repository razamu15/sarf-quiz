// One parse row asked of one drawn word: its chips, in the order shown, and which of them are right.

import SarfCore

extension ParseAxisRule {
    /// This row asked of one drawn word: its chips in order, each right or not.
    /// Every reading the word's spelling admits in the pool's charts is right,
    /// whichever of them the word was drawn from.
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
    ///     تَرْمِينَ, from رمي I, drawn as marfūʿ أَنْتِ, or as أَنْتُنَّ from any mood's chart
    ///       mood    raf ✓ · nasb · jazm · mabni ✓
    ///       doer    you (f) ✓ · you (f, 3+) ✓ and two others, shuffled
    ///
    ///     تَرْمِي, from رمي I, drawn as marfūʿ هِيَ or أَنْتَ, or as manṣūb or majzūm أَنْتِ
    ///       mood    raf ✓ · nasb ✓ · jazm ✓ · mabni
    ///       doer    she ✓ · you (m) ✓ · you (f) ✓ and one other, shuffled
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
            let rightTenses = pool.cells(spelling: drawn).map(\.shape.tense)
            options = Tense.allCases.filter { cells.tenses.contains($0) }.map { tense in
                AnswerOption(key: .tense(tense), wordSpec: nil, isCorrect: rightTenses.contains(tense),
                             governingParticle: nil)
            }

        case .mood:
            let moods = Mood.allCases.filter { cells.moods.contains($0) }
            // Every reading names its state, so the row can want several: تَرْمِينَ is أَنْتِ,
            // marfūʿ, and أَنْتُنَّ, mabnī; أُكْتِبَ is past هُوَ, mabnī, and present manṣūb أَنَا.
            let rightStates = pool.cells(spelling: drawn).map(\.irabState)
            // Mabnī is always offered: any word of the pool may be one.
            options = (moods.map { IrabState($0) } + [.mabni]).map { state in
                AnswerOption(key: .irabState(state), wordSpec: nil, isCorrect: rightStates.contains(state),
                             governingParticle: nil)
            }

        case .voice:
            // Every reading names its voice: خِفْتَ is both, and so is أُكْتِبَ, past majhūl هُوَ
            // and present maʿrūf أَنَا.
            let rightVoices = pool.cells(spelling: drawn).map(\.shape.voice)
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

// CHOICE: every reading the word admits names its doer, another chart's too, so
// تَكَاتَبُوا is هُمْ (past) and أَنْتُمْ (command), and the doer row wants both.
/// The pronouns of every reading the word's spelling admits, each once: the drawn
/// chart's, in chart order, then the other charts'.
///
///     تَنْصُرُ, present active marfūʿ, drawn as she   →   she, you (m)
///     تَرْمِي, drawn as manṣūb you (f)                →   you (f), she, you (m)
///     تَكَاتَبُوا, past, in a pool of the past and the command   →   they (m, 3+), you (m, 3+)
///
/// Used by: row(for:in:using:), for the doer, Gender, Person and Number rows.
private func readingSlots(of drawn: DrawnWord, in pool: WordPool) -> [PronounSlot] {
    let cells = pool.cells(spelling: drawn)
    let ownChart = cells.filter { $0.shape == drawn.conjugationSpec.shape }
    let otherCharts = cells.filter { $0.shape != drawn.conjugationSpec.shape }
    var slots: [PronounSlot] = []
    for cell in ownChart + otherCharts where !slots.contains(cell.slot) {
        slots.append(cell.slot)
    }
    return slots
}
