// "Form": a chip for each form Practice offers, the numeral and the wazn, as the Tables screen names them.

import SarfCore
import SarfQuiz
import SwiftUI

/// The forms, each a chip with its numeral and the wazn it is known by (`II فَعَّلَ`),
/// in form order. Any number can be picked; a tap ticks or unticks one.
///
///     I مُجَرَّد   II فَعَّلَ   III فَاعَلَ   …   VIII اِفْتَعَلَ   X اِسْتَفْعَلَ
///
/// Used by: the previews below. Built for the Practice screen, which lays out the sections.
struct PracticeFormSection: View {
    let model: PracticeModel

    var body: some View {
        let chips = Self.chips(model.draft, toggle: model.toggle)
        VStack(alignment: .leading, spacing: Midad.space3) {
            SectionLabel(PracticeWording.formLabel)
            FlowLayout {
                ForEach(chips.indices, id: \.self) { index in
                    Chip(chips[index].label, isSelected: chips[index].isSelected, action: chips[index].action)
                }
            }
        }
    }

    // CHOICE: every form the engine conjugates, written out: I–VIII and X. Form IX is
    // shown for recognition only and has no charts to draw a word from, so it gets no
    // chip. A test keeps this list the same as the conjugation service's.
    /// The forms a student can pick.
    ///
    /// Used by: chips(_:toggle:); PracticeFormSectionTests.
    static let offeredForms: [VerbForm] = [.i, .ii, .iii, .iv, .v, .vi, .vii, .viii, .x]

    // CHOICE: takes the draft and the intent, not the model, so a test reads the
    // mapping with no model and no recount.
    /// A chip for each offered form: the glossary's numeral and wazn, ticked when the
    /// form is in the draft, and toggling its own form when tapped.
    ///
    /// Used by: the body; PracticeFormSectionTests.
    static func chips(_ draft: PlanDraft, toggle: @escaping @MainActor (VerbForm) -> Void) -> [PracticeChip] {
        offeredForms.map { form in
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
