// A session's header card: its score in questions, what started it and when, its setup, and Same setup again.

import SwiftUI

/// The top of a session's screen, on one card: the score; what started it and
/// how long it ran; its day and start time; its setup, and what the setup lost
/// since; then Same setup again, off with its reason when it can't start.
///
///     4 of 5
///     Sound verbs · 4 min
///     Today · 21:30
///     Break down the word · māḍī, muḍāriʿ · maʿrūf · marfūʿ · Form I · Sound, Doubled · 5 questions
///     [■ Same setup again ■]
///
/// Used by: HistorySessionScreen, at the top.
struct HistorySessionHeaderSection: View {
    let header: HistorySessionModel.Header
    let sameSetupAgain: HistorySessionModel.SameSetupAgain
    /// What Same setup again does: the screen starts the replay.
    let start: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            VStack(alignment: .leading, spacing: Midad.space1) {
                Text(header.score)
                    .typeStyle(.numeral)
                    .foregroundStyle(Midad.ink)
                Text(header.kindLine.bidiIsolated)
                    .typeStyle(.headline)
                    .foregroundStyle(Midad.ink)
                Text(header.whenLine)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
            }
            .accessibilityElement(children: .combine)
            VStack(alignment: .leading, spacing: Midad.space1) {
                Text(header.setupLine.bidiIsolated)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
                Hint(header.leftOutLine)
            }
            VStack(alignment: .leading, spacing: Midad.space2) {
                Button(HistoryCopy.sameSetupAgain, action: start)
                    .buttonStyle(.midadPrimary)
                    .disabled(!sameSetupAgain.isEnabled)
                Hint(sameSetupAgain.line)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .statsCardSurface()
    }
}
