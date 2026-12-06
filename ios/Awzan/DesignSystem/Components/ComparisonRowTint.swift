// The background of a comparison row that differs, as an environment value the gallery can vary.

import SwiftUI

private struct ComparisonDifferingRowTintKey: EnvironmentKey {
    // CHOICE: `fill`, the neutral control background, which reads as "look here" on a raised
    // card without the gold of a selection or the red of a sign. `ground` is fainter.
    static let defaultValue: Color = Midad.fill
}

extension EnvironmentValues {
    /// The tint behind a row whose two words differ. A row that is the same has none.
    ///
    /// Used by: ComparisonTable, for each differing row; the gallery's CompareComponentsBench,
    /// to show the candidates side by side.
    var comparisonDifferingRowTint: Color {
        get { self[ComparisonDifferingRowTintKey.self] }
        set { self[ComparisonDifferingRowTintKey.self] = newValue }
    }
}
