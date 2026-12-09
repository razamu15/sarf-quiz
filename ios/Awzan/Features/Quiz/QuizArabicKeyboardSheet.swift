// The sheet that asks for the Arabic keyboard before Write the word: why, the path to add it, Open Settings, and Not now.

import SwiftUI
import UIKit

// CHOICE: drawn here from the Midad tokens: the design has no keyboard sheet.
// CHOICE: one sheet for every place a Write the word session starts, Practice's Start,
// Results' Same setup again, History's Same setup again and Stats' Drill these now, so it lives
// with the quiz they start.
// CHOICE: Open Settings closes the sheet too, so the student comes back to where they
// tapped and taps again once the keyboard is added.
/// Put up when a Write the word session would start on a phone with no Arabic
/// keyboard. It says why, and where the keyboard is added; Open Settings opens
/// this app's page in Settings, the nearest page an app can open, and Not now
/// closes the sheet.
///
///     Add the Arabic keyboard
///     Write the word is answered in Arabic, and this phone has no Arabic keyboard yet.
///     Settings → General → Keyboard → Keyboards → Add New Keyboard → Arabic
///     [ Open Settings ]
///          Not now
///
/// Used by: PracticeScreen, ResultsScreen, HistorySessionScreen and StatsSegment, as a sheet.
struct QuizArabicKeyboardSheet: View {
    /// Takes the sheet down: the screen's.
    let close: () -> Void

    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            Text(QuizCopy.keyboardSheetTitle.bidiIsolated)
                .typeStyle(.headline)
                .foregroundStyle(Midad.ink)
                .accessibilityAddTraits(.isHeader)
            Text(QuizCopy.keyboardSheetReason.bidiIsolated)
                .typeStyle(.body)
                .foregroundStyle(Midad.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
            Text(QuizCopy.keyboardSheetPath.bidiIsolated)
                .typeStyle(.label)
                .foregroundStyle(Midad.ink)
                .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: Midad.space2) {
                Button(QuizCopy.openSettings, action: openSettings)
                    .buttonStyle(.midadPrimary)
                Button(QuizCopy.notNow, action: close)
                    .buttonStyle(.midadQuiet)
            }
        }
        .padding(Midad.space5)
        .frame(maxWidth: .infinity, alignment: .leading)
        // The path reads left to right, Settings first, whatever the phone's language.
        .environment(\.layoutDirection, .leftToRight)
    }

    /// Opens this app's page in Settings and closes the sheet.
    private func openSettings() {
        close()
        guard let settings = URL(string: UIApplication.openSettingsURLString) else {
            preconditionFailure("the system's Settings URL doesn't parse")
        }
        openURL(settings)
    }
}

extension View {
    /// The Arabic keyboard sheet, up while `isPresented` is true, as every place a
    /// Write the word session starts presents it.
    ///
    /// Used by: PracticeScreen, ResultsScreen, HistorySessionScreen, StatsSegment.
    func arabicKeyboardSheet(isPresented: Binding<Bool>) -> some View {
        sheet(isPresented: isPresented) {
            QuizArabicKeyboardSheet { isPresented.wrappedValue = false }
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(Midad.raised)
        }
    }
}

#if DEBUG
#Preview("QuizArabicKeyboardSheet · Paper", traits: .sizeThatFitsLayout) {
    QuizArabicKeyboardSheet(close: {})
        .frame(width: 390)
        .background(Midad.raised)
}

#Preview("QuizArabicKeyboardSheet · Night", traits: .sizeThatFitsLayout) {
    QuizArabicKeyboardSheet(close: {})
        .frame(width: 390)
        .background(Midad.raised)
        .preferredColorScheme(.dark)
}
#endif
