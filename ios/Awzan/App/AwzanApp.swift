// Awzan (أوزان, "patterns"): the app target. It holds UI and platform code only;
// the logic lives in the SarfCore and SarfQuiz packages.

import SwiftUI

@main
struct AwzanApp: App {
    private let startup: Result<AppModel, Error>

    init() {
        // A font that fails to load doesn't crash; the Arabic just renders in
        // Helvetica. This catches it in debug builds.
        assert(
            MidadFonts.missing().isEmpty,
            "Bundled fonts did not register: \(MidadFonts.missing()). "
                + "Check UIAppFonts in Info.plist against Resources/Fonts."
        )
        // The app ships the imported lexicon; tests and previews load the engines' reference set.
        var coverageStorage: any CoverageStorage = UserDefaults.standard
        #if DEBUG
        // A screenshot launch that names a coverage leaves the device's own alone.
        if let launchStorage = LaunchCoverage.storage(environment: ProcessInfo.processInfo.environment) {
            coverageStorage = launchStorage
        }
        #endif
        startup = Result { [coverageStorage] in
            let model = try AppModel.load(lexicon: .importedLexicon, practiceFirstCount: .offTheMainActor,
                                          coverageStore: coverageStorage)
            #if DEBUG
            LaunchCoverage.seed(model, environment: ProcessInfo.processInfo.environment)
            #endif
            return model
        }
    }

    var body: some Scene {
        WindowGroup {
            AppRoot(startup: startup)
        }
    }
}
