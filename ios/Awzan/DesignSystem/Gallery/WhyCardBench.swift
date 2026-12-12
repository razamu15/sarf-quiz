// The gallery's pages for the Why? button and card: missed rows with their buttons, the card with every thing its columns can hold, and each at the largest text.

import SwiftUI

/// The Why? pieces, a page at a time: يُكْتَبُ's card with the Voice and Iʿrāb rows
/// missed and their buttons, then a card for each thing the columns can hold. Each card
/// with words has a page at the largest text, and the new boxes one at Night.
///
///     why-card             يَكْتُبُ beside يُكْتَبُ
///     why-card-particle    لَنْ يَكْتُبَ beside لَمْ يَكْتُبْ
///     why-card-long        لَنْ يَسْتَنْصِرُوا beside يَسْتَنْصِرُونَ
///     why-card-made-up     يُدَالَى in a dashed box, not a form we list for this verb
///     why-card-no-word     there is no command for هُنَّ, beside نَوَّلْنَ
///     why-card-no-words    two wrong chips, the labels alone
///
/// CHOICE: a bench of its own, as the quiz's pages already fill their file.
///
/// Used by: DesignSystemGallery, through `benches`.
struct WhyCardBench: View {
    /// One page. The raw value is the name a screenshot asks for.
    enum Page: String, CaseIterable {
        case rows = "why-rows"
        case card = "why-card"
        case particle = "why-card-particle"
        case long = "why-card-long"
        case madeUp = "why-card-made-up"
        case noWord = "why-card-no-word"
        case noWords = "why-card-no-words"
        case cardLargest = "why-card-largest"
        case particleLargest = "why-card-particle-largest"
        case longLargest = "why-card-long-largest"
        case madeUpLargest = "why-card-made-up-largest"
        case noWordLargest = "why-card-no-word-largest"
        case particleNight = "why-card-particle-night"
        case madeUpNight = "why-card-made-up-night"
        case noWordNight = "why-card-no-word-night"

        var title: String {
            switch self {
            case .rows: "Why? · missed rows"
            case .card: "Why? · two words"
            case .particle: "Why? · two particles"
            case .long: "Why? · a long word"
            case .madeUp: "Why? · a made-up word"
            case .noWord: "Why? · no word, and why"
            case .noWords: "Why? · labels alone"
            case .cardLargest: "Why? · two words, largest text"
            case .particleLargest: "Why? · two particles, largest text"
            case .longLargest: "Why? · a long word, largest text"
            case .madeUpLargest: "Why? · a made-up word, largest text"
            case .noWordLargest: "Why? · no word, largest text"
            case .particleNight: "Why? · two particles, Night"
            case .madeUpNight: "Why? · a made-up word, Night"
            case .noWordNight: "Why? · no word, Night"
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
        case .particle: particleCard.frame(height: 640)
        case .long: longCard.frame(height: 640)
        case .madeUp: madeUpCard.frame(height: 640)
        case .noWord: noWordCard.frame(height: 640)
        case .noWords: noWordsCard.frame(height: 640)
        case .cardLargest: largest(voiceCard)
        case .particleLargest: largest(particleCard)
        case .longLargest: largest(longCard)
        case .madeUpLargest: largest(madeUpCard)
        case .noWordLargest: largest(noWordCard)
        case .particleNight: night(particleCard)
        case .madeUpNight: night(madeUpCard)
        case .noWordNight: night(noWordCard)
        }
    }

    private func largest(_ card: some View) -> some View {
        card.frame(height: 1400).environment(\.dynamicTypeSize, .accessibility5)
    }

    private func night(_ card: some View) -> some View {
        card.frame(height: 640).preferredColorScheme(.dark)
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
            AxisGroup("Pronoun", mark: .tick, level: .top, isCollapsed: true) {
                Chip(ChipLabel(english: "he", arabic: "هُوَ"), answer: .correct, picking: .many) {}
            }
        }
    }

    /// One card, with the heads and button the quiz gives it.
    private func card(_ title: String, head: String = "You picked", picked: [ChipLabel], right: [ChipLabel],
                      words: WhyCardWords?, tip: TipLine) -> some View {
        WhyCard(title: title, pickedHead: head, picked: picked, rightHead: "It is", right: right, words: words, tip: tip,
                close: AnswerSheetButton("Got it") {})
    }

    private var voiceCard: some View {
        card("Voice", picked: [ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف")],
             right: [ChipLabel(english: "majhūl", arabic: "مَجْهُول")],
             words: WhyCardWords(picked: .made(WhyCardWord(particle: nil, word: "يَكْتُبُ", differingLetters: [0, 2])),
                                 right: WhyCardWord(particle: nil, word: "يُكْتَبُ", differingLetters: [0, 2])),
             tip: TipLine(rule: "A ḍamma on the prefix means majhūl. Any other vowel means maʿrūf.",
                          arabicExample: ["يُكْتَبُ", "يَكْتُبُ"]))
    }

    private var particleCard: some View {
        card("Iʿrāb", picked: [ChipLabel(english: "manṣūb", arabic: "مَنْصُوب")],
             right: [ChipLabel(english: "majzūm", arabic: "مَجْزُوم")],
             words: WhyCardWords(picked: .made(WhyCardWord(particle: "لَنْ", word: "يَكْتُبَ", differingLetters: [3])),
                                 right: WhyCardWord(particle: "لَمْ", word: "يَكْتُبْ", differingLetters: [3])),
             tip: TipLine(rule: "The last letter has a ḍamma for marfūʿ, a fatḥa for manṣūb, a sukūn for majzūm.",
                          arabicExample: ["يَكْتُبُ", "لَنْ يَكْتُبَ", "لَمْ يَكْتُبْ"]))
    }

    private var longCard: some View {
        card("Iʿrāb", picked: [ChipLabel(english: "manṣūb", arabic: "مَنْصُوب")],
             right: [ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع")],
             words: WhyCardWords(
                picked: .made(WhyCardWord(particle: "لَنْ", word: "يَسْتَنْصِرُوا", differingLetters: [7])),
                right: WhyCardWord(particle: nil, word: "يَسْتَنْصِرُونَ", differingLetters: [7])),
             tip: TipLine(rule: "The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it.",
                          arabicExample: ["يَكْتُبُونَ", "لَنْ يَكْتُبُوا"]))
    }

    private var madeUpCard: some View {
        card("Form", head: "It would be", picked: [ChipLabel(numeral: "III", arabic: "فَاعَلَ")],
             right: [ChipLabel(numeral: "II", arabic: "فَعَّلَ")],
             words: WhyCardWords(
                picked: .wouldBe(WhyCardWord(particle: nil, word: "يُدَالَى", differingLetters: [2, 3]),
                                 note: "not a form we list for this verb"),
                right: WhyCardWord(particle: nil, word: "يُدَلَّى", differingLetters: [2])),
             tip: TipLine(rule: "A shadda on the middle root letter means Form II.", arabicExample: ["كَتَّبَ"]))
    }

    private var noWordCard: some View {
        card("Tense", picked: [ChipLabel(english: "command", arabic: "أَمْر")],
             right: [ChipLabel(english: "past", arabic: "مَاضٍ")],
             words: WhyCardWords(picked: .noWord(reason: "there is no command for هُنَّ"),
                                 right: WhyCardWord(particle: nil, word: "نَوَّلْنَ", differingLetters: [])),
             tip: TipLine(rule: "If one of أ ن ي ت is in front of the root, the verb is a muḍāriʿ.",
                          arabicExample: ["نَصَرَ", "يَنْصُرُ"]))
    }

    private var noWordsCard: some View {
        card("Iʿrāb", picked: [ChipLabel(english: "manṣūb", arabic: "مَنْصُوب"),
                               ChipLabel(english: "majzūm", arabic: "مَجْزُوم")],
             right: [ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع")],
             words: nil,
             tip: TipLine(rule: "The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it.",
                          arabicExample: ["يَكْتُبُونَ", "لَنْ يَكْتُبُوا"]))
    }
}
