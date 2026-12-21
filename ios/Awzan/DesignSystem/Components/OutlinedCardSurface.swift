// The surface of an outlined card: raised with a strong border, or gold-tinted once it is picked.

import SwiftUI

extension View {
    /// Fills the width and draws the card behind this view. A picked card takes the tint and
    /// line of a picked answer option.
    ///
    /// Used by: TopicCard and LevelCard, which can be picked; TickSection and the
    /// beginner list's Verbs card, which never are.
    func outlinedCardSurface(isPicked: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusLg, style: .continuous)
        return frame(maxWidth: .infinity, alignment: .leading)
            .background(isPicked ? Midad.selectSoft : Midad.raised, in: shape)
            .overlay(shape.strokeBorder(isPicked ? Midad.selectLine : Midad.lineStrong,
                                        lineWidth: isPicked ? 1.5 : 1))
            .contentShape(shape)
    }
}
