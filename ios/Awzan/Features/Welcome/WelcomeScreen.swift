// The welcome screen: what the app is and how a question goes, shown once before Home and again from More.

import SwiftData
import SwiftUI

// CHOICE: the intro plays by itself and a tap anywhere but Start moves it on, so someone
// who has seen it can hurry it or leave at once.
// CHOICE: the three steps hold their final places from the start, 32pt apart, the group a
// third of the way down the room between the title and Start; each rises into its place
// as it arrives, so nothing shown moves again.
/// The wordmark, the app's one sentence, the three steps of a question with a real
/// example, and Start, which goes to Home. It opens with an intro: the wordmark alone in
/// the middle, then the tagline, then the header moves to the top and the steps rise in
/// one by one, each staying as the next joins it. The steps sit together in the room
/// between the header and Start; when they don't fit, as at the largest text, they scroll. Start
/// stays at the foot of the screen throughout. With Reduce Motion or VoiceOver on, it
/// shows all three steps at once.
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
    /// The header's height, once measured, to set it in the middle; nil before the first layout.
    @State private var headerHeight: CGFloat?
    @ScaledMetric(relativeTo: .largeTitle) private var wordmarkWidth: CGFloat = 156
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled

    /// How one beat of the intro gives way to the next.
    private static let beatAnimation: Animation = .easeInOut(duration: 0.6)
    /// How far below its place a step starts as it rises in.
    private static let riseDistance: CGFloat = 48
    /// The page's padding above the header.
    private static let topPadding: CGFloat = Midad.space6

    init(app: AppModel) {
        // SwiftUI keeps the first model; one made on a later draw is dropped, unread.
        _model = State(initialValue: app.makeWelcomeModel())
    }

    /// Whether the intro plays; with Reduce Motion or VoiceOver on it does not.
    private var playsIntro: Bool { !reduceMotion && !voiceOverEnabled }

    /// The beat drawn: the model's while the intro plays, and the last when it does not.
    private var shownPhase: WelcomeIntroPhase { playsIntro ? model.introPhase : .learnFromEveryMistake }

    var body: some View {
        let phase = shownPhase
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(phase)
                    .onGeometryChange(for: CGFloat.self, of: \.size.height) { headerHeight = $0 }
                    .offset(y: headerOffset(phase))
                Spacer(minLength: Midad.space8)
                VStack(alignment: .leading, spacing: Midad.space8) {
                    ForEach(WelcomeStep.allCases) { step in
                        stepView(step, isShown: phase.shownSteps.contains(step))
                    }
                }
                // Two spacers under the steps to the one above: the room left over goes a
                // third above the steps and two thirds below, so they read from the top.
                Spacer(minLength: Midad.space4)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Midad.space4)
            .padding(.top, Self.topPadding)
            .frame(maxWidth: .infinity, minHeight: viewportHeight, alignment: .topLeading)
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

    /// How far down the header is drawn from its place at the top: to the screen's
    /// middle while it is all there is, then none.
    private func headerOffset(_ phase: WelcomeIntroPhase) -> CGFloat {
        switch phase.headerPlace {
        case .middle:
            guard let viewportHeight, let headerHeight else { return 0 }
            return max(0, (viewportHeight - headerHeight) / 2 - Self.topPadding)
        case .top:
            return 0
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
            Text(AppWording.tagline)
                .typeStyle(.screenTitle)
                .foregroundStyle(Midad.ink)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(phase.showsTagline ? 1 : 0)
                .offset(y: phase.showsTagline ? 0 : Midad.space3)
                .accessibilityHidden(!phase.showsTagline)
        }
    }

    /// A step in its place: unseen and a little below it until its beat, then rising in,
    /// after the header has cleared the way.
    private func stepView(_ step: WelcomeStep, isShown: Bool) -> some View {
        WelcomeStepView(step: step, example: model.example)
            .opacity(isShown ? 1 : 0)
            .offset(y: isShown ? 0 : Self.riseDistance)
            .animation(isShown && playsIntro ? .easeOut(duration: 0.6).delay(0.3) : nil, value: isShown)
            .accessibilityHidden(!isShown)
    }

    /// Moves the intro on one beat, animated. Does nothing on the last beat or when the
    /// intro does not play.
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
