// Which label columns each labelling asks of the paradigm grid, on which side, in which order.

import Testing
@testable import Awzan

struct ParadigmGridLabelColumnsTests {
    private func columns(_ personLabels: ParadigmGridLabelling.PersonLabels,
                         _ genderMark: ParadigmGridLabelling.GenderMark) -> ParadigmGridLabelColumns {
        ParadigmGridLabelColumns(ParadigmGridLabelling(personLabels: personLabels, language: .arabicOverEnglish, genderMark: genderMark))
    }

    /// Labels on the right: the person labels outermost, the m / f beside the words.
    @Test func labelsOnTheRightAreBeforeTheWords() {
        let right = columns(.right, .text)
        #expect(right.side == .right)
        #expect(right.columnsBeforeWords == [.personLabels, .genderMarks])
        #expect(right.columnsAfterWords.isEmpty)
    }

    /// Labels on the left: the m / f beside the words, the person labels outermost.
    @Test func labelsOnTheLeftAreAfterTheWords() {
        let left = columns(.left, .text)
        #expect(left.side == .left)
        #expect(left.columnsBeforeWords.isEmpty)
        #expect(left.columnsAfterWords == [.genderMarks, .personLabels])
    }

    /// Only the m / f setting makes a column; colour, stripe and none need none.
    @Test func onlyTheTextMarkMakesAGenderColumn() {
        for mark in [ParadigmGridLabelling.GenderMark.colour, .stripe, .none] {
            #expect(columns(.right, mark).columnsBeforeWords == [.personLabels])
            #expect(columns(.left, mark).columnsAfterWords == [.personLabels])
        }
    }

    /// With the person labels off, the m / f column stays, on the right.
    @Test func withLabelsOffTheMarksStandOnTheRight() {
        let off = columns(.off, .text)
        #expect(off.side == .right)
        #expect(off.columnsBeforeWords == [.genderMarks])
        #expect(off.columnsAfterWords.isEmpty)
    }

    /// Labels off and no m / f: no column, and a stripe still goes on the right.
    @Test func withLabelsOffAndNoMarksThereIsNoColumn() {
        for mark in [ParadigmGridLabelling.GenderMark.colour, .stripe, .none] {
            let off = columns(.off, mark)
            #expect(off.side == .right)
            #expect(off.columnsBeforeWords.isEmpty)
            #expect(off.columnsAfterWords.isEmpty)
        }
    }

    /// Both columns together take about 80pt, which the words give up.
    @Test func theColumnsHaveTheirWidths() {
        #expect(ParadigmGridLabelColumns.width(of: .personLabels) == 56)
        #expect(ParadigmGridLabelColumns.width(of: .genderMarks) == 24)
    }
}
