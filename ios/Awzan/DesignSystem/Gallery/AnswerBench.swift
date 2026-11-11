// The gallery's pages for the answer components: options, chips and axis groups, the typed answer.

import SwiftUI

/// Every answer component in every state, on four gallery pages, each packed to fit
/// one screen so a screenshot shows all of it. The words are the design previews'.
///
/// CHOICE: four pages, not one, because the options alone fill a screen and a
/// screenshot does not scroll. Their ids are `answer-options`,
/// `answer-options-arabic`, `answer-chips` and `typed-answer`; AnswerBenchTests pins
/// them.
///
/// Used by: DesignSystemGallery, as those four benches; the previews of
/// AnswerOptionButton and TypedAnswerField, for their samples.
enum AnswerBench {
    // MARK: - Options

    /// شَرِبَتْ's tense before a tap, تَنْصُرُ's doer before and after Check, and
    /// شَرِبَتْ's tense graded with a wrong pick.
    ///
    /// Used by: the answer-options page, and AnswerOptionButton's previews.
    @MainActor static var options: some View {
        VStack(spacing: Midad.space2) {
            AnswerOptionButton(english: "past (māḍī)", arabic: "فِعْل مَاضٍ", governingParticle: nil,
                               state: .untouched, picking: .one) {}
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
        }
    }

    /// "they two (m) did not teach", whose options have no English: before a tap,
    /// picked right, then picked wrong with the right one missed. The particle is ink
    /// before the answer and `sign` in every option after it.
    ///
    /// Used by: the answer-options-arabic page, and AnswerOptionButton's previews.
    @MainActor static var arabicOptions: some View {
        VStack(spacing: Midad.space4) {
            VStack(spacing: Midad.space2) {
                AnswerOptionButton(english: nil, arabic: "يُعَلِّمَا", governingParticle: "لَمْ",
                                   state: .untouched, picking: .one) {}
                AnswerOptionButton(english: nil, arabic: "تَعْلَمْنَ", governingParticle: "لَنْ",
                                   state: .untouched, picking: .one) {}
            }
            VStack(spacing: Midad.space2) {
                AnswerOptionButton(english: nil, arabic: "يُعَلِّمَا", governingParticle: "لَمْ",
                                   state: .correct, picking: .one) {}
                AnswerOptionButton(english: nil, arabic: "تَعْلَمْنَ", governingParticle: "لَنْ",
                                   state: .rest, picking: .one) {}
            }
            VStack(spacing: Midad.space2) {
                AnswerOptionButton(english: nil, arabic: "أَسْتَعْلِمْ", governingParticle: "لَمْ",
                                   state: .wrong, picking: .one) {}
                AnswerOptionButton(english: nil, arabic: "يُعَلِّمَا", governingParticle: "لَمْ",
                                   state: .missed, picking: .one) {}
            }
        }
    }

    // MARK: - Chips and axis groups

    /// Answer chips on a `one` row and a `many` row before Check, every graded state,
    /// then the chart scope's groups, a graded row that is right, and one with a miss.
    ///
    /// Used by: the answer-chips page.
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
                AxisGroup("Voice", mark: .tick, level: .top) {
                    Chip(ChipLabel(english: "maʿrūf", arabic: "مَعْلُوم"), answer: .correct, picking: .many) {}
                    Chip(ChipLabel(english: "majhūl", arabic: "مَجْهُول"), answer: .rest, picking: .many) {}
                }
                AxisGroup("Who the doer can be", mark: .cross, level: .top) {
                    Chip(ChipLabel(english: "he", arabic: "هُوَ"), answer: .rest, picking: .many) {}
                    Chip(ChipLabel(english: "she", arabic: "هِيَ"), answer: .correct, picking: .many) {}
                    Chip(ChipLabel(english: "you (m)", arabic: "أَنْتَ"), answer: .missed, picking: .many) {}
                    Chip(ChipLabel(english: "you (f)", arabic: "أَنْتِ"), answer: .rest, picking: .many) {}
                }
            }
        }
    }

    // MARK: - The typed answer

    /// تَدْرُسُ's field: empty with its `…`, with a word typed, the focused look drawn
    /// still (a real focus would raise the keyboard over the page), then right and
    /// wrong.
    ///
    /// Used by: the typed-answer page, and TypedAnswerField's previews.
    @MainActor static var typedAnswer: some View {
        VStack(spacing: Midad.space3) {
            TypedAnswerSample(typed: "", isRight: nil)
            TypedAnswerSample(typed: "تَدْرُسَ", isRight: nil)
            TypedAnswerBox(look: .focused) { Text("تَدْرُسَ") }
            TypedAnswerSample(typed: "تَدْرُسُ", isRight: true)
            TypedAnswerSample(typed: "تَدْرُسَ", isRight: false)
        }
    }
}
