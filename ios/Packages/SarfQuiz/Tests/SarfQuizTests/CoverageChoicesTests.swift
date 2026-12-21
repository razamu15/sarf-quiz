// The quiz choices a coverage offers, table by table, and Home's quick practice on them.

import SarfCore
import Testing
@testable import SarfQuiz

private let playable: [VerbType] = [.salim, .mudaaf, .mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa]

/// The choices of these tables on sound Form I verbs.
///
/// Used by: the tests below.
private func choices(_ tables: Set<CoveredTable>) -> CoveredChoices {
    Coverage(tables: tables, verbs: .verbTypes([.salim]), forms: [.i]).choices
}

@Suite("Coverage choices")
struct CoverageChoicesTests {
    /// Each table alone gives its own charts and no other.
    @Test(arguments: [
        (CoveredTable.past, [Tense.madi], [Voice.malum], [Mood]()),
        (.present, [.mudari], [.malum], [.raf]),
        (.mansubAndMajzum, [.mudari], [.malum], [.nasb, .jazm]),
        (.command, [.amr], [], []),
        (.passivePast, [.madi], [.majhul], []),
        (.passivePresent, [.mudari], [.majhul], [.raf]),
        (.derivedNouns, [], [], []),
    ])
    func whatEachTableAdds(table: CoveredTable, tenses: [Tense], voices: [Voice], moods: [Mood]) {
        let choices = choices([table])
        #expect(choices.tenses == Set(tenses))
        #expect(choices.voices == Set(voices))
        #expect(choices.moods == Set(moods))
        #expect(choices.offersDerivedNouns == (table == .derivedNouns))
    }

    /// The charts a table's own choices make are that table's, so a table alone asks nothing else.
    @Test func aTableAloneAsksOnlyItself() {
        func charts(_ table: CoveredTable) -> [String] {
            Coverage(tables: [table], verbs: .verbTypes([.salim]), forms: [.i]).quickPracticePlan(playableTypes: playable)
                .charts.map { [$0.tense.rawValue, $0.voice.rawValue, $0.mood?.rawValue].compactMap { $0 }.joined(separator: " ") }
        }
        #expect(charts(.past) == ["madi malum"])
        #expect(charts(.present) == ["mudari malum raf"])
        #expect(charts(.mansubAndMajzum) == ["mudari malum nasb", "mudari malum jazm"])
        #expect(charts(.command) == ["amr malum"])
        #expect(charts(.passivePast) == ["madi majhul"])
        #expect(charts(.passivePresent) == ["mudari majhul raf"])
        #expect(charts(.derivedNouns) == [])
    }

    /// The accepted trade-off: the past passive beside the present offers the present passive too.
    @Test func tablesTogetherAreACrossProduct() {
        let both = choices([.present, .passivePast])
        #expect(both.tenses == [.madi, .mudari])
        #expect(both.voices == [.malum, .majhul])
        #expect(both.moods == [.raf])
    }

    @Test func theCommonVerbsAreSoundVerbsInTheirOwnRange() {
        let common = Coverage.startingPoint(for: .beginner).choices
        #expect(common.verbTypes == [.salim])
        #expect(common.verbRange == .commonVerbs)
        #expect(choices([.past]).verbRange == .everyVerb)
    }

    @Test func homesQuickPracticeForABeginner() {
        #expect(Coverage.startingPoint(for: .beginner).quickPracticePlan(playableTypes: playable) == QuizPlan(
            quizType: .identify, tenses: [.madi], voices: [.malum], moods: [], forms: [.i], verbTypes: [.salim],
            derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(5), verbRange: .commonVerbs))
    }

    /// A type held back is covered but not played.
    @Test func homesQuickPracticeHoldsOnlyPlayableTypes() {
        let plan = Coverage.startingPoint(for: .advanced).quickPracticePlan(playableTypes: playable)
        #expect(plan.verbTypes == Set(playable))
        #expect(plan.charts == ChartShape.all)
        #expect(plan.verbRange == .everyVerb)
    }
}

@Suite("Verb type families")
struct VerbTypeFamilyTests {
    /// Every group is in one family, so none is missed and none is counted twice.
    @Test func everyGroupIsInOneFamily() {
        let groups = VerbTypeFamily.allCases.flatMap(\.groups)
        #expect(groups == [.salim, .mudaaf, .mithal, .ajwaf, .naqis, .lafif, .mahmuz])
        #expect(groups.count == VerbTypeGroup.allCases.count)
    }

    @Test func aFamilyWithNothingPlayableIsNotOffered() {
        #expect(VerbTypeFamily.offered(playableTypes: playable) == [.sound, .doubled, .weak])
        #expect(VerbTypeFamily.offered(playableTypes: playable + [.mahmuz]) == [.sound, .doubled, .weak, .hamzated])
        #expect(VerbTypeFamily.offered(playableTypes: [.salim]) == [.sound])
    }
}
