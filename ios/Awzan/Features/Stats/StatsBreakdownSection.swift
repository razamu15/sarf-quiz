// The stats segment's breakdown: a scope control over the four quiz types, and the bars of the one chosen.

import SarfQuiz
import SwiftUI

/// The scope control, one segment per quiz type and no "All", then the chosen
/// quiz type's groups of bars, each under its heading, or a line saying it has no
/// answer yet.
///
///     [Parse | Write | Derived | Meaning]
///     By question   Form 91% · Tense 88% · Doer 74% · Voice 61%
///     By form       I 86% · II 72% · VII 48%
///
/// Used by: StatsSegment.
struct StatsBreakdownSection: View {
    let scopeSegments: [Segment<QuizType>]
    @Binding var scope: QuizType
    /// How many answers are in no quiz type this version knows.
    let scopeUnknownLine: String?
    /// Why no bar is drawn, when the quiz type has no answer.
    let emptyLine: String?
    let groups: [StatsModel.BarGroup]

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            VStack(alignment: .leading, spacing: Midad.space2) {
                SegmentedRow(scopeSegments, selection: $scope)
                Hint(StatsWording.neverMerged)
                Hint(scopeUnknownLine)
            }
            Hint(emptyLine)
            ForEach(groups) { group in
                VStack(alignment: .leading, spacing: Midad.space1) {
                    SectionLabel(group.heading)
                    if !group.bars.isEmpty {
                        AccuracyBarGroup(group.bars)
                    }
                    Hint(group.emptyLine)
                    Hint(group.unknownValueLine)
                }
            }
        }
    }
}
