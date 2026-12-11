// The welcome screen: what the app is and how a question goes, shown once before Home and again from More.

import SwiftData
import SwiftUI

/// The wordmark, the app's one sentence, the three steps of a question with a real
/// example, and Start, which goes to Home. Start stays at the foot of the screen, in
/// reach at once, and the rest scrolls above it when it doesn't fit.
///
///     Abwab
///     The easiest way to learn ṣarf
///     ① Read an Arabic verb · ② Break it down · ③ Learn from every mistake
///     [ Start ]
///
/// Used by: RootView, over every tab while the app model's welcome is up.
struct WelcomeScreen: View {
    @State private var model: WelcomeModel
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
            }
            .padding(.horizontal, Midad.space4)
            .padding(.top, Midad.space6)
            .padding(.bottom, Midad.space4)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(WelcomeWording.start, action: model.start)
                .buttonStyle(.midadPrimary)
                .padding(.horizontal, Midad.space4)
                .padding(.vertical, Midad.space3)
                .background(Midad.ground)
        }
        .background(Midad.ground)
        .groundBehindTheStatusBar()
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
