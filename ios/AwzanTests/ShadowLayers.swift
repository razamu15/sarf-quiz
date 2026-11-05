// A shadow's layers as plain values, so a test can say which shadow a look casts.

import SwiftUI
@testable import Awzan

/// Every layer of a `MidadShadow`, in Paper and in Night, as values that compare
/// equal when they draw the same.
///
/// CHOICE: the comparison lives in the tests, because `MidadShadow` is generated
/// without `Equatable`.
///
///     #expect(ShadowLayers(AnswerState.untouched.shadow(on: .option)) == ShadowLayers(.raised))
///
/// Used by: AnswerStateTests and RootTileSizeTests, to pin `.raised` rather than
/// any shadow at all.
struct ShadowLayers: Equatable {
    let paper: [Layer]
    let night: [Layer]

    /// One layer's offset, blur, spread and colour.
    struct Layer: Equatable {
        let x: CGFloat
        let y: CGFloat
        let blur: CGFloat
        let spread: CGFloat
        let color: Color

        init(_ layer: MidadShadow.Layer) {
            x = layer.x
            y = layer.y
            blur = layer.blur
            spread = layer.spread
            color = layer.color
        }
    }

    /// Nil for no shadow, so `ShadowLayers(nil) == ShadowLayers(.raised)` is false.
    init?(_ shadow: MidadShadow?) {
        guard let shadow else { return nil }
        paper = shadow.paper.map(Layer.init)
        night = shadow.night.map(Layer.init)
    }
}
