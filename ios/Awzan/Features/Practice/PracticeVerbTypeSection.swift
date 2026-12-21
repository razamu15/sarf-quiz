// "Verb type": a chip for each group a student can play.

import SarfCore
import SarfQuiz
import SwiftUI

/// The kinds of verb, as a student is taught them (Sound, Doubled, …), each a chip
/// in the order the groups are listed. A tap puts all of a group's playable types in
/// the draft, or takes them all out. A group with nothing playable gets no chip, and
/// nothing names it.
///
///     Verb type
///     Select verb types you want to include.
///     Sound سَالِم   Doubled مُضَاعَف   Assimilated مِثَال   Hollow أَجْوَف   Defective نَاقِص
///
/// Used by: PracticeScreen, in the Which verbs card; the previews below.
struct PracticeVerbTypeSection: View {
    let model: PracticeModel
    /// What the student has covered; nil when nothing is left out.
    var partial: PracticePartialCoverage? = nil

    var body: some View {
        let playableTypes = model.playableTypes()
        let chips = Self.chips(model.draft, playableTypes: playableTypes, partial: partial, toggle: model.toggle)
        ChipGroup(PracticeWording.verbTypeLabel, sentence: PracticeWording.verbTypeSentence, hint: nil) {
            ForEach(chips.indices, id: \.self) { index in
                Chip(chips[index].label, isSelected: chips[index].isSelected, action: chips[index].action)
            }
        }
    }

    // CHOICE: one playable type is enough for a chip (ajwafYa alone), since the
    // draft's toggle puts in only a group's playable types.
    /// The groups with at least one playable type that is covered, in the order the groups
    /// are listed.
    ///
    ///     as shipped                    salim, mudaaf, mithal, ajwaf, naqis
    ///     covered sālim and muḍāʿaf     salim, mudaaf
    ///
    /// Used by: chips(_:playableTypes:partial:toggle:); PracticeCardAnswers, for the Which verbs card's answer;
    /// PracticePartialCoverage, for whether the row is drawn; PracticeEmptyRow; PracticeVerbTypeSectionTests.
    nonisolated static func offeredGroups(playableTypes: [VerbType],
                                          partial: PracticePartialCoverage? = nil) -> [VerbTypeGroup] {
        let playable = VerbTypeGroup.allCases.filter { group in
            group.verbTypes.contains { playableTypes.contains($0) }
        }
        guard let partial else { return playable }
        return playable.filter { group in
            group.verbTypes.contains { playableTypes.contains($0) && partial.choices.verbTypes.contains($0) }
        }
    }

    // CHOICE: takes the draft and the intent, not the model, so a test reads the
    // mapping with no model and no recount.
    /// A chip for each offered group: the glossary's name and Arabic, picked when
    /// any of its types is in the draft, and toggling its own group when tapped.
    ///
    /// Used by: the body; PracticeVerbTypeSectionTests.
    static func chips(
        _ draft: PlanDraft,
        playableTypes: [VerbType],
        partial: PracticePartialCoverage? = nil,
        toggle: @escaping @MainActor (VerbTypeGroup) -> Void
    ) -> [PracticeChip] {
        offeredGroups(playableTypes: playableTypes, partial: partial).map { group in
            PracticeChip(ChipLabel(english: group.term.english, arabic: group.term.arabic),
                         isSelected: draft.isPicked(group)) {
                toggle(group)
            }
        }
    }
}

#if DEBUG
#Preview("PracticeVerbTypeSection · as shipped, Paper", traits: .sizeThatFitsLayout) {
    PracticeVerbTypeSection(model: .preview { draft, playable in draft.toggle(.ajwaf, playableTypes: playable) })
        .frame(width: 358)
        .padding(Midad.space4)
        .background(Midad.ground)
}

#Preview("PracticeVerbTypeSection · mahmūz released, Night", traits: .sizeThatFitsLayout) {
    PracticeVerbTypeSection(model: .preview(gate: ContentGate(mahmuz: true, lafif: false)))
        .frame(width: 358)
        .padding(Midad.space4)
        .background(Midad.ground)
        .preferredColorScheme(.dark)
}
#endif
