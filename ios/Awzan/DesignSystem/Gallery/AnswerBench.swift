// The gallery's pages for the answer components: options, chips and axis groups, the parse card, the typed answer.

import SwiftUI

/// Every answer component in every state, on four gallery pages, each packed to fit
/// one screen so a screenshot shows all of it. The words are the design previews'.
///
/// CHOICE: four pages, not one, because the options alone fill a screen and a
/// screenshot does not scroll. Their ids are `answer-options`, `answer-chips`,
/// `parse-axes` and `typed-answer`; AnswerBenchTests pins them.
///
/// Used by: DesignSystemGallery, as those four benches; ParseAxes' previews, for
/// `parseRows(picks:)`.
enum AnswerBench {
    // MARK: - Options

    /// شَرِبَتْ's tense, تَنْصُرُ's doer before and after Check, and a meaning question
    /// whose particle turns `sign` once graded.
    @MainActor static var options: some View {
        VStack(spacing: Midad.space2) {
            AnswerOptionButton(english: "he", arabic: "هُوَ", governingParticle: nil,
                               state: .untouched, picking: .many) {}
            AnswerOptionButton(english: "she", arabic: "هِيَ", governingParticle: nil,
                               state: .picked, picking: .many) {}
            AnswerOptionButton(english: "she", arabic: "هِيَ", governingParticle: nil,
                               state: .correct, picking: .many) {}
            AnswerOptionButton(english: "you (m)", arabic: "أَنْتَ", governingParticle: nil,
                               state: .missed, picking: .many) {}
            AnswerOptionButton(english: "command (amr)", arabic: "فِعْل أَمْر", governingParticle: nil,
                               state: .wrong, picking: .one) {}
            AnswerOptionButton(english: "you (f)", arabic: "أَنْتِ", governingParticle: nil,
                               state: .rest, picking: .many) {}
            AnswerOptionButton(english: nil, arabic: "يُعَلِّمَا", governingParticle: "لَمْ",
                               state: .untouched, picking: .one) {}
            AnswerOptionButton(english: nil, arabic: "تَضْرِبَا", governingParticle: "لَمْ",
                               state: .correct, picking: .one) {}
            AnswerOptionButton(english: nil, arabic: "تَعْلَمْنَ", governingParticle: "لَنْ",
                               state: .rest, picking: .one) {}
        }
    }

    // MARK: - Chips and axis groups

    /// Answer chips on a `one` row and a `many` row before Check, every graded state,
    /// then the chart scope's groups and a graded row with a miss.
    @MainActor static var chips: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            FlowLayout {
                Chip(ChipLabel(english: "past", arabic: "مَاضٍ"), answer: .untouched, picking: .one) {}
                Chip(ChipLabel(english: "present", arabic: "مُضَارِع"), answer: .picked, picking: .one) {}
                Chip(ChipLabel(english: "maʿrūf", arabic: "مَعْلُوم"), answer: .untouched, picking: .many) {}
                Chip(ChipLabel(english: "majhūl", arabic: "مَجْهُول"), answer: .picked, picking: .many) {}
                Chip(ChipLabel(english: "she", arabic: "هِيَ"), answer: .correct, picking: .many) {}
                Chip(ChipLabel(english: "you (m)", arabic: "أَنْتَ"), answer: .missed, picking: .many) {}
                Chip(ChipLabel(numeral: "III", arabic: "فَاعَلَ"), answer: .wrong, picking: .one) {}
                Chip(ChipLabel(english: "he", arabic: "هُوَ"), answer: .rest, picking: .many) {}
            }

            AxisStack {
                AxisGroup("Tense", level: .top) {
                    Chip(ChipLabel(english: "māḍī", arabic: "مَاضٍ"), isSelected: false) {}
                    Chip(ChipLabel(english: "muḍāriʿ", arabic: "مُضَارِع"), isSelected: false) {}
                    Chip(ChipLabel(english: "amr", arabic: "أَمْر"), isSelected: true) {}
                }
                AxisGroup("Iʿrāb", note: "needs the muḍāriʿ", level: .under) {
                    Chip(ChipLabel(english: "marfūʿ"), isSelected: true, isEnabled: false) {}
                    Chip(ChipLabel(english: "manṣūb"), isSelected: false, isEnabled: false) {}
                    Chip(ChipLabel(english: "majzūm"), isSelected: false, isEnabled: false) {}
                }
                AxisGroup("Voice", hint: "The amr has neither voice nor iʿrāb — it is one chart on its own.",
                          level: .top) {
                    Chip(ChipLabel(english: "maʿrūf"), isSelected: true, isEnabled: false) {}
                    Chip(ChipLabel(english: "majhūl"), isSelected: false, isEnabled: false) {}
                }
                AxisGroup("Who the doer can be", mark: .cross, level: .top) {
                    Chip(ChipLabel(english: "he", arabic: "هُوَ"), answer: .rest, picking: .many) {}
                    Chip(ChipLabel(english: "she", arabic: "هِيَ"), answer: .correct, picking: .many) {}
                    Chip(ChipLabel(english: "you (m)", arabic: "أَنْتَ"), answer: .missed, picking: .many) {}
                    Chip(ChipLabel(english: "you (f)", arabic: "أَنْتِ"), answer: .rest, picking: .many) {}
                    Chip(ChipLabel(english: "we", arabic: "نَحْنُ"), answer: .rest, picking: .many) {}
                }
            }
        }
    }

    // MARK: - The parse card

    /// تَنْصُرُ's card before Check, with Form I, present, marfūʿ and she picked.
    @MainActor static var parseCard: some View {
        ParseAxes(parseRows(picks: ["I", "present", "marfu", "she"]))
    }

    /// تَنْصُرُ's five rows, from the design's ParseAxes preview. `picks` names the
    /// chips picked so far: `I`, `present`, `marfu`, `she`.
    ///
    /// Used by: `parseCard`, and ParseAxes' previews.
    @MainActor static func parseRows(picks: Set<String>) -> [ParseRow] {
        func chips(_ labels: [(String, ChipLabel)]) -> [ParseChip] {
            labels.map { id, label in ParseChip(label, isPicked: picks.contains(id)) {} }
        }
        let manyNote = "select all that apply"
        return [
            ParseRow("Form", note: nil, level: .top, picking: .one, chips: chips([
                ("I", ChipLabel(numeral: "I", arabic: "مُجَرَّد")),
                ("III", ChipLabel(numeral: "III", arabic: "فَاعَلَ")),
                ("VIII", ChipLabel(numeral: "VIII", arabic: "اِفْتَعَلَ")),
                ("X", ChipLabel(numeral: "X", arabic: "اِسْتَفْعَلَ")),
            ])),
            ParseRow("Tense", note: nil, level: .top, picking: .one, chips: chips([
                ("past", ChipLabel(english: "past", arabic: "مَاضٍ")),
                ("present", ChipLabel(english: "present", arabic: "مُضَارِع")),
                ("command", ChipLabel(english: "command", arabic: "أَمْر")),
            ])),
            ParseRow("Iʿrāb", note: manyNote, level: .under, picking: .many, chips: chips([
                ("marfu", ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع")),
                ("mansub", ChipLabel(english: "manṣūb", arabic: "مَنْصُوب")),
                ("majzum", ChipLabel(english: "majzūm", arabic: "مَجْزُوم")),
                ("mabni", ChipLabel(english: "mabnī — no iʿrāb", arabic: "مَبْنِيّ")),
            ])),
            ParseRow("Voice", note: manyNote, level: .top, picking: .many, chips: chips([
                ("malum", ChipLabel(english: "maʿrūf", arabic: "مَعْلُوم")),
                ("majhul", ChipLabel(english: "majhūl", arabic: "مَجْهُول")),
            ])),
            ParseRow("Who the doer can be", note: manyNote, level: .top, picking: .many, chips: chips([
                ("he", ChipLabel(english: "he", arabic: "هُوَ")),
                ("she", ChipLabel(english: "she", arabic: "هِيَ")),
                ("you-m", ChipLabel(english: "you (m)", arabic: "أَنْتَ")),
                ("you-f", ChipLabel(english: "you (f)", arabic: "أَنْتِ")),
                ("we", ChipLabel(english: "we", arabic: "نَحْنُ")),
            ])),
        ]
    }

    // MARK: - The typed answer

    /// The field empty and with a word typed, the focused look drawn still (a real
    /// focus would raise the keyboard over the page), then right and wrong. The
    /// words are fixed: typing on this page changes nothing.
    @MainActor static var typedAnswer: some View {
        VStack(spacing: Midad.space3) {
            TypedAnswerField("Your answer", text: .constant(""), isRight: nil) {}
            TypedAnswerField("Your answer", text: .constant("يَظْهَرُ"), isRight: nil) {}
            TypedAnswerBox(look: .focused) { Text("يَظْهَرُ") }
            TypedAnswerField("Your answer", text: .constant("تَدْرُسُ"), isRight: true) {}
            TypedAnswerField("Your answer", text: .constant("تَدْرُسَ"), isRight: false) {}
        }
    }
}
