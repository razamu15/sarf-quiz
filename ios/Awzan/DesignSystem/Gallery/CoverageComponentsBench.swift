// The gallery's pages for what a student has covered: example words, topic cards, tick rows and sections, level cards, and the line for what is left out.

import SwiftUI

/// Each component in every state, one gallery page each and the same page in Night, short
/// enough for one screenshot.
/// The components' previews draw these samples too.
///
/// Used by: DesignSystemGallery, as the benches below; the previews of ExampleWordsRow,
/// TopicCard, TickRow, TickSection, LevelCard and NotCoveredYetRow; CoverageComponentsBenchTests.
@MainActor
enum CoverageComponentsBench {
    static let benches: [GalleryBench] =
        paperAndNight(id: "example-words", title: "Covered · example words") { exampleWords }
        + paperAndNight(id: "topic-card", title: "Covered · topic cards") { topicCards }
        + paperAndNight(id: "tick-row", title: "Covered · tick rows") { tickRows }
        + paperAndNight(id: "tick-section", title: "Covered · tick sections") { tickSections }
        + paperAndNight(id: "level-card", title: "Covered · level cards") { levelCards }
        + paperAndNight(id: "not-covered-yet", title: "Covered · not covered yet") { notCoveredYetRows }

    /// A page as the simulator shows it, and one that is always in Night: `tick-row`, `tick-row-night`.
    private static func paperAndNight(
        id: String,
        title: String,
        @ViewBuilder content: @escaping () -> some View
    ) -> [GalleryBench] {
        [
            GalleryBench(id: id, title: title, content: content),
            GalleryBench(id: "\(id)-night", title: "\(title), Night") { content().preferredColorScheme(.dark) },
        ]
    }

    private static let pastWords = ["كَتَبَ", "كَتَبَا", "كَتَبُوا"]
    private static let presentWords = ["يَكْتُبُ", "يَكْتُبَانِ", "يَكْتُبُونَ"]
    private static let foldWords = DisclosureWords(expanded: "Expanded", collapsed: "Collapsed",
                                                   hint: "Shows or hides the rows")

    /// The three looks, each on the ground it is for.
    static var exampleWords: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            ExampleWordsRow(pastWords, look: .boxes)
                .padding(Midad.space4)
                .background(Midad.raised)
            ExampleWordsRow(presentWords, look: .boxesOnTint)
                .padding(Midad.space4)
                .background(Midad.selectSoft)
            ExampleWordsRow(["كَتَبَ", "نَصَرَ", "فَتَحَ"], look: .plain)
        }
    }

    /// Ticked, not ticked, a long name, Add, and a card that is only read.
    static var topicCards: some View {
        VStack(spacing: Midad.space3) {
            TopicCard("The past", termLatin: "māḍī", termArabic: "مَاضٍ", words: pastWords,
                      accessory: .tick(isTicked: true) {})
            TopicCard("The present", termLatin: "muḍāriʿ", termArabic: "مُضَارِع", words: presentWords,
                      accessory: .tick(isTicked: false) {})
            TopicCard("Manṣūb and majzūm", termLatin: "manṣūb, majzūm", termArabic: "مَنْصُوب وَمَجْزُوم",
                      words: ["لَنْ يَكْتُبَ", "لَمْ يَكْتُبْ"], accessory: .add(label: "Add") {})
            TopicCard("The present", termLatin: "muḍāriʿ", termArabic: "مُضَارِع", words: presentWords,
                      accessory: .add(label: "Add") {})
            TopicCard("The command", termLatin: nil, termArabic: "أَمْر", words: [], accessory: nil)
        }
    }

    /// Every kind of row, in one card with no heading.
    static var tickRows: some View {
        TickSection {
            TickRow(included: "The past", detail: nil, trailing: .note("Included"))
            TickRow(included: "The present", detail: "with iʿrāb", trailing: .note("Included"))
            TickRow("Sound", detail: nil, trailing: .arabic("سَالِم"), isTicked: true) {}
            TickRow("Weak", detail: nil, trailing: .arabic("مُعْتَلّ"), isTicked: false) {}
            TickRow("Derived nouns, the doer and the done-to", detail: "with the maṣdar",
                    trailing: .arabic("مُشْتَقَّات"), isTicked: false) {}
            TickRow("Common verbs only", detail: nil, trailing: nil, isTicked: true) {}
            TickRow("Forms", value: "Form I") {}
        }
    }

    /// A link with its summary, an open section that folds, one folded, two columns, and a row alone.
    static var tickSections: some View {
        VStack(spacing: Midad.space3) {
            TickSection("Charts", selectAll: TickSectionSelectAll("All", isTicked: true) {},
                        opener: .link(label: "Customize") {}, summary: "Past · Present · Command · Passive",
                        isExpanded: false, layout: .list) { EmptyView() }
            TickSection("Kinds of verb", selectAll: nil, opener: nil, summary: nil,
                        isExpanded: true, layout: .list) {
                TickRow("Sound", detail: nil, trailing: .arabic("سَالِم"), isTicked: true) {}
                TickRow("Weak", detail: nil, trailing: .arabic("مُعْتَلّ"), isTicked: false) {}
            }
            TickSection("Forms", selectAll: TickSectionSelectAll("All", isTicked: false) {},
                        opener: .fold(words: foldWords) {}, summary: nil,
                        isExpanded: true, layout: .twoColumns) { formRows }
            TickSection("Kinds of verb", selectAll: TickSectionSelectAll("All", isTicked: true) {},
                        opener: .fold(words: foldWords) {}, summary: nil,
                        isExpanded: false, layout: .list) { EmptyView() }
            TickSection { TickRow("Forms", value: "Form I") {} }
        }
    }

    @ViewBuilder private static var formRows: some View {
        TickRow("I", detail: nil, trailing: .arabic("فَعَلَ"), isTicked: true) {}
        TickRow("II", detail: nil, trailing: .arabic("فَعَّلَ"), isTicked: true) {}
        TickRow("III", detail: nil, trailing: .arabic("فَاعَلَ"), isTicked: true) {}
        TickRow("IV", detail: nil, trailing: .arabic("أَفْعَلَ"), isTicked: true) {}
        TickRow("V", detail: nil, trailing: .arabic("تَفَعَّلَ"), isTicked: true) {}
        TickRow("VI", detail: nil, trailing: .arabic("تَفَاعَلَ"), isTicked: true) {}
        TickRow("VII", detail: nil, trailing: .arabic("اِنْفَعَلَ"), isTicked: false) {}
        TickRow("VIII", detail: nil, trailing: .arabic("اِفْتَعَلَ"), isTicked: false) {}
        TickRow("X", detail: nil, trailing: .arabic("اِسْتَفْعَلَ"), isTicked: false) {}
    }

    /// The first picked, two not.
    static var levelCards: some View {
        VStack(spacing: Midad.space3) {
            LevelCard("Beginner", arabic: "كَتَبَ",
                      sentence: "I’m new to ṣarf, or still learning my first verb tables.", isPicked: true) {}
            LevelCard("Intermediate", arabic: "يُنْصَرُ",
                      sentence: "I know the past and present tables, and I’m working through the rest.",
                      isPicked: false) {}
            LevelCard("Advanced", arabic: "اِسْتَفْعَلَ",
                      sentence: "I know the tables. I want to practise weak verbs and the mazīd fīhi forms.",
                      isPicked: false) {}
        }
    }

    /// A short line and one that wraps, each at the foot of a card.
    static var notCoveredYetRows: some View {
        VStack(spacing: Midad.space3) {
            cardFoot("6 tables")
            cardFoot("the command, the passive, derived nouns")
        }
    }

    private static func cardFoot(_ detail: String) -> some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            Pill("The past", arabic: "كَتَبَ كَتَبَا كَتَبُوا")
            NotCoveredYetRow("Not covered yet", detail: detail) {}
        }
        .padding(.horizontal, Midad.space4)
        .padding(.top, Midad.space4)
        .outlinedCardSurface(isPicked: false)
    }
}
