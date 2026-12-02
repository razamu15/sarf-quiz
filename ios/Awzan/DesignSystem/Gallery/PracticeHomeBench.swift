// The gallery's pages for the Practice and Home components: chart scope, disclosure cards, setup bar, stats, drills, list rows, quote, titles.

import SwiftUI

/// Every Practice and Home component in every state, on six gallery pages, each
/// packed to fit one screen so a screenshot shows all of it. The words and numbers are
/// the design previews' and the spec's; the stats are sample history.
///
/// CHOICE: six pages, not one, because the components fill six screens and a
/// screenshot does not scroll. Their ids are `chart-scope`, `disclosure-card`,
/// `setup-bar`, `stat-strip`, `drill-card` and `list-and-quote`; PracticeHomeBenchTests
/// pins them.
///
/// CHOICE: the components' previews draw these samples too, so each sample is
/// written once.
///
/// Used by: DesignSystemGallery, as those six benches; the previews of ChartScope,
/// DisclosureCard, SetupBar, StatStrip, DrillCard, ListRow, ListGroup and Quote, for
/// their samples.
enum PracticeHomeBench {
    // MARK: - Chart scope

    /// Practice's title, then the chart scope of the default setup, of the māḍī alone
    /// and of the amr alone.
    ///
    /// Used by: the chart-scope page.
    @MainActor static var chartScopePage: some View {
        VStack(alignment: .leading, spacing: Midad.space6) {
            ScreenTitle("Practice")
            scopeOfTheDefaultSetup
            scopeOfTheMadiAlone
            scopeOfTheAmrAlone
        }
    }

    /// māḍī and muḍāriʿ, marfūʿ, maʿrūf: every axis applying.
    ///
    /// Used by: the chart-scope page, and ChartScope's previews.
    @MainActor static var scopeOfTheDefaultSetup: some View {
        ChartScope(
            tense: tenseAxis(madi: true, mudari: true, amr: false, hint: nil),
            mood: ChartScopeAxis("Iʿrāb", hint: nil, applies: true, chips: moodChips),
            voice: ChartScopeAxis("Voice", hint: nil, applies: true, chips: voiceChips)
        )
    }

    /// The māḍī alone: no Iʿrāb row, and a line under Tense saying how to bring it.
    ///
    /// Used by: the chart-scope page, and the previews of ChartScope and ChipGroup.
    @MainActor static var scopeOfTheMadiAlone: some View {
        ChartScope(
            tense: tenseAxis(madi: true, mudari: false, amr: false, hint: tickMudariForIrab),
            mood: nil,
            voice: ChartScopeAxis("Voice", hint: nil, applies: true, chips: voiceChips)
        )
    }

    /// The amr alone: no Iʿrāb row, and Voice cannot apply, so its chips are disabled
    /// in place with their choices kept, and a line says how to bring it.
    ///
    /// Used by: the chart-scope page, and ChartScope's previews.
    @MainActor static var scopeOfTheAmrAlone: some View {
        ChartScope(
            tense: tenseAxis(madi: false, mudari: false, amr: true, hint: tickMudariForIrab),
            mood: nil,
            voice: ChartScopeAxis("Voice", hint: "Tick māḍī or muḍāriʿ to choose a voice.",
                                  applies: false, chips: voiceChips)
        )
    }

    private static let tickMudariForIrab = "Tick muḍāriʿ to choose iʿrāb."

    private static func tenseAxis(madi: Bool, mudari: Bool, amr: Bool, hint: String?) -> ChartScopeAxis {
        ChartScopeAxis("Tense", hint: hint, applies: true, chips: [
            ChartScopeChip(ChipLabel(english: "māḍī", arabic: "مَاضٍ"), isSelected: madi) {},
            ChartScopeChip(ChipLabel(english: "muḍāriʿ", arabic: "مُضَارِع"), isSelected: mudari) {},
            ChartScopeChip(ChipLabel(english: "amr", arabic: "أَمْر"), isSelected: amr) {},
        ])
    }

    private static var moodChips: [ChartScopeChip] {
        [
            ChartScopeChip(ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع"), isSelected: true) {},
            ChartScopeChip(ChipLabel(english: "manṣūb", arabic: "مَنْصُوب"), isSelected: false) {},
            ChartScopeChip(ChipLabel(english: "majzūm", arabic: "مَجْزُوم"), isSelected: false) {},
        ]
    }

    private static var voiceChips: [ChartScopeChip] {
        [
            ChartScopeChip(ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف"), isSelected: true) {},
            ChartScopeChip(ChipLabel(english: "majhūl", arabic: "مَجْهُول"), isSelected: false) {},
        ]
    }

    // MARK: - Disclosure cards

    /// Two cards closed, with their lines and answers, one saying a row has nothing
    /// ticked; then the verbs card open on its two chip groups.
    ///
    /// Used by: the disclosure-card page, and DisclosureCard's previews.
    @MainActor static var disclosureCards: some View {
        VStack(spacing: Midad.space5) {
            DisclosureCard("What kind of question", line: "Pick how each word is asked.",
                           answer: [PillLabel("Parse the word", arabic: "تَحْلِيل صَرْفِي")],
                           isExpanded: false, disclosure: cardWords, toggle: {}) { EmptyView() }
            DisclosureCard("Which charts", line: "Choose which tenses, voices and iʿrāb to include.",
                           answer: [PillLabel("No tense ticked")],
                           isExpanded: false, disclosure: cardWords, toggle: {}) { EmptyView() }
            DisclosureCard("Which verbs", line: nil,
                           answer: [PillLabel("Sound", arabic: "سَالِم"), PillLabel("Forms I, II, X")],
                           isExpanded: true, disclosure: cardWords, toggle: {}) { verbGroups }
        }
        .padding(.horizontal, Midad.space4)
    }

    /// Verb type with its line, and Form: two chip groups in their stack.
    @MainActor private static var verbGroups: some View {
        ChipGroupStack {
            ChipGroup("Verb type", hint: "Hamzated and lafīf verbs arrive in a later version.") {
                Chip(ChipLabel(english: "Sound", arabic: "سَالِم"), isSelected: true) {}
                Chip(ChipLabel(english: "Doubled", arabic: "مُضَاعَف"), isSelected: false) {}
                Chip(ChipLabel(english: "Hollow", arabic: "أَجْوَف"), isSelected: false) {}
            }
            ChipGroup("Form", hint: nil) {
                Chip(ChipLabel(numeral: "I", arabic: "مُجَرَّد"), isSelected: true) {}
                Chip(ChipLabel(numeral: "II", arabic: "فَعَّلَ"), isSelected: true) {}
                Chip(ChipLabel(numeral: "III", arabic: "فَاعَلَ"), isSelected: false) {}
                Chip(ChipLabel(numeral: "X", arabic: "اِسْتَفْعَلَ"), isSelected: true) {}
            }
        }
    }

    private static let cardWords = DisclosureWords(expanded: "Expanded", collapsed: "Collapsed",
                                                   hint: "Shows or hides this card's choices")

    // MARK: - Setup bar

    /// The bar with the count on Start, asking and with nothing to ask; then the asks
    /// line closed and open.
    ///
    /// Used by: the setup-bar page.
    @MainActor static var setupBarPage: some View {
        VStack(spacing: Midad.space8) {
            setupBarCountOnStart
            setupBarCountOnStartWithNothing
            setupBarAsking
            setupBarAskingOpen
        }
    }

    /// Sound verbs, forms I, II and X, māḍī and muḍāriʿ, maʿrūf, marfūʿ, with the count
    /// as Start's second line.
    ///
    /// Used by: the setup-bar page, and SetupBar's previews.
    @MainActor static var setupBarCountOnStart: some View {
        setupBar(count: "≈ 1,400", countLabel: "words", asks: askingThreeKinds, mode: .countOnStart)
    }

    /// Nothing left to ask: the line above the row says why, and Start is off with no count.
    ///
    /// Used by: the setup-bar page, and SetupBar's previews.
    @MainActor static var setupBarCountOnStartWithNothing: some View {
        setupBar(count: "Nothing", countLabel: "in scope", asks: .nothing("Nothing — widen the selection"),
                 mode: .countOnStart)
    }

    /// The same setup with the asks line: three kinds live, two retired. Closed.
    ///
    /// Used by: the setup-bar page, and SetupBar's previews.
    @MainActor static var setupBarAsking: some View {
        setupBar(count: "≈ 1,400", countLabel: "words", asks: askingThreeKinds,
                 mode: asksLine(retired: twoRetired, isExpanded: false))
    }

    /// The same bar open: the heading and count, each kind ticked, each reason.
    ///
    /// Used by: the setup-bar page, and SetupBar's previews.
    @MainActor static var setupBarAskingOpen: some View {
        setupBar(count: "≈ 1,400", countLabel: "words", asks: askingThreeKinds,
                 mode: asksLine(retired: twoRetired, isExpanded: true))
    }

    private static let askingThreeKinds = SetupBarAsks.liveKinds([form, tense, doer])

    private static let form = SetupBarAsks.Kind(label: "Form", shortLabel: "Form")
    private static let tense = SetupBarAsks.Kind(label: "Tense", shortLabel: "Tense")
    private static let doer = SetupBarAsks.Kind(label: "Who the doer can be", shortLabel: "Doer")

    private static let twoRetired = [
        RetiredQuestionKind("Iʿrāb", reason: "iʿrāb needs the muḍāriʿ in more than one state"),
        RetiredQuestionKind("Voice", reason: "only one voice reachable"),
    ]

    private static func asksLine(retired: [RetiredQuestionKind], isExpanded: Bool) -> SetupBarMode {
        .asksLine(SetupBarAsksLine(
            heading: "This setup asks", retired: retired,
            notAsked: retired.isEmpty ? nil : "\(retired.count) not asked",
            disclosure: DisclosureWords(expanded: "Expanded", collapsed: "Collapsed",
                                        hint: "Shows or hides each kind, and why some are not asked"),
            isExpanded: .constant(isExpanded)))
    }

    @MainActor private static func setupBar(count: String, countLabel: String, asks: SetupBarAsks,
                                            mode: SetupBarMode) -> some View {
        SetupBar(count: count, countLabel: countLabel, asks: asks, mode: mode,
                 lengthLabel: "How many", lengths: lengths, length: .constant("15"),
                 startLabel: "Start") {}
    }

    private static var lengths: [Segment<String>] {
        [
            Segment("5", english: "5"),
            Segment("15", english: "15"),
            Segment("endless", english: "∞"),
        ]
    }

    // MARK: - Stat strip

    /// Home's title, then the stat strip with a weakest question, without one, and
    /// before the first drill.
    ///
    /// Used by: the stat-strip page.
    @MainActor static var statStripPage: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            ScreenTitle("Sarf Quiz", arabic: "الصَّرْف")
            statsWithWeakest
            statsWithoutWeakest
            statsBeforeTheFirstDrill
        }
    }

    /// The design's sample history: 5, 86, 71%, and Iʿrāb at 58% of 40 answers.
    ///
    /// Used by: the stat-strip page, and StatStrip's previews.
    @MainActor static var statsWithWeakest: some View {
        StatStrip(streak: StatFigure("5", label: "day streak"),
                  thisWeek: StatFigure("86", label: "this week"),
                  accuracy: StatFigure("71%", label: "accuracy"),
                  weakest: WeakestQuestion(heading: "Weakest question", question: "Iʿrāb",
                                           accuracyText: "58% of 40 answers", accuracy: 0.58))
    }

    /// History, but no question with enough answers to name the weakest.
    ///
    /// Used by: the stat-strip page, and StatStrip's previews.
    @MainActor static var statsWithoutWeakest: some View {
        StatStrip(streak: StatFigure("1", label: "day streak"),
                  thisWeek: StatFigure("12", label: "this week"),
                  accuracy: StatFigure("64%", label: "accuracy"),
                  weakest: nil)
    }

    /// Before the first drill.
    ///
    /// Used by: the stat-strip page, and StatStrip's previews.
    @MainActor static var statsBeforeTheFirstDrill: some View {
        StatStrip(noHistory: "No drills yet",
                  explanation: "Your streak, your accuracy and what to work on show up here.")
    }

    // MARK: - Drill cards

    /// The hero drill ready to start, and one that cannot.
    ///
    /// Used by: the drill-card page.
    @MainActor static var drillCardPage: some View {
        VStack(spacing: Midad.space4) {
            weakVerbsDrill
            drillThatCannotStart
        }
    }

    /// The design's hero: Weak verbs, picked up where it was left.
    ///
    /// Used by: the drill-card page, and DrillCard's previews.
    @MainActor static var weakVerbsDrill: some View {
        DrillCard(kicker: "Pick up where you left off", title: "Weak verbs", arabic: "مُعْتَلّ",
                  description: "Hollow, defective and assimilated, mixed.",
                  length: "5 words", quizType: "Parse the word",
                  startLabel: "Start", startDisabledReason: nil) {}
    }

    /// A first run's hero that cannot build its words. The reason is sample text.
    ///
    /// Used by: the drill-card page, and DrillCard's previews.
    @MainActor static var drillThatCannotStart: some View {
        DrillCard(kicker: "Start here", title: "Sound verbs", arabic: "سَالِم",
                  description: "No weak letters — the foundation.",
                  length: "5 words", quizType: "Parse the word",
                  startLabel: "Start",
                  startDisabledReason: "No sound verb can be drawn for this drill.") {}
    }

    // MARK: - Quote

    /// The design's quote, from the Qurʾān.
    ///
    /// Used by: the list-and-quote page, and Quote's previews.
    @MainActor static var quote: some View {
        Quote(arabic: "وَقُل رَّبِّ زِدْنِي عِلْمًا",
              translation: "And say: My Lord, increase me in knowledge.",
              sourceKind: "Qurʾān", source: "Sūrat Ṭāhā 20:114")
    }

    /// A longer quote from the bundled ones, which wraps.
    ///
    /// Used by: Quote's previews.
    @MainActor static var longQuote: some View {
        Quote(arabic: "مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا سَهَّلَ اللَّهُ لَهُ بِهِ طَرِيقًا إِلَى الْجَنَّةِ",
              translation: "Whoever treads a path seeking knowledge, Allah makes easy for him a path to Paradise.",
              sourceKind: "Ḥadīth", source: "Ṣaḥīḥ Muslim 2699")
    }

    // MARK: - List rows, and the page they share with the quote

    /// Home's other drills and a settings row, then the quote.
    ///
    /// Used by: the list-and-quote page.
    @MainActor static var listAndQuotePage: some View {
        VStack(spacing: Midad.space4) {
            otherDrills
            quote
        }
    }

    /// Home's other two drills, then a settings row with no Arabic, in a group of its own.
    ///
    /// Used by: the list-and-quote page, and the previews of ListRow and ListGroup.
    @MainActor static var otherDrills: some View {
        VStack(spacing: Midad.space4) {
            ListGroup {
                ListRow("Sound verbs", arabic: "سَالِم", subtitle: "No weak letters — the foundation.") {}
                ListRow("Mazīd fīhi", arabic: "مَزِيد فِيه", subtitle: "The derived forms II–X, shuffled.") {}
            }
            ListGroup {
                ListRow("Default quiz length", subtitle: "15") {}
            }
        }
    }
}
