// The bar above a quiz: the way out, where you are, and how many.

import SwiftUI

/// Where one question stands in a fixed-length session. A tick never says right or
/// wrong: the score belongs to Results, and a bar that changes colour mid-quiz teaches
/// nothing.
///
/// CHOICE: it lives beside QuizBar, the one view that draws it, as RootTileSize does.
///
/// Used by: QuizBar, and QuizBarTickTests.
public enum QuizBarTick: CaseIterable, Sendable {
    /// Asked before this one.
    case done
    /// The question on screen.
    case now
    /// Still to come.
    case upcoming

    /// One tick per question: those before `now` are done, those after it upcoming.
    ///
    ///     ticks(now: 3, total: 10)   →   done done done now upcoming × 6
    ///
    /// Used by: QuizBar, and QuizBarTickTests.
    static func ticks(now: Int, total: Int) -> [QuizBarTick] {
        precondition((0..<total).contains(now), "question \(now) is not one of \(total)")
        return (0..<total).map { index in
            if index < now { .done } else if index == now { .now } else { .upcoming }
        }
    }

    /// The tick's colour: ink once done, `lineStrong` now, `fill` still to come.
    ///
    /// Used by: QuizBar, for each tick, and QuizBarTickTests.
    var fill: Color {
        switch self {
        case .done: Midad.ink
        case .now: Midad.lineStrong
        case .upcoming: Midad.fill
        }
    }
}

/// What the bar shows after the ✕.
///
/// CHOICE: the count comes in as written, beside the numbers the ticks need, so its
/// wording stays the quiz screen's.
///
/// CHOICE: it lives beside QuizBar, the one view that takes it, as ChipLabel lives
/// beside Chip.
///
/// Used by: QuizBar, QuizBarSection, QuizBarTests, and the gallery's QuizComponentsBench.
public enum QuizBarProgress {
    /// A session of a fixed length: a tick per question, `now` the one on screen
    /// (counted from 0), and the count as written (`2 of 5`).
    case fixedLength(now: Int, total: Int, count: String)
    /// An endless session has no total, so no bar: the running score instead, and a
    /// small button that ends the quiz.
    ///
    /// CHOICE: the case carries the button's label and action, so only an endless bar
    /// can have one.
    case endless(right: Int, wrong: Int, endLabel: String, onEnd: () -> Void)
}

/// The quiz's top bar: ✕ to quit at the left, then the ticks and the count, or, in an
/// endless session, the score and *End quiz*; last, an optional faint icon button.
///
///     ✕  ━━ ━━ ── ── ──  3 of 5  (!)
///     QuizBar(.fixedLength(now: 1, total: 5, count: "2 of 5"), quitLabel: "Quit") { quit() }
///
/// Used by: QuizBarSection, the quiz screen's top bar; the gallery's QuizComponentsBench.
public struct QuizBar: View {
    private let progress: QuizBarProgress
    private let quitLabel: String
    private let endButton: IconAction?
    private let onQuit: () -> Void

    @ScaledMetric(relativeTo: .body) private var quitIconSize: CGFloat = 18
    @ScaledMetric(relativeTo: .footnote) private var scoreMarkSize: CGFloat = 14

    /// - Parameters:
    ///   - quitLabel: what VoiceOver says for the ✕.
    ///   - endButton: an icon at the bar's right end, in the faintest ink, its label
    ///     spoken only; nil draws none.
    public init(_ progress: QuizBarProgress, quitLabel: String, endButton: IconAction? = nil,
                onQuit: @escaping () -> Void) {
        self.progress = progress
        self.quitLabel = quitLabel
        self.endButton = endButton
        self.onQuit = onQuit
    }

    public var body: some View {
        HStack(spacing: Midad.space3) {
            Button(action: onQuit) {
                Image(systemName: "xmark")
                    .font(.system(size: quitIconSize, weight: .medium))
                    .foregroundStyle(Midad.inkMuted)
                    .frame(width: Midad.tapTarget, height: Midad.tapTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // CHOICE: the ✕'s glyph lines up with the screen's gutter, so its 44pt tap area
            // reaches 10pt past it, as the design's -10px margin does.
            .padding(.leading, -10)
            .accessibilityLabel(quitLabel)

            switch progress {
            case .fixedLength(let now, let total, let count):
                HStack(spacing: 6) {
                    ForEach(Array(QuizBarTick.ticks(now: now, total: total).enumerated()), id: \.offset) { _, tick in
                        Capsule().fill(tick.fill).frame(height: 6)
                    }
                }
                .accessibilityHidden(true)
                Text(count)
                    .typeStyle(.label)
                    .monospacedDigit()
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize()
            case .endless(let right, let wrong, let endLabel, let onEnd):
                HStack(spacing: Midad.space3) {
                    score(.tick, right)
                    score(.cross, wrong)
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 0)
                Button(endLabel, action: onEnd)
                    .buttonStyle(.midadSmall)
            }
            if let endButton {
                Button(action: endButton.action) {
                    Image(systemName: endButton.systemImage)
                        .font(.system(size: quitIconSize, weight: .medium))
                        .foregroundStyle(Midad.inkFaint)
                        .frame(width: Midad.tapTarget, height: Midad.tapTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                // As the ✕ does at the left: the glyph on the gutter, the tap area past it.
                .padding(.trailing, -10)
                .accessibilityLabel(endButton.label)
            }
        }
        .frame(minHeight: Midad.tapTarget)
        .environment(\.layoutDirection, .leftToRight)
    }

    private func score(_ mark: VerdictMark, _ count: Int) -> some View {
        HStack(spacing: Midad.space1) {
            mark.image(size: scoreMarkSize)
            Text(count, format: .number)
                // CHOICE: `label` (13/600); the design's score is 14/600, which no style holds.
                .typeStyle(.label)
                .monospacedDigit()
                .foregroundStyle(mark.color)
        }
    }
}

// MARK: - Previews

@MainActor private func barSamples() -> some View {
    VStack(spacing: Midad.space4) {
        // A Home drill: five words, the second on screen.
        QuizBar(.fixedLength(now: 1, total: 5, count: "2 of 5"), quitLabel: "Quit") {}
        // A Practice session of ten, the fourth on screen.
        QuizBar(.fixedLength(now: 3, total: 10, count: "4 of 10"), quitLabel: "Quit") {}
        // The first and the last question.
        QuizBar(.fixedLength(now: 0, total: 20, count: "1 of 20"), quitLabel: "Quit") {}
        QuizBar(.fixedLength(now: 9, total: 10, count: "10 of 10"), quitLabel: "Quit") {}
        // Endless: the score, and a way out.
        QuizBar(.endless(right: 12, wrong: 3, endLabel: "End quiz") {}, quitLabel: "Quit") {}
        // With an icon at the end, before Check and after.
        QuizBar(.fixedLength(now: 2, total: 5, count: "3 of 5"), quitLabel: "Quit",
                endButton: IconAction("Report a problem", systemImage: "exclamationmark.bubble") {}) {}
        QuizBar(.endless(right: 4, wrong: 1, endLabel: "End quiz") {}, quitLabel: "Quit",
                endButton: IconAction("Report a problem", systemImage: "exclamationmark.bubble") {}) {}
    }
    .frame(width: 370)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("QuizBar · every state", traits: .sizeThatFitsLayout) { barSamples() }

#Preview("QuizBar · Night", traits: .sizeThatFitsLayout) {
    barSamples().preferredColorScheme(.dark)
}

#Preview("QuizBar · largest text", traits: .sizeThatFitsLayout) {
    barSamples().environment(\.dynamicTypeSize, .accessibility5)
}
