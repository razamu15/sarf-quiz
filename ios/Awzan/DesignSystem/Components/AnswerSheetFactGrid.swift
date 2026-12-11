// The answer sheet's facts as a grid between two rules: each fact's row name, its Arabic, and its English.

import SwiftUI

/// The facts in equal columns, left to right, each with its row's name over its Arabic
/// and its English, every value lined up under its name. Up to four go in a line, two
/// at the accessibility text sizes, and the lines share the facts evenly.
///
///     ───────────────────────────────────────────────
///     Tense       Iʿrāb       Voice       Pronoun
///     مُضَارِع      مَرْفُوع      مَعْرُوف      هُمَا
///     present     marfūʿ      maʿrūf      they two (m)
///     ───────────────────────────────────────────────
///
/// VoiceOver reads each fact as one element: its name, its Arabic, its English.
///
/// Used by: AnswerSheetDetails, under the word's lines.
struct AnswerSheetFactGrid: View {
    let facts: [AnswerSheetFact]

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// How many columns the grid has for this many facts: the fewest lines that hold
    /// them at the most a line takes, then as few columns as fill those lines.
    ///
    ///     4 facts, most 4 a line    one line of 4
    ///     5 facts, most 4 a line    two lines, 3 columns: 3 and 2
    ///     4 facts, most 2 a line    two lines of 2
    ///     3 facts, most 2 a line    two lines, 2 columns: 2 and 1
    ///
    /// Used by: body, and AnswerSheetTests.
    nonisolated static func columnCount(factCount: Int, mostInALine: Int) -> Int {
        let lineCount = (factCount + mostInALine - 1) / mostInALine
        return lineCount == 0 ? 0 : (factCount + lineCount - 1) / lineCount
    }

    /// The most facts a line takes: four, or two at the accessibility text sizes.
    ///
    /// Used by: body, and AnswerSheetTests.
    nonisolated static func mostInALine(at size: DynamicTypeSize) -> Int {
        size.isAccessibilitySize ? 2 : 4
    }

    var body: some View {
        let columns = Self.columnCount(factCount: facts.count, mostInALine: Self.mostInALine(at: dynamicTypeSize))
        VStack(alignment: .leading, spacing: Midad.space3) {
            ForEach(Array(stride(from: 0, to: facts.count, by: columns)), id: \.self) { start in
                let line = facts[start..<min(start + columns, facts.count)]
                HStack(alignment: .top, spacing: Midad.space3) {
                    ForEach(Array(line.enumerated()), id: \.offset) { _, fact in
                        cell(fact)
                    }
                    // A short last line keeps its columns the width of the full ones.
                    ForEach(line.count..<columns, id: \.self) { _ in
                        Color.clear.frame(maxWidth: .infinity, maxHeight: 0)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Midad.space3)
        .overlay(alignment: .top) { Rectangle().fill(Midad.line).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(Midad.line).frame(height: 1) }
    }

    /// One fact, its parts on the column's left edge.
    private func cell(_ fact: AnswerSheetFact) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let label = fact.label {
                Text(label.bidiIsolated)
                    .typeStyle(.label)
                    .foregroundStyle(Midad.inkMuted)
            }
            if let arabic = fact.arabic {
                Text(arabic)
                    .typeStyle(.arabicBody)
                    .foregroundStyle(Midad.ink)
            }
            if let english = fact.english {
                Text(english.bidiIsolated)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([fact.label, fact.arabic, fact.english].compactMap { $0 }.joined(separator: ", "))
    }
}
