// The Kinds of verb section of the coverage list: Sound, Doubled, Weak, and Hamzated once it can be drilled.

import SarfQuiz
import SwiftUI

/// The kinds of verb, each a tick. A student on the common verbs sees them first, as already
/// in; they give way to Sound once a whole kind is ticked.
///
/// Used by: StartingPointCoverageList.
struct StartingPointVerbsSection: View {
    let list: CoverageList
    let change: ((inout CoverageList) -> Void) -> Void

    var body: some View {
        TickSection(StartingPointWording.title(of: .kindsOfVerb), selectAll: selectAll, opener: opener,
                    summary: StartingPointWording.summary(of: .kindsOfVerb, in: list),
                    isExpanded: list.openSections.contains(.kindsOfVerb), layout: .list) {
            if list.isOnCommonVerbs {
                TickRow(included: StartingPointWording.commonVerbs, detail: nil,
                        trailing: .note(StartingPointWording.included))
            }
            ForEach(list.families, id: \.self) { family in
                TickRow(family.term.english, detail: StartingPointWording.detail(of: family, in: list),
                        trailing: .arabic(family.term.arabic), isTicked: list.isTicked(family)) {
                    change { $0.toggle(family) }
                }
            }
        }
    }

    private var selectAll: TickSectionSelectAll? {
        switch list.purpose.shape {
        case .firstTables, .nextCharts: nil
        case .everySection:
            TickSectionSelectAll(StartingPointWording.all, isTicked: list.isAllTicked(.kindsOfVerb)) {
                change { $0.toggleAll(.kindsOfVerb) }
            }
        }
    }

    private var opener: TickSectionOpener? {
        switch list.purpose.shape {
        case .firstTables, .nextCharts: nil
        case .everySection:
            .fold(words: StartingPointWording.foldWords) { change { $0.toggleOpen(.kindsOfVerb) } }
        }
    }
}
