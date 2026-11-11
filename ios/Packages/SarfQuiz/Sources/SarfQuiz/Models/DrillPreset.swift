// Home's three drills, by the id a session saves when one starts it.

// CHOICE: only the ids live here, so a session can say which drill started it.
// Each drill's plan is in DrillPreset+Plan.swift; its title is in the glossary,
// since Home and Results both print it; its one-line description is Home's.
/// Home's three drills. A session started from one saves its id.
///
///     salim    Sound verbs   سَالِم
///     mutall   Weak verbs    مُعْتَلّ
///     mazeed   Mazīd fīhi    مَزِيد فِيه
///
/// The raw values are saved with every session a drill starts, so a case can be
/// renamed but its raw value can't.
///
/// Used by: SessionKind.preset, Home's hero and drill list, Results' setup label.
public enum DrillPreset: String, CaseIterable, Sendable {
    case salim, mutall, mazeed
}
