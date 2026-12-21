// "Form": a chip for each form Practice offers, the numeral and the wazn, as the Tables screen names them.

import SarfCore
import SarfQuiz
import SwiftUI

/// The forms, each a chip with its numeral and the wazn it is known by (`II فَعَّلَ`),
/// in form order. Any number can be picked; a tap ticks or unticks one.
///
///     I مُجَرَّد   II فَعَّلَ   III فَاعَلَ   …   VIII اِفْتَعَلَ   X اِسْتَفْعَلَ
///
/// Used by: PracticeScreen, in the Which verbs card; the previews below.
struct PracticeFormSection: View {
    let model: PracticeModel
    /// What the student has covered; nil when nothing is left out.
    var partial: PracticePartialCoverage? = nil

    var body: some View {
        let chips = Self.chips(model.draft, partial: partial, toggle: model.toggle)
        ChipGroup(PracticeWording.formLabel, sentence: PracticeWording.formSentence, hint: nil) {
            ForEach(chips.indices, id: \.self) { index in
                Chip(chips[index].label, isSelected: chips[index].isSelected, action: chips[index].action)
            }
        }
    }

    /// The forms a student can pick, or those of them they have covered.
    ///
    /// Used by: chips(_:partial:toggle:); PracticePartialCoverage, for whether the row is drawn;
    /// PracticeCardAnswers.
    nonisolated static func offeredForms(partial: PracticePartialCoverage?) -> [VerbForm] {
        guard let partial else { return VerbForm.offeredForms }
        return VerbForm.offeredForms.filter { partial.choices.forms.contains($0) }
    }

    // CHOICE: takes the draft and the intent, not the model, so a test reads the
    // mapping with no model and no recount.
    /// A chip for each offered form: the glossary's numeral and wazn, ticked when the
    /// form is in the draft, and toggling its own form when tapped.
    ///
    /// Used by: the body; PracticeFormSectionTests.
    static func chips(_ draft: PlanDraft, partial: PracticePartialCoverage? = nil,
                      toggle: @escaping @MainActor (VerbForm) -> Void) -> [PracticeChip] {
        offeredForms(partial: partial).map { form in
            PracticeChip(ChipLabel(numeral: form.term.english, arabic: form.term.arabic),
                         isSelected: draft.forms.contains(form)) {
                toggle(form)
            }
        }
    }
}

#if DEBUG
#Preview("PracticeFormSection · first open, Paper", traits: .sizeThatFitsLayout) {
    PracticeFormSection(model: .preview())
        .frame(width: 358)
        .padding(Midad.space4)
        .background(Midad.ground)
}

#Preview("PracticeFormSection · I and VII, Night", traits: .sizeThatFitsLayout) {
    PracticeFormSection(model: .preview { draft, _ in
        draft.toggle(VerbForm.ii)
        draft.toggle(VerbForm.x)
        draft.toggle(VerbForm.vii)
    })
    .frame(width: 358)
    .padding(Midad.space4)
    .background(Midad.ground)
    .preferredColorScheme(.dark)
}
#endif
