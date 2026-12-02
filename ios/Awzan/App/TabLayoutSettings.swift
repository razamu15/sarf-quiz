// The settings that change how a tab's screen is laid out, so a still taken under others is out of date.

/// The settings that change how a tab's screen is laid out. When they change, the
/// pager drops its stills, so a swipe never shows a tab as it was laid out before.
///
///     TabLayoutSettings(showsWhatASetupAsks: true)    // Practice's bar has its asks line
///
/// Used by: RootView, which reads them from the settings; TabPager, which hands them
/// to TabPagerController; TabPagerControllerTests.
struct TabLayoutSettings: Equatable {
    /// "Show what a setup asks": Practice's setup bar with or without its asks line.
    let showsWhatASetupAsks: Bool
}
