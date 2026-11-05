// The box a More section's rows sit in, drawn the way Home lists its drills.

import SwiftUI

// CHOICE: More draws its own rows and box now, in Home's list style, rather
// than waiting for the design system's list row.

/// Rows one under the other on the raised colour, with a hairline border and
/// rounded corners. The section puts the dividers between its rows.
///
/// FUTURE FIX, list rows: the design system has no list row or group yet. When
/// Home's list row is a component, More's rows and this box use it.
///
/// Used by: the Study and About sections.
struct MoreGroup<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(Midad.raised)
        .overlay(
            RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
                .strokeBorder(Midad.line, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous))
    }
}
