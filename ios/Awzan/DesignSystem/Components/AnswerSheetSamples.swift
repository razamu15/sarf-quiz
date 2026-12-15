// The answer sheet's previews: the gallery's samples at both heights, in Paper, Night and the largest text.

import SwiftUI

/// The gallery's sheets: a Form II word missed, short with its pull bar and tall; a typed
/// miss; and a right derived-noun answer, short.
///
/// Used by: the previews below.
@MainActor private func sheetSamples() -> some View {
    VStack(spacing: Midad.space8) {
        AnswerSheetBenchSamples.formII(AnswerSheetBenchSamples.short)
        AnswerSheetBenchSamples.formII(AnswerSheetBenchSamples.tall)
        AnswerSheetBenchSamples.writeMiss()
        AnswerSheetBenchSamples.right(AnswerSheetBenchSamples.shortRight)
    }
    .frame(width: 390)
    .padding(.vertical, Midad.space6)
    .background(Midad.ground)
}

#Preview("AnswerSheet · every state", traits: .sizeThatFitsLayout) { sheetSamples() }

#Preview("AnswerSheet · Night", traits: .sizeThatFitsLayout) {
    sheetSamples().preferredColorScheme(.dark)
}

#Preview("AnswerSheet · largest text", traits: .sizeThatFitsLayout) {
    sheetSamples().environment(\.dynamicTypeSize, .accessibility5)
}
