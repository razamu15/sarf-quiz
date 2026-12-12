// The gallery's pages for the table peek's note: each kind, in Paper, at Night and at the largest text.

import SwiftUI

/// The table peek with a note over its grid, a page for each.
///
///     peek-mabni         تُحَلَّيْنَ: أَنْتِ and أَنْتُنَّ outlined, أَنْتُنَّ is mabnī
///     peek-other-moods   تُسَامِي: هِيَ and أَنْتَ outlined, أَنْتِ in the other two moods
///
/// CHOICE: a bench of its own, as the quiz's pages already fill their file. The largest
/// text's pages are a phone's height, so the chart scrolls over the button as it does there.
///
/// Used by: DesignSystemGallery, through `benches`.
struct FullTablePeekBench: View {
    /// One page. The raw value is the name a screenshot asks for.
    enum Page: String, CaseIterable {
        case mabni = "peek-mabni"
        case otherMoods = "peek-other-moods"
        case mabniNight = "peek-mabni-night"
        case otherMoodsNight = "peek-other-moods-night"
        case mabniLargest = "peek-mabni-largest"
        case otherMoodsLargest = "peek-other-moods-largest"

        var title: String {
            switch self {
            case .mabni: "Peek · a mabnī word"
            case .otherMoods: "Peek · other moods"
            case .mabniNight: "Peek · a mabnī word, Night"
            case .otherMoodsNight: "Peek · other moods, Night"
            case .mabniLargest: "Peek · a mabnī word, largest text"
            case .otherMoodsLargest: "Peek · other moods, largest text"
            }
        }
    }

    /// Every page as a gallery bench, in the page's order.
    ///
    /// Used by: DesignSystemGallery's `benches`; FullTablePeekBenchTests.
    static var benches: [GalleryBench] {
        Page.allCases.map { page in
            GalleryBench(id: page.rawValue, title: page.title) { FullTablePeekBench(page: page) }
        }
    }

    let page: Page

    var body: some View {
        switch page {
        case .mabni: mabni
        case .otherMoods: otherMoods
        case .mabniNight: mabni.preferredColorScheme(.dark)
        case .otherMoodsNight: otherMoods.preferredColorScheme(.dark)
        case .mabniLargest: mabni.environment(\.dynamicTypeSize, .accessibility5)
        case .otherMoodsLargest: otherMoods.environment(\.dynamicTypeSize, .accessibility5)
        }
    }

    private func peek(_ citation: String, _ chartLabel: String, note: String, _ cells: [ParadigmGridCell]) -> some View {
        FullTablePeek(citation: citation, chartLabel: chartLabel, note: note, layout: .fullChart, cells: cells,
                      columnHeads: ParadigmGridSamples.columnHeads, rowHeads: ParadigmGridSamples.rowHeads,
                      labelling: ParadigmGridSamples.standardLabelling, backLabel: "Back to the question") {}
            .frame(height: 740)
    }

    private var mabni: some View {
        peek("حَلَّى يُحَلِّي", "Form II · muḍāriʿ · majhūl · marfūʿ",
             note: "أَنْتُنَّ is mabnī: تُحَلَّيْنَ is the same word in marfūʿ, manṣūb and majzūm.", Self.tuhallayna)
    }

    private var otherMoods: some View {
        peek("سَامَى يُسَامِي", "Form III · muḍāriʿ · maʿrūf · marfūʿ",
             note: "أَنْتِ is تُسَامِي too, in manṣūb and majzūm.", Self.tusami)
    }

    /// حلو, Form II, muḍāriʿ, majhūl, marfūʿ.
    private static let tuhallayna: [ParadigmGridCell] = [
        ("هُوَ", "يُحَلَّى"), ("هُمَا", "يُحَلَّيَانِ"), ("هُمْ", "يُحَلَّوْنَ"),
        ("هِيَ", "تُحَلَّى"), ("هُمَا", "تُحَلَّيَانِ"), ("هُنَّ", "يُحَلَّيْنَ"),
        ("أَنْتَ", "تُحَلَّى"), ("أَنْتُمَا", "تُحَلَّيَانِ"), ("أَنْتُمْ", "تُحَلَّوْنَ"),
        ("أَنْتِ", "تُحَلَّيْنَ"), ("أَنْتُمَا", "تُحَلَّيَانِ"), ("أَنْتُنَّ", "تُحَلَّيْنَ"),
        ("أَنَا", "أُحَلَّى"), ("نَحْنُ", "نُحَلَّى"),
    ].map { ParadigmGridCell(pronoun: $0.0, word: $0.1, isHit: $0.1 == "تُحَلَّيْنَ") }

    /// سمو, Form III, muḍāriʿ, maʿrūf, marfūʿ.
    private static let tusami: [ParadigmGridCell] = [
        ("هُوَ", "يُسَامِي"), ("هُمَا", "يُسَامِيَانِ"), ("هُمْ", "يُسَامُونَ"),
        ("هِيَ", "تُسَامِي"), ("هُمَا", "تُسَامِيَانِ"), ("هُنَّ", "يُسَامِينَ"),
        ("أَنْتَ", "تُسَامِي"), ("أَنْتُمَا", "تُسَامِيَانِ"), ("أَنْتُمْ", "تُسَامُونَ"),
        ("أَنْتِ", "تُسَامِينَ"), ("أَنْتُمَا", "تُسَامِيَانِ"), ("أَنْتُنَّ", "تُسَامِينَ"),
        ("أَنَا", "أُسَامِي"), ("نَحْنُ", "نُسَامِي"),
    ].map { ParadigmGridCell(pronoun: $0.0, word: $0.1, isHit: $0.1 == "تُسَامِي") }
}
