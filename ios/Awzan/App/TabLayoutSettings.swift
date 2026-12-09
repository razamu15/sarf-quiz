// The settings that change how a tab's screen is laid out or worded, so a still taken under others is out of date.

import SarfQuiz

/// The settings that change how a tab's screen is laid out or worded. When they
/// change, the pager drops its stills, so a swipe never shows a tab as it was drawn before.
///
///     TabLayoutSettings(showsWhatASetupAsks: true, doerRowName: .pronoun)
///
/// Used by: RootView, which reads them from the settings; TabPager, which hands them
/// to TabPagerController; TabPagerControllerTests.
struct TabLayoutSettings: Equatable {
    /// "Show what a setup asks": whether Practice shows the "This setup asks" block.
    let showsWhatASetupAsks: Bool
    /// The word on the doer's row, which Practice's block and the Stats tab write.
    let doerRowName: DoerRowName
}
