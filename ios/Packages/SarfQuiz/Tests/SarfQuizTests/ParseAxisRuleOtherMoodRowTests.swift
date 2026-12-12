// The parse rows and readings of a defective present spelt alike in two moods' charts: the same whichever it was drawn from.

import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = SplitDoerSamples

/// The defective present in these moods, both voices, in the forms of the two words below.
///
/// Used by: the tests below.
private func defectivePresent(_ moods: Set<Mood>) -> QuizPlan {
    QuizPlan(quizType: .identify, tenses: [.mudari], voices: [.malum, .majhul], moods: moods, forms: [.i, .iii],
             verbTypes: [.naqisWaw, .naqisYa], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
}

@Suite("Parse rows for a word spelt alike in two moods")
struct ParseAxisRuleOtherMoodRowTests {
    /// تَرْمِينَ in each cell that spells it: marfūʿ أَنْتِ, and أَنْتُنَّ in every mood. Used by: the tests below.
    private func tarmina() throws -> [DrawnWord] {
        try [(Mood.raf, PronounSlot.p2fs), (.raf, .p2fp), (.nasb, .p2fp), (.jazm, .p2fp)].map { mood, slot in
            let drawn = try Samples.drawn("رمي", .i, .mudari, .malum, mood, slot)
            #expect(drawn.word == "تَرْمِينَ")
            return drawn
        }
    }

    /// تَرْمِي in each cell that spells it: marfūʿ هِيَ and أَنْتَ, manṣūb and majzūm أَنْتِ. Used by: the tests below.
    private func tarmi() throws -> [DrawnWord] {
        try [(Mood.raf, PronounSlot.p3fs), (.raf, .p2ms), (.nasb, .p2fs), (.jazm, .p2fs)].map { mood, slot in
            let drawn = try Samples.drawn("رمي", .i, .mudari, .malum, mood, slot)
            #expect(drawn.word == "تَرْمِي")
            return drawn
        }
    }

    /// The right chips of this axis's row, from either way a card asks the doer. Used by: the tests below.
    private func rightKeys(_ axis: ParseAxis, for drawn: DrawnWord, in pool: WordPool) throws -> Set<OptionKey> {
        let rule = try #require((ParseAxisRule.all + ParseAxisRule.allSplittingTheDoer).first { $0.axis == axis })
        var random = SeededRandomSource(seed: 0)
        return Set(rule.row(for: drawn, in: pool, using: &random).correctKeys)
    }

    /// تَرْمِينَ is marfūʿ أَنْتِ and mabnī أَنْتُنَّ, from whichever mood's chart it was drawn.
    @Test func tarminaIsMarfuAndMabni() throws {
        let pool = try Samples.pool(defectivePresent([.raf, .nasb, .jazm]))
        for drawn in try tarmina() {
            let label: Comment = "from \(String(describing: drawn.conjugationSpec.mood)) \(drawn.slot)"
            #expect(try rightKeys(.mood, for: drawn, in: pool) == [.irabState(.raf), .irabState(.mabni)], label)
            #expect(try rightKeys(.doer, for: drawn, in: pool) == [.pronounSlot(.p2fs), .pronounSlot(.p2fp)], label)
            #expect(try rightKeys(.gender, for: drawn, in: pool) == [.grammaticalGender(.feminine)], label)
            #expect(try rightKeys(.person, for: drawn, in: pool) == [.grammaticalPerson(.second)], label)
            #expect(try rightKeys(.number, for: drawn, in: pool)
                == [.grammaticalNumber(.singular), .grammaticalNumber(.plural)], label)
            #expect(try rightKeys(.tense, for: drawn, in: pool) == [.tense(.mudari)], label)
            #expect(try rightKeys(.voice, for: drawn, in: pool) == [.voice(.malum)], label)
        }
    }

    /// تَرْمِي is marfūʿ هِيَ and أَنْتَ, and manṣūb and majzūm أَنْتِ, from whichever mood's chart it was drawn.
    @Test func tarmiIsEveryMood() throws {
        let pool = try Samples.pool(defectivePresent([.raf, .nasb, .jazm]))
        for drawn in try tarmi() {
            let label: Comment = "from \(String(describing: drawn.conjugationSpec.mood)) \(drawn.slot)"
            #expect(try rightKeys(.mood, for: drawn, in: pool)
                == [.irabState(.raf), .irabState(.nasb), .irabState(.jazm)], label)
            #expect(try rightKeys(.doer, for: drawn, in: pool)
                == [.pronounSlot(.p3fs), .pronounSlot(.p2ms), .pronounSlot(.p2fs)], label)
            #expect(try rightKeys(.gender, for: drawn, in: pool)
                == [.grammaticalGender(.masculine), .grammaticalGender(.feminine)], label)
            #expect(try rightKeys(.person, for: drawn, in: pool)
                == [.grammaticalPerson(.second), .grammaticalPerson(.third)], label)
            #expect(try rightKeys(.number, for: drawn, in: pool) == [.grammaticalNumber(.singular)], label)
        }
    }

    /// A root in wāw shares the spelling outside Form I: تُسَامِي, from سمو III, is every mood.
    @Test func tusamiIsEveryMood() throws {
        let pool = try Samples.pool(defectivePresent([.raf, .nasb, .jazm]))
        let cells: [(Mood, PronounSlot)] = [(.raf, .p3fs), (.raf, .p2ms), (.nasb, .p2fs), (.jazm, .p2fs)]
        for (mood, slot) in cells {
            let drawn = try Samples.drawn("سمو", .iii, .mudari, .malum, mood, slot)
            #expect(drawn.word == "تُسَامِي")
            #expect(try rightKeys(.mood, for: drawn, in: pool)
                == [.irabState(.raf), .irabState(.nasb), .irabState(.jazm)], "from \(mood) \(slot)")
        }
    }

    /// Only the quiz's moods count: without jazm تَرْمِي is marfūʿ and manṣūb, and
    /// without rafʿ it is أَنْتِ alone and تَرْمِينَ is أَنْتُنَّ alone.
    @Test func onlyTheQuizsMoodsCount() throws {
        let rafAndNasb = try Samples.pool(defectivePresent([.raf, .nasb]))
        for drawn in try tarmi() where drawn.conjugationSpec.mood != .jazm {
            #expect(try rightKeys(.mood, for: drawn, in: rafAndNasb) == [.irabState(.raf), .irabState(.nasb)])
            #expect(try rightKeys(.doer, for: drawn, in: rafAndNasb)
                == [.pronounSlot(.p3fs), .pronounSlot(.p2ms), .pronounSlot(.p2fs)])
        }
        let nasbAndJazm = try Samples.pool(defectivePresent([.nasb, .jazm]))
        for drawn in try tarmi() where drawn.conjugationSpec.mood != .raf {
            #expect(try rightKeys(.mood, for: drawn, in: nasbAndJazm) == [.irabState(.nasb), .irabState(.jazm)])
            #expect(try rightKeys(.doer, for: drawn, in: nasbAndJazm) == [.pronounSlot(.p2fs)])
        }
        for drawn in try tarmina() where drawn.conjugationSpec.mood != .raf {
            #expect(try rightKeys(.mood, for: drawn, in: nasbAndJazm) == [.irabState(.mabni)])
            #expect(try rightKeys(.doer, for: drawn, in: nasbAndJazm) == [.pronounSlot(.p2fp)])
        }
    }

    /// The doer row still makes four: three right for تَرْمِي and one wrong.
    @Test func theDoerRowStillMakesFour() throws {
        let pool = try Samples.pool(defectivePresent([.raf, .nasb, .jazm]))
        let doerRule = try #require(ParseAxisRule.all.first { $0.axis == .doer })
        for drawn in try tarmi() {
            var random = SeededRandomSource(seed: 5)
            let row = doerRule.row(for: drawn, in: pool, using: &random)
            #expect(row.options.count == 4)
            #expect(row.correctKeys.count == 3)
        }
    }

    /// The sheet reads every cell that spells the word, the drawn pronoun's first,
    /// whichever way the card asks the doer.
    @Test func theSheetReadsEveryReading() throws {
        let pool = try Samples.pool(defectivePresent([.raf, .nasb, .jazm]))
        for style in DoerQuestionStyle.allCases {
            for drawn in try tarmina() {
                let readings = try Samples.card(for: drawn, in: pool, style).feedback.readings
                #expect(Set(readings) == [
                    "you (f) throw / will throw", "you (f, 3+) throw / will throw",
                    "you (f, 3+) will not throw", "you (f, 3+) did not throw",
                ], "\(style), from \(String(describing: drawn.conjugationSpec.mood)) \(drawn.slot)")
                #expect(readings.first == (drawn.slot == .p2fs ? "you (f) throw / will throw" : "you (f, 3+) throw / will throw"))
                #expect(readings.count == 4)
            }
            for drawn in try tarmi() {
                let readings = try Samples.card(for: drawn, in: pool, style).feedback.readings
                #expect(Set(readings) == [
                    "she throws / will throw", "you (m) throw / will throw",
                    "you (f) will not throw", "you (f) did not throw",
                ], "\(style), from \(String(describing: drawn.conjugationSpec.mood)) \(drawn.slot)")
                #expect(readings.first == MeaningService.verbMeaning(drawn.conjugationSpec, slot: drawn.slot))
                #expect(readings.count == 4)
            }
        }
    }

    // The iOS simulator has no exit tests, so this runs only under `swift test` on the Mac.
    #if os(macOS)
    /// A word asked about in a pool without the chart it was drawn from is a mistake in the code.
    @Test func aWordFromOutsideThePoolStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let drawn = try SplitDoerSamples.drawn("رمي", .i, .mudari, .malum, .jazm, .p2fs)
            _ = try SplitDoerSamples.pool(SplitDoerSamples.defectivePresent).cells(spelling: drawn)
        }
        #expect(standardError(result).contains("a pool that does not hold the cell it was drawn from"))
    }
    #endif
}
