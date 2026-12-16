// What a guide's spotlight leaves bright: nothing, or the frame of what the callout points at.

import CoreGraphics

/// What a guide's spotlight leaves bright. A box in the middle of the screen lights
/// nothing; a callout lights the frame of what it points at, in the layer's space,
/// rounded to match its corners.
///
///     nothing                                the Practice tour's first box
///     around(cardFrame, cornerRadius: 28)    the tour's Which verbs step
///
/// Used by: GuideSpotlight (draws it), QuizGuideLayer and PracticeGuideLayer (choose it).
enum GuideLitArea: Equatable {
    case nothing
    case around(CGRect, cornerRadius: CGFloat)
}
