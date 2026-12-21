// A developer page showing every text style, colour, shadow and family of
// components on one scrollable screen, for checking them by eye (in Night mode,
// or at the largest text size). It is not part of the real app.

import SwiftUI

struct DesignSystemGallery: View {
    /// Every family of components, in the order the page shows them. A new family
    /// is its own bench file in Gallery/ and one line here.
    ///
    /// Used by: the page, Page, and DesignSystemGalleryTests.
    static let benches: [GalleryBench] = [
        // CHOICE: the Tables bench's id is `tables-components`, after what it holds.
        GalleryBench(id: "tables-components", title: "Components · what Tables needs") { TablesComponentsBench() },
        GalleryBench(id: "shared-pieces", title: "Shared components") { SharedPiecesBench() },
        GalleryBench(id: "answer-options", title: "Answer options") { AnswerBench.options },
        GalleryBench(id: "answer-options-arabic", title: "Answer options · Arabic only") { AnswerBench.arabicOptions },
        GalleryBench(id: "answer-chips", title: "Answer chips · axis groups") { AnswerBench.chips },
        GalleryBench(id: "typed-answer", title: "The typed answer") { AnswerBench.typedAnswer },
        GalleryBench(id: "chart-scope", title: "Practice · chart scope") { PracticeHomeBench.chartScopePage },
        GalleryBench(id: "disclosure-card", title: "Practice · disclosure cards") { PracticeHomeBench.disclosureCards },
        GalleryBench(id: "start-row", title: "Practice · floating Start row") { PracticeHomeBench.startRowPage },
        GalleryBench(id: "drill-card", title: "Home · Quick practice") { PracticeHomeBench.drillCardPage },
        GalleryBench(id: "list-and-quote", title: "Home and More · list rows and quote") { PracticeHomeBench.listAndQuotePage },
        GalleryBench(id: "stats-components", title: "Stats components") { StatsComponentsBench.mainPage },
        GalleryBench(id: "stats-components-map", title: "Stats components · map") { StatsComponentsBench.mapBenchPage },
        GalleryBench(id: "stats-components-history", title: "Stats components · history") { StatsComponentsBench.historyPage },
        GalleryBench(id: "stats-components-states", title: "Stats components · other states") { StatsComponentsBench.statesPage },
    ] + QuizComponentsBench.benches + AnswerSheetBench.benches + AnswerDiffBench.benches + WhyCardBench.benches
        + FullTablePeekBench.benches + CompareComponentsBench.benches
        + CoverageComponentsBench.benches
        + TopicsStartCardBench.benches
        + NotCoveredYetSheetBench.benches

    /// The sections drawn from the tokens, in the order the page shows them. Each
    /// name is also a page `AWZAN_GALLERY` can ask for.
    enum TokenSection: String, CaseIterable { case type, colour, shadow }

    /// What the page shows, as the `AWZAN_GALLERY` environment variable picks it.
    ///
    /// Used by: the page, and DesignSystemGalleryTests.
    enum Page: Equatable {
        /// `AWZAN_GALLERY` unset: every token section and every bench.
        case everything
        case tokens(TokenSection)
        // CHOICE: `components` shows every bench, and a bench's id shows it alone.
        case everyBench
        case bench(id: String)

        /// The page a name asks for: `shadow`, `components` or a bench's id. Nil
        /// for a name the gallery doesn't know.
        @MainActor init?(named name: String) {
            if let section = TokenSection(rawValue: name) {
                self = .tokens(section)
            } else if name == "components" {
                self = .everyBench
            } else if DesignSystemGallery.benches.contains(where: { $0.id == name }) {
                self = .bench(id: name)
            } else {
                return nil
            }
        }

        /// Every name `AWZAN_GALLERY` accepts, in the page's order.
        @MainActor static var names: [String] {
            TokenSection.allCases.map(\.rawValue) + ["components"] + DesignSystemGallery.benches.map(\.id)
        }

        func shows(_ section: TokenSection) -> Bool {
            switch self {
            case .everything: true
            case .tokens(let picked): picked == section
            case .everyBench, .bench: false
            }
        }

        func shows(_ bench: GalleryBench) -> Bool {
            switch self {
            case .everything, .everyBench: true
            case .tokens: false
            case .bench(let id): id == bench.id
            }
        }
    }

    /// Shows only one part when `AWZAN_GALLERY` is set, for taking screenshots
    /// from the command line, as `ios/tools/agent-gallery-shot.sh` does:
    ///
    /// ```
    /// SIMCTL_CHILD_AWZAN_GALLERY=components xcrun simctl launch \
    ///   --terminate-running-process "iPhone 17 Pro" com.awzan.Awzan
    /// ```
    ///
    /// (The `SIMCTL_CHILD_` prefix is what passes it into the app as an
    /// environment variable.) A name the gallery doesn't know stops the app.
    private let page: Page = {
        guard let name = ProcessInfo.processInfo.environment["AWZAN_GALLERY"] else { return .everything }
        guard let page = Page(named: name) else {
            fatalError("AWZAN_GALLERY=\(name) is not one of \(Page.names)")
        }
        return page
    }()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Midad.space8) {
                    ForEach(TokenSection.allCases.filter { page.shows($0) }, id: \.self) { tokenSection in
                        switch tokenSection {
                        case .type: typeSpecimen
                        case .colour: palette
                        case .shadow: shadows
                        }
                    }
                    ForEach(Self.benches.filter { page.shows($0) }) { bench in
                        section(bench.title) { bench.content() }
                    }
                }
                .padding(.horizontal, Midad.space4)
                .padding(.vertical, Midad.space6)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Midad.ground)
            .navigationTitle("Midād")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Type

    private var typeSpecimen: some View {
        section("Type") {
            // The samples include the hardest Arabic cases: يُعَلِّمُ has a shadda over
            // a damma, and اِسْتَخْرَجَ is a long word with many marks.
            specimen("arabic-hero 60/104", .arabicHero, "تَنْصُرُ")
            specimen("arabic-display 40/70", .arabicDisplay, "اِسْتَخْرَجَ يَسْتَخْرِجُ")
            specimen("arabic-title 28/50", .arabicTitle, "يُعَلِّمُ · لَمْ تَسْلَمَا")
            specimen("arabic-cell 24/42", .arabicCell, "نَصَرْتُمَا")
            specimen("arabic-body 21/36", .arabicBody, "فِعْل مُضَارِع مَعْلُوم")
            specimen("arabic-label 19/30", .arabicLabel, "مَعْلُوم")
            Divider().overlay(Midad.line)
            specimen("screen-title 30/36 · 500", .screenTitle, "Practice")
            specimen("meaning-display 28/36", .meaningDisplay, "“they two (f) were not safe”")
            specimen("reading 19/26", .reading, "“she drank”")
            specimen("gloss 17/24", .gloss, "“to help”")
            Divider().overlay(Midad.line)
            specimen("headline 17/24 · 600", .headline, "What is the tense?")
            specimen("verdict 20/26 · 700", .verdict, "Not quite")
            specimen("body 15/22", .body, "The ḍamma on the prefix is the passive marker.")
            specimen("label 13/18 · 600", .label, "VERB TYPES")
            specimen("caption 12/16 · 500", .caption, "14 ṣiyagh")
            specimen("numeral 32/38 · 600 tabular", .numeral, "1,408")
        }
    }

    private func specimen(_ name: String, _ style: TypeStyle, _ sample: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(name)
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkFaint)
            Text(sample.bidiIsolated)
                .typeStyle(style)
                .foregroundStyle(Midad.ink)
                // The tinted background shows the line height. If a vowel mark
                // sticks out above it, the line height isn't being applied.
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Midad.fill)
        }
    }

    // MARK: - Colour

    private var palette: some View {
        section("Colour") {
            ForEach(Self.swatches, id: \.name) { row in
                HStack(spacing: Midad.space3) {
                    RoundedRectangle(cornerRadius: Midad.radiusXs, style: .continuous)
                        .fill(row.color)
                        .frame(width: 44, height: 44)
                        .overlay(
                            RoundedRectangle(cornerRadius: Midad.radiusXs, style: .continuous)
                                .strokeBorder(Midad.line, lineWidth: 1)
                        )
                    Text(row.name).typeStyle(.label).foregroundStyle(Midad.ink)
                    Spacer()
                }
            }
        }
    }

    private struct Swatch { let name: String; let color: Color }

    /// Listed by hand, so a colour that failed to generate shows up as missing.
    private static let swatches: [Swatch] = [
        .init(name: "ground", color: Midad.ground),
        .init(name: "raised", color: Midad.raised),
        .init(name: "fill", color: Midad.fill),
        .init(name: "line", color: Midad.line),
        .init(name: "lineStrong", color: Midad.lineStrong),
        .init(name: "ink", color: Midad.ink),
        .init(name: "inkMuted", color: Midad.inkMuted),
        .init(name: "inkFaint", color: Midad.inkFaint),
        .init(name: "sign", color: Midad.sign),
        .init(name: "signSoft", color: Midad.signSoft),
        .init(name: "select", color: Midad.select),
        .init(name: "selectLine", color: Midad.selectLine),
        .init(name: "selectSoft", color: Midad.selectSoft),
        .init(name: "onSelect", color: Midad.onSelect),
        .init(name: "action", color: Midad.action),
        .init(name: "onAction", color: Midad.onAction),
        .init(name: "correct", color: Midad.correct),
        .init(name: "correctSoft", color: Midad.correctSoft),
        .init(name: "wrong", color: Midad.wrong),
        .init(name: "wrongSoft", color: Midad.wrongSoft),
        .init(name: "focus", color: Midad.focus),
    ]

    // MARK: - Shadow

    /// Each shadow under a raised sample, in the shape the design casts it from.
    private var shadows: some View {
        section("Shadow") {
            VStack(alignment: .leading, spacing: Midad.space8) {
                shadowSample("shadow-raised · a resting card or option", .raised,
                             RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous))
                shadowSample("shadow-sheet · the answer sheet and Practice's floating Start", .sheet,
                             UnevenRoundedRectangle(topLeadingRadius: Midad.radiusLg,
                                                    topTrailingRadius: Midad.radiusLg,
                                                    style: .continuous))
                shadowSample("focus-ring · keyboard focus", .focusRing,
                             RoundedRectangle(cornerRadius: Midad.radiusSm, style: .continuous),
                             width: 120)
            }
        }
    }

    private func shadowSample(
        _ name: String,
        _ shadow: MidadShadow,
        _ shape: some InsettableShape,
        width: CGFloat? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            Text(name).typeStyle(.caption).foregroundStyle(Midad.inkFaint)
            shape.fill(Midad.raised)
                // No width fills the row.
                .frame(width: width, height: Midad.tapTarget)
                .midadShadow(shadow, in: shape)
        }
    }

    private func section<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            Text(title)
                .typeStyle(.screenTitle)
                .foregroundStyle(Midad.ink)
            content()
        }
    }
}

#Preview("Paper") { DesignSystemGallery() }
#Preview("Night") { DesignSystemGallery().preferredColorScheme(.dark) }
