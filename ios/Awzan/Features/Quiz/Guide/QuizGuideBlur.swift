// What a quiz callout blurs: nothing while none is up, or every part of the screen but its target and the word's card.

import SwiftUI

/// What the Quiz screen blurs for its callouts. While one is up, every part but the
/// one it points at is blurred; the card with the word at the top never is.
///
///     no callout                   off
///     "Then tap Check" up          allBut(.checkButton)    the rows, the hint and the bar blurred
///
/// Used by: the Quiz screen (works it out, blurs its parts), QuizParseAnswers (blurs its rows).
enum QuizGuideBlur: Equatable {
    case off
    case allBut(QuizGuideTarget)

    /// Whether a part that is any of `targets` is blurred; a part with none is blurred
    /// whenever a callout is up.
    ///
    ///     allBut(.checkButton), [.checkButton]     false
    ///     allBut(.checkButton), []                 true
    ///     off, anything                            false
    ///
    /// Used by: the Quiz screen's parts, QuizParseAnswers' rows.
    func blurs(_ targets: [QuizGuideTarget]) -> Bool {
        switch self {
        case .off:                return false
        case .allBut(let target): return !targets.contains(target)
        }
    }
}

extension View {
    /// Blurred by the pop-ups' blur while a callout points elsewhere.
    ///
    /// Used by: the Quiz screen's parts, QuizParseAnswers' rows.
    func quizGuideBlur(_ blur: QuizGuideBlur, unless targets: [QuizGuideTarget] = [],
                       reduceMotion: Bool) -> some View {
        blurredBehindPopUp(blur.blurs(targets), reduceMotion: reduceMotion)
    }
}
