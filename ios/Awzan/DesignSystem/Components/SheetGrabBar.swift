// The bar at the top of a sheet: drawn and still, or a handle that opens or closes the sheet.

import SwiftUI

/// What the bar at the top of a SheetSurface is. A sheet with no bar passes nil. A
/// panel that can be dragged takes the drag on its bar either way.
///
///     drawn                                  the table peek's bar
///     handle("Show the explanation", …)      a short answer sheet's: a tap opens it
///     handle("Hide the explanation", …)      a tall one's: a tap closes it
///     handleSkippedByVoiceOver(…)            a short answer sheet's beside its See why tab
///
/// Used by: SheetSurface, which draws it; AnswerSheet, which picks it for its height.
public enum SheetGrabBar {
    /// Drawn and still. VoiceOver skips it.
    case drawn
    /// A button: a tap does `action`. VoiceOver reads it as a button named `label`.
    case handle(label: String, action: () -> Void)
    /// A button a tap does `action` on, which VoiceOver skips: another button on the
    /// sheet does the same and says it, as the answer sheet's See why tab does.
    case handleSkippedByVoiceOver(action: () -> Void)
}
