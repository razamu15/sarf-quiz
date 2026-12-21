// The More tab's model, as the app makes it from its own settings.

import Foundation

// CHOICE: the More model is made here, from the app's settings, each time it is
// asked for, rather than kept on the app model beside `tables`. RootView's More
// tab then reads like its Tables tab, and a test can see whose settings it saves.

extension AppModel {
    /// The More tab's model, saving to the app's one `Settings`, so what is
    /// chosen there is what RootView reads for the appearance. A new one each
    /// time; it holds no state.
    ///
    /// Used by: RootView (the More tab), and AppModelMoreTests.
    var more: MoreModel {
        var model = MoreModel(settings: settings, bundle: .main)
        #if DEBUG
        model.historySeeding = DebugHistorySeeding(
            seeder: DebugHistorySeeder(lexicon: lexicon, conjugation: conjugation, history: history,
                                       playableTypes: { [self] in playableTypes }, calendar: .autoupdatingCurrent),
            storedHistoryChanged: { [moreHistory] in moreHistory.refresh() })
        model.forgetGuidesAndCoverage = { [guidesSeen, coverage] in
            guidesSeen.forgetAll()
            coverage.forget()
        }
        #endif
        return model
    }
}
