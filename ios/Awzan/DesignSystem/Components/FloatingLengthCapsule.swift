// The quiz lengths as round segments in one raised capsule, for the floating Start row.

import SwiftUI

/// A few lengths in a raised capsule with a hairline, one chosen: `( 5 | 15 | ∞ )`.
/// Each segment is round and at least a tap target wide and high, so the capsule is
/// as tall as Start beside it.
///
/// CHOICE: its own control, not a small SegmentedRow in a capsule, because a small
/// segment is 30pt high, under the 44pt tap target a floating control needs.
///
/// Used by: FloatingStartRow.
struct FloatingLengthCapsule<Value: Hashable>: View {
    private let segments: [Segment<Value>]
    @Binding private var selection: Value
    private let height: CGFloat

    /// - Parameter height: the capsule's height, Start's, so the row lines up.
    init(_ segments: [Segment<Value>], selection: Binding<Value>, height: CGFloat) {
        self.segments = segments
        self._selection = selection
        self.height = height
    }

    var body: some View {
        // The capsule's inset around the segments, so a segment is the tap target high.
        let inset = (height - Midad.tapTarget) / 2
        HStack(spacing: 2) {
            ForEach(segments) { segment in
                let isSelected = segment.value == selection
                Button { selection = segment.value } label: {
                    Text(segment.english.bidiIsolated)
                        .typeStyle(.body)
                        .padding(.horizontal, Midad.space2)
                        .frame(minWidth: Midad.tapTarget, minHeight: Midad.tapTarget)
                        .foregroundStyle(isSelected ? Midad.ink : Midad.inkMuted)
                        .overlay {
                            if isSelected { Capsule().strokeBorder(Midad.lineStrong, lineWidth: 1) }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .disabled(!segment.isEnabled)
                .accessibilityLabel(segment.spokenName ?? segment.english)
                .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
            }
        }
        .padding(inset)
        .background(Midad.raised, in: Capsule())
        .overlay { Capsule().strokeBorder(Midad.line, lineWidth: 1) }
        .midadShadow(.sheet, in: Capsule())
        .fixedSize()
    }
}
