// The Forms section of the coverage list: the nine forms two to a line, or one row that opens them.

import SarfCore
import SarfQuiz
import SwiftUI

/// The forms, each with its pattern. On the intermediate list it is one row, `Forms  Form I  ›`,
/// until a tap opens the grid in its place.
///
///     [✓] I   فَعَلَ      [✓] II   فَعَّلَ
///     [✓] III فَاعَلَ     [✓] IV   أَفْعَلَ
///
/// Used by: StartingPointCoverageList.
struct StartingPointFormsSection: View {
    let list: CoverageList
    /// The pattern beside a form; nil draws none.
    let pattern: (VerbForm) -> String?
    let change: ((inout CoverageList) -> Void) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isExpanded: Bool { list.openSections.contains(.forms) }

    var body: some View {
        switch list.purpose.shape {
        case .firstTables:
            EmptyView()
        case .nextCharts where !isExpanded:
            TickSection {
                TickRow(StartingPointWording.title(of: .forms), value: StartingPointWording.formsValue(in: list)) {
                    withAnimation(DisclosureCard<EmptyView>.motion(reduceMotion: reduceMotion)) {
                        change { $0.toggleOpen(.forms) }
                    }
                }
            }
        case .nextCharts:
            section(selectAll: nil)
        case .everySection:
            section(selectAll: TickSectionSelectAll(StartingPointWording.all, isTicked: list.isAllTicked(.forms)) {
                change { $0.toggleAll(.forms) }
            })
        }
    }

    private func section(selectAll: TickSectionSelectAll?) -> some View {
        TickSection(StartingPointWording.title(of: .forms), selectAll: selectAll,
                    opener: .fold(words: StartingPointWording.foldWords) { change { $0.toggleOpen(.forms) } },
                    summary: StartingPointWording.summary(of: .forms, in: list),
                    isExpanded: isExpanded, layout: .twoColumns) {
            ForEach(VerbForm.offeredForms, id: \.self) { form in
                TickRow(form.term.english, detail: nil, trailing: pattern(form).map { .arabic($0) },
                        isTicked: list.isTicked(form)) { change { $0.toggle(form) } }
            }
        }
    }
}
