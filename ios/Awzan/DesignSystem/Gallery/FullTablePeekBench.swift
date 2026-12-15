// The gallery's pages for the table peek: each kind of note, in Paper, at Night and at the largest text, and the table opened from an Explain card with the picks marked.

import SwiftUI

/// The table peek with a note over its grid, a page for each, and the table opened from
/// a Pronoun card.
///
///     peek-mabni         تُحَلَّيْنَ: أَنْتِ and أَنْتُنَّ outlined, أَنْتُنَّ is mabnī
///     peek-other-moods   تُسَامِي: هِيَ and أَنْتَ outlined, أَنْتِ in the other two moods
///     peek-from-a-card   تَصْخَبَانِ with هُمَا (f) and هُوَ picked: the answer's line, هُمَا (f)
///                        filled, both أَنْتُمَا hatched, هُوَ crossed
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
        case fromACard = "peek-from-a-card"
        case fromACardNight = "peek-from-a-card-night"

        var title: String {
            switch self {
            case .mabni: "Peek · a mabnī word"
            case .otherMoods: "Peek · other moods"
            case .mabniNight: "Peek · a mabnī word, Night"
            case .otherMoodsNight: "Peek · other moods, Night"
            case .mabniLargest: "Peek · a mabnī word, largest text"
            case .otherMoodsLargest: "Peek · other moods, largest text"
            case .fromACard: "Peek · from an Explain card"
            case .fromACardNight: "Peek · from an Explain card, Night"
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
        case .fromACard: fromACard
        case .fromACardNight: fromACard.preferredColorScheme(.dark)
        }
    }

    /// The Pronoun card's table over its hidden card, which keeps the scrim.
    private var fromACard: some View {
        ZStack {
            Midad.ground
            WhyCard(title: "Pronoun", contents: .pickedAgainstRight(
                        pickedHead: "You picked", picked: [ChipLabel(english: "they two (f)", arabic: "هُمَا")],
                        rightHead: "It is", right: [ChipLabel(english: "they two (f)", arabic: "هُمَا")], words: nil),
                    tip: nil, close: AnswerSheetButton("Got it") {}, isUnderTheTable: true)
            FullTablePeek(citation: "صَخِبَ يَصْخَبُ", chartLabel: "Form I · muḍāriʿ · maʿrūf · marfūʿ", note: nil,
                          layout: .fullChart, cells: Self.tasKhabani, columnHeads: ParadigmGridSamples.columnHeads,
                          rowHeads: ParadigmGridSamples.rowHeads, labelling: ParadigmGridSamples.standardLabelling,
                          backLabel: "Back to the mistake",
                          over: .whyCard(answerLine: "It is هُمَا (f) or أَنْتُمَا (m, f). You picked هُمَا (f) ✓ and هُوَ ✕.",
                                         hideCard: { _ in })) {}
        }
        .frame(height: 800)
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
    ].map { ParadigmGridCell(pronoun: $0.0, word: $0.1, mark: $0.1 == "تُحَلَّيْنَ" ? .met : .plain) }

    /// صخب, Form I, muḍāriʿ, maʿrūf, marfūʿ, from its Pronoun card: هُمَا (f) and هُوَ picked.
    private static let tasKhabani: [ParadigmGridCell] = [
        ParadigmGridCell(pronoun: "هُوَ", word: "يَصْخَبُ", mark: .pickedWrong(caption: "you picked")),
        ParadigmGridCell(pronoun: "هُمَا", word: "يَصْخَبَانِ", mark: .plain),
        ParadigmGridCell(pronoun: "هُمْ", word: "يَصْخَبُونَ", mark: .plain),
        ParadigmGridCell(pronoun: "هِيَ", word: "تَصْخَبُ", mark: .plain),
        ParadigmGridCell(pronoun: "هُمَا", word: "تَصْخَبَانِ", mark: .pickedRight(caption: "you picked")),
        ParadigmGridCell(pronoun: "هُنَّ", word: "يَصْخَبْنَ", mark: .plain),
        ParadigmGridCell(pronoun: "أَنْتَ", word: "تَصْخَبُ", mark: .plain),
        ParadigmGridCell(pronoun: "أَنْتُمَا", word: "تَصْخَبَانِ", mark: .missedRight(caption: "also right")),
        ParadigmGridCell(pronoun: "أَنْتُمْ", word: "تَصْخَبُونَ", mark: .plain),
        ParadigmGridCell(pronoun: "أَنْتِ", word: "تَصْخَبِينَ", mark: .plain),
        ParadigmGridCell(pronoun: "أَنْتُمَا", word: "تَصْخَبَانِ", mark: .missedRight(caption: "also right")),
        ParadigmGridCell(pronoun: "أَنْتُنَّ", word: "تَصْخَبْنَ", mark: .plain),
        ParadigmGridCell(pronoun: "أَنَا", word: "أَصْخَبُ", mark: .plain),
        ParadigmGridCell(pronoun: "نَحْنُ", word: "نَصْخَبُ", mark: .plain),
    ]

    /// سمو, Form III, muḍāriʿ, maʿrūf, marfūʿ.
    private static let tusami: [ParadigmGridCell] = [
        ("هُوَ", "يُسَامِي"), ("هُمَا", "يُسَامِيَانِ"), ("هُمْ", "يُسَامُونَ"),
        ("هِيَ", "تُسَامِي"), ("هُمَا", "تُسَامِيَانِ"), ("هُنَّ", "يُسَامِينَ"),
        ("أَنْتَ", "تُسَامِي"), ("أَنْتُمَا", "تُسَامِيَانِ"), ("أَنْتُمْ", "تُسَامُونَ"),
        ("أَنْتِ", "تُسَامِينَ"), ("أَنْتُمَا", "تُسَامِيَانِ"), ("أَنْتُنَّ", "تُسَامِينَ"),
        ("أَنَا", "أُسَامِي"), ("نَحْنُ", "نُسَامِي"),
    ].map { ParadigmGridCell(pronoun: $0.0, word: $0.1, mark: $0.1 == "تُسَامِي" ? .met : .plain) }
}
