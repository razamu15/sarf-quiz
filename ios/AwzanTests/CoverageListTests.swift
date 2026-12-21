// The coverage list's rows to a coverage and back: each level's list, the rows that fold two tables, the fixed rows, the All ticks, and when its button is held back.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

struct CoverageListTests {
    /// What can be drilled today: every type but mahmūz and lafīf.
    private let playable: [VerbType] = [.salim, .mudaaf, .mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa]

    private func list(_ level: StudentLevel) -> CoverageList {
        CoverageList(startingAt: level, playableTypes: playable)
    }

    private func tickedCharts(_ list: CoverageList) -> [CoverageListChart] {
        CoverageListChart.allCases.filter { list.isTicked($0) }
    }

    @Test(arguments: StudentLevel.allCases)
    func anUntouchedListIsTheStartingPoint(level: StudentLevel) {
        let list = list(level)
        #expect(list.coverage == .startingPoint(for: level))
        #expect(list.purpose == .startingPoint(level))
        #expect(list.gap == nil)
    }

    @Test func eachLevelHasItsShape() {
        #expect(list(.beginner).purpose.shape == .firstTables)
        #expect(list(.intermediate).purpose.shape == .nextCharts)
        #expect(list(.advanced).purpose.shape == .everySection)
        #expect(CoverageListPurpose.savedCoverage.shape == .everySection)
        #expect(list(.intermediate).openSections == [.charts, .kindsOfVerb])
        #expect(list(.advanced).openSections == [.kindsOfVerb, .forms])
    }

    /// Every table but the derived nouns has one row, and only one.
    @Test func theRowsFoldTheTables() {
        let tables = CoverageListChart.allCases.flatMap(\.tables)
        #expect(tables == [.past, .present, .mansubAndMajzum, .command, .passivePast, .passivePresent])
        #expect(CoverageListChart.allCases.allSatisfy { $0.tables.contains($0.exampleTable) })
    }

    @Test func theBeginnerTicksThePresent() {
        var list = list(.beginner)
        list.toggle(CoveredTable.present)
        #expect(list.coverage == Coverage(tables: [.past, .present], verbs: .commonVerbs, forms: [.i]))
        list.toggle(CoveredTable.present)
        #expect(list.coverage == .startingPoint(for: .beginner))
    }

    @Test func theIntermediateTicksThePassiveAndTheWeakVerbs() {
        var list = list(.intermediate)
        #expect(tickedCharts(list) == [.past, .present])
        list.toggle(CoverageListChart.passive)
        #expect(list.coverage.tables == [.past, .present, .mansubAndMajzum, .passivePast, .passivePresent])
        #expect(list.families == [.sound, .doubled, .weak])
        #expect(list.families.map { list.isTicked($0) } == [true, true, false])
        list.toggle(VerbTypeFamily.weak)
        #expect(list.isAllTicked(.kindsOfVerb))
        list.toggle(VerbTypeFamily.weak)
        list.toggle(CoverageListChart.passive)
        #expect(list.coverage == .startingPoint(for: .intermediate))
    }

    /// The past and the present are fixed on the intermediate list alone.
    @Test func aFixedRowDoesNotChange() {
        var intermediate = list(.intermediate)
        intermediate.toggle(CoverageListChart.past)
        intermediate.toggle(CoverageListChart.present)
        #expect(intermediate.coverage == .startingPoint(for: .intermediate))
        var advanced = list(.advanced)
        advanced.toggle(CoverageListChart.present)
        #expect(tickedCharts(advanced) == [.past, .command, .passive])
        #expect(!advanced.coverage.tables.contains(.mansubAndMajzum))
    }

    /// All unticks a section that is all ticked, and ticks the rest of one that is not. The
    /// derived nouns and the types held back have no row, and stay.
    @Test func allTicksAndUnticksASection() {
        var list = list(.advanced)
        for section in CoverageListSection.allCases {
            #expect(list.isAllTicked(section))
            list.toggleAll(section)
            #expect(!list.isAllTicked(section))
        }
        #expect(list.coverage.tables == [.derivedNouns])
        #expect(list.coverage.forms.isEmpty)
        #expect(list.coverage.verbs == .verbTypes([.mahmuz]))
        list.toggle(CoverageListChart.command)
        for section in CoverageListSection.allCases { list.toggleAll(section) }
        #expect(list.coverage == .startingPoint(for: .advanced))
    }

    /// A row half covered is not ticked; a tap covers the rest of it.
    @Test func aRowCoveredInPartIsTickedWhole() {
        var list = CoverageList(changing: Coverage(tables: [.past, .present], verbs: .verbTypes([.salim, .ajwafWaw, .ajwafYa]),
                                                   forms: [.i]), playableTypes: playable)
        #expect(!list.isTicked(CoverageListChart.present))
        #expect(!list.isTicked(VerbTypeFamily.weak))
        #expect(list.groupsCoveredInPart(of: .weak) == [.ajwaf])
        list.toggle(CoverageListChart.present)
        list.toggle(VerbTypeFamily.weak)
        #expect(list.coverage.tables == [.past, .present, .mansubAndMajzum])
        #expect(list.isTicked(VerbTypeFamily.weak))
        #expect(list.groupsCoveredInPart(of: .weak).isEmpty)
    }

    /// The saved list keeps what it has no row for.
    @Test func whatHasNoRowIsKept() {
        let saved = Coverage(tables: [.past, .derivedNouns], verbs: .verbTypes([.salim, .mahmuz]), forms: [.i])
        var list = CoverageList(changing: saved, playableTypes: playable)
        #expect(!list.families.contains(.hamzated))
        list.toggle(CoverageListChart.command)
        list.toggle(VerbTypeFamily.sound)
        list.toggle(VerbTypeFamily.doubled)
        #expect(list.coverage == Coverage(tables: [.past, .command, .derivedNouns], verbs: .verbTypes([.mudaaf, .mahmuz]),
                                          forms: [.i]))
    }

    /// On the common verbs, Sound ticked and unticked again goes back to them.
    @Test func untickingEveryKindGoesBackToTheCommonVerbs() {
        var list = CoverageList(changing: .startingPoint(for: .beginner), playableTypes: playable)
        #expect(list.isOnCommonVerbs)
        list.toggle(VerbTypeFamily.sound)
        #expect(list.coverage.verbs == .verbTypes([.salim]))
        list.toggle(VerbTypeFamily.sound)
        #expect(list.coverage == .startingPoint(for: .beginner))
        // With Form II ticked too there are no common verbs to go back to.
        list.toggle(VerbForm.ii)
        list.toggle(VerbTypeFamily.sound)
        #expect(list.coverage.verbs == .verbTypes([]))
        #expect(list.gap == .kindOfVerb)
    }

    /// The button waits for a chart, a kind of verb and a form.
    @Test func aListThatAsksNothingHasAGap() {
        var beginner = list(.beginner)
        beginner.toggle(CoveredTable.past)
        #expect(beginner.gap == .chart)

        var verbs = list(.intermediate)
        verbs.toggle(VerbTypeFamily.sound)
        #expect(verbs.gap == nil)
        verbs.toggle(VerbTypeFamily.doubled)
        #expect(verbs.gap == .kindOfVerb)

        var forms = list(.intermediate)
        forms.toggle(VerbForm.i)
        #expect(forms.gap == .form)
        forms.toggle(VerbForm.x)
        #expect(forms.gap == nil)
    }

    @Test func aSectionOpensAndFolds() {
        var list = list(.advanced)
        list.toggleOpen(.charts)
        list.toggleOpen(.forms)
        #expect(list.openSections == [.charts, .kindsOfVerb])
        #expect(list.coverage == .startingPoint(for: .advanced))
    }
}
