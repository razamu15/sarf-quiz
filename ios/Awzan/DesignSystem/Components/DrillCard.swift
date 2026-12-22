// The card that starts a drill: its title, one line, a switch between the drills, Start, and a line that leads on.

import SwiftUI

/// A raised card with a title in the serif, one line under it, a segmented switch
/// between a few drills, and a full-width Start for the drill the switch is on.
/// Start is off, with the reason under it, when that drill cannot start. A last line may
/// lead somewhere: `Covering everything ›`.
///
///     DrillCard(title: "Quick practice", description: "Pick a set of verbs, then press Start.",
///               drills: [Segment(.salim, english: "Sound"), …], selection: $drill,
///               startLabel: "Start", startDisabledReason: nil) { … }
///
/// Used by: HomeQuickPracticeSection (Home's Quick practice), the gallery's
/// PracticeHomeBench, and DrillCardTests.
public struct DrillCard<Drill: Hashable>: View {
    private let title: String
    private let description: String
    private let drills: [Segment<Drill>]
    @Binding private var selection: Drill
    private let startLabel: String
    private let startDisabledReason: String?
    private let foot: CardFootLink?
    private let start: () -> Void

    /// - Parameters:
    ///   - title: the card's name: `Quick practice`.
    ///   - description: one line saying what to do.
    ///   - drills: the switch's segments, one per drill.
    ///   - selection: the drill the switch is on, which Start starts.
    ///   - startLabel: the button's label: `Start`.
    ///   - startDisabledReason: why the drill the switch is on cannot start, printed
    ///     under the button, which is then disabled; nil when it can start.
    ///   - foot: a line under Start that leads somewhere; nil draws none.
    // CHOICE: the reason has no default, so a caller says nil.
    public init(
        title: String,
        description: String,
        drills: [Segment<Drill>],
        selection: Binding<Drill>,
        startLabel: String,
        startDisabledReason: String?,
        foot: CardFootLink? = nil,
        start: @escaping () -> Void
    ) {
        self.title = title
        self.description = description
        self.drills = drills
        self._selection = selection
        self.startLabel = startLabel
        self.startDisabledReason = startDisabledReason
        self.foot = foot
        self.start = start
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusLg, style: .continuous)
        VStack(alignment: .leading, spacing: Midad.space2) {
            Text(title.bidiIsolated)
                // CHOICE: `screenTitle` (30/36), the serif at 500; the design sets the
                // card's title at 26/32, which no style holds.
                .typeStyle(.screenTitle)
                .foregroundStyle(Midad.ink)
                .accessibilityAddTraits(.isHeader)
            Text(description.bidiIsolated)
                .typeStyle(.body)
                .foregroundStyle(Midad.inkMuted)
            // CHOICE: the design's own numbers: 4pt more above the switch and 8pt more below.
            // ACCEPTED TRADE-OFF: the switch stops growing at the first accessibility size, where
            // three labels (English over Arabic) still fit a third of the card each; past it a
            // label breaks mid-word.
            SegmentedRow(drills, selection: $selection, size: .large)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.top, Midad.space1)
                .padding(.bottom, Midad.space2)
            Button(startLabel, action: start)
                .buttonStyle(.midadPrimary)
                .disabled(startDisabledReason != nil)
            if let startDisabledReason {
                Hint(startDisabledReason)
            }
            foot
        }
        .padding([.horizontal, .top], Midad.space5)
        // The foot line's own height holds space under its words.
        .padding(.bottom, foot == nil ? Midad.space5 : Midad.space2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Midad.raised, in: shape)
        .overlay(shape.strokeBorder(Midad.line, lineWidth: 1))
        .midadShadow(.raised, in: shape)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Previews

#Preview("DrillCard · ready", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.quickPractice.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("DrillCard · cannot start", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.quickPracticeThatCannotStart.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("DrillCard · Night", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.quickPractice.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("DrillCard · largest text", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.quickPractice.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
