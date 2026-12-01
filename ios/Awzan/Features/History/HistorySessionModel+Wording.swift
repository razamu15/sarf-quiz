// How a session's header words Same setup again: whether it takes a tap, and the line under it.

extension HistorySessionModel.Header {
    /// What started the session, and how long it ran when that is known.
    ///
    ///     Sound verbs · 4 min
    ///     Endless                 no end saved
    ///
    /// Used by: HistorySessionHeaderSection.
    var kindLine: String {
        guard let duration else { return title }
        return "\(title) · \(duration)"
    }
}

extension HistorySessionModel.SameSetupAgain {
    /// Whether the button takes a tap.
    ///
    /// Used by: HistorySessionHeaderSection.
    var isEnabled: Bool {
        switch self {
        case .ready:                     return true
        case .findingWords, .cannotStart: return false
        }
    }

    /// The line under the button: why it is off, or that the last tap drew no
    /// question. Nil when it is on and has nothing to say.
    ///
    ///     findingWords                          Finding this setup's words…
    ///     cannotStart(.noWordsNow)              None of this setup's verbs can be drawn now.
    ///     ready(lastTapGaveNoQuestion: true)    This setup gave no question this time.
    ///
    /// Used by: HistorySessionHeaderSection.
    var line: String? {
        switch self {
        case .findingWords:                          return HistoryCopy.findingWords
        case .ready(lastTapGaveNoQuestion: true):    return HistoryCopy.gaveNoQuestion
        case .ready(lastTapGaveNoQuestion: false):   return nil
        case .cannotStart(.setupUnreadable):         return HistoryCopy.nothingToReplay
        case .cannotStart(.noWordsNow):              return HistoryCopy.noWordsNow
        }
    }
}
