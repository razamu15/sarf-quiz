// The title and the card while they stay over the scrolling answers.

import SwiftUI

/// The Quiz screen's title and card, pinned over the answers; nothing while they scroll
/// with them. It reports its height, so the sheet knows the room left under it.
///
/// Used by: the Quiz screen, as its scroll view's top inset.
struct QuizPinnedTop<Top: View>: View {
    let isPinned: Bool
    /// 0 while nothing is pinned.
    @Binding var height: CGFloat
    @ViewBuilder let top: Top

    var body: some View {
        VStack(spacing: 0) {
            if isPinned {
                top
                    .padding(.horizontal, Midad.space4)
                    .padding(.vertical, Midad.space2)
                    .background(Midad.ground)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
    }
}
