// The nāqiṣ endings: sālim's, except the rows whose ending lands on the weak lām.
//
// One row to a line, in slot order. A row that is sālim's names sālim's row.

private let F = Mark.fatha

extension NaqisGrammar {
    /// The ending a slot takes in a chart's ending set: the mark on the last radical, then the
    /// letters that follow.
    ///
    /// Where the ending lands on the weak lām, the row leaves the mark unwritten. The ḥaraka in
    /// front of the lām decides whether it takes a sukūn or nothing (يُرْمَيْنَ, يَرْمِينَ), and only
    /// the conjugator sees that.
    ///
    /// A switch with no default, so a slot can't be left out of a set.
    ///
    /// CHOICE: one row per slot, in slot order, and a row that is sālim's names sālim's row in its
    /// place, so each row reads against its line on a chart.
    ///
    /// Used by: NaqisConjugator.conjugate.
    static func ending(_ set: EndingSet, _ slot: PronounSlot) -> Affix {
        switch set {
        case .madi:       return madiEnding(slot)
        case .mudariRaf:  return mudariRafEnding(slot)
        // The weak lām carries the naṣb's fatḥa only on some stems and drops in the jazm, and the
        // conjugator does both, so the manṣūb and the majzūm read one row.
        case .mudariNasb: return mudariNonRafEnding(.mudariNasb, slot)
        case .mudariJazm: return mudariNonRafEnding(.mudariJazm, slot)
        }
    }

    /// Sālim's, except 3ms, which ends on the bare weak letter, so the conjugator can write it as
    /// the long vowel: رَمَى، دَعَا. A kasra ʿayn's 3ms takes a fatḥa there (رَضِيَ); the conjugator
    /// adds it.
    ///
    /// Used by: ending(_:_:).
    private static func madiEnding(_ slot: PronounSlot) -> Affix {
        switch slot {
        case .p3ms: return Affix(.unmarked, "")
        case .p3md: return SalimGrammar.ending(.madi, slot)
        case .p3mp: return SalimGrammar.ending(.madi, slot)
        case .p3fs: return SalimGrammar.ending(.madi, slot)
        case .p3fd: return SalimGrammar.ending(.madi, slot)
        case .p3fp: return SalimGrammar.ending(.madi, slot)
        case .p2ms: return SalimGrammar.ending(.madi, slot)
        case .p2md: return SalimGrammar.ending(.madi, slot)
        // 2mp's mīm is bare on purpose (رَمَيْتُم, no sukūn), as in sālim's.
        case .p2mp: return SalimGrammar.ending(.madi, slot)
        case .p2fs: return SalimGrammar.ending(.madi, slot)
        case .p2fd: return SalimGrammar.ending(.madi, slot)
        case .p2fp: return SalimGrammar.ending(.madi, slot)
        case .p1s:  return SalimGrammar.ending(.madi, slot)
        case .p1p:  return SalimGrammar.ending(.madi, slot)
        }
    }

    /// Sālim's letters, with the mark left off every row but the duals, whose alif keeps the lām
    /// a consonant with a fatḥa: يَرْمِيَانِ. Nūn al-niswa takes no sukūn from the table either:
    /// يَرْمِينَ, but يُرْمَيْنَ.
    ///
    /// Used by: ending(_:_:).
    private static func mudariRafEnding(_ slot: PronounSlot) -> Affix {
        switch slot {
        case .p3ms: return Affix(.unmarked, "")
        case .p3md: return SalimGrammar.ending(.mudariRaf, slot)
        case .p3mp: return Affix(.unmarked, "ون\(F)")
        case .p3fs: return Affix(.unmarked, "")
        case .p3fd: return SalimGrammar.ending(.mudariRaf, slot)
        case .p3fp: return Affix(.unmarked, "ن\(F)")
        case .p2ms: return Affix(.unmarked, "")
        case .p2md: return SalimGrammar.ending(.mudariRaf, slot)
        case .p2mp: return Affix(.unmarked, "ون\(F)")
        case .p2fs: return Affix(.unmarked, "ين\(F)")
        case .p2fd: return SalimGrammar.ending(.mudariRaf, slot)
        case .p2fp: return Affix(.unmarked, "ن\(F)")
        case .p1s:  return Affix(.unmarked, "")
        case .p1p:  return Affix(.unmarked, "")
        }
    }

    /// The manṣūb and the majzūm: sālim's letters, with the mark left off every row but the
    /// duals. The duals are sālim's row in the set asked for, which is the same in both.
    ///
    /// CHOICE: one function for the two sets, which share every row; the set is passed only to
    /// name sālim's duals.
    ///
    /// Used by: ending(_:_:), for both sets.
    private static func mudariNonRafEnding(_ set: EndingSet, _ slot: PronounSlot) -> Affix {
        switch slot {
        case .p3ms: return Affix(.unmarked, "")
        case .p3md: return SalimGrammar.ending(set, slot)
        case .p3mp: return Affix(.unmarked, "وا")
        case .p3fs: return Affix(.unmarked, "")
        case .p3fd: return SalimGrammar.ending(set, slot)
        case .p3fp: return Affix(.unmarked, "ن\(F)")
        case .p2ms: return Affix(.unmarked, "")
        case .p2md: return SalimGrammar.ending(set, slot)
        case .p2mp: return Affix(.unmarked, "وا")
        case .p2fs: return Affix(.unmarked, "ي")
        case .p2fd: return SalimGrammar.ending(set, slot)
        case .p2fp: return Affix(.unmarked, "ن\(F)")
        case .p1s:  return Affix(.unmarked, "")
        case .p1p:  return Affix(.unmarked, "")
        }
    }
}
