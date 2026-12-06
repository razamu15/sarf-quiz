// The gallery's pages for the comparison components: the bar, and the table in each pairing of كتب.

import SwiftUI

/// The comparison table and bar on realistic charts, a page at a time. Each page is about
/// one screen tall, so a screenshot of it shows all of it.
///
/// CHOICE: several pages from one file, because the pairs are several screens tall; the
/// ids are what the screenshot script takes.
///
/// Used by: DesignSystemGallery, through `benches`.
struct CompareComponentsBench: View {
    /// One page, in the order the gallery shows them. The raw value is the name a
    /// screenshot asks for: `compare-components`.
    ///
    /// Used by: `benches`, the body's switch, and CompareComponentsBenchTests.
    enum Page: String, CaseIterable {
        case overview = "compare-components"
        case voice = "compare-components-voice"
        case cases = "compare-components-cases"
        case absent = "compare-components-absent"
        case tint = "compare-components-tint"
        case bar = "compare-components-bar"
        case overviewNight = "compare-components-night"
        case voiceNight = "compare-components-voice-night"
        case casesNight = "compare-components-cases-night"
        case absentNight = "compare-components-absent-night"
        case barNight = "compare-components-bar-night"

        /// The page's heading, short enough for one line.
        ///
        /// Used by: `benches`, for each bench's title.
        var title: String {
            switch self {
            case .overview: "Compare components"
            case .voice: "Compare · maʿrūf beside majhūl"
            case .cases: "Compare · one ḥaraka, and the same"
            case .absent: "Compare · past beside command"
            case .tint: "Compare · the row tint"
            case .bar: "Compare · the bar"
            case .overviewNight: "Compare components · Night"
            case .voiceNight: "Compare · maʿrūf beside majhūl · Night"
            case .casesNight: "Compare · one ḥaraka, and the same · Night"
            case .absentNight: "Compare · past beside command · Night"
            case .barNight: "Compare · the bar · Night"
            }
        }

        /// The Paper page a Night page repeats, or the page itself.
        ///
        /// Used by: the body.
        var paperPage: Page {
            switch self {
            case .overviewNight: .overview
            case .voiceNight: .voice
            case .casesNight: .cases
            case .absentNight: .absent
            case .barNight: .bar
            case .overview, .voice, .cases, .absent, .tint, .bar: self
            }
        }

        /// Whether the page is drawn in Night whatever the device is set to, so a shot of it
        /// does not depend on the simulator's appearance.
        ///
        /// Used by: the body.
        var isNight: Bool { paperPage != self }
    }

    /// Every page as a gallery bench, in the page's order.
    ///
    /// Used by: DesignSystemGallery's `benches`, and CompareComponentsBenchTests.
    static var benches: [GalleryBench] {
        Page.allCases.map { page in
            GalleryBench(id: page.rawValue, title: page.title) { CompareComponentsBench(page: page) }
        }
    }

    let page: Page

    @State private var differingOnly = false

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            switch page.paperPage {
            case .overview: overview
            case .voice: voice
            case .cases: cases
            case .absent: absent
            case .tint: tint
            case .bar: bars
            case .overviewNight, .voiceNight, .casesNight, .absentNight, .barNight:
                preconditionFailure("paperPage is never a Night page")
            }
        }
        // The colour scheme reaches the whole page, not only this bench.
        .preferredColorScheme(page.isNight ? .dark : nil)
    }

    // MARK: - The pages

    private var overview: some View {
        Group {
            bar(rightSideName: "majhūl", presets: ComparisonSamples.presets, summary: "14 of 14 rows differ")
            table("Form I · maʿrūf", "Form I · majhūl", ComparisonSamples.mudariMaruf, ComparisonSamples.mudariMajhul, first: 6)
        }
    }

    private var voice: some View {
        table("Form I · maʿrūf", "Form I · majhūl", ComparisonSamples.mudariMaruf, ComparisonSamples.mudariMajhul)
    }

    private var cases: some View {
        Group {
            caption("subjunctive beside jussive: only the last ḥaraka, and some rows the same")
            table("Subjunctive", "Jussive", ComparisonSamples.mudariMansub, ComparisonSamples.mudariMajzum, first: 8)
            caption("a chart beside itself: every row dimmed")
            table("Form I · maʿrūf", "The same chart", ComparisonSamples.mudariMaruf, ComparisonSamples.mudariMaruf, first: 4)
        }
    }

    private var absent: some View {
        table("Past · maʿrūf", "Command", ComparisonSamples.madi, ComparisonSamples.amr)
    }

    private var tint: some View {
        Group {
            caption("fill: the control background")
            table("Form I · maʿrūf", "Form I · majhūl", ComparisonSamples.mudariMansub, ComparisonSamples.mudariMajzum, first: 6)
                .environment(\.comparisonDifferingRowTint, Midad.fill)
            caption("ground: the page background")
            table("Form I · maʿrūf", "Form I · majhūl", ComparisonSamples.mudariMansub, ComparisonSamples.mudariMajzum, first: 6)
                .environment(\.comparisonDifferingRowTint, Midad.ground)
        }
    }

    private var bars: some View {
        Group {
            caption("Voice on, two presets greyed out")
            bar(rightSideName: "majhūl", presets: ComparisonSamples.presets, summary: "14 of 14 rows differ")
            caption("nothing on, and the differing-rows tick picked")
            bar(rightSideName: "the same chart",
                presets: ComparisonSamples.presets.map {
                    ComparisonPreset(id: $0.id, label: $0.label, isAvailable: $0.isAvailable, isOn: false)
                },
                summary: "These two charts are identical", isTicked: true)
            caption("a long name and summary")
            bar(rightSideName: "Form II · majhūl · muḍāriʿ manṣūb",
                presets: ComparisonSamples.presets, summary: "9 of 14 rows differ")
        }
    }

    // MARK: - Pieces

    private func table(_ left: String, _ right: String, _ leftWords: [String?], _ rightWords: [String?], first: Int = 14) -> some View {
        ComparisonTable(
            leftHeading: left, rightHeading: right,
            rows: ComparisonSamples.rows(left: leftWords, right: rightWords, first: first),
            absentWords: "no word")
    }

    private func bar(
        rightSideName: String, presets: [ComparisonPreset], summary: String, isTicked: Bool? = nil
    ) -> some View {
        ComparisonBar(
            heading: "Compared with", rightSideName: rightSideName, presetsLabel: "Vary", presets: presets,
            choosePreset: { _ in }, summary: summary, differingOnlyLabel: "Differing rows only",
            differingOnly: isTicked.map { .constant($0) } ?? $differingOnly, closeLabel: "Close the comparison", close: {})
    }

    private func caption(_ text: String) -> some View {
        Text(text).typeStyle(.caption).foregroundStyle(Midad.inkFaint)
    }
}
