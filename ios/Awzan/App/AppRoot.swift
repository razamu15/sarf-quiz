// The first thing on screen: the app, or why it could not start.

import SarfCore
import SarfQuiz
import SwiftUI

/// Shows the tabs once the verbs have loaded, and the reason if they did not.
///
/// In a debug build, setting `AWZAN_GALLERY` shows the design-system gallery
/// instead (see DesignSystemGallery), `AWZAN_TAB` opens the app on a tab, and
/// `AWZAN_QUIZ` opens a quiz over it. Either of the last two holds the welcome
/// screen, the coverage questions and the quiz callouts back for that launch, unless `AWZAN_GUIDES=show`.
///
/// Used by: AwzanApp.
struct AppRoot: View {
    let startup: Result<AppModel, Error>

    var body: some View {
        #if DEBUG
        if ProcessInfo.processInfo.environment["AWZAN_GALLERY"] != nil {
            DesignSystemGallery()
        } else {
            content.onAppear {
                holdGuidesBack(environment: ProcessInfo.processInfo.environment)
                openLaunchTab(environment: ProcessInfo.processInfo.environment)
                openLaunchQuiz(environment: ProcessInfo.processInfo.environment)
            }
        }
        #else
        content
        #endif
    }

    @ViewBuilder
    private var content: some View {
        switch startup {
        case .success(let model): RootView(model: model)
        case .failure(let error): StartupFailureView(error: error)
        }
    }

    #if DEBUG
    // CHOICE: the names are written out here, not raw values on AppTab or its
    // titles lower-cased. Any other name stops the app, as AWZAN_GALLERY does.

    /// The name `AWZAN_TAB` takes for each tab. Scripts pass these in, so a test
    /// pins them.
    ///
    /// Used by: launchTab(named:), and AppRootLaunchTabTests.
    static func launchName(of tab: AppTab) -> String {
        switch tab {
        case .home:     return "home"
        case .practice: return "practice"
        case .tables:   return "tables"
        case .more:     return "more"
        }
    }

    /// The tab a name opens. Nil for a name that is not a tab's.
    ///
    /// Used by: openLaunchTab(environment:), and AppRootLaunchTabTests.
    static func launchTab(named name: String) -> AppTab? {
        AppTab.allCases.first { launchName(of: $0) == name }
    }

    // CHOICE: the tab is set when the root first appears, not when the app
    // model loads.

    /// Opens the tab `AWZAN_TAB` names in the environment, for taking
    /// screenshots from the command line, as `ios/tools/agent-screen-shot.sh` does:
    ///
    /// ```
    /// SIMCTL_CHILD_AWZAN_TAB=more xcrun simctl launch "Awzan Agents" com.awzan.Awzan
    /// ```
    ///
    /// A name that is not a tab's stops the app.
    ///
    /// Used by: body (with the app's own environment), and AppRootLaunchTabTests.
    func openLaunchTab(environment: [String: String]) {
        guard let name = environment["AWZAN_TAB"], case .success(let model) = startup else { return }
        guard let tab = Self.launchTab(named: name) else {
            fatalError("AWZAN_TAB=\(name) is not one of \(AppTab.allCases.map(Self.launchName(of:)))")
        }
        model.selectedTab = tab
    }

    // CHOICE: a screenshot launch holds the guides back, so a fresh install opens where
    // the script asked and its quiz shows no callouts; nothing is saved as seen.

    /// Whether this launch shows the guides, from its launch switches: held back when
    /// `AWZAN_TAB` or `AWZAN_QUIZ` is set, unless `AWZAN_GUIDES=show`, which shows them
    /// as on a normal launch:
    ///
    /// ```
    /// SIMCTL_CHILD_AWZAN_QUIZ=identify SIMCTL_CHILD_AWZAN_GUIDES=show xcrun simctl launch "Awzan Agents" com.awzan.Awzan
    /// ```
    ///
    /// Any other value of `AWZAN_GUIDES` stops the app.
    ///
    /// Used by: holdGuidesBack(environment:), and AppRootLaunchGuidesTests.
    static func guidesInThisLaunch(environment: [String: String]) -> GuidesInThisLaunch {
        if let guides = environment["AWZAN_GUIDES"] {
            guard guides == "show" else { fatalError("AWZAN_GUIDES=\(guides) is not show") }
            return .shownUntilSeen
        }
        let opensWhereAsked = environment["AWZAN_TAB"] != nil || environment["AWZAN_QUIZ"] != nil
        return opensWhereAsked ? .heldBack : .shownUntilSeen
    }

    /// Holds the welcome screen, the coverage questions and the quiz callouts back for
    /// this launch when its switches say so.
    ///
    /// Used by: body (with the app's own environment), and AppRootLaunchGuidesTests.
    func holdGuidesBack(environment: [String: String]) {
        guard case .success(let model) = startup else { return }
        switch Self.guidesInThisLaunch(environment: environment) {
        case .heldBack:       model.holdGuidesBack()
        case .shownUntilSeen: break
        }
    }

    // The `AWZAN_QUIZ` switch opens a quiz straight away, for the screenshot script and the launch tests.
    // CHOICE: the value is a quiz type's saved id, so one switch opens each kind of
    // question over the same first-open verbs and charts.

    /// Opens a quiz over the tabs when `AWZAN_QUIZ` names a quiz type by its saved
    /// id, for taking screenshots from the command line: the Practice draft's
    /// first-open plan, asked as that type, at the default length.
    ///
    /// ```
    /// SIMCTL_CHILD_AWZAN_QUIZ=identify xcrun simctl launch "Awzan Agents" com.awzan.Awzan
    /// ```
    ///
    /// A name that is no quiz type's, or a plan that gives no question, stops the app.
    ///
    /// Used by: body (with the app's own environment), and AppRootLaunchQuizTests.
    func openLaunchQuiz(environment: [String: String]) {
        guard let name = environment["AWZAN_QUIZ"], case .success(let model) = startup else { return }
        guard let quizType = QuizType(rawValue: name) else {
            fatalError("AWZAN_QUIZ=\(name) is not one of \(QuizType.allCases.map(\.rawValue))")
        }
        var draft = model.practice.draft
        draft.quizType = quizType
        // The switch opens the same quiz whatever a student on this simulator has covered.
        let plan = draft.plan(playableTypes: model.playableTypes, covered: nil)
        let sessionKind: SessionKind
        switch plan.length {
        case .fixed:   sessionKind = .custom
        case .endless: sessionKind = .endless
        }
        let pool = WordPool(plan: plan, lexicon: model.lexicon, conjugation: model.conjugation)
        guard model.openQuiz(drawingFrom: pool, as: sessionKind) == .opened else {
            fatalError("AWZAN_QUIZ=\(name): the first-open plan gave no question")
        }
    }
    #endif
}

/// What a build with a bad lexicon or corpus shows. The text is the error as
/// the loader wrote it, so a wrong file can be named from a screenshot.
///
/// Used by: AppRoot.
private struct StartupFailureView: View {
    let error: Error

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Midad.space3) {
                Text("The verbs did not load")
                    .typeStyle(.screenTitle)
                    .foregroundStyle(Midad.ink)
                Text(String(describing: error))
                    .typeStyle(.body)
                    .foregroundStyle(Midad.ink)
                    .textSelection(.enabled)
            }
            .padding(Midad.space4)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Midad.ground)
    }
}

#Preview("Failed") {
    AppRoot(startup: .failure(LexiconError.duplicateRoot("كتب")))
}
