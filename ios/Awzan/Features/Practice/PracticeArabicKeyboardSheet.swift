// The sheet that asks for the Arabic keyboard before Write the word: why, the path to add it, Open Settings, and Not now.

import SwiftUI

// CHOICE: drawn here from the Midad tokens: the design has no keyboard sheet, and
// only Practice's Start puts one up.
/// Put up when Start is tapped for Write the word on a phone with no Arabic
/// keyboard. It says why, and where the keyboard is added; Open Settings opens
/// Settings, and Not now goes back to Practice.
///
///     Add the Arabic keyboard
///     Write the word is answered in Arabic, and this phone has no Arabic keyboard yet.
///     Settings → General → Keyboard → Keyboards → Add New Keyboard → Arabic
///     [ Open Settings ]
///          Not now
///
/// Used by: PracticeScreen, as a sheet.
struct PracticeArabicKeyboardSheet: View {
    /// Opens Settings and closes the sheet: the screen's.
    let openSettings: () -> Void
    /// Closes the sheet: the screen's.
    let notNow: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            Text(PracticeWording.keyboardSheetTitle.bidiIsolated)
                .typeStyle(.headline)
                .foregroundStyle(Midad.ink)
                .accessibilityAddTraits(.isHeader)
            Text(PracticeWording.keyboardSheetReason.bidiIsolated)
                .typeStyle(.body)
                .foregroundStyle(Midad.inkMuted)
                .fixedSize(horizontal: false, vertical: true)
            Text(PracticeWording.keyboardSheetPath.bidiIsolated)
                .typeStyle(.label)
                .foregroundStyle(Midad.ink)
                .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: Midad.space2) {
                Button(PracticeWording.openSettings, action: openSettings)
                    .buttonStyle(.midadPrimary)
                Button(PracticeWording.notNow, action: notNow)
                    .buttonStyle(.midadQuiet)
            }
        }
        .padding(Midad.space5)
        .frame(maxWidth: .infinity, alignment: .leading)
        // The path reads left to right, Settings first, whatever the phone's language.
        .environment(\.layoutDirection, .leftToRight)
    }
}

#if DEBUG
#Preview("PracticeArabicKeyboardSheet · Paper", traits: .sizeThatFitsLayout) {
    PracticeArabicKeyboardSheet(openSettings: {}, notNow: {})
        .frame(width: 390)
        .background(Midad.raised)
}

#Preview("PracticeArabicKeyboardSheet · Night", traits: .sizeThatFitsLayout) {
    PracticeArabicKeyboardSheet(openSettings: {}, notNow: {})
        .frame(width: 390)
        .background(Midad.raised)
        .preferredColorScheme(.dark)
}
#endif
