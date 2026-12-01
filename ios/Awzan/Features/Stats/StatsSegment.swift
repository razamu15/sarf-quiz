// The Stats segment of Stats | History: the overview, the trend, the weak spots, the breakdown and the most common mistakes.

import SarfQuiz
import SwiftData
import SwiftUI
import UIKit

// CHOICE: the segment is the scroll's content only, with no scroll, title or
// padding of its own, so the screen around it puts it under its segment control
// in its own scroll.
/// The Stats segment: the overview tiles, the last 30 days, the weak spots with
/// Drill these now, the breakdown by quiz type, and the most common mistakes; a
/// worded card when no history is stored. The sections draw and the model reads;
/// this puts them in order, reads history again each time it appears and when a
/// quiz over it closes, and asks before a reset.
///
///     ScrollView { StatsSegment(model: stats).padding(.horizontal, Midad.space4) }
///
/// Used by: the Stats | History screen.
struct StatsSegment: View {
    let model: StatsModel

    @State private var asksForArabicKeyboard = false

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space6) {
            switch model.load {
            case .loading:
                loading
            case .noHistory:
                StatsNoHistorySection()
            case .failed:
                Hint(StatsWording.readFailed)
            case .read(let figures):
                sections(figures)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .task { await model.reload() }
        // A quiz over the segment has closed: its answers change every number.
        .onChange(of: model.isQuizShowing) { _, isShowing in
            if !isShowing { Task { await model.reload() } }
        }
        .alert(StatsWording.resetQuestion, isPresented: isAskingToReset) {
            Button(StatsWording.resetConfirm, role: .destructive) { model.confirmResetWeakSpots() }
            Button(StatsWording.resetCancel, role: .cancel) { model.cancelResetWeakSpots() }
        } message: {
            Text(StatsWording.resetExplanation)
        }
        .arabicKeyboardSheet(isPresented: $asksForArabicKeyboard)
    }

    /// Drill these now: hands the model the languages of the keyboards the student
    /// has added, and puts the sheet up when the drill is Write the word and needs
    /// the Arabic one. Every other outcome shows itself.
    ///
    /// Used by: the weak spots section's Drill these now.
    private func drillTheWorstSpot() {
        let installedKeyboardLanguages = UITextInputMode.activeInputModes.compactMap(\.primaryLanguage)
        Task {
            if await model.drillTheWorstSpot(installedKeyboardLanguages: installedKeyboardLanguages)
                == .needsArabicKeyboard {
                asksForArabicKeyboard = true
            }
        }
    }

    /// Every section, from one read's figures.
    @ViewBuilder private func sections(_ figures: StatsModel.Figures) -> some View {
        StatsOverviewSection(tiles: figures.overviewTiles)
        StatsTrendSection(trend: figures.trendPanel, weeks: figures.weekPanel, calendar: figures.calendar)
        StatsWeakSpotsSection(bars: figures.weakSpotBars, emptyLine: figures.weakSpotsEmptyLine,
                              unknownLine: figures.weakSpotsUnknownLine, countingLine: figures.weakSpotsCountingLine,
                              drill: model.worstSpotDrill, drillLine: model.drillLine,
                              drillTheWorstSpot: drillTheWorstSpot,
                              askToReset: model.askToResetWeakSpots)
        let scope = model.scope(of: figures)
        StatsBreakdownSection(scopeSegments: StatsModel.Figures.scopeSegments,
                              scope: Binding(get: { scope }, set: { model.choose($0) }),
                              scopeUnknownLine: figures.scopeUnknownLine,
                              emptyLine: figures.breakdownEmptyLine(in: scope), groups: figures.barGroups(in: scope))
        StatsMistakesSection(lines: figures.mistakeLines, emptyLine: figures.mistakesEmptyLine,
                             unreadableLine: figures.mistakesUnreadableLine, windowLine: figures.mistakesWindowLine)
    }

    /// A quiet line while history is read.
    private var loading: some View {
        HStack(spacing: Midad.space2) {
            ProgressView()
            Text(StatsWording.loading)
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted)
        }
        .padding(.vertical, Midad.space4)
    }

    /// Up while the model asks; the alert going away unanswered is a cancel.
    private var isAskingToReset: Binding<Bool> {
        Binding(get: { model.isAskingToResetWeakSpots }, set: { if !$0 { model.cancelResetWeakSpots() } })
    }
}

#if DEBUG
/// The segment over an app model whose history is kept in memory, in a scroll as
/// the screen around it will hold it.
///
/// Used by: the previews below.
@MainActor private func previewSegment() -> some View {
    let app = try! AppModel.load(historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
    return ScrollView {
        StatsSegment(model: app.makeStatsModel())
            .padding(.horizontal, Midad.space4)
            .padding(.vertical, Midad.space6)
    }
    .background(Midad.ground)
}

#Preview("StatsSegment · no history") { previewSegment() }

#Preview("StatsSegment · no history, Night") { previewSegment().preferredColorScheme(.dark) }
#endif
