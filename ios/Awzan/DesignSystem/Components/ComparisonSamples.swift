// Sample charts for the comparison components' previews, gallery page and tests: كتب, in a few pairings.

import Foundation

/// Rows and presets built by hand from the words of كَتَبَ, so a preview, a gallery page and a
/// test draw the same realistic charts. The differing clusters are found here by trimming
/// what the two words share at either end, which is enough for these pairs.
///
/// Used by: ComparisonPreviews; the gallery's CompareComponentsBench; ComparisonTableTests
/// and ComparisonBarTests.
enum ComparisonSamples {
    /// The fourteen pronouns of a chart, in chart order: Arabic, then the English hint.
    static let pronouns: [(id: String, arabic: String, hint: String)] = [
        ("3ms", "هُوَ", "he"), ("3md", "هُمَا", "they two (m)"), ("3mp", "هُمْ", "they (m, 3+)"),
        ("3fs", "هِيَ", "she"), ("3fd", "هُمَا", "they two (f)"), ("3fp", "هُنَّ", "they (f, 3+)"),
        ("2ms", "أَنْتَ", "you (m)"), ("2md", "أَنْتُمَا", "you two (m)"), ("2mp", "أَنْتُمْ", "you (m, 3+)"),
        ("2fs", "أَنْتِ", "you (f)"), ("2fd", "أَنْتُمَا", "you two (f)"), ("2fp", "أَنْتُنَّ", "you (f, 3+)"),
        ("1s", "أَنَا", "I"), ("1p", "نَحْنُ", "we"),
    ]

    /// يَكْتُبُ: the present, active, raised.
    static let mudariMaruf = [
        "يَكْتُبُ", "يَكْتُبَانِ", "يَكْتُبُونَ", "تَكْتُبُ", "تَكْتُبَانِ", "يَكْتُبْنَ", "تَكْتُبُ",
        "تَكْتُبَانِ", "تَكْتُبُونَ", "تَكْتُبِينَ", "تَكْتُبَانِ", "تَكْتُبْنَ", "أَكْتُبُ", "نَكْتُبُ",
    ]

    /// يُكْتَبُ: the same chart, passive.
    static let mudariMajhul = [
        "يُكْتَبُ", "يُكْتَبَانِ", "يُكْتَبُونَ", "تُكْتَبُ", "تُكْتَبَانِ", "يُكْتَبْنَ", "تُكْتَبُ",
        "تُكْتَبَانِ", "تُكْتَبُونَ", "تُكْتَبِينَ", "تُكْتَبَانِ", "تُكْتَبْنَ", "أُكْتَبُ", "نُكْتَبُ",
    ]

    /// يَكْتُبَ: the present, active, subjunctive.
    static let mudariMansub = [
        "يَكْتُبَ", "يَكْتُبَا", "يَكْتُبُوا", "تَكْتُبَ", "تَكْتُبَا", "يَكْتُبْنَ", "تَكْتُبَ",
        "تَكْتُبَا", "تَكْتُبُوا", "تَكْتُبِي", "تَكْتُبَا", "تَكْتُبْنَ", "أَكْتُبَ", "نَكْتُبَ",
    ]

    /// يَكْتُبْ: the present, active, jussive.
    static let mudariMajzum = [
        "يَكْتُبْ", "يَكْتُبَا", "يَكْتُبُوا", "تَكْتُبْ", "تَكْتُبَا", "يَكْتُبْنَ", "تَكْتُبْ",
        "تَكْتُبَا", "تَكْتُبُوا", "تَكْتُبِي", "تَكْتُبَا", "تَكْتُبْنَ", "أَكْتُبْ", "نَكْتُبْ",
    ]

    /// كَتَبَ: the past, active.
    static let madi = [
        "كَتَبَ", "كَتَبَا", "كَتَبُوا", "كَتَبَتْ", "كَتَبَتَا", "كَتَبْنَ", "كَتَبْتَ",
        "كَتَبْتُمَا", "كَتَبْتُمْ", "كَتَبْتِ", "كَتَبْتُمَا", "كَتَبْتُنَّ", "كَتَبْتُ", "كَتَبْنَا",
    ]

    /// اُكْتُبْ: the command, which has words for the second person only. A slot with no
    /// word is nil.
    static let amr: [String?] = [
        nil, nil, nil, nil, nil, nil,
        "اُكْتُبْ", "اُكْتُبَا", "اُكْتُبُوا", "اُكْتُبِي", "اُكْتُبَا", "اُكْتُبْنَ", nil, nil,
    ]

    /// The rows of two charts, `first` rows or all of them: each pronoun with its word on each side.
    static func rows(left: [String?], right: [String?], first count: Int = 14) -> [ComparisonRow] {
        precondition(left.count == pronouns.count && right.count == pronouns.count, "a chart has one slot for each pronoun")
        return pronouns.indices.prefix(count).map { slot in
            let pronoun = pronouns[slot]
            let pair = compared(left[slot], right[slot])
            return ComparisonRow(id: pronoun.id, pronoun: pronoun.arabic, pronounHint: pronoun.hint,
                                 left: pair.left, right: pair.right, differs: pair.differs)
        }
    }

    /// Two words with the clusters between their shared start and end marked on each. A side
    /// that is nil has no word, and the other side marks nothing.
    static func compared(_ left: String?, _ right: String?) -> (left: ComparedWord?, right: ComparedWord?, differs: Bool) {
        guard let left, let right else {
            return (left.map { ComparedWord(clusters: clusters($0), differingClusters: nil) },
                    right.map { ComparedWord(clusters: clusters($0), differingClusters: nil) },
                    left != right)
        }
        let leftClusters = clusters(left), rightClusters = clusters(right)
        guard leftClusters != rightClusters else {
            return (ComparedWord(clusters: leftClusters, differingClusters: nil),
                    ComparedWord(clusters: rightClusters, differingClusters: nil), false)
        }
        let shared = zip(leftClusters, rightClusters).prefix { $0 == $1 }.count
        let sharedEnd = zip(leftClusters.dropFirst(shared).reversed(), rightClusters.dropFirst(shared).reversed())
            .prefix { $0 == $1 }.count
        return (ComparedWord(clusters: leftClusters, differingClusters: shared..<(leftClusters.count - sharedEnd)),
                ComparedWord(clusters: rightClusters, differingClusters: shared..<(rightClusters.count - sharedEnd)),
                true)
    }

    /// A word's grapheme clusters: يَكْتُبُ is يَ كْ تُ بُ.
    static func clusters(_ word: String) -> [String] { word.map(String.init) }

    /// The right-hand side's preset chips, with Voice on, Tense unavailable and Wazn unavailable.
    static let presets = [
        ComparisonPreset(id: "voice", label: "Voice", isAvailable: true, isOn: true),
        ComparisonPreset(id: "irab", label: "Iʿrāb", isAvailable: true, isOn: false),
        ComparisonPreset(id: "tense", label: "Tense", isAvailable: false, isOn: false),
        ComparisonPreset(id: "next-form", label: "Next form", isAvailable: true, isOn: false),
        ComparisonPreset(id: "wazn", label: "Wazn", isAvailable: false, isOn: false),
    ]
}
