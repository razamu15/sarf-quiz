// How a written word differs from the right one, letter by letter, for marking a typed miss.

/// How a written word differs from the right one, counted in letters with their
/// marks (`ArabicText.clusters`).
///
///     يَنْصِرَ   vs  يَنْصُرَ    →  harakat(at: [2])         same letters, one ḥaraka wrong
///     يَنْصِرُ   vs  يَنْصُرَ    →  harakat(at: [2, 3])      same letters, two wrong
///     نَصَرَ    vs  نَصَرَتْ    →  letters(firstAt: 3)      a letter short
///
/// Used by: QuizModel.typedMiss (the quiz's and History's typed-answer diff) and
/// WhatWasSaid (Results' miss cards, History's question rows), to mark the letters
/// that differ.
public enum SpellingDifference: Equatable, Sendable {
    /// The same letters in the same places, and these letters carry other marks:
    /// a wrong, missing or extra ḥaraka, shadda, sukūn or tanwīn.
    case harakat(at: Set<Int>)
    /// A letter is missing, extra or not the same, so past it the two words' letters
    /// can't be paired. Only the first letter where they part is known.
    case letters(firstAt: Int)

    /// How `written` differs from `right`, or nil when they are the same word.
    ///
    ///     عَلِّمَ  vs  عَلَّمَ    →  harakat(at: [1])    the whole لِّ, shadda and vowel together
    ///     يَنْصُرُوا vs يَنْصُرُ  →  letters(firstAt: 4)
    ///
    /// Used by: QuizModel.typedMiss and WhatWasSaid, for a typed answer that missed.
    public static func between(_ written: String, _ right: String) -> SpellingDifference? {
        guard let firstAt = ArabicText.firstDifferingCluster(written, right) else { return nil }
        let writtenClusters = ArabicText.clusters(written)
        let rightClusters = ArabicText.clusters(right)
        if writtenClusters.map(letter(of:)) == rightClusters.map(letter(of:)) {
            // Character == compares by meaning, so marks typed in another order still match.
            return .harakat(at: Set(writtenClusters.indices.filter { writtenClusters[$0] != rightClusters[$0] }))
        }
        return .letters(firstAt: firstAt)
    }

    /// The letters known to differ: every one for `harakat`, the first for `letters`.
    ///
    /// Used by: QuizModel.typedMiss and WhatWasSaid, which hand it to the drawn word.
    public var clustersKnownToDiffer: Set<Int> {
        switch self {
        case .harakat(let at): return at
        case .letters(let firstAt): return [firstAt]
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
