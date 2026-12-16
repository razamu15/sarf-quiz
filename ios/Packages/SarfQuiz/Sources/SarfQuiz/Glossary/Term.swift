// A grammar word as the app writes it: in Latin letters and in Arabic.

/// The name of a grammar idea, spelled both ways, and a short note for a name that
/// needs one said beside it.
///
///     Tense.madi.term        →   "māḍī"   مَاضٍ
///     IrabState.mabni.term   →   "mabnī"  مَبْنِيّ   note: "no iʿrāb"
///
/// The Arabic has its vowels. A screen chooses which half to show: Tables'
/// tense row shows both, its voice row only the Latin.
///
/// Used by: the Tables pickers, chart line and search rows; Home's drill names
/// (`DrillPreset.term`, in the app); the parse card's chips and the Explain card's labels,
/// which show the note.
public struct Term: Equatable, Sendable {
    public let english: String
    public let arabic: String
    /// What the name means, said beside it: `no iʿrāb` for mabnī. Nil for a name that
    /// says enough alone.
    public let note: String?

    /// A term whose name says enough alone.
    public init(_ english: String, _ arabic: String) {
        self.english = english
        self.arabic = arabic
        self.note = nil
    }

    /// A term with a note said beside its name.
    public init(_ english: String, _ arabic: String, note: String) {
        self.english = english
        self.arabic = arabic
        self.note = note
    }

    // CHOICE: a sentence keeps the note after a dash, `mabnī — no iʿrāb`, so a line
    // naming mabnī still says what it means.
    /// The English with its note after a dash, for a sentence or a fact on one line.
    ///
    ///     mabnī    →   mabnī — no iʿrāb
    ///     marfūʿ   →   marfūʿ
    ///
    /// Used by: the answer sheet's iʿrāb fact (FeedbackFact(irabState:)); Results' and Stats'
    /// miss sentences (WhatWasSaid.phrase); the Explain card's list of right answers; the
    /// welcome screen's facts.
    public var englishWithNote: String {
        guard let note else { return english }
        return "\(english) — \(note)"
    }
}
