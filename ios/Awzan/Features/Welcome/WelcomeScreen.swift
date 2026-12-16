// The welcome screen: what the app is and how a question goes, shown once before Home and again from More.

import SwiftData
import SwiftUI

// CHOICE: the intro plays by itself and a tap anywhere but Start moves it on, so someone
// who has seen it can hurry it or leave at once.
/// The wordmark, the app's one sentence, the three steps of a question with a real
/// example, and Start, which goes to Home. It opens with an intro: the wordmark alone in
/// the middle, then the tagline, then the header moves to the top and each step shows
/// alone in turn, before all three settle stacked under it. Start stays at the foot of
/// the screen throughout, in reach at once, and the rest scrolls above it when it
/// doesn't fit. With Reduce Motion or VoiceOver on, it shows the settled screen at once.
///
///     Abwab
///     The best way to learn ṣarf
///     ① Read an Arabic verb · ② Break it down · ③ Learn from every mistake
///     [ Start ]
///
/// Used by: RootView, over every tab while the app model's welcome is up.
struct WelcomeScreen: View {
    @State private var model: WelcomeModel
    /// Whether the wordmark has faded in, which it does once the screen is up.
    @State private var wordmarkHasArrived = false
    /// The height the scroll view shows, once measured; nil before the first layout.
    @State private var viewportHeight: CGFloat?
    @ScaledMetric(relativeTo: .largeTitle) private var wordmarkWidth: CGFloat = 156
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled

    /// How one beat of the intro gives way to the next.
    private static let beatAnimation: Animation = .easeInOut(duration: 0.6)

    init(app: AppModel) {
        // SwiftUI keeps the first model; one made on a later draw is dropped, unread.
        _model = State(initialValue: app.makeWelcomeModel())
    }

    /// Whether the intro plays; with Reduce Motion or VoiceOver on it does not.
    private var playsIntro: Bool { !reduceMotion && !voiceOverEnabled }

    /// The beat drawn: the model's while the intro plays, and settled when it does not.
    private var shownPhase: WelcomeIntroPhase { playsIntro ? model.introPhase : .settled }

    var body: some View {
        let phase = shownPhase
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(phase)
                VStack(alignment: .leading, spacing: Midad.space5) {
                    ForEach(phase.shownSteps) { step in
                        WelcomeStepView(step: step, example: model.example)
                            .transition(stepTransition(arrivingIn: phase))
                    }
                }
                .padding(.top, phase.shownSteps.isEmpty ? 0 : Midad.space6)
            }
            .padding(.horizontal, Midad.space4)
            .padding(.top, Midad.space6)
            .padding(.bottom, Midad.space4)
            .frame(maxWidth: .infinity, minHeight: headerRoom(phase),
                   alignment: phase.headerPlace == .middle ? .leading : .topLeading)
            .contentShape(Rectangle())
            .onTapGesture { advance() }
        }
        .onGeometryChange(for: CGFloat.self, of: \.size.height) { viewportHeight = $0 }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(WelcomeWording.start, action: model.start)
                .buttonStyle(.midadPrimary)
                .padding(.horizontal, Midad.space4)
                .padding(.vertical, Midad.space3)
                .background(Midad.ground)
        }
        .background(Midad.ground)
        .groundBehindTheStatusBar()
        .onAppear {
            withAnimation(playsIntro ? .easeOut(duration: 0.7) : nil) { wordmarkHasArrived = true }
        }
        .task(id: phase) {
            guard playsIntro, let hold = phase.hold else { return }
            do { try await Task.sleep(for: hold) } catch { return }
            advance()
        }
    }

    /// The height the content takes at least: the screen's, so the header can sit in its
    /// middle, while it is in the middle; nil, its own height, once it is at the top.
    private func headerRoom(_ phase: WelcomeIntroPhase) -> CGFloat? {
        switch phase.headerPlace {
        case .middle: viewportHeight
        case .top: nil
        }
    }

    /// The wordmark and, from the second beat on, the tagline under it.
    private func header(_ phase: WelcomeIntroPhase) -> some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            Image(.abwabWordmark)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: wordmarkWidth)
                .opacity(wordmarkHasArrived || !playsIntro ? 1 : 0)
                .scaleEffect(wordmarkHasArrived || !playsIntro ? 1 : 0.92, anchor: .leading)
                .accessibilityLabel(AppWording.name)
                .accessibilityAddTraits(.isHeader)
            if phase.showsTagline {
                Text(AppWording.tagline)
                    .typeStyle(.screenTitle)
                    .foregroundStyle(Midad.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity.combined(with: .offset(y: Midad.space3)))
            }
        }
    }

    /// A step rises into place as it arrives and rises out of the way as it goes. The
    /// two that join the last one when the intro settles fade in where they stand.
    private func stepTransition(arrivingIn phase: WelcomeIntroPhase) -> AnyTransition {
        .asymmetric(
            insertion: (phase == .settled ? AnyTransition.opacity : .opacity.combined(with: .offset(y: Midad.space8)))
                // Waits for the header, or the step before it, to clear the way.
                .animation(.easeOut(duration: 0.5).delay(0.3)),
            removal: .opacity.combined(with: .offset(y: -Midad.space8)))
    }

    /// Moves the intro on one beat, animated. Does nothing once settled or when the intro
    /// does not play.
    private func advance() {
        guard playsIntro else { return }
        withAnimation(Self.beatAnimation) { model.advanceIntro() }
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
