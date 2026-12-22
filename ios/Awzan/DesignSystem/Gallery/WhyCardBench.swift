// The gallery's pages for the Explain button and card: missed rows with their buttons, the card with every thing its columns can hold, the list of right answers, and each at the largest text.

import SwiftUI

/// The Explain pieces, a page at a time: يُكْتَبُ's card with the Voice and Iʿrāb rows
/// missed and their buttons, then a card for each thing the columns can hold. Each card
/// with words has a page at the largest text, and the new boxes one at Night.
///
///     why-card             يَكْتُبُ beside يُكْتَبُ
///     why-card-particle    لَنْ يَكْتُبَ beside لَمْ يَكْتُبْ
///     why-card-long        لَنْ يَسْتَنْصِرُوا beside يَسْتَنْصِرُونَ
///     why-card-made-up     يُدَالَى in a dashed box, not a form we list for this verb
///     why-card-no-word     there is no command for هُنَّ, beside نَوَّلْنَ
///     why-card-mabni       mabnī picked, with its no iʿrāb tag, beside تَنْصُرُ
///     why-card-no-words    two wrong chips, the labels alone
///     why-card-both-right  a wrong chip against two right ones
///     why-card-found       تُحَاجَيْنَ, marfūʿ found and mabnī missed
///     why-card-found-three تُسَامِي, two of its three iʿrābs found
///     why-card-found-voice بِعْتَ, its two voices told apart by their English
///     why-card-found-person تَنْصُرُ's Person row: 3rd person found, 2nd person missed
///     why-card-table       تَنْصُرُ's Pronoun row, with the button that opens the full table
///
/// The last five cards are in WhyCardBench+RightAnswers.swift.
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
        case mabni = "why-card-mabni"
        case noWords = "why-card-no-words"
        case bothRight = "why-card-both-right"
        case found = "why-card-found"
        case foundThree = "why-card-found-three"
        case foundVoice = "why-card-found-voice"
        case foundPerson = "why-card-found-person"
        case table = "why-card-table"
        case cardLargest = "why-card-largest"
        case particleLargest = "why-card-particle-largest"
        case longLargest = "why-card-long-largest"
        case madeUpLargest = "why-card-made-up-largest"
        case noWordLargest = "why-card-no-word-largest"
        case mabniLargest = "why-card-mabni-largest"
        case foundLargest = "why-card-found-largest"
        case foundThreeLargest = "why-card-found-three-largest"
        case foundVoiceLargest = "why-card-found-voice-largest"
        case particleNight = "why-card-particle-night"
        case madeUpNight = "why-card-made-up-night"
        case noWordNight = "why-card-no-word-night"
        case mabniNight = "why-card-mabni-night"
        case foundNight = "why-card-found-night"
        case foundVoiceNight = "why-card-found-voice-night"

        var title: String {
            switch self {
            case .rows: "Explain · missed rows"
            case .card: "Explain · two words"
            case .particle: "Explain · two particles"
            case .long: "Explain · a long word"
            case .madeUp: "Explain · a made-up word"
            case .noWord: "Explain · no word, and why"
            case .mabni: "Explain · mabnī picked"
            case .noWords: "Explain · labels alone"
            case .bothRight: "Explain · two right chips"
            case .found: "Explain · one of two found"
            case .foundThree: "Explain · two of three found"
            case .foundVoice: "Explain · one of two voices found"
            case .foundPerson: "Explain · one of two persons found"
            case .table: "Explain · with See the full table"
            case .cardLargest: "Explain · two words, largest text"
            case .particleLargest: "Explain · two particles, largest text"
            case .longLargest: "Explain · a long word, largest text"
            case .madeUpLargest: "Explain · a made-up word, largest text"
            case .noWordLargest: "Explain · no word, largest text"
            case .mabniLargest: "Explain · mabnī picked, largest text"
            case .foundLargest: "Explain · one of two found, largest text"
            case .foundThreeLargest: "Explain · two of three found, largest text"
            case .foundVoiceLargest: "Explain · one of two voices found, largest text"
            case .particleNight: "Explain · two particles, Night"
            case .madeUpNight: "Explain · a made-up word, Night"
            case .noWordNight: "Explain · no word, Night"
            case .mabniNight: "Explain · mabnī picked, Night"
            case .foundNight: "Explain · one of two found, Night"
            case .foundVoiceNight: "Explain · one of two voices found, Night"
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
        case .mabni: mabniCard.frame(height: 640)
        case .noWords: noWordsCard.frame(height: 640)
        case .bothRight: bothRightCard.frame(height: 640)
        case .found: Self.foundCard.frame(height: 640)
        case .foundThree: Self.foundThreeCard.frame(height: 640)
        case .foundVoice: Self.foundVoiceCard.frame(height: 640)
        case .foundPerson: Self.foundPersonCard.frame(height: 640)
        case .table: Self.foundPronounCard.frame(height: 680)
        case .cardLargest: largest(voiceCard)
        case .particleLargest: largest(particleCard)
        case .longLargest: largest(longCard)
        case .madeUpLargest: largest(madeUpCard)
        case .noWordLargest: largest(noWordCard)
        case .mabniLargest: largest(mabniCard)
        case .foundLargest: largest(Self.foundCard)
        case .foundThreeLargest: largest(Self.foundThreeCard)
        case .foundVoiceLargest: largest(Self.foundVoiceCard)
        case .particleNight: night(particleCard)
        case .madeUpNight: night(madeUpCard)
        case .noWordNight: night(noWordCard)
        case .mabniNight: night(mabniCard)
        case .foundNight: night(Self.foundCard)
        case .foundVoiceNight: night(Self.foundVoiceCard)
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
            AxisGroup("Form", mark: .tick, level: .top) {
                Chip(ChipLabel(numeral: "I", arabic: "مُجَرَّد"), answer: .correct, picking: .one) {}
                Chip(ChipLabel(numeral: "II", arabic: "فَعَّلَ"), answer: .rest, picking: .one) {}
            }
            AxisGroup("Voice", mark: .cross, level: .top, why: AnswerSheetButton("Explain") {}) {
                Chip(ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف"), answer: .wrong, picking: .many) {}
                Chip(ChipLabel(english: "majhūl", arabic: "مَجْهُول"), answer: .missed, picking: .many) {}
            }
            AxisGroup("Iʿrāb", mark: .cross, level: .top, why: AnswerSheetButton("Explain") {}) {
                Chip(ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع"), answer: .missed, picking: .many) {}
                Chip(ChipLabel(english: "manṣūb", arabic: "مَنْصُوب"), answer: .rest, picking: .many) {}
                Chip(ChipLabel(english: "mabnī", arabic: "مَبْنِيّ", note: "no iʿrāb"), answer: .wrong, picking: .many) {}
            }
            AxisGroup("Pronoun", mark: .tick, level: .top) {
                Chip(ChipLabel(english: "he", arabic: "هُوَ"), answer: .correct, picking: .many) {}
            }
        }
    }

    /// One card of two columns, with the heads and button the quiz gives it.
    private func card(_ title: String, head: String = "You picked", picked: [ChipLabel], rightHead: String = "It is",
                      right: [ChipLabel], words: WhyCardWords?, tip: TipLine) -> some View {
        WhyCard(title: title,
                contents: .pickedAgainstRight(pickedHead: head, picked: picked, rightHead: rightHead, right: right,
                                              words: words),
                tip: tip, close: AnswerSheetButton("Got it") {})
    }

    private var voiceCard: some View {
        card("Voice", picked: [ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف")],
             right: [ChipLabel(english: "majhūl", arabic: "مَجْهُول")],
             words: WhyCardWords(picked: .made(WhyCardWord(particle: nil, word: "يَكْتُبُ", differingLetters: [0, 2])),
                                 right: WhyCardWord(particle: nil, word: "يُكْتَبُ", differingLetters: [0, 2])),
             tip: TipLine(rule: "A ḍamma on the prefix means majhūl. A fatḥa means maʿrūf.",
                          arabicExample: ["يُنْصَرُ", "يَنْصُرُ"]))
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
             tip: TipLine(rule: "The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it. Only the nūn "
                          + "of هُنَّ and أَنْتُنَّ always stays, because they're mabnī.",
                          arabicExample: ["يَنْصُرُونَ", "لَنْ يَنْصُرُوا"]))
    }

    private var madeUpCard: some View {
        card("Form", head: "It would be", picked: [ChipLabel(numeral: "III", arabic: "فَاعَلَ")],
             right: [ChipLabel(numeral: "II", arabic: "فَعَّلَ")],
             words: WhyCardWords(
                picked: .wouldBe(WhyCardWord(particle: nil, word: "يُدَالَى", differingLetters: [2, 3]),
                                 note: WhyCardNote("not a form we list for this verb")),
                right: WhyCardWord(particle: nil, word: "يُدَلَّى", differingLetters: [2])),
             tip: TipLine(rule: "A shadda on the middle root letter means Form II.", arabicExample: ["كَتَّبَ"]))
    }

    private var noWordCard: some View {
        card("Tense", picked: [ChipLabel(english: "command", arabic: "أَمْر")],
             right: [ChipLabel(english: "past", arabic: "مَاضٍ")],
             words: WhyCardWords(picked: .noWord(reason: WhyCardNote("there is no command", "for هُنَّ")),
                                 right: WhyCardWord(particle: nil, word: "نَوَّلْنَ", differingLetters: [])),
             tip: TipLine(rule: "If one of أ ن ي ت is in front of the root, the verb is a muḍāriʿ.",
                          arabicExample: ["نَصَرَ", "يَنْصُرُ"]))
    }

    /// تَنْصُرُ with mabnī picked: the note in its tag, and the line in its two phrases.
    private var mabniCard: some View {
        card("Iʿrāb", picked: [ChipLabel(english: "mabnī", arabic: "مَبْنِيّ", note: "no iʿrāb")],
             right: [ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع")],
             words: WhyCardWords(picked: .noWord(reason: WhyCardNote("a present is mabnī", "only for هُنَّ and أَنْتُنَّ")),
                                 right: WhyCardWord(particle: nil, word: "تَنْصُرُ", differingLetters: [])),
             tip: TipLine(rule: "The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it. Only the nūn "
                          + "of هُنَّ and أَنْتُنَّ always stays, because they're mabnī.",
                          arabicExample: ["يَنْصُرُونَ", "لَنْ يَنْصُرُوا"]))
    }

    private var noWordsCard: some View {
        card("Iʿrāb", picked: [ChipLabel(english: "manṣūb", arabic: "مَنْصُوب"),
                               ChipLabel(english: "majzūm", arabic: "مَجْزُوم")],
             right: [ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع")],
             words: nil,
             tip: TipLine(rule: "The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it. Only the nūn "
                          + "of هُنَّ and أَنْتُنَّ always stays, because they're mabnī.",
                          arabicExample: ["يَنْصُرُونَ", "لَنْ يَنْصُرُوا"]))
    }

    private var bothRightCard: some View {
        card("Iʿrāb", picked: [ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع")], rightHead: "Both are right",
             right: [ChipLabel(english: "manṣūb", arabic: "مَنْصُوب"), ChipLabel(english: "majzūm", arabic: "مَجْزُوم")],
             words: WhyCardWords(picked: .made(WhyCardWord(particle: nil, word: "يَكْتُبُونَ", differingLetters: [5])),
                                 right: WhyCardWord(particle: nil, word: "يَكْتُبُوا", differingLetters: [5])),
             tip: TipLine(rule: "The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it. Only the nūn "
                          + "of هُنَّ and أَنْتُنَّ always stays, because they're mabnī.",
                          arabicExample: ["يَنْصُرُونَ", "لَنْ يَنْصُرُوا"]))
    }
}
