// The bar at the top of a sheet: drawn and still, or a labelled band that is the sheet's top edge and opens or closes it.

import SwiftUI

/// What the bar at the top of a SheetSurface is. A sheet with no bar passes nil. A
/// panel that can be dragged takes the drag on its bar either way.
///
///     drawn                       the table peek's bar
///     pullBar(SheetPullBar(…))    the answer sheet's tinted top edge: ⌃ See why
///
/// Used by: SheetSurface, which draws it; AnswerSheet, which picks it for its height.
public enum SheetGrabBar {
    /// Drawn and still. VoiceOver skips it.
    case drawn
    /// A tinted band across the panel's top edge, with the handle and what a tap does.
    case pullBar(SheetPullBar)
}
