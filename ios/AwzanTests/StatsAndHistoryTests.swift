// The Stats | History page and its ways in: reachable only while the detailedStats setting is on, Stats first, and both segments' models kept while the segment control switches.

import SwiftData
import SwiftUI
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards, and a store of
/// history in memory.
@MainActor
final class StatsAndHistoryTests {
    private let storageName = "StatsAndHistoryTests-\(UUID().uuidString)"
    private let app: AppModel

    init() throws {
        app = try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                                historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    // MARK: The gate

    @Test func theSettingIsOffUntilTurnedOn() {
        #expect(app.settings.showsStatsAndHistory == false)
        app.settings[.detailedStats] = true
        #expect(app.settings.showsStatsAndHistory == true)
        app.settings[.detailedStats] = false
        #expect(app.settings.showsStatsAndHistory == false)
    }

    /// With the setting off, a way in that sets its state still does not push the page.
    @Test func theSettingOffKeepsThePageUnpushedWhateverIsAsked() {
        var asked = true
        let pushed = StatsAndHistoryScreen.isPushed(Binding(get: { asked }, set: { asked = $0 }), in: app.settings)
        #expect(pushed.wrappedValue == false)
        asked = false
        #expect(pushed.wrappedValue == false)
    }

    @Test func theSettingOnPushesThePageWhenAsked() {
        app.settings[.detailedStats] = true
        var asked = false
        let pushed = StatsAndHistoryScreen.isPushed(Binding(get: { asked }, set: { asked = $0 }), in: app.settings)
        #expect(pushed.wrappedValue == false)
        asked = true
        #expect(pushed.wrappedValue == true)
        // The back button sets it down.
        pushed.wrappedValue = false
        #expect(asked == false)
    }

    /// The page is taken down if the setting goes off while it is up, with no relaunch.
    @Test func turningTheSettingOffTakesThePageDown() {
        app.settings[.detailedStats] = true
        var asked = true
        let pushed = StatsAndHistoryScreen.isPushed(Binding(get: { asked }, set: { asked = $0 }), in: app.settings)
        #expect(pushed.wrappedValue == true)
        app.settings[.detailedStats] = false
        #expect(pushed.wrappedValue == false)
    }

    // MARK: More's row

    private func studySection(openedWith opens: @escaping () -> Void = {}) throws -> RenderedView {
        let model = MoreModel(settings: app.settings, bundle: .main)
        return try RenderedView(MoreStudySection(model: model, openStatsAndHistory: opens).frame(width: 360))
    }

    /// The row is one more row of the Study group, under its settings, and the Show
    /// history setting comes with it.
    @Test func moreHasTheRowOnlyWhileTheSettingIsOn() throws {
        let off = try studySection()
        app.settings[.detailedStats] = true
        let on = try studySection()
        // Two rows: Show history, then the page's list row, each with the hairline above it.
        #expect(on.size.height - off.size.height > 2 * (ListRow.minHeight + ListGroup<EmptyView>.ruleWidth),
                "\(on.size.height) against \(off.size.height)")
        app.settings[.detailedStats] = false
        #expect(try studySection().size == off.size)
    }

    // MARK: Home's strip

    private func strip(opens: (() -> Void)?) throws -> RenderedView {
        try RenderedView(HomeStatsSection(historyStats: .noHistory, opensStatsAndHistory: opens).frame(width: 360))
    }

    /// The strip is the same card either way, with a chevron at its top right only when it opens the page.
    @Test func theStripShowsAChevronOnlyWhenItOpensThePage() throws {
        let plain = try strip(opens: nil)
        let opening = try strip(opens: {})
        #expect(plain.size == opening.size)
        // Only the chevron differs between the two drawings.
        let chevron = try #require(opening.difference(from: plain).bounds)
        #expect(chevron.maxX > 360 - Midad.space4 - 4 && chevron.minY < Midad.space4 + 8, "\(chevron)")
        #expect(chevron.width < 20 && chevron.height < 20, "\(chevron)")
    }

    // MARK: The segments

    @Test func theControlHasStatsThenHistory() {
        #expect(StatsAndHistorySegment.segments.map(\.english) == ["Stats", "History"])
        #expect(StatsAndHistorySegment.segments.map(\.value) == [.stats, .history])
    }

    @Test func statsShowsFirst() {
        #expect(app.makeStatsAndHistoryModel().segment == .stats)
    }

    /// Switching to History and back keeps both models, and reads neither again.
    @Test func switchingSegmentsKeepsBothModelsAndReadsNothing() {
        let page = app.makeStatsAndHistoryModel()
        let stats = page.stats, history = page.history
        for segment in [StatsAndHistorySegment.history, .stats, .history] {
            page.segment = segment
            #expect(page.stats === stats && page.history === history)
        }
        if case .loading = stats.load {} else { Issue.record("the Stats model was read by switching") }
        if case .notReadYet = history.content {} else { Issue.record("the History list was read by switching") }
    }

    /// With Show history off the page is Stats alone, whatever was picked; turned back
    /// on, the segment picked before shows again.
    @Test func showHistoryOffShowsStatsAlone() {
        let page = app.makeStatsAndHistoryModel()
        page.segment = .history
        #expect(page.showsHistory && page.shownSegment == .history)
        app.settings[.showHistory] = false
        #expect(!page.showsHistory && page.shownSegment == .stats)
        app.settings[.showHistory] = true
        #expect(page.shownSegment == .history)
    }

    /// More lists Show history only while it offers the page the setting is about.
    @Test func moreListsShowHistoryOnlyWithThePage() {
        let more = MoreModel(settings: app.settings, bundle: .main)
        app.settings[.detailedStats] = false
        #expect(!more.settingRows(in: .study).map(\.id).contains(.showHistory))
        app.settings[.detailedStats] = true
        #expect(more.settingRows(in: .study).map(\.id).contains(.showHistory))
    }

    @Test func moreRowNamesHistoryOnlyWhileItShows() {
        #expect(StatsAndHistoryCopy.moreRow(showsHistory: true).title == "Stats and history")
        #expect(StatsAndHistoryCopy.moreRow(showsHistory: false).title == "Stats")
    }

    @Test func eachPageIsOverModelsOfItsOwn() {
        let one = app.makeStatsAndHistoryModel(), another = app.makeStatsAndHistoryModel()
        #expect(one.stats !== another.stats && one.history !== another.history)
    }
}
