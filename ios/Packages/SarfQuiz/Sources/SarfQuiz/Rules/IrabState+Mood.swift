// A muʿrab word's iʿrāb, read off its chart's mood.

import SarfCore

extension IrabState {
    /// The iʿrāb a chart's mood gives a muʿrab word: يَنْصُرُ, in the marfūʿ
    /// chart, is raf. Mabnī has no mood, so no mood gives it.
    ///
    /// Used by: the parse card's iʿrāb row (its chips, and which are right).
    init(_ mood: Mood) {
        switch mood {
        case .raf:  self = .raf
        case .nasb: self = .nasb
        case .jazm: self = .jazm
        }
    }
}
