// The gallery's pages for the Practice and Home components: chart scope, setup bar, stats, drills, list rows, quote, titles.

import SwiftUI

/// Every Practice and Home component in every state, on five gallery pages, each
/// packed to fit one screen so a screenshot shows all of it. The words and numbers are
/// the design previews' and the spec's; the stats are sample history.
///
/// CHOICE: five pages, not one, because the components fill five screens and a
/// screenshot does not scroll. Their ids are `chart-scope`, `setup-bar`, `stat-strip`,
/// `drill-card` and `list-and-quote`; PracticeHomeBenchTests pins them.
///
/// CHOICE: the components' previews draw these samples too, so each sample is
/// written once.
///
/// Used by: DesignSystemGallery, as those five benches; the previews of ChartScope,
/// SetupBar, StatStrip, DrillCard, ListRow, ListGroup and Quote, for their samples.
enum PracticeHomeBench {
    // MARK: - Chart scope

    /// Practice's title, then the chart scope of the default setup and of the amr alone.
    ///
    /// Used by: the chart-scope page.
    @MainActor static var chartScopePage: some View {
        VStack(alignment: .leading, spacing: Midad.space6) {
            ScreenTitle("Practice")
            scopeOfTheDefaultSetup
            scopeOfTheAmrAlone
        }
    }

    /// māḍī and muḍāriʿ, marfūʿ, maʿrūf: two charts, every axis applying.
    ///
    /// Used by: the chart-scope page, and ChartScope's previews.
    @MainActor static var scopeOfTheDefaultSetup: some View {
        ChartScope(
            tense: tenseAxis(madi: true, mudari: true, amr: false),
            mood: ChartScopeAxis("Iʿrāb", note: "of the muḍāriʿ", hint: nil, applies: true, chips: moodChips),
            voice: ChartScopeAxis("Voice", note: nil, hint: nil, applies: true, chips: voiceChips),
            count: "2 of 9", countLabel: "charts in scope"
        )
    }

    /// The amr alone: Iʿrāb and Voice cannot apply, so their chips are disabled in
    /// place with their choices kept and shown, and Voice says why.
    ///
    /// Used by: the chart-scope page, and ChartScope's previews.
    @MainActor static var scopeOfTheAmrAlone: some View {
        ChartScope(
            tense: tenseAxis(madi: false, mudari: false, amr: true),
            mood: ChartScopeAxis("Iʿrāb", note: "needs the muḍāriʿ", hint: nil, applies: false, chips: moodChips),
            voice: ChartScopeAxis("Voice", note: nil,
                                  hint: "The amr has neither voice nor iʿrāb — it is one chart on its own.",
                                  applies: false, chips: voiceChips),
            count: "1 of 9", countLabel: "charts in scope"
        )
    }

    private static func tenseAxis(madi: Bool, mudari: Bool, amr: Bool) -> ChartScopeAxis {
        ChartScopeAxis("Tense", note: nil, hint: nil, applies: true, chips: [
            ChartScopeChip(ChipLabel(english: "māḍī", arabic: "مَاضٍ"), isSelected: madi) {},
            ChartScopeChip(ChipLabel(english: "muḍāriʿ", arabic: "مُضَارِع"), isSelected: mudari) {},
            ChartScopeChip(ChipLabel(english: "amr", arabic: "أَمْر"), isSelected: amr) {},
        ])
    }

    private static var moodChips: [ChartScopeChip] {
        [
            ChartScopeChip(ChipLabel(english: "marfūʿ"), isSelected: true) {},
            ChartScopeChip(ChipLabel(english: "manṣūb"), isSelected: false) {},
            ChartScopeChip(ChipLabel(english: "majzūm"), isSelected: false) {},
        ]
    }

    private static var voiceChips: [ChartScopeChip] {
        [
            ChartScopeChip(ChipLabel(english: "maʿrūf"), isSelected: true) {},
            ChartScopeChip(ChipLabel(english: "majhūl"), isSelected: false) {},
        ]
    }

    // MARK: - Setup bar

    /// The bar asking three kinds closed and open, then the bar with nothing to ask
    /// closed: its line says why Start is off.
    ///
    /// Used by: the setup-bar page.
    @MainActor static var setupBarPage: some View {
        VStack(spacing: Midad.space8) {
            setupBarAsking
            setupBarAskingOpen
            setupBarWithNothing
        }
    }

    /// Sound verbs, forms I, II and X, māḍī and muḍāriʿ, maʿrūf, marfūʿ: three kinds
    /// live, two retired. Closed.
    ///
    /// Used by: the setup-bar page, and SetupBar's previews.
    @MainActor static var setupBarAsking: some View {
        setupBar(count: "≈ 1,400", countLabel: "words",
                 asks: askingThreeKinds, retired: twoRetired)
    }

    /// The same bar open: the heading and count, each kind ticked, each reason.
    ///
    /// Used by: the setup-bar page, and SetupBar's previews.
    @MainActor static var setupBarAskingOpen: some View {
        setupBar(count: "≈ 1,400", countLabel: "words",
                 asks: askingThreeKinds, retired: twoRetired, isExpanded: true)
    }

    private static let askingThreeKinds = SetupBarAsks.liveKinds([form, tense, doer])

    private static let form = SetupBarAsks.Kind(label: "Form", shortLabel: "Form")
    private static let tense = SetupBarAsks.Kind(label: "Tense", shortLabel: "Tense")
    private static let doer = SetupBarAsks.Kind(label: "Who the doer can be", shortLabel: "Doer")

    private static let twoRetired = [
        RetiredQuestionKind("Iʿrāb", reason: "iʿrāb needs the muḍāriʿ in more than one state"),
        RetiredQuestionKind("Voice", reason: "only one voice reachable"),
    ]

    /// The same setup with the māḍī dropped: two kinds left, three reasons. Open.
    ///
    /// Used by: SetupBar's previews.
    @MainActor static var setupBarNarrowed: some View {
        setupBar(count: "≈ 700", countLabel: "words",
                 asks: .liveKinds([form, doer]),
                 retired: [
                     RetiredQuestionKind("Tense", reason: "only one tense selected"),
                     RetiredQuestionKind("Iʿrāb", reason: "iʿrāb needs the muḍāriʿ in more than one state"),
                     RetiredQuestionKind("Voice", reason: "only one voice reachable"),
                 ], isExpanded: true)
    }

    /// Nothing left to ask: the line in place of the kinds, and Start disabled. Closed.
    ///
    /// Used by: the setup-bar page, and SetupBar's previews.
    @MainActor static var setupBarWithNothing: some View {
        setupBar(count: "Nothing", countLabel: "in scope",
                 asks: .nothing("Nothing — widen the selection"),
                 retired: [
                     RetiredQuestionKind("Form", reason: "only one form selected"),
                     RetiredQuestionKind("Tense", reason: "only one tense selected"),
                     RetiredQuestionKind("Who the doer can be", reason: "only one pronoun reachable"),
                 ])
    }

    @MainActor private static func setupBar(
        count: String,
        countLabel: String,
        asks: SetupBarAsks,
        retired: [RetiredQuestionKind],
        isExpanded: Bool = false
    ) -> some View {
        SetupBar(heading: "This setup asks", count: count, countLabel: countLabel,
                 asks: asks, retired: retired,
                 notAsked: retired.isEmpty ? nil : "\(retired.count) not asked",
                 disclosure: SetupBarDisclosureWords(expanded: "Expanded", collapsed: "Collapsed",
                                                     hint: "Shows or hides each kind, and why some are not asked"),
                 isExpanded: .constant(isExpanded),
                 lengthLabel: "How many", lengths: lengths, length: .constant("10"),
                 startLabel: "Start") {}
    }

    private static var lengths: [Segment<String>] {
        [
            Segment("5", english: "5"),
            Segment("10", english: "10"),
            Segment("20", english: "20"),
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
                ListRow("Default quiz length", subtitle: "10") {}
            }
        }
    }
}
