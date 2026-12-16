// Home's Quick practice: a switch between the three drills, and Start.

import SarfQuiz
import SwiftUI

/// The Quick practice card: its title and line, a switch of the three drills by
/// their short names with the Arabic under each, and Start for the drill the switch is on. Start is off, with
/// the reason under it, when that drill can't start.
///
/// Used by: the Home screen.
struct HomeQuickPracticeSection: View {
    @Binding var drill: DrillPreset
    /// Why the drill the switch is on can't start; nil when it can.
    let cannotStart: HomeModel.CannotStartReason?
    let start: () -> Void

    var body: some View {
        DrillCard(title: HomeWording.quickPracticeTitle, description: HomeWording.quickPracticeLine,
                  drills: Self.segments, selection: $drill,
                  startLabel: HomeWording.start, startDisabledReason: cannotStart?.explanation, start: start)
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
