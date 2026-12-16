// The screen behind a pop-up, blurred while the pop-up is up, so its buttons no longer look live.

import SwiftUI

extension View {
    /// Blurs this screen by `Midad.popUpBlur` while a pop-up stands over it, and fades the
    /// blur in and out. The pop-up draws the `scrim` over it and takes its taps.
    ///
    ///     QuizScreen's content, while an Explain card is up    blurred, under the card's scrim
    ///
    /// Used by: QuizScreen and ResultsScreen, under their pop-up layers; PracticeScreen,
    /// on the parts the Practice tour does not light.
    func blurredBehindPopUp(_ isBehind: Bool, reduceMotion: Bool) -> some View {
        // Scoped to the blur, so nothing else that changes with the pop-up is animated.
        animation(reduceMotion ? nil : .easeOut(duration: 0.2)) { content in
            content.blur(radius: isBehind ? Midad.popUpBlur : 0)
        }
    }
}
