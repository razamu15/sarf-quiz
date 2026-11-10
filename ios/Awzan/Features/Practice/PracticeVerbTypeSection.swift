// "Verb type": a chip for each group a student can play, and one sentence naming the groups that come later.

import SarfCore
import SarfQuiz
import SwiftUI

/// The kinds of verb, as a student is taught them (Sound, Doubled, …), each a chip
/// in the order the groups are listed. A tap puts all of a group's playable types in
/// the draft, or takes them all out. A group with nothing playable gets no chip; the
/// sentence under the row names it instead.
///
///     Sound سَالِم   Doubled مُضَاعَف   Assimilated مِثَال   Hollow أَجْوَف   Defective نَاقِص
///     Hamzated and lafīf verbs arrive in a later version.
///
/// Used by: the previews below. Built for the Practice screen, which lays out the sections.
struct PracticeVerbTypeSection: View {
    let model: PracticeModel

    var body: some View {
        let playableTypes = model.playableTypes()
        let chips = Self.chips(model.draft, playableTypes: playableTypes, toggle: model.toggle)
        VStack(alignment: .leading, spacing: Midad.space3) {
            SectionLabel(PracticeWording.verbTypeLabel)
            FlowLayout {
                ForEach(chips.indices, id: \.self) { index in
                    Chip(chips[index].label, isSelected: chips[index].isSelected, action: chips[index].action)
                }
            }
            Hint(Self.arriveLaterSentence(playableTypes: playableTypes))
        }
    }

    // CHOICE: one playable type is enough for a chip (ajwafYa alone), since the
    // draft's toggle puts in only a group's playable types.
    /// The groups with at least one playable type, in the order the groups are listed.
    ///
    ///     as shipped   salim, mudaaf, mithal, ajwaf, naqis
    ///
    /// Used by: chips(_:playableTypes:toggle:), heldBackGroups(playableTypes:);
    /// PracticeVerbTypeSectionTests.
    static func offeredGroups(playableTypes: [VerbType]) -> [VerbTypeGroup] {
        VerbTypeGroup.allCases.filter { group in
            group.verbTypes.contains { playableTypes.contains($0) }
        }
    }

    /// The groups with no playable type, which get no chip.
    ///
    ///     as shipped   mahmuz, lafif
    ///
    /// Used by: arriveLaterSentence(playableTypes:); PracticeVerbTypeSectionTests.
    static func heldBackGroups(playableTypes: [VerbType]) -> [VerbTypeGroup] {
        let offered = offeredGroups(playableTypes: playableTypes)
        return VerbTypeGroup.allCases.filter { !offered.contains($0) }
    }

    /// The sentence under the row, naming the groups that get no chip; nil when
    /// every group can be played.
    ///
    ///     as shipped   Hamzated and lafīf verbs arrive in a later version.
    ///
    /// Used by: the body; PracticeVerbTypeSectionTests.
    static func arriveLaterSentence(playableTypes: [VerbType]) -> String? {
        PracticeWording.arriveLater(heldBackGroups(playableTypes: playableTypes))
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
        toggle: @escaping @MainActor (VerbTypeGroup) -> Void
    ) -> [PracticeChip] {
        offeredGroups(playableTypes: playableTypes).map { group in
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
