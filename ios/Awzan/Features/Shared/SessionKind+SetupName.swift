// What started a session, in words: the one name Results' setup label and the History screens both print.

import SarfQuiz

extension SessionKind {
    // CHOICE: a replay is "Same setup again" and a drill of the misses "Your
    // misses again", named after the buttons that start them. A drill of the weak
    // spot is "Weak spot drill": its button, Drill these now, names no setup.
    /// What started a session, in words.
    ///
    ///     preset(.salim)     Sound verbs
    ///     coveredMix         What you’ve covered
    ///     custom             Custom setup
    ///     replay             Same setup again
    ///     drillTheMisses     Your misses again
    ///     drillTheWeakSpot   Weak spot drill
    ///
    /// Used by: ResultsModel.setupLabel; the History list's rows and a session's
    /// header, through HistoryWording.
    var setupName: String {
        switch self {
        case .preset(let drill): return drill.term.english
        case .coveredMix:        return "What you’ve covered"
        case .custom:            return "Custom setup"
        case .endless:           return "Endless"
        case .replay:            return "Same setup again"
        case .drillTheMisses:    return "Your misses again"
        case .drillTheWeakSpot:  return "Weak spot drill"
        }
    }
}
