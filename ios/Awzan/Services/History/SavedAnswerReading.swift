// A saved answer read back: the Answer itself, or the fact that this version can't read it.

import Foundation
import SarfQuiz

// CHOICE: a result the reader must handle, never a nil to filter out or a throw to
// `try?` away, so an answer this version can't read keeps its place in its session.
/// A saved answer read back, or the fact that this version can't read it.
///
///     readable(the parse card for تَنْصُرُ, and what was picked)
///     unreadable(answeredAt: 2026-11-04 21:31:07)    "This answer can't be shown in this version"
///
/// Used by: SavedAnswer.read(), and through it the session detail, confusion
/// pairs and the distractor profile.
enum SavedAnswerReading {
    case readable(Answer)
    case unreadable(answeredAt: Date)
}
