// The labelled lines under the answer sheet's word: its root as tiles, its verb, and its root's Form I verb.

import SwiftUI

/// The lines under the sheet's word, each name in muted `label` text with its value
/// beside it, the values lined up in one column. At the accessibility text sizes each
/// name stands over its value instead, so a long value keeps the width.
///
///     Root      [ق] [د] [م]
///     Verb      قَدَّمَ يُقَدِّمُ · Form II
///     Form I    قَدُمَ يَقْدُمُ · “to be old / ancient”
///
/// VoiceOver reads each line as one element: its name, then its value.
///
/// Used by: AnswerSheetDetails, under the word.
struct AnswerSheetSourceList: View {
    let lines: [AnswerSheetSourceLine]

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Midad.space2) {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    VStack(alignment: .leading, spacing: 0) {
                        name(line)
                        value(line, besideItsName: false)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        } else {
            Grid(alignment: .leading, horizontalSpacing: Midad.space3, verticalSpacing: Midad.space2) {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    // The tiles have no text to line a name up with, so their row is centred.
                    GridRow(alignment: line.value.isRootLetters ? .center : .firstTextBaseline) {
                        name(line)
                        value(line, besideItsName: true)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private func name(_ line: AnswerSheetSourceLine) -> some View {
        Text(line.label.bidiIsolated)
            .typeStyle(.label)
            .foregroundStyle(Midad.inkMuted)
    }

    @ViewBuilder
    private func value(_ line: AnswerSheetSourceLine, besideItsName: Bool) -> some View {
        switch line.value {
        case .rootLetters(let letters) where besideItsName:
            // As tall as one line of the Arabic below it, so the lines sit evenly apart.
            ZStack(alignment: .leading) {
                Text(verbatim: "ق").typeStyle(.arabicBody).hidden()
                RootTiles(letters, size: .small)
            }
        case .rootLetters(let letters):
            RootTiles(letters, size: .small)
        case .text(let text):
            RunningText(text, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
                .foregroundStyle(Midad.ink)
        }
    }
}

extension AnswerSheetSourceLine.Value {
    /// Whether the value is a root's tiles, which its row centres on.
    ///
    /// Used by: AnswerSheetSourceList.
    fileprivate var isRootLetters: Bool {
        switch self {
        case .rootLetters: true
        case .text: false
        }
    }
}
