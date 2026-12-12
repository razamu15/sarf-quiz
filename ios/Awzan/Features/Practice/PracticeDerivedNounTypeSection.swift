// "Derived noun": a chip for each kind of derived noun, with its Arabic.

import SarfCore
import SarfQuiz
import SwiftUI

/// The kinds of derived noun, each a chip with the glossary's English and Arabic, in the
/// order of the cases. Any number can be picked; a tap ticks or unticks one.
///
///     ism fāʿil اسْم فَاعِل   ism mafʿūl اسْم مَفْعُول   maṣdar مَصْدَر
///     ism ẓarf اسْم ظَرْف   ism āla اسْم آلَة
///
/// Used by: PracticeScreen, in the third card while the question kind is derived nouns;
/// the previews below.
struct PracticeDerivedNounTypeSection: View {
    let model: PracticeModel

    var body: some View {
        let chips = Self.chips(model.draft, toggle: model.toggle)
        ChipGroup(PracticeWording.derivedNounTypeLabel, sentence: PracticeWording.derivedNounTypeSentence, hint: nil) {
            ForEach(chips.indices, id: \.self) { index in
                Chip(chips[index].label, isSelected: chips[index].isSelected, action: chips[index].action)
            }
        }
    }

    // CHOICE: takes the draft and the intent, not the model, so a test reads the
    // mapping with no model and no recount.
    /// A chip for each kind: the glossary's English and Arabic, ticked when the kind is
    /// in the draft, and toggling its own kind when tapped.
    ///
    /// Used by: the body; PracticeDerivedNounTypeSectionTests.
    static func chips(_ draft: PlanDraft, toggle: @escaping @MainActor (DerivedNounType) -> Void) -> [PracticeChip] {
        DerivedNounType.allCases.map { derivedNounType in
            PracticeChip(ChipLabel(english: derivedNounType.term.english, arabic: derivedNounType.term.arabic),
                         isSelected: draft.derivedNounTypes.contains(derivedNounType)) {
                toggle(derivedNounType)
            }
        }
    }
}

#if DEBUG
#Preview("PracticeDerivedNounTypeSection · first open, Paper", traits: .sizeThatFitsLayout) {
    PracticeDerivedNounTypeSection(model: .preview { draft, _ in draft.quizType = .derived })
        .frame(width: 358)
        .padding(Midad.space4)
        .background(Midad.ground)
}

#Preview("PracticeDerivedNounTypeSection · the maṣdar alone, Night", traits: .sizeThatFitsLayout) {
    PracticeDerivedNounTypeSection(model: .preview { draft, _ in
        draft.quizType = .derived
        for type in DerivedNounType.allCases where type != .masdar { draft.toggle(type) }
    })
    .frame(width: 358)
    .padding(Midad.space4)
    .background(Midad.ground)
    .preferredColorScheme(.dark)
}
#endif
