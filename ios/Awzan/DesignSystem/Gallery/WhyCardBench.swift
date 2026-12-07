// The gallery's pages for the Why? button and card: missed rows with their buttons, the card with two words and without, and at the largest text.

import SwiftUI

/// The Why? pieces, a page at a time: يُكْتَبُ's card with the Voice and Iʿrāb rows
/// missed and their buttons, then the Voice row's card with its two words, the Iʿrāb
/// row's card with mabnī picked and no words, and the first at the largest text.
///
/// CHOICE: a bench of its own, as the quiz's pages already fill their file. Its ids
/// are `why-rows`, `why-card`, `why-card-no-words` and `why-card-largest`.
///
/// Used by: DesignSystemGallery, through `benches`.
struct WhyCardBench: View {
    /// One page. The raw value is the name a screenshot asks for.
    enum Page: String, CaseIterable {
        case rows = "why-rows"
        case card = "why-card"
        case cardNoWords = "why-card-no-words"
        case cardLargest = "why-card-largest"

        var title: String {
            switch self {
            case .rows: "Why? · missed rows"
            case .card: "Why? · two words"
            case .cardNoWords: "Why? · no words"
            case .cardLargest: "Why? · largest text"
            }
        }
    }

    /// Every page as a gallery bench, in the page's order.
    ///
    /// Used by: DesignSystemGallery's `benches`.
    static var benches: [GalleryBench] {
        Page.allCases.map { page in
            GalleryBench(id: page.rawValue, title: page.title) { WhyCardBench(page: page) }
        }
    }

    let page: Page

    var body: some View {
        switch page {
        case .rows: rows
        case .card: voiceCard.frame(height: 640)
        case .cardNoWords: irabCard.frame(height: 640)
        case .cardLargest: voiceCard.frame(height: 1400).environment(\.dynamicTypeSize, .accessibility5)
        }
    }

    /// يُكْتَبُ checked: Form right, Voice and Iʿrāb missed with their buttons, the doer right.
    private var rows: some View {
        AxisStack {
            AxisGroup("Form", mark: .tick, level: .top, isCollapsed: true) {
                Chip(ChipLabel(numeral: "I", arabic: "مُجَرَّد"), answer: .correct, picking: .one) {}
            }
            AxisGroup("Voice", mark: .cross, level: .top, why: AnswerSheetButton("Why?") {}) {
                Chip(ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف"), answer: .wrong, picking: .many) {}
                Chip(ChipLabel(english: "majhūl", arabic: "مَجْهُول"), answer: .missed, picking: .many) {}
            }
            AxisGroup("Iʿrāb", mark: .cross, level: .top, why: AnswerSheetButton("Why?") {}) {
                Chip(ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع"), answer: .missed, picking: .many) {}
                Chip(ChipLabel(english: "manṣūb", arabic: "مَنْصُوب"), answer: .rest, picking: .many) {}
                Chip(ChipLabel(english: "mabnī — no iʿrāb", arabic: "مَبْنِيّ"), answer: .wrong, picking: .many) {}
            }
            AxisGroup("Who the doer can be", mark: .tick, level: .top, isCollapsed: true) {
                Chip(ChipLabel(english: "he", arabic: "هُوَ"), answer: .correct, picking: .many) {}
            }
        }
    }

    private var voiceCard: some View {
        WhyCard(
            title: "Voice",
            pickedHead: "You picked", picked: [ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف")],
            rightHead: "It is", right: [ChipLabel(english: "majhūl", arabic: "مَجْهُول")],
            words: WhyCardWordPair(picked: "يَكْتُبُ", pickedLetters: [0, 2], right: "يُكْتَبُ", rightLetters: [0, 2]),
            tip: TipLine(rule: "A ḍamma on the prefix means majhūl. Any other vowel means maʿrūf.",
                         arabicExample: ["يُكْتَبُ", "يَكْتُبُ"]),
            close: AnswerSheetButton("Got it") {})
    }

    private var irabCard: some View {
        WhyCard(
            title: "Iʿrāb",
            pickedHead: "You picked", picked: [ChipLabel(english: "mabnī — no iʿrāb", arabic: "مَبْنِيّ")],
            rightHead: "It is", right: [ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع")],
            words: nil,
            tip: TipLine(rule: "Only the nūn of هُنَّ and أَنْتُنَّ makes a muḍāriʿ mabnī. "
                            + "Any other muḍāriʿ is marfūʿ, manṣūb or majzūm.",
                         arabicExample: ["يَكْتُبْنَ", "يَكْتُبُ"]),
            close: AnswerSheetButton("Got it") {})
    }
}
