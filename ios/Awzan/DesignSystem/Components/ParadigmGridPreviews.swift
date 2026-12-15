// The paradigm grid's previews and samples: each labelling, the command, a gap, in Paper, Night and the largest text.

import SwiftUI

/// The words and cells the grid's previews and gallery pages draw: the column heads, the
/// row heads, and نصر's māḍī and قول's amr.
///
/// Used by: the previews below, FullTablePeek's preview, and the gallery's QuizComponentsBench.
@MainActor enum ParadigmGridSamples {
    static let columnHeads = [
        ParadigmGridColumnHead(arabic: "مُفْرَد", english: "one"),
        ParadigmGridColumnHead(arabic: "مُثَنًّى", english: "two"),
        ParadigmGridColumnHead(arabic: "جَمْع", english: "three +"),
    ]

    static let rowHeads = ParadigmGridRowHeads(
        third: ParadigmGridPersonLabel(arabic: "غَائِب", english: "3rd"),
        second: ParadigmGridPersonLabel(arabic: "مُخَاطَب", english: "2nd"),
        first: ParadigmGridPersonLabel(arabic: "مُتَكَلِّم", english: "1st"),
        masculine: ParadigmGridGenderLabel(mark: "m", spoken: "masculine"),
        feminine: ParadigmGridGenderLabel(mark: "f", spoken: "feminine")
    )

    /// The labelling a student gets without choosing: person labels on the right, Arabic
    /// over English, m and f.
    static let standardLabelling = ParadigmGridLabelling(personLabels: .right, language: .arabicOverEnglish, genderMark: .text)

    /// نصر, Form I, māḍī, maʿrūf, with هِيَ outlined.
    static let madi: [ParadigmGridCell] = [
        ("هُوَ", "نَصَرَ"), ("هُمَا", "نَصَرَا"), ("هُمْ", "نَصَرُوا"),
        ("هِيَ", "نَصَرَتْ"), ("هُمَا", "نَصَرَتَا"), ("هُنَّ", "نَصَرْنَ"),
        ("أَنْتَ", "نَصَرْتَ"), ("أَنْتُمَا", "نَصَرْتُمَا"), ("أَنْتُمْ", "نَصَرْتُم"),
        ("أَنْتِ", "نَصَرْتِ"), ("أَنْتُمَا", "نَصَرْتُمَا"), ("أَنْتُنَّ", "نَصَرْتُنَّ"),
        ("أَنَا", "نَصَرْتُ"), ("نَحْنُ", "نَصَرْنَا"),
    ].map { ParadigmGridCell(pronoun: $0.0, word: $0.1, mark: $0.0 == "هِيَ" ? .met : .plain) }

    /// قول, Form I, amr, with أَنْتَ outlined.
    static let amr: [ParadigmGridCell] = [
        ParadigmGridCell(pronoun: "أَنْتَ", word: "قُلْ", mark: .met),
        ParadigmGridCell(pronoun: "أَنْتُمَا", word: "قُولَا", mark: .plain),
        ParadigmGridCell(pronoun: "أَنْتُمْ", word: "قُولُوا", mark: .plain),
        ParadigmGridCell(pronoun: "أَنْتِ", word: "قُولِي", mark: .plain),
        ParadigmGridCell(pronoun: "أَنْتُمَا", word: "قُولَا", mark: .plain),
        ParadigmGridCell(pronoun: "أَنْتُنَّ", word: "قُلْنَ", mark: .plain),
    ]

    /// The same, with the last word taken out to show a cell with no word. Made up: قول
    /// has every cell.
    static let amrWithAGap = Array(amr.dropLast()) + [ParadigmGridCell(pronoun: "أَنْتُنَّ", word: nil, mark: .plain)]

    /// The full chart, then the command, then the command with a gap, each labelled.
    static func every(_ labelling: ParadigmGridLabelling) -> some View {
        VStack(spacing: Midad.space6) {
            ParadigmGrid(.fullChart, cells: madi, columnHeads: columnHeads, rowHeads: rowHeads, labelling: labelling)
            ParadigmGrid(.command, cells: amr, columnHeads: columnHeads, rowHeads: rowHeads, labelling: labelling)
            ParadigmGrid(.command, cells: amrWithAGap, columnHeads: columnHeads, rowHeads: rowHeads, labelling: labelling)
        }
        .frame(width: 358)
        .padding(Midad.space4)
        .background(Midad.ground)
    }
}

#Preview("ParadigmGrid · labels right, m / f", traits: .sizeThatFitsLayout) {
    ParadigmGridSamples.every(ParadigmGridSamples.standardLabelling)
}

#Preview("ParadigmGrid · labels left, colour", traits: .sizeThatFitsLayout) {
    ParadigmGridSamples.every(ParadigmGridLabelling(personLabels: .left, language: .english, genderMark: .colour))
}

#Preview("ParadigmGrid · no labels, stripe", traits: .sizeThatFitsLayout) {
    ParadigmGridSamples.every(ParadigmGridLabelling(personLabels: .off, language: .arabicOverEnglish, genderMark: .stripe))
}

#Preview("ParadigmGrid · no labels, no gender", traits: .sizeThatFitsLayout) {
    ParadigmGridSamples.every(ParadigmGridLabelling(personLabels: .off, language: .arabicOverEnglish, genderMark: .none))
}

#Preview("ParadigmGrid · Night", traits: .sizeThatFitsLayout) {
    ParadigmGridSamples.every(ParadigmGridSamples.standardLabelling).preferredColorScheme(.dark)
}

#Preview("ParadigmGrid · largest text", traits: .sizeThatFitsLayout) {
    ParadigmGridSamples.every(ParadigmGridSamples.standardLabelling).environment(\.dynamicTypeSize, .accessibility5)
}
