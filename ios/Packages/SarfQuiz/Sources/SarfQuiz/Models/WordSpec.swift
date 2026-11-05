// Which word a question is about, written as keys so it stays true after the
// lexicon changes.

import SarfCore

/// Where a word sits within a root's form: one row of a chart, or one derived
/// noun.
///
///     كَتَبُوا   chartCell(shape: past active, slot: 3mp)
///     كَاتِب     derivedNoun(type: ismFail)
///
/// Used by: WordSpec.
public enum WordPosition: Hashable, Sendable, Codable {
    case chartCell(shape: ChartShape, slot: PronounSlot)
    case derivedNoun(type: DerivedNounType)
}

/// The identity of one word: its root, its form and where it sits.
///
///     كتب, Form I, past active, 3mp
///       rootKey كتب · form I · verbType salim · bab au · chartCell(past active, 3mp)
///
/// Every field is a key and none is looked up later, so a saved answer still says
/// what it asked after the lexicon is edited or a root is removed. The verb type
/// and bāb are copied from the root when the spec is made. The word itself is
/// not here, only where to find it.
///
/// Used by: the question (what it is about), the saved answers, and the stats
/// that slice them.
public struct WordSpec: Hashable, Sendable, Codable {
    /// The root as a string: "كتب".
    public let rootKey: String
    public let form: VerbForm
    /// The engine type (`ajwafWaw`), never the group a student picks (`ajwaf`).
    public let verbType: VerbType
    /// The root's bāb in this form. Nil for forms II–X, which have none.
    public let bab: Bab?
    public let position: WordPosition

    public init(root: Root, form: VerbForm, position: WordPosition) {
        rootKey = root.key
        self.form = form
        verbType = root.verbType
        bab = root.bab(for: form)
        self.position = position
    }
}

// The position, one fact at a time. Each is nil when it doesn't apply: a derived
// noun has no tense, and a past verb has no mood.
extension WordSpec {
    public var shape: ChartShape? {
        switch position {
        case .chartCell(let shape, _): return shape
        case .derivedNoun:             return nil
        }
    }

    public var slot: PronounSlot? {
        switch position {
        case .chartCell(_, let slot): return slot
        case .derivedNoun:            return nil
        }
    }

    public var derivedNounType: DerivedNounType? {
        switch position {
        case .chartCell:                 return nil
        case .derivedNoun(let type):     return type
        }
    }

    public var tense: Tense? { shape?.tense }
    public var voice: Voice? { shape?.voice }
    public var mood: Mood? { shape?.mood }
}
