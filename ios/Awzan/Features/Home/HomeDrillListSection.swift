// Home's other two drills, as a quiet list under the one in front.

import SarfQuiz
import SwiftUI

/// The drills not in front, one row each: the name both ways and its line. A
/// tap starts the drill; there is no page for it.
///
/// Used by: the Home screen.
struct HomeDrillListSection: View {
    let drills: [DrillPreset]
    let cannotStart: [DrillPreset: HomeModel.CannotStartReason]
    let start: (DrillPreset) -> Void

    var body: some View {
        ListGroup {
            ForEach(drills, id: \.self) { drill in
                ListRow(drill.term.english, arabic: drill.term.arabic, subtitle: subtitle(of: drill)) {
                    start(drill)
                }
                // CHOICE: a drill that can't start is a row that takes no tap, its
                // reason in place of its line; a list row has no Start to turn off.
                .disabled(cannotStart[drill] != nil)
            }
        }
    }

    /// The row's line: why the drill can't start, or what it holds.
    private func subtitle(of drill: DrillPreset) -> String {
        if let reason = cannotStart[drill] {
            return reason.explanation
        }
        return drill.summary
    }
}
