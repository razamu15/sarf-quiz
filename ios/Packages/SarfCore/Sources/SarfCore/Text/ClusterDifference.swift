// Where two words differ, as a run of letters in each, for highlighting.

/// The letters that differ between two words: what is left in each once the
/// letters they start with and the letters they end with in common are trimmed.
/// The ranges count clusters (`ArabicText.clusters`), so a letter is never split
/// from its vowel marks.
///
///     يَكْتُبَ   vs  يَكْتُبْ    →   left 3..<4, right 3..<4   (the last letter)
///     كَتَبَ    vs  كَتَبَتْ    →   left 3..<3, right 3..<4   (nothing on the left)
///
/// One range can be empty when the other word only adds letters. The words still
/// differ; that side just has nothing to mark.
///
/// Used by: the Tables comparison, to mark the differing letters of each row.
public struct ClusterDifference: Equatable, Sendable {
    /// The differing clusters of the first word.
    public let left: Range<Int>
    /// The differing clusters of the second word.
    public let right: Range<Int>

    public init(left: Range<Int>, right: Range<Int>) {
        self.left = left
        self.right = right
    }

    /// The differing run of each word, or nil when the words are the same.
    ///
    /// The common start and the common end never overlap, so a word made of a
    /// repeated letter still gives one run: كَكَ vs كَكَكَ marks one letter.
    ///
    /// Used by: the Tables comparison's rows.
    public static func between(_ left: String, _ right: String) -> ClusterDifference? {
        let a = ArabicText.clusters(left)
        let b = ArabicText.clusters(right)
        if a == b { return nil }
        let shorter = min(a.count, b.count)
        var prefix = 0
        while prefix < shorter && a[prefix] == b[prefix] { prefix += 1 }
        var suffix = 0
        while suffix < shorter - prefix && a[a.count - 1 - suffix] == b[b.count - 1 - suffix] { suffix += 1 }
        return ClusterDifference(left: prefix..<(a.count - suffix), right: prefix..<(b.count - suffix))
    }
}
