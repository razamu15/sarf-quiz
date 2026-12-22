// Home's Quick practice: a switch between the three drills, and Start.

import SarfQuiz
import SwiftUI

/// The Quick practice card: its title and line, a switch of the three drills by
/// their short names with the Arabic under each, and Start for the drill the switch is on. Start is off, with
/// the reason under it, when that drill can't start. A student who has covered everything
/// also has a line that opens the list of it.
///
/// Used by: the Home screen.
struct HomeQuickPracticeSection: View {
    @Binding var drill: DrillPreset
    /// Why the drill the switch is on can't start; nil when it can.
    let cannotStart: HomeModel.CannotStartReason?
    /// Opens the list of what is covered, for a student who has covered everything; nil for
    /// one who was never asked, who has no line.
    let openCoverageList: (() -> Void)?
    let start: () -> Void

    var body: some View {
        DrillCard(title: HomeWording.quickPracticeTitle, description: HomeWording.quickPracticeLine,
                  drills: Self.segments, selection: $drill,
                  startLabel: HomeWording.start, startDisabledReason: cannotStart?.explanation,
                  foot: openCoverageList.map { CardFootLink(HomeWording.coveringEverythingLine, open: $0) },
                  start: start)
    }

    /// One segment per drill, in the drills' order: its short name and its Arabic
    /// drawn, its full name read out.
    ///
    ///     salim   Sound   سَالِم   read as Sound verbs
    ///
    /// Used by: body; HomeWordingTests.
    static var segments: [Segment<DrillPreset>] {
        DrillPreset.allCases.map { Segment($0, english: $0.shortLabel, arabic: $0.term.arabic, spokenName: $0.term.english) }
    }
}
