// The gallery's pages for the sheet of what is not covered yet, each opening the real sheet on one coverage.

import SarfCore
import SarfQuiz
import SwiftUI

/// The sheet on the app's own verbs, for a beginner, an intermediate student and one with
/// nothing left, each page again in Night.
///
/// Used by: DesignSystemGallery; NotCoveredYetSheetBenchTests.
@MainActor
enum NotCoveredYetSheetBench {
    static let benches: [GalleryBench] =
        pages("not-covered-tables", "tables, beginner", .tables, .beginner)
        + pages("not-covered-tables-unfolded", "tables, unfolded", .tables, .beginner, isUnfolded: true)
        + pages("not-covered-verbs", "verbs, beginner", .verbs, .beginner)
        + pages("not-covered-verbs-unfolded", "verbs, unfolded", .verbs, .beginner, isUnfolded: true)
        + pages("not-covered-verbs-intermediate", "verbs, intermediate", .verbs, .intermediate)
        + pages("not-covered-nothing-left", "nothing left", .tables, .advanced)
        + pages("not-covered-largest-text", "largest text", .tables, .beginner, textSize: .accessibility5)

    private static func pages(_ id: String, _ title: String, _ topic: NotCoveredYetTopic, _ level: StudentLevel,
                              isUnfolded: Bool = false, textSize: DynamicTypeSize = .large) -> [GalleryBench] {
        [(id, title, ColorScheme?.none), ("\(id)-night", "\(title), Night", .dark)].map { id, title, appearance in
            GalleryBench(id: id, title: "Not covered yet · \(title)") {
                Page(id: id, topic: topic, level: level, isUnfolded: isUnfolded, textSize: textSize,
                     appearance: appearance)
            }
        }
    }

    /// A button that opens the sheet. The page shown alone opens it by itself, for a screenshot.
    private struct Page: View {
        let id: String
        let topic: NotCoveredYetTopic
        let level: StudentLevel
        let isUnfolded: Bool
        let textSize: DynamicTypeSize
        /// Nil follows the simulator's.
        let appearance: ColorScheme?

        @State private var store = CoverageStore(storage: CoverageStorageInMemory())
        @State private var isOpen = false
        @State private var opensWholeList = false

        var body: some View {
            Button("Open the sheet") { open() }
                .buttonStyle(.midadSecondary)
                .sheet(isPresented: $isOpen) {
                    NotCoveredYetSheet(topic: topic, coverage: store, examples: AppVerbs.examples,
                                       playableTypes: AppVerbs.playableTypes, seeWholeList: { opensWholeList = true },
                                       close: { isOpen = false }, isUnfolded: isUnfolded)
                        .dynamicTypeSize(textSize)
                        .preferredColorScheme(appearance)
                }
                .alert("The whole list opens here", isPresented: $opensWholeList) {}
                .onAppear {
                    if ProcessInfo.processInfo.environment["AWZAN_GALLERY"] == id { open() }
                }
        }

        private func open() {
            store.set(.startingPoint(for: level))
            isOpen = true
        }
    }

    /// The app's verbs, loaded the first time a page opens its sheet.
    @MainActor private enum AppVerbs {
        static let lexicon = try! LexiconService.load(.importedLexicon)
        static let conjugation = try! ConjugationService.load(for: .importedLexicon)
        static let examples = CoverageExamples.make(lexicon: lexicon, conjugation: conjugation)
        /// As the app ships: mahmūz and lafīf held back.
        static let playableTypes = lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false),
                                                          conjugation: conjugation)
    }
}
