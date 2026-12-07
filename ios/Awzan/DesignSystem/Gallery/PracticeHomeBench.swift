// The gallery's pages for the Practice and Home components: chart scope, disclosure cards, setup bar, the drill card, list rows, quote, titles.

import SwiftUI

/// Every Practice and Home component in every state, on five gallery pages, each
/// packed to fit one screen so a screenshot shows all of it. The words and numbers are
/// the design previews' and the spec's.
///
/// CHOICE: five pages, not one, because the components fill five screens and a
/// screenshot does not scroll. Their ids are `chart-scope`, `disclosure-card`,
/// `setup-bar`, `drill-card` and `list-and-quote`; PracticeHomeBenchTests
/// pins them.
///
/// CHOICE: the components' previews draw these samples too, so each sample is
/// written once.
///
/// Used by: DesignSystemGallery, as those five benches; the previews of ChartScope,
/// DisclosureCard, SetupBar, DrillCard, ListRow, ListGroup and Quote, for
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
                           answer: [PillLabel("Break down the word", arabic: "تَحْلِيل صَرْفِي")],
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

    // MARK: - Drill cards

    /// Home's Quick practice ready to start, and one whose drill cannot.
    ///
    /// Used by: the drill-card page.
    @MainActor static var drillCardPage: some View {
        VStack(spacing: Midad.space4) {
            quickPractice
            quickPracticeThatCannotStart
        }
    }

    /// The design's Quick practice, its switch on Weak.
    ///
    /// Used by: the drill-card page, and DrillCard's previews.
    @MainActor static var quickPractice: some View {
        drillCard(on: "mutall", startDisabledReason: nil)
    }

    /// Quick practice on a drill that cannot build its words. The reason is sample text.
    ///
    /// Used by: the drill-card page, and DrillCard's previews.
    @MainActor static var quickPracticeThatCannotStart: some View {
        drillCard(on: "salim", startDisabledReason: "None of this drill's verbs can be drawn yet.")
    }

    @MainActor private static func drillCard(on drill: String, startDisabledReason: String?) -> some View {
        DrillCard(title: "Quick practice", description: "Pick a set of verbs, then press Start.",
                  drills: [
                      Segment("salim", english: "Sound", spokenName: "Sound verbs"),
                      Segment("mutall", english: "Weak", spokenName: "Weak verbs"),
                      Segment("mazeed", english: "Mazīd", spokenName: "Mazīd fīhi"),
                  ],
                  selection: .constant(drill),
                  startLabel: "Start", startDisabledReason: startDisabledReason) {}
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

    /// Home's one-line rows, More's described rows, then the quote.
    ///
    /// Used by: the list-and-quote page.
    @MainActor static var listAndQuotePage: some View {
        VStack(spacing: Midad.space4) {
            homeDestinations
            describedRows
            quote
        }
    }

    /// Home's three one-line rows, each an icon and a title.
    ///
    /// Used by: the list-and-quote page, and ListRow's previews.
    @MainActor static var homeDestinations: some View {
        ListGroup {
            ListRow("Build your own quiz", systemImage: "slider.horizontal.3") {}
            ListRow("Look up a verb", systemImage: "tablecells") {}
            ListRow("See my weak spots", systemImage: "chart.bar") {}
        }
    }

    /// Two of More's rows with a line under each, then a third in a group of its own.
    ///
    /// Used by: the list-and-quote page, and the previews of ListRow and ListGroup.
    @MainActor static var describedRows: some View {
        VStack(spacing: Midad.space4) {
            ListGroup {
                ListRow("Stats and history", subtitle: "Your mistakes, weak spots and every past quiz") {}
                ListRow("Licences", subtitle: "Newsreader · Scheherazade New") {}
            }
            ListGroup {
                ListRow("Default quiz length", subtitle: "15") {}
            }
        }
    }
}
