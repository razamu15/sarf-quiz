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
    /// The first four offer the pool's values in case order. The doer row
    /// offers every slot spelt like the word, and enough others to make four.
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
            var rightStates: [IrabState]
            if isMabni(spec.tense, drawn.slot) {
                rightStates = [.mabni]
            } else {
                // Only the pool's moods: a jazm reading is no answer in a quiz of rafʿ and naṣb.
                rightStates = moods.filter { mood in
                    guard let shape = ChartShape(tense: spec.tense, voice: spec.voice, mood: mood) else { return false }
                    let moodSpec = ConjugationSpec(root: spec.root, form: spec.form, shape: shape)
                    return pool.conjugation.conjugate(moodSpec, slot: drawn.slot) == drawn.word
                }.map { IrabState($0) }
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
            let words = spec.tense.slots.map { slot in
                (slot: slot, word: pool.conjugation.conjugate(spec, slot: slot))
            }
            var rightSlots = words.filter { $0.word == drawn.word }.map(\.slot)
            // CHOICE: every reading the word admits names its doer, another tense's too, so
            // تَكَاتَبُوا is هُمْ (past) and أَنْتُمْ (command), and the row wants both.
            for cell in cellsOfAnotherTense(spelling: drawn, in: pool) where !rightSlots.contains(cell.slot) {
                rightSlots.append(cell.slot)
            }
            // Sampled, not all fourteen: the row is a question, and the whole chart is one tap away.
            let wrongSlots = words.filter { $0.word != nil && !rightSlots.contains($0.slot) }.map(\.slot)
                .shuffled(using: &random)
                .prefix(max(1, 4 - rightSlots.count))
            options = (rightSlots + wrongSlots).shuffled(using: &random).map { slot in
                AnswerOption(key: .pronounSlot(slot), wordSpec: nil, isCorrect: rightSlots.contains(slot),
                             governingParticle: nil)
            }
        }

        return AxisRow(axis: axis, selectionRule: selectionRule, options: options)
    }
}

/// The cells of another tense that write this word, in the charts the pool
/// holds: تَكَاتَبُوا, drawn as past هُمْ, is the command's أَنْتُمْ too. Any chart
/// of that tense counts, whatever its voice or mood: أُكْتِبَ, past passive هُوَ,
/// is the present active manṣūb أَنَا.
///
/// Used by: row(for:in:using:), for the Tense, Iʿrāb, Voice and doer rows.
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
