// One cell of the answer sheet's fact line: the Arabic word, and its English under it.

import SwiftUI

/// One fact as the line draws it: Arabic at the sheet's Arabic size over a small muted
/// English. A fact with one half draws that half. VoiceOver reads it as one element,
/// Arabic first.
///
///     مَرْفُوع
///     marfūʿ        reads "مَرْفُوع, marfūʿ"
///
/// Used by: AnswerSheetDetails, for each fact of the line.
struct AnswerSheetFactCell: View {
    let fact: AnswerSheetFact

    var body: some View {
        VStack(spacing: 0) {
            if let arabic = fact.arabic {
                Text(arabic)
                    .typeStyle(.arabicBody)
                    .foregroundStyle(Midad.ink)
            }
            if let english = fact.english {
                Text(english)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
            }
        }
        .multilineTextAlignment(.center)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([fact.arabic, fact.english].compactMap { $0 }.joined(separator: ", "))
    }
}
