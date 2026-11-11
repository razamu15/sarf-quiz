// The bar at the top of a sheet: drawn and still, or a handle that opens or closes the sheet.

import SwiftUI

/// What the bar at the top of a SheetSurface is. A sheet with no bar passes nil.
///
///     drawn                                       the table peek's bar
///     handle("Show the explanation", .top, …)     a short answer sheet's: a tap or a drag up opens it
///     handle("Hide the explanation", .bottom, …)  a tall one's: a tap or a drag down closes it
///
/// Used by: SheetSurface, which draws it; AnswerSheet, which picks it for its height.
public enum SheetGrabBar {
    /// Drawn and still. VoiceOver skips it.
    case drawn
    /// A button: a tap does `action`, and so does a drag towards `edge`. VoiceOver
    /// reads it as a button named `label`.
    case handle(label: String, dragTowards: VerticalEdge, action: () -> Void)
}
