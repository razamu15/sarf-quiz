// The answer sheet's previews: the design's samples at both heights, in Paper, Night and the largest text.

import SwiftUI

/// The design's samples: a parse card with one row missed, short and tall; a typed
/// miss, tall; and a right derived-noun answer, which names no chart, short with every
/// block fitting its room.
///
/// Used by: the previews below.
@MainActor private enum AnswerSheetSamples {
    static func parseMiss(_ height: AnswerSheetHeight) -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: [.plain("Four rows right · "), .axisName("Who the doer can be"), .plain(" missed.")],
            readings: ["“she helps / will help”", "“you (m) help / will help”"],
            fullTable: AnswerSheetButton("Full table") {},
            diff: nil,
            explanation: "تَنْصُرُ is فِعْل مُضَارِع مَعْلُوم مَرْفُوع, Form I, from نَصَرَ يَنْصُرُ — and it serves هِيَ and أَنْتَ alike. One written form, two pronouns.",
            tips: [
                "The تـ prefix serves both هِيَ and أَنْتَ — only context separates them.",
                "Every muḍāriʿ opens with one of أ ن ي ت, remembered as one word: أَنَيْتُ.",
            ],
            continueButton: AnswerSheetButton("Continue") {},
            height: height,
            room: Self.room
        )
    }

    static func typedMiss() -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: nil,
            readings: ["“he appears / will appear”"],
            fullTable: AnswerSheetButton("Full table") {},
            diff: AnswerDiff(typed: "يَظْهَرَ", typedLabel: "You wrote", expected: "يَظْهَرُ", expectedLabel: "Correct",
                             divergeAt: 3, note: "It diverges at letter 4."),
            explanation: "يَظْهَرُ is فِعْل مُضَارِع مَرْفُوع, Form I, from ظَهَرَ يَظْهَرُ.",
            tips: [],
            continueButton: AnswerSheetButton("See results") {},
            height: Self.tall,
            room: Self.room
        )
    }

    static func derivedRight() -> AnswerSheet {
        AnswerSheet(
            verdict: .tick, verdictWord: "Correct",
            verdictNote: nil,
            readings: [],
            fullTable: nil,
            diff: nil,
            explanation: "مُسْتَمِدّ is the اسْم فَاعِل of اِسْتَمَدَّ, Form X.",
            tips: [],
            continueButton: AnswerSheetButton("Continue") {},
            height: .short(open: AnswerSheetButton("Show the explanation") {}),
            room: AnswerSheetRoom(short: 400, tall: nil)
        )
    }

    static let short = AnswerSheetHeight.short(open: AnswerSheetButton("Show the explanation") {})
    static let tall = AnswerSheetHeight.tall(close: AnswerSheetButton("Hide the explanation") {})
    /// Too little short room for every block, so a short sheet is the head and Continue;
    /// no limit when tall, so a tall one shows every block.
    static let room = AnswerSheetRoom(short: 100, tall: nil)
}

@MainActor private func sheetSamples() -> some View {
    VStack(spacing: Midad.space6) {
        AnswerSheetSamples.parseMiss(AnswerSheetSamples.short)
        AnswerSheetSamples.parseMiss(AnswerSheetSamples.tall)
        AnswerSheetSamples.typedMiss()
        AnswerSheetSamples.derivedRight()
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
