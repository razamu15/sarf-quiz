// The sheet listing what the student has not covered yet, each with a way to add it.

import SarfCore
import SarfQuiz
import SwiftUI

// FUTURE FIX, empty sheet: it shows one line and offers nothing to add yet. No screen opens it.
/// What the student has not covered yet, of one topic.
///
/// Used by: Practice's closed lines and Home's Add.
struct NotCoveredYetSheet: View {
    let topic: NotCoveredYetTopic
    let coverage: CoverageStore
    let examples: CoverageExamples
    let playableTypes: [VerbType]
    /// Opens the whole list of what is covered.
    let seeWholeList: () -> Void
    /// Takes the sheet down.
    let close: () -> Void

    var body: some View {
        Text("Not covered yet")
            .typeStyle(.headline)
            .foregroundStyle(Midad.ink)
    }
}
