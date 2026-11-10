// Home's quotation, set as type under the drills.

import SwiftUI

/// The quotation picked when Home was last shown: the Arabic, its English, and
/// the kind of source before the source. No box, and no tap.
///
/// Used by: the Home screen.
struct HomeQuoteSection: View {
    let quote: HomeQuote

    var body: some View {
        Quote(arabic: quote.arabic, translation: quote.translation,
              sourceKind: quote.sourceKind.label, source: quote.source)
    }
}
