// How a written word differs from the right one, letter by letter, for marking a typed miss.

/// How a written word differs from the right one, counted in letters with their
/// marks (`ArabicText.clusters`).
///
///     يَنْصِرَ   vs  يَنْصُرَ    →  harakat(at: [2])                          same letters, one ḥaraka wrong
///     يَنْصِرُ   vs  يَنْصُرَ    →  harakat(at: [2, 3])                       same letters, two wrong
///     يَنْصِرُوا vs  يَنْصُرَ    →  letters(harakatBefore: [2, 3], partAt: 4)  a letter more
///
/// Used by: QuizModel.typedMiss (the quiz's and History's typed-answer diff) and
/// WhatWasSaid (Results' miss cards, History's question rows), to mark the letters
/// that differ.
public enum SpellingDifference: Equatable, Sendable {
    /// The same letters in the same places, and these letters carry other marks:
    /// a wrong, missing or extra ḥaraka, shadda, sukūn or tanwīn.
    case harakat(at: Set<Int>)
    /// A letter is missing, extra or not the same at `partAt`. The letters before it
    /// pair up one to one, and `harakatBefore` are those whose marks differ. Past
    /// `partAt` the letters can't be paired, so nothing there is known.
    case letters(harakatBefore: Set<Int>, partAt: Int)

    /// How `written` differs from `right`, or nil when they are the same word.
    ///
    ///     عَلِّمَ  vs  عَلَّمَ    →  harakat(at: [1])    the whole لِّ, shadda and vowel together
    ///     نَصَرَ  vs  نَصَرَتْ   →  letters(harakatBefore: [], partAt: 3)
    ///
    /// Used by: QuizModel.typedMiss and WhatWasSaid, for a typed answer that missed.
    public static func between(_ written: String, _ right: String) -> SpellingDifference? {
        let writtenClusters = ArabicText.clusters(written)
        let rightClusters = ArabicText.clusters(right)
        if writtenClusters == rightClusters { return nil }
        let writtenLetters = writtenClusters.map(letter(of:))
        let rightLetters = rightClusters.map(letter(of:))
        let shorter = min(writtenClusters.count, rightClusters.count)
        // Where the letters part: the first other letter, or where the shorter word ends.
        let partAt = (0..<shorter).first { writtenLetters[$0] != rightLetters[$0] } ?? shorter
        // Character == compares by meaning, so marks typed in another order still match.
        let harakat = Set((0..<partAt).filter { writtenClusters[$0] != rightClusters[$0] })
        if writtenLetters == rightLetters { return .harakat(at: harakat) }
        return .letters(harakatBefore: harakat, partAt: partAt)
    }

    /// The letters known to differ: every one for `harakat`; for `letters`, those
    /// before the parting letter and the parting letter itself.
    ///
    /// Used by: QuizModel.typedMiss and WhatWasSaid, which hand it to the drawn word
    /// and count it for the note.
    public var clustersKnownToDiffer: Set<Int> {
        switch self {
        case .harakat(let at): return at
        case .letters(let harakatBefore, let partAt): return harakatBefore.union([partAt])
        }
    }

    /// A cluster's letter without its marks: لِّ → ل. A hamza seat is a letter of its
    /// own, so أ and ا differ.
    private static func letter(of cluster: Character) -> String {
        var scalars = String.UnicodeScalarView()
        scalars.append(contentsOf: cluster.unicodeScalars.filter { $0.properties.generalCategory != .nonspacingMark })
        return String(scalars)
    }
}
