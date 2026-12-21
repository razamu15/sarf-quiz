// A Practice card with nothing to choose on it: its title, what it holds, and the line of what is not covered yet.

import SwiftUI

/// A card that says what the quiz draws from and does not open, for a card whose rows each
/// have one covered value.
///
///     Which verbs
///     ( Common verbs كَتَبَ نَصَرَ ضَرَبَ )
///     - - - - - - - - - - - - - - - -
///     Not covered yet · more verbs, 8 forms   ›
///
/// Used by: the Practice screen's Which verbs and Which charts cards; PracticeShortCardTests.
struct PracticeShortCard<Content: View>: View {
    let title: String
    /// The line at the card's foot; nil draws none.
    let notCoveredYet: NotCoveredYetRow?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // The same title and padding as a card that opens, without its chevron.
            Text(title.bidiIsolated)
                .typeStyle(.headline)
                .foregroundStyle(Midad.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            content
                .padding(.top, Midad.space3)
            if let notCoveredYet {
                notCoveredYet
                    .padding(.top, Midad.space4)
            }
        }
        .padding([.horizontal, .top], Midad.space5)
        .padding(.bottom, notCoveredYet == nil ? Midad.space5 : Midad.space1)
        .outlinedCardSurface(isPicked: false)
        .environment(\.layoutDirection, .leftToRight)
    }
}

#if DEBUG
#Preview("PracticeShortCard · common verbs, Paper", traits: .sizeThatFitsLayout) {
    PracticeShortCard(title: "Which verbs",
                      notCoveredYet: NotCoveredYetRow("Not covered yet", detail: "more verbs, 8 forms") {}) {
        Pill("Common verbs", arabic: "كَتَبَ نَصَرَ ضَرَبَ")
    }
    .frame(width: 358)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("PracticeShortCard · one table, Night", traits: .sizeThatFitsLayout) {
    PracticeShortCard(title: "Which charts",
                      notCoveredYet: NotCoveredYetRow("Not covered yet", detail: "6 tables") {}) {
        TopicCard("The past", termLatin: "māḍī", termArabic: "مَاضٍ", words: ["كَتَبَ", "كَتَبَا", "كَتَبُوا"],
                  accessory: nil)
    }
    .frame(width: 358)
    .padding(Midad.space4)
    .background(Midad.ground)
    .preferredColorScheme(.dark)
}
#endif
