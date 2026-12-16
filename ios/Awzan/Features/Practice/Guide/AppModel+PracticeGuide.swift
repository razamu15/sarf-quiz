// How the Practice tour starts: on a visit to Practice, from what the student has seen, in this launch.

extension AppModel {
    /// Starts the Practice tour if it is due: not going already, never ended, and not
    /// held back by a debug launch switch. It is built for the draft and the ⓘ setting
    /// as they are now.
    ///
    /// Used by: RootView, when Practice is on screen with nothing over it; AppModelPracticeGuideTests.
    func startPracticeGuide() {
        if let practiceGuide, practiceGuide.ending == nil { return }
        practiceGuide = PracticeGuide.starting(seen: guidesSeen, inThisLaunch: guidesInThisLaunch,
                                               draft: practice.draft,
                                               infoButtonShown: settings[.showWhatASetupAsks])
    }
}
