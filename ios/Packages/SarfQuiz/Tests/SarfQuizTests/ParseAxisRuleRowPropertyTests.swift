// What holds for every parse row of every drawn word: a right chip, chips of its own kind, and the right readings.

import SarfCore
import Testing
@testable import SarfQuiz

/// A parse plan on sound verbs in forms I, II and X, with these chips.
///
/// Used by: the plans below.
private func soundPlan(tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>) -> QuizPlan {
    QuizPlan(quizType: .identify, tenses: tenses, voices: voices, moods: moods, forms: [.i, .ii, .x],
             verbTypes: [.salim], length: .fixed(10))
}

/// The six standard plans, one whose verbs spell both voices alike, and the
/// past and the command in Forms V and VI, where تَكَاتَبُوا is both.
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
             forms: [.i, .iii], verbTypes: [.salim, .mudaaf, .ajwafWaw, .ajwafYa], length: .fixed(10)),
    QuizPlan(quizType: .identify, tenses: [.madi, .amr], voices: [.malum], moods: [.raf], forms: [.v, .vi],
             verbTypes: [.salim], length: .fixed(10)),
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

    /// Iʿrāb: mabnī for a māḍī, an amr and nūn al-niswa, and only for them. A
    /// muʿrab word's own mood is always right.
    @Test func theIrabRowIsMabniForAMadiAnAmrAndNunAlNiswa() throws {
        for draw in draws {
            let spec = draw.drawn.conjugationSpec
            let mood = try row(.mood, of: draw.rows)
            #expect(mood.options.last?.key == .irabState(.mabni))
            let takesNoIrab = spec.tense != .mudari || [.p3fp, .p2fp].contains(draw.drawn.slot)
            if takesNoIrab {
                #expect(mood.correctKeys == [.irabState(.mabni)], "\(draw.drawn.word)")
            } else {
                let ownMood = try #require(spec.mood)
                #expect(mood.correctKeys.contains(.irabState(IrabState(ownMood))), "\(draw.drawn.word)")
                #expect(!mood.correctKeys.contains(.irabState(.mabni)), "\(draw.drawn.word)")
            }
        }
    }

    /// Voice: the pool's voices, and the word's own voice is always right.
    @Test func theWordsOwnVoiceIsAlwaysRight() throws {
        for draw in draws {
            let voice = try row(.voice, of: draw.rows)
            #expect(voice.options.map(\.key) == Voice.allCases.filter(draw.cells.voices.contains).map { .voice($0) })
            #expect(voice.correctKeys.contains(.voice(draw.drawn.conjugationSpec.voice)), "\(draw.drawn.word)")
        }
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
