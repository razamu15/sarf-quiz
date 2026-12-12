// The pop-up behind Practice's ? button: the kinds the setup asks and each kind it does not ask.

import SarfCore
import SarfQuiz
import SwiftUI

// CHOICE: a system sheet with one detent as tall as its content, as the Arabic keyboard
// sheet is a system sheet, so it is a short bottom sheet the student can drag down. Its
// content scrolls once it is taller than the screen allows, as at the largest text sizes.
/// What the draft asks, from the last count that landed. It shows no count.
///
///     This setup asks                                   Done
///     ASKED       ✓ Form   ✓ Tense   ✓ Pronoun
///     NOT ASKED   Iʿrāb · muḍāriʿ always marfūʿ   Voice · always maʿrūf
///
///     This setup asks                                   Done
///     Nothing — widen the selection
///
/// Used by: PracticeScreen, as the sheet its ? button opens; the previews below.
struct PracticeSetupAsksSheet: View {
    let counted: CountedSetup
    /// The word on the doer's row, from the setting.
    let doerRowName: DoerRowName
    /// Takes the sheet down: the screen's.
    let close: () -> Void

    /// The content's height, which the sheet's one detent follows.
    @State private var contentHeight: CGFloat = Self.heightBeforeMeasuring
    /// The room under the content that the home indicator takes.
    @State private var bottomInset: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Midad.space4) {
                HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                    Text(PracticeSetupAsksWording.heading)
                        .typeStyle(.headline)
                        .foregroundStyle(Midad.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: Midad.space2)
                    Button(PracticeSetupAsksWording.done, action: close)
                        .buttonStyle(.midadQuiet)
                }
                Self.block(counted, doerRowName: doerRowName)
            }
            .padding(.horizontal, Midad.space5)
            .padding(.top, Midad.space5)
            .padding(.bottom, Midad.space5)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.bottom } action: { bottomInset = $0 }
        .presentationDetents([.height(contentHeight + bottomInset)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Midad.raised)
        // The path reads left to right whatever the phone's language, as the rows do.
        .environment(\.layoutDirection, .leftToRight)
    }

    /// A height to open at before the content has been measured, so the sheet never opens flat.
    private static let heightBeforeMeasuring: CGFloat = 220

    /// The rows for a count.
    ///
    /// Used by: the body; PracticeSetupAsksSheetTests.
    static func block(_ counted: CountedSetup, doerRowName: DoerRowName) -> SetupAsksBlock {
        SetupAsksBlock(
            askedLabel: PracticeSetupAsksWording.askedLabel, notAskedLabel: PracticeSetupAsksWording.notAskedLabel,
            rows: rows(counted, doerRowName: doerRowName), nothingLine: PracticeWording.widenTheSelection)
    }

    // CHOICE: reads whether the count is empty, not whether a kind is live: Write the
    // word with no tense ticked has a live kind and no word to write.
    /// The rows: each live kind by the glossary's label, in the rules' order, then
    /// each kind not asked with what it always is. A setup that gives no question has
    /// no rows.
    ///
    ///     first open   asked Form, Tense, Pronoun
    ///                  not asked Iʿrāb · muḍāriʿ always marfūʿ, Voice · always maʿrūf
    ///
    /// Used by: block(_:doerRowName:); PracticeSetupAsksSheetTests.
    static func rows(_ counted: CountedSetup, doerRowName: DoerRowName) -> SetupAsksBlock.Rows {
        guard !counted.isEmpty else { return .nothing }
        return .asking(
            asked: counted.relevance.liveCategories.map { $0.label(doerRowName: doerRowName) },
            notAsked: counted.notAskedKinds.map { chip($0, doerRowName: doerRowName) })
    }

    /// A kind not asked: its label, and what it always is or its rule's reason.
    ///
    /// Used by: rows(_:).
    private static func chip(_ kind: NotAskedKind, doerRowName: DoerRowName) -> SetupAsksBlock.NotAskedChip {
        switch kind.retiredRule.reason {
        case .fewerThanTwoAnswers(let reason):
            return SetupAsksBlock.NotAskedChip(
                label: kind.retiredRule.judgementCategory.label(doerRowName: doerRowName),
                detail: PracticeSetupAsksWording.detail(of: kind.answer, reason: reason))
        case .noWordFitsEveryRow:
            // CHOICE: a stop. Only a quiz run drops a row, and the count drops none.
            preconditionFailure("Practice's count drops no row, so none can be retired for the session")
        }
    }
}

#if DEBUG
#Preview("PracticeSetupAsksSheet · first open, Paper", traits: .sizeThatFitsLayout) {
    PracticeSetupAsksSheet(counted: PracticeModel.preview().counted!, doerRowName: .pronoun, close: {})
        .frame(width: 390, height: 260)
        .background(Midad.raised)
}

#Preview("PracticeSetupAsksSheet · the māḍī alone, Night", traits: .sizeThatFitsLayout) {
    PracticeSetupAsksSheet(
        counted: PracticeModel.preview { draft, _ in draft.toggle(Tense.mudari) }.counted!,
        doerRowName: .pronoun, close: {})
        .frame(width: 390, height: 260)
        .background(Midad.raised)
        .preferredColorScheme(.dark)
}

#Preview("PracticeSetupAsksSheet · nothing asked", traits: .sizeThatFitsLayout) {
    PracticeSetupAsksSheet(
        counted: PracticeModel.preview { draft, _ in
            draft.toggle(Tense.madi)
            draft.toggle(Tense.mudari)
        }.counted!,
        doerRowName: .pronoun, close: {})
        .frame(width: 390, height: 200)
        .background(Midad.raised)
}
#endif
