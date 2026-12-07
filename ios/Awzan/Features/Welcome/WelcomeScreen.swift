// The welcome screen: what the app is and how a question goes, shown once before Home and again from More.

import SwiftData
import SwiftUI

/// The wordmark, the app's one sentence, the three steps of a question with a real
/// example, and two ways out: Start my first drill, which opens the Sound verbs drill,
/// and Look around first, which goes to Home. Start is off, with the reason under it,
/// when the drill can't start. The buttons sit at the foot of the screen when
/// everything fits, and the whole screen scrolls when it doesn't.
///
///     Abwab
///     The easiest way to learn ṣarf
///     ① You see a word · ② You say what it is · ③ You see why
///     [ Start my first drill ]
///       Look around first
///
/// Used by: RootView, over every tab while the app model's welcome is up.
struct WelcomeScreen: View {
    @State private var model: WelcomeModel
    /// The scroll view's height, which the content fills at least, so the buttons sit
    /// at its foot. Nil until first laid out.
    @State private var viewportHeight: CGFloat?

    @ScaledMetric(relativeTo: .largeTitle) private var wordmarkWidth: CGFloat = 156

    init(app: AppModel) {
        // SwiftUI keeps the first model; one made on a later draw is dropped, unread.
        _model = State(initialValue: app.makeWelcomeModel())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Midad.space6) {
                VStack(alignment: .leading, spacing: Midad.space4) {
                    Image(.abwabWordmark)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: wordmarkWidth)
                        .accessibilityLabel(AppWording.name)
                        .accessibilityAddTraits(.isHeader)
                    Text(AppWording.tagline)
                        .typeStyle(.screenTitle)
                        .foregroundStyle(Midad.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                WelcomeStepsSection(example: model.example)
                Spacer(minLength: 0)
                actions
            }
            .padding(.horizontal, Midad.space4)
            .padding(.top, Midad.space6)
            .padding(.bottom, Midad.space4)
            .frame(minHeight: viewportHeight, alignment: .top)
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { viewportHeight = $0 }
        .background(Midad.ground)
        .groundBehindTheStatusBar()
        .onAppear { model.appear() }
    }

    /// Start my first drill, off with its reason when it can't start, then Look around first.
    private var actions: some View {
        VStack(spacing: Midad.space1) {
            Button(WelcomeWording.startFirstDrill) {
                Task { await model.startFirstDrill() }
            }
            .buttonStyle(.midadPrimary)
            .disabled(model.cannotStartFirstDrill != nil)
            Hint(model.cannotStartFirstDrill?.explanation)
            Button(WelcomeWording.lookAroundFirst, action: model.lookAroundFirst)
                .buttonStyle(.midadQuiet)
        }
    }
}

#if DEBUG
@MainActor private func previewApp() -> AppModel {
    try! AppModel.load(historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
}

#Preview("WelcomeScreen · Paper") { WelcomeScreen(app: previewApp()) }

#Preview("WelcomeScreen · Night") { WelcomeScreen(app: previewApp()).preferredColorScheme(.dark) }

#Preview("WelcomeScreen · largest text") {
    WelcomeScreen(app: previewApp()).environment(\.dynamicTypeSize, .accessibility5)
}
#endif
