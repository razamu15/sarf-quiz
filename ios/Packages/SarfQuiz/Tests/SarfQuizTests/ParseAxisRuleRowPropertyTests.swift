// What holds for every parse row of every drawn word: a right chip, chips of its own kind, and the right readings.

import SarfCore
import Testing
@testable import SarfQuiz

/// A parse plan on sound verbs in forms I, II and X, with these chips.
///
/// Used by: the plans below.
private func soundPlan(tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>) -> QuizPlan {
    QuizPlan(quizType: .identify, tenses: tenses, voices: voices, moods: moods, forms: [.i, .ii, .x],
             verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
}

/// The six standard plans, one whose verbs spell both voices alike, the past
/// and the command in Forms V and VI, where تَكَاتَبُوا is both, and Form IV's
/// past and present, where أُكْتِبَ is past majhūl and present maʿrūf manṣūb.
///
/// Used by: the tests below.
private let plans: [QuizPlan] = [
    soundPlan(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf]),
    soundPlan(tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf]),
    soundPlan(tenses: [.mudari], voices: [.malum], moods: [.raf]),
    soundPlan(tenses: [.mudari], voices: [.malum], moods: [.raf, .nasb, .jazm]),
    soundPlan(tenses: [.amr], voices: [.malum], moods: [.raf]),
    soundPlan(tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm]),
    QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb],
             forms: [.i, .iii], verbTypes: [.salim, .mudaaf, .ajwafWaw, .ajwafYa], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
    QuizPlan(quizType: .identify, tenses: [.madi, .amr], voices: [.malum], moods: [.raf], forms: [.v, .vi],
             verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
    QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm],
             forms: [.iv], verbTypes: [.salim, .mudaaf], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
]

@Suite("Parse rows for every drawn word")
struct ParseAxisRuleRowPropertyTests {
    /// Each plan's pool, and 150 words drawn from it with every row's
    /// chips, from a seeded source.
    private let draws: [(pool: WordPool, cells: ChartCellSummary, drawn: DrawnWord, rows: [AxisRow])]
    private let conjugation: ConjugationService

    init() throws {
        let lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
        var draws: [(pool: WordPool, cells: ChartCellSummary, drawn: DrawnWord, rows: [AxisRow])] = []
        for plan in plans {
            let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
            guard case .chartCells(let cells) = pool.contents else { throw PoolIsNotOfChartCells() }
            var random = SeededRandomSource(seed: 11)
            for _ in 0..<150 {
                let drawn = try #require(pool.draw(meeting: [], using: &random))
                let rows = ParseAxisRule.all.map { $0.row(for: drawn, in: pool, using: &random) }
                draws.append((pool, cells, drawn, rows))
            }
        }
        self.draws = draws
    }

    /// A parse plan's pool held derived nouns. Used by: init.
    private struct PoolIsNotOfChartCells: Error {}

    /// The row for this axis, of one draw. Used by: the tests below.
    private func row(_ axis: ParseAxis, of rows: [AxisRow]) throws -> AxisRow {
        try #require(rows.first { $0.axis == axis })
    }

    /// The cells of another tense the pool holds that write the drawn word, read
    /// off the full tables. Used by: the Iʿrāb and Voice tests below.
    private func cellsOfAnotherTense(_ drawn: DrawnWord, in pool: WordPool) -> [(shape: ChartShape, slot: PronounSlot)] {
        let spec = drawn.conjugationSpec
        return pool.charts.filter { $0.tense != spec.tense }.flatMap { shape in
            let table = conjugation.fullTable(ConjugationSpec(root: spec.root, form: spec.form, shape: shape)) ?? [:]
            return table.filter { $0.value == drawn.word }.map { (shape: shape, slot: $0.key) }
        }
    }

    /// Every row can be answered right: it has at least one right chip.
    @Test func everyRowHasARightChip() {
        for draw in draws {
            for row in draw.rows {
                #expect(!row.correctKeys.isEmpty, "\(draw.drawn.word), \(row.axis)")
            }
        }
    }

    /// Every chip is its row's kind, none comes twice, and a chip carries no word
    /// and no particle: its key says what it is.
    @Test func everyChipIsItsRowsKind() {
        for draw in draws {
            for row in draw.rows {
                #expect(Set(row.options.map(\.key)).count == row.options.count, "\(draw.drawn.word), \(row.axis)")
                for option in row.options {
                    #expect(option.wordSpec == nil && option.governingParticle == nil)
                    switch (row.axis, option.key) {
                    case (.form, .form), (.tense, .tense), (.mood, .irabState), (.voice, .voice),
                         (.doer, .pronounSlot):
                        break
                    default:
                        Issue.record("the \(row.axis) row offers \(option.key)")
                    }
                }
            }
        }
    }

    /// Form and Tense: the pool's values in case order, and the word's own is
    /// right. No two forms of these pools spell a cell alike, so it is the Form row's one.
    @Test func formAndTenseOfferThePoolsValuesAndTheWordsOwnIsRight() throws {
        for draw in draws {
            let spec = draw.drawn.conjugationSpec
            let form = try row(.form, of: draw.rows)
            #expect(form.options.map(\.key) == VerbForm.allCases.filter(draw.cells.forms.contains).map { .form($0) })
            #expect(form.correctKeys == [.form(spec.form)])
            let tense = try row(.tense, of: draw.rows)
            #expect(tense.options.map(\.key) == Tense.allCases.filter(draw.cells.tenses.contains).map { .tense($0) })
            #expect(tense.correctKeys.contains(.tense(spec.tense)))
        }
    }

    /// The Tense row's right chips are exactly the tenses offered that spell the
    /// word in a chart of the pool, in any slot: تَكَاتَبُوا is past and command.
    @Test func theTenseRowsRightChipsAreTheTensesThatSpellTheWord() throws {
        var twoTenses = 0
        for draw in draws {
            let spec = draw.drawn.conjugationSpec
            let tense = try row(.tense, of: draw.rows)
            let speltAlike = tense.options.map(\.key).filter { key in
                guard case .tense(let offered) = key else { return false }
                return draw.pool.charts.contains { shape in
                    let table = conjugation.fullTable(ConjugationSpec(root: spec.root, form: spec.form, shape: shape))
                    return shape.tense == offered && table?.values.contains(draw.drawn.word) == true
                }
            }
            #expect(tense.correctKeys == speltAlike, "\(draw.drawn.word)")
            if tense.correctKeys.count > 1 { twoTenses += 1 }
        }
        // تَكَاتَبُوا-shaped words are among the draws.
        #expect(twoTenses > 0)
    }

    /// Iʿrāb: exactly every reading's state, for every pronoun of the drawn chart
    /// spelt like the word. Mabnī for a māḍī, an amr and nūn al-niswa; a muʿrab
    /// pronoun's own mood, and every other of the pool's that spells it; and the
    /// state of each cell of another tense that writes it: أُكْتِبَ, past هُوَ and
    /// present manṣūb أَنَا, is mabnī and manṣūb, and تَرْمِينَ, أَنْتِ and أَنْتُنَّ,
    /// is marfūʿ and mabnī.
    @Test func theIrabRowsRightChipsAreEveryReadingsState() throws {
        var namedByAnotherTense = 0
        for draw in draws {
            let spec = draw.drawn.conjugationSpec
            let mood = try row(.mood, of: draw.rows)
            #expect(mood.options.last?.key == .irabState(.mabni))
            var states = Set<OptionKey>()
            let ownChart = conjugation.fullTable(spec)
            let otherTenses = cellsOfAnotherTense(draw.drawn, in: draw.pool)
            let readings = spec.tense.slots.filter { ownChart?[$0] == draw.drawn.word }.map { (shape: spec.shape, slot: $0) }
                + otherTenses
            for reading in readings {
                if reading.shape.tense != .mudari || [.p3fp, .p2fp].contains(reading.slot) {
                    states.insert(.irabState(.mabni))
                    continue
                }
                for poolMood in Mood.allCases where draw.cells.moods.contains(poolMood) {
                    let shape = try #require(ChartShape(tense: .mudari, voice: reading.shape.voice, mood: poolMood))
                    let table = conjugation.fullTable(ConjugationSpec(root: spec.root, form: spec.form, shape: shape))
                    if table?[reading.slot] == draw.drawn.word { states.insert(.irabState(IrabState(poolMood))) }
                }
            }
            #expect(Set(mood.correctKeys) == states, "\(draw.drawn.word)")
            if !otherTenses.isEmpty && mood.correctKeys.count > 1 { namedByAnotherTense += 1 }
        }
        // أُكْتِبَ-shaped words, whose iʿrāb is named by another tense too, are among the draws.
        #expect(namedByAnotherTense > 0)
    }

    /// Voice: the pool's voices. The right ones are exactly every voice that
    /// writes the drawn cell, and the voice of each cell of another tense that
    /// writes the word: خِفْتَ is both, and so is أُكْتِبَ, past majhūl and present maʿrūf.
    @Test func theVoiceRowsRightChipsAreEveryReadingsVoice() throws {
        var namedByAnotherTense = 0
        for draw in draws {
            let spec = draw.drawn.conjugationSpec
            let voice = try row(.voice, of: draw.rows)
            let offered = Voice.allCases.filter(draw.cells.voices.contains)
            #expect(voice.options.map(\.key) == offered.map { .voice($0) })
            let otherTenses = cellsOfAnotherTense(draw.drawn, in: draw.pool)
            let voices = offered.filter { candidate in
                if otherTenses.contains(where: { $0.shape.voice == candidate }) { return true }
                guard let shape = ChartShape(tense: spec.tense, voice: candidate, mood: spec.mood) else { return false }
                let table = conjugation.fullTable(ConjugationSpec(root: spec.root, form: spec.form, shape: shape))
                return table?[draw.drawn.slot] == draw.drawn.word
            }
            #expect(voice.correctKeys == voices.map { .voice($0) }, "\(draw.drawn.word)")
            #expect(voice.correctKeys.contains(.voice(spec.voice)), "\(draw.drawn.word)")
            if otherTenses.contains(where: { $0.shape.voice != spec.voice }) { namedByAnotherTense += 1 }
        }
        // أُكْتِبَ-shaped words, whose voice is named by another tense too, are among the draws.
        #expect(namedByAnotherTense > 0)
    }

    /// The doer's right chips are exactly the slots whose word in the full chart,
    /// or in a chart of another tense the pool holds, is the drawn word, and
    /// every wrong chip is a slot of the drawn chart with another word.
    @Test func theDoersRightChipsAreExactlyTheSlotsSpeltLikeTheWord() throws {
        for draw in draws {
            let spec = draw.drawn.conjugationSpec
            let table = try #require(conjugation.fullTable(spec))
            let doer = try row(.doer, of: draw.rows)
            var spelledAlike = Set(table.filter { $0.value == draw.drawn.word }.map { OptionKey.pronounSlot($0.key) })
            for shape in draw.pool.charts where shape.tense != spec.tense {
                let other = conjugation.fullTable(ConjugationSpec(root: spec.root, form: spec.form, shape: shape)) ?? [:]
                spelledAlike.formUnion(other.filter { $0.value == draw.drawn.word }.map { OptionKey.pronounSlot($0.key) })
            }
            #expect(Set(doer.correctKeys) == spelledAlike, "\(draw.drawn.word)")
            for option in doer.options where !option.isCorrect {
                guard case .pronounSlot(let slot) = option.key else { continue }
                let word = try #require(table[slot], "\(draw.drawn.word): a wrong chip with no word")
                #expect(word != draw.drawn.word)
            }
        }
    }
}
