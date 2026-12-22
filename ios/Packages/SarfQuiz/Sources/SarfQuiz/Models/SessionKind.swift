// What started a session; it is saved with the session as one string.

// CHOICE: seven kinds. `endless` is Practice started with an endless length; a
// replay of an endless session is a `replay`, and its plan still says endless.
/// What started a session. The quiz run is given it, and the saved session keeps
/// it.
///
///     preset(.salim)     a Home drill, here Sound verbs
///     coveredMix         Home's quick practice: a mix of what the student has covered
///     custom             Practice, a set number of questions
///     endless            Practice, until the student stops
///     replay             Same setup again: a saved session's plan, a fresh draw
///     drillTheMisses     Drill these again: the questions missed, exactly as asked
///     drillTheWeakSpot   Drill these now: a fresh draw from the weakest spot's plan
///
/// A replay and a drill of the misses save the plan they came from. Neither says
/// which drill, if any, that plan first came from. A drill of the weak spot saves
/// its plan, not which category it drilled.
///
/// Used by: the quiz run (is given it), SavedSession (saves it), Practice's Start
/// (custom, or endless for the ∞ length), the stats' Drill these now, Home's Quick practice,
/// Results' setup label, the session list.
public enum SessionKind: Hashable, Sendable {
    case preset(DrillPreset)
    case coveredMix
    case custom
    case endless
    case replay
    case drillTheMisses
    case drillTheWeakSpot
}

// CHOICE: saved as one string, a drill's id or the kind's own name, so one
// comparison finds every session a Home drill started. No drill's id may be a
// kind's name: `==` compares these strings, so two kinds saved alike would be equal.
/// The saved form: "salim", "mutall" or "mazeed" for a drill, else "coveredMix",
/// "custom", "endless", "replay", "drillTheMisses" or "drillTheWeakSpot".
///
///     SessionKind.preset(.salim).rawValue     "salim"
///     SessionKind(rawValue: "replay")         .replay
///     SessionKind(rawValue: "classic")        nil, not a kind
///
/// Used by: SavedSession (writes it), the queries that read a session's kind back.
extension SessionKind: RawRepresentable {
    public init?(rawValue: String) {
        if let drill = DrillPreset(rawValue: rawValue) {
            self = .preset(drill)
            return
        }
        switch rawValue {
        case "coveredMix":       self = .coveredMix
        case "custom":           self = .custom
        case "endless":          self = .endless
        case "replay":           self = .replay
        case "drillTheMisses":   self = .drillTheMisses
        case "drillTheWeakSpot": self = .drillTheWeakSpot
        default:                 return nil
        }
    }

    public var rawValue: String {
        switch self {
        case .preset(let drill): return drill.rawValue
        case .coveredMix:        return "coveredMix"
        case .custom:            return "custom"
        case .endless:           return "endless"
        case .replay:            return "replay"
        case .drillTheMisses:    return "drillTheMisses"
        case .drillTheWeakSpot:  return "drillTheWeakSpot"
        }
    }
}
