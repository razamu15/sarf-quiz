// The ? button in Practice's title row that opens the setup pop-up.

import SwiftUI

/// A question mark in a circle, 44pt to tap. It is there while "Show what a setup
/// asks" is on, and disabled until the first count has landed, since there is nothing
/// to list before it.
///
///     Practice                                   ( ? )
///
/// Used by: PracticeScreen, at the trailing end of the title row.
struct PracticeSetupAsksButton: View {
    /// False until the first count lands.
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "questionmark.circle")
                .typeStyle(.headline)
                .foregroundStyle(isEnabled ? Midad.inkMuted : Midad.inkFaint)
                .frame(width: Midad.tapTarget, height: Midad.tapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityLabel(PracticeSetupAsksWording.buttonLabel)
    }
}

#if DEBUG
#Preview("PracticeSetupAsksButton · on and disabled", traits: .sizeThatFitsLayout) {
    HStack {
        PracticeSetupAsksButton(isEnabled: true, action: {})
        PracticeSetupAsksButton(isEnabled: false, action: {})
    }
    .padding(Midad.space4)
    .background(Midad.ground)
}
#endif
