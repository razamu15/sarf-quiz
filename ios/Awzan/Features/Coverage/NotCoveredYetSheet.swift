// The sheet listing what the student has not covered yet, each with a way to add it.

import SarfCore
import SarfQuiz
import SwiftUI

// CHOICE: a system sheet as tall as its content, as Practice's setup pop-up is. Its content
// scrolls once it is taller than the screen allows.
/// What the student has not covered yet, of one topic: the next one, and a row that unfolds
/// the others. Add covers one at once and leaves the sheet open for more.
///
///     Not covered yet · tables                  Done
///     Add one when you’ve been taught it. …
///     [ The present   muḍāriʿ مُضَارِع     Add ]
///     [ 5 more tables                        ⌄ ]
///     See the whole list
///
/// Used by: Practice's closed lines and Home's Add; NotCoveredYetSheetBench.
struct NotCoveredYetSheet: View {
    let topic: NotCoveredYetTopic
    /// Must hold a coverage: a student who was never asked is not shown this sheet.
    let coverage: CoverageStore
    let examples: CoverageExamples
    let playableTypes: [VerbType]
    /// Opens the whole list of what is covered. Called once the sheet is down.
    let seeWholeList: () -> Void
    /// Takes the sheet down.
    let close: () -> Void
    /// Whether the cards after the first show. Only the gallery sets it.
    @State var isUnfolded = false

    /// Whether the sheet is going down to make way for the whole list.
    @State private var leavesForWholeList = false
    /// When an Add was last taken; nil until one is.
    @State private var lastAdd: ContinuousClock.Instant?
    /// The content's height, which the sheet's one detent follows.
    @State private var contentHeight: CGFloat = Self.heightBeforeMeasuring
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// A height to open at before the content has been measured, so the sheet never opens flat.
    private static let heightBeforeMeasuring: CGFloat = 340

    private var model: NotCoveredYetModel {
        NotCoveredYetModel(topic: topic, store: coverage, playableTypes: playableTypes)
    }

    private var motion: Animation? { DisclosureCard<EmptyView>.motion(reduceMotion: reduceMotion) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Midad.space4) {
                heading
                if let next = model.next {
                    card(next)
                    let rest = model.rest
                    if !rest.isEmpty {
                        NotCoveredYetRestRow(rest: rest, isUnfolded: isUnfolded) {
                            withAnimation(motion) { isUnfolded.toggle() }
                        }
                        if isUnfolded {
                            ForEach(rest, content: card)
                        }
                    }
                }
                Button(NotCoveredYetWording.seeWholeList) {
                    leavesForWholeList = true
                    close()
                }
                .buttonStyle(.midadLink)
                .frame(maxWidth: .infinity)
            }
            .padding(Midad.space5)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents([.height(contentHeight)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Midad.raised)
        .environment(\.layoutDirection, .leftToRight)
        // The whole list covers the tabs, not this sheet, so it waits until the sheet has gone.
        .onDisappear { if leavesForWholeList { seeWholeList() } }
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                Text(NotCoveredYetWording.title(topic))
                    .typeStyle(.headline)
                    .foregroundStyle(Midad.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: Midad.space2)
                Button(NotCoveredYetWording.done, action: close)
                    .buttonStyle(.midadQuiet)
            }
            Text(model.next == nil ? NotCoveredYetWording.nothingLeft(topic) : NotCoveredYetWording.line)
                .typeStyle(.body)
                .foregroundStyle(Midad.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func card(_ item: NotCoveredYetItem) -> some View {
        NotCoveredYetCard(item: item, examples: examples) {
            let now = ContinuousClock.now
            guard NotCoveredYetModel.takesAdd(at: now, after: lastAdd) else { return }
            lastAdd = now
            withAnimation(motion) { model.add(item) }
            AccessibilityNotification.Announcement(NotCoveredYetWording.added(item)).post()
        }
        .id(item)
        .transition(.opacity)
    }
}
