// A row of segments where exactly one is selected, for choosing between a few
// fixed options (tense, voice, mood).
//
// This replaces `Picker(.segmented)`, which can't disable a single segment (with
// a reason) or show an English and an Arabic label together.
//
// Used by: Tables' tense, voice and mood rows, More's setting rows, and Home's
// Quick practice switch.

import SwiftUI

/// One option in a segmented row.
///
/// If `disabledReason` is set, the segment is disabled and the reason is shown
/// to the user (see `Hint` and `ReasonNote`).
public struct Segment<Value: Hashable>: Identifiable {
    public let value: Value
    public let english: String
    public let arabic: String?
    public let disabledReason: String?
    /// How the segment is drawn while disabled; read only then.
    public let disabledLook: DisabledSegmentLook
    /// What a screen reader says in place of the label, for a label cut short to fit:
    /// `Breakdown` is read as `Break down the word`. Nil reads the label as drawn.
    public let spokenName: String?

    public var id: Value { value }
    public var isEnabled: Bool { disabledReason == nil }

    public init(_ value: Value, english: String, arabic: String? = nil, disabledReason: String? = nil,
                disabledLook: DisabledSegmentLook = .faint, spokenName: String? = nil) {
        self.value = value
        self.english = english
        self.arabic = arabic
        self.disabledReason = disabledReason
        self.disabledLook = disabledLook
        self.spokenName = spokenName
    }

    /// Whether the label is drawn struck through: only while disabled, and only when asked for.
    public var isStruckThrough: Bool {
        switch disabledLook {
        case .faint:         false
        case .struckThrough: !isEnabled
        }
    }
}

/// The three sizes of a segmented row.
///
/// CHOICE: it lives beside SegmentedRow, the one view that reads it, as
/// RootTileSize does. The sizes are the design's own numbers, not rounded to the
/// spacing scale.
///
/// Used by: SegmentedRow; DrillCard (`large`); SegmentedRowSizeTests and SegmentedRowTests.
public enum SegmentedRowSize: CaseIterable, Sendable {
    /// A control the screen is built around: Tables' tense row. Fills the width.
    case regular
    /// A short set of values beside a label, such as a quiz's length. Sized to its
    /// content, never stretched.
    case small
    /// Three labels across a card, each with its Arabic under the English: Home's
    /// Quick practice switch. Fills the width.
    case large

    var segmentHeight: CGFloat {
        switch self {
        case .regular: 38
        case .small: 30
        case .large: 56
        }
    }

    /// Whether a segment's Arabic sits under its English, centred, rather than beside it.
    var stacksArabic: Bool {
        switch self {
        case .regular: false
        case .small: false
        case .large: true
        }
    }

    var segmentSidePadding: CGFloat {
        switch self {
        // CHOICE: a regular segment has the design's 8pt sides, Tables' rows included.
        case .regular: Midad.space2
        case .small: 11
        case .large: Midad.space2
        }
    }

    var segmentRadius: CGFloat {
        switch self {
        case .regular: 8
        case .small: 7
        case .large: 10
        }
    }

    /// The track's inset around the segments.
    var trackPadding: CGFloat {
        switch self {
        case .regular: 3
        case .small: 2
        case .large: 3
        }
    }

    var fillsWidth: Bool {
        switch self {
        case .regular: true
        case .small: false
        case .large: true
        }
    }
}

/// A fixed set of values with one selected. The selection is a `Binding`, since
/// the screen owns the one selected value. The selected segment is raised on its
/// track. A disabled segment never changes the selection; a screen can hear its
/// tap through `onDisabledTap`, to point at the reason.
///
/// FUTURE FIX, Arabic line height: a segment with Arabic is 39pt, not 38, because
/// the font's own line at 19pt is taller than `arabicLabel`'s 30pt line. Laying an
/// Arabic style out at its line height, as CSS does, belongs in TypeStyle.
///
/// Used by: Tables' tense, voice and mood rows; More's setting rows (Study, and the
/// debug page's levers); the Stats | History page's control and the Stats
/// breakdown's scope; DrillCard, for Home's Quick practice switch; the gallery's
/// benches; and
/// SegmentedRowTests.
public struct SegmentedRow<Value: Hashable>: View {
    private let segments: [Segment<Value>]
    @Binding private var selection: Value
    private let size: SegmentedRowSize
    /// Called with a disabled segment's value when it is tapped. Nil leaves the tap unheard.
    private let onDisabledTap: ((Value) -> Void)?

    public init(_ segments: [Segment<Value>], selection: Binding<Value>, size: SegmentedRowSize = .regular,
                onDisabledTap: ((Value) -> Void)? = nil) {
        self.segments = segments
        self._selection = selection
        self.size = size
        self.onDisabledTap = onDisabledTap
    }

    public var body: some View {
        HStack(spacing: 2) {
            ForEach(segments) { segment in
                let isSelected = segment.value == selection
                let shape = RoundedRectangle(cornerRadius: size.segmentRadius, style: .continuous)
                Button { selection = segment.value } label: {
                    label(of: segment)
                    .padding(.horizontal, size.segmentSidePadding)
                    .frame(maxWidth: size.fillsWidth ? .infinity : nil)
                    .frame(minHeight: size.segmentHeight)
                    .background(isSelected ? Midad.raised : .clear, in: shape)
                    .foregroundStyle(foreground(for: segment))
                    .overlay {
                        if isSelected { shape.strokeBorder(Midad.lineStrong, lineWidth: 1) }
                    }
                    .midadShadow(isSelected ? .raised : nil, in: shape)
                    // CHOICE: the whole segment takes the tap, not only its text.
                    .contentShape(shape)
                }
                .buttonStyle(.plain)
                .disabled(!segment.isEnabled)
                .spokenAs(segment.spokenName)
                .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
                .accessibilityHint(segment.disabledReason ?? "")
                .overlay {
                    // Laid over the disabled button, outside it, so the tap is heard.
                    // A screen reader still meets the button, dimmed, with its reason.
                    if !segment.isEnabled, let onDisabledTap {
                        Color.clear
                            .contentShape(shape)
                            .onTapGesture { onDisabledTap(segment.value) }
                            .accessibilityHidden(true)
                    }
                }
            }
        }
        .padding(size.trackPadding)
        // A background rather than a clip, so the selected segment's shadow shows.
        .background(Midad.fill, in: RoundedRectangle(cornerRadius: Midad.radiusSm, style: .continuous))
        // Segments always run left to right (past, present, command).
        .environment(\.layoutDirection, .leftToRight)
    }

    /// The segment's English, with its Arabic beside it, or under it, centred, at the
    /// large size.
    ///
    /// Used by: body.
    private func label(of segment: Segment<Value>) -> some View {
        let layout = size.stacksArabic ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 6))
        return layout {
            Text(segment.english.bidiIsolated)
                // CHOICE: `label` (13/600) at every size. The design sets a
                // small segment at 14pt, which no type style holds.
                .typeStyle(.label)
                .strikethrough(segment.isStruckThrough)
            if let arabic = segment.arabic {
                Text(arabic.bidiIsolated)
                    .typeStyle(.arabicLabel)
                    .strikethrough(segment.isStruckThrough)
            }
        }
        .multilineTextAlignment(.center)
    }

    private func foreground(for segment: Segment<Value>) -> Color {
        if !segment.isEnabled { return Midad.inkFaint }
        return segment.value == selection ? Midad.ink : Midad.inkMuted
    }
}

private extension View {
    /// A screen reader's name for the view, when it has one; otherwise the view as drawn.
    ///
    /// Used by: SegmentedRow, for a segment with a spoken name.
    @ViewBuilder func spokenAs(_ name: String?) -> some View {
        if let name {
            accessibilityLabel(name)
        } else {
            self
        }
    }
}

// MARK: - Previews

#Preview("Segmented · tense and a struck-through voice", traits: .sizeThatFitsLayout) {
    @Previewable @State var tense = "madi"
    @Previewable @State var voice = "malum"
    VStack(alignment: .leading, spacing: Midad.space4) {
        SegmentedRow([
            Segment("madi", english: "Past", arabic: "مَاضٍ"),
            Segment("mudari", english: "Present", arabic: "مُضَارِع"),
            Segment("amr", english: "Command", arabic: "أَمْر"),
        ], selection: $tense)

        VStack(alignment: .leading, spacing: Midad.space1) {
            SegmentedRow([
                Segment("malum", english: "Active", arabic: "مَعْرُوف"),
                Segment("majhul", english: "Passive", arabic: "مَجْهُول",
                        disabledReason: "خَرَجَ has no majhūl. It is intransitive.", disabledLook: .struckThrough),
            ], selection: $voice)
            ReasonNote("خَرَجَ has no majhūl. It is intransitive.", pulses: 0)
        }
    }
    .padding(Midad.space4)
    .background(Midad.ground)
}

@MainActor private func smallSegmentedSample(_ length: Binding<String>) -> some View {
    // A quiz's length, beside its label.
    HStack {
        SectionLabel("How many").fixedSize()
        Spacer()
        SegmentedRow([
            Segment("5", english: "5"),
            Segment("10", english: "10"),
            Segment("20", english: "20"),
            Segment("endless", english: "∞"),
        ], selection: length, size: .small)
    }
    .frame(width: 340)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("Segmented · small", traits: .sizeThatFitsLayout) {
    @Previewable @State var length = "10"
    smallSegmentedSample($length)
}

#Preview("Segmented · small, Night", traits: .sizeThatFitsLayout) {
    @Previewable @State var length = "10"
    smallSegmentedSample($length).preferredColorScheme(.dark)
}

#Preview("Segmented · small, largest text", traits: .sizeThatFitsLayout) {
    @Previewable @State var length = "10"
    smallSegmentedSample($length).environment(\.dynamicTypeSize, .accessibility5)
}
