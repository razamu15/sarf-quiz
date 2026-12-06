// One word of a comparison: its letters as clusters, and which of them differ from the other side's word.

import Foundation

/// A word as the comparison table draws it. The clusters are in reading order, a letter
/// with its ḥaraka and shadda being one, so a difference is never marked on half a letter.
///
///     ComparedWord(clusters: ["يَ", "كْ", "تُ", "بُ"], differingClusters: 2..<3)   // يَكْتُبُ, تُ marked
///
/// Used by: ComparisonRow, which holds one for each side; ComparisonWordText, which
/// draws it; the Tables screen's compare view, which builds them; the gallery's
/// CompareComponentsBench.
public struct ComparedWord: Equatable, Sendable {
    /// The word as grapheme clusters, in logical (reading) order.
    public let clusters: [String]
    /// The clusters that differ from the other side's word; nil when the two words are the same.
    public let differingClusters: Range<Int>?

    /// - Parameter differingClusters: counted from 0 at the first cluster. A range running
    ///   past the end marks only the clusters the word has, so the shorter of two words
    ///   needs no clamping by the caller.
    public init(clusters: [String], differingClusters: Range<Int>?) {
        if let differingClusters {
            precondition(differingClusters.lowerBound >= 0, "differingClusters starts at a cluster index, not \(differingClusters.lowerBound)")
        }
        self.clusters = clusters
        self.differingClusters = differingClusters
    }

    /// The whole word as one string, for the spoken label.
    ///
    /// Used by: ComparisonRow's spoken label.
    var text: String { clusters.joined() }

    /// The word cut into runs of neighbouring clusters that are all marked or all not.
    ///
    ///     يَكْتُبُ with 2..<3   →   [يَكْ plain, تُ marked, بُ plain]
    ///
    /// Used by: ComparisonWordText, which colours the marked runs; ComparedWordTests.
    var runs: [SignRun] {
        var runs: [SignRun] = []
        for (offset, cluster) in clusters.enumerated() {
            let isSign = differingClusters?.contains(offset) ?? false
            if let last = runs.last, last.isSign == isSign {
                runs[runs.count - 1] = SignRun(text: last.text + cluster, isSign: isSign)
            } else {
                runs.append(SignRun(text: cluster, isSign: isSign))
            }
        }
        return runs
    }
}
