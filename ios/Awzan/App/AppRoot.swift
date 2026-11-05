// The first thing on screen: the app, or why it could not start.

import SarfCore
import SwiftUI

/// Shows the tabs once the verbs have loaded, and the reason if they did not.
///
/// In a debug build, setting `AWZAN_GALLERY` shows the design-system gallery
/// instead (see DesignSystemGallery), and `AWZAN_TAB` opens the app on a tab.
///
/// Used by: AwzanApp.
struct AppRoot: View {
    let startup: Result<AppModel, Error>

    var body: some View {
        #if DEBUG
        if ProcessInfo.processInfo.environment["AWZAN_GALLERY"] != nil {
            DesignSystemGallery()
        } else {
            content.onAppear(perform: openLaunchTab)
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
    /// Used by: openLaunchTab, and AppRootLaunchTabTests.
    static func launchTab(named name: String) -> AppTab? {
        AppTab.allCases.first { launchName(of: $0) == name }
    }

    /// Opens the tab `AWZAN_TAB` names, for taking screenshots from the command
    /// line, as `ios/tools/agent-screen-shot.sh` does:
    ///
    /// ```
    /// SIMCTL_CHILD_AWZAN_TAB=more xcrun simctl launch "Awzan Agents" com.awzan.Awzan
    /// ```
    ///
    /// A name that is not a tab's stops the app.
    private func openLaunchTab() {
        guard let name = ProcessInfo.processInfo.environment["AWZAN_TAB"],
              case .success(let model) = startup
        else { return }
        guard let tab = Self.launchTab(named: name) else {
            fatalError("AWZAN_TAB=\(name) is not one of \(AppTab.allCases.map(Self.launchName(of:)))")
        }
        model.selectedTab = tab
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
