// Results' ways out, docked at the bottom: Drill these again when something was missed, Same setup again, Done.

import SwiftUI

// CHOICE: Same setup again is the one primary button; Drill these again and Done
// are outlined, as the design draws Done.
/// The ways out, full width and stacked in the model's order, docked under the
/// scroll: Drill these N again only after a miss, then Same setup again, then
/// Done. When Same setup again drew no question, a line over them says so.
///
///     [ Drill these 2 again ]
///     [■ Same setup again  ■]
///     [        Done         ]
///
/// Used by: the Results screen, as its bottom inset.
struct ResultsButtonsSection: View {
    let exits: [ResultsModel.Exit]
    /// Whether the last Same setup again drew no question.
    let sameSetupGaveNothing: Bool
    /// What a button does with its way out: the screen hands it to the quiz cover.
    let leave: (ResultsModel.Exit) -> Void

    var body: some View {
        VStack(spacing: Midad.space2) {
            if sameSetupGaveNothing {
                Hint(ResultsCopy.sameSetupGaveNothing)
            }
            ForEach(exits, id: \.self) { exit in
                switch exit {
                case .sameSetupAgain:
                    Button(exit.label) { leave(exit) }
                        .buttonStyle(.midadPrimary)
                case .drillTheMisses, .done:
                    Button(exit.label) { leave(exit) }
                        .buttonStyle(.midadSecondary)
                }
            }
        }
        .padding(.horizontal, Midad.space4)
        .padding(.top, Midad.space2)
        .padding(.bottom, Midad.space4)
        .background(Midad.ground)
    }
}
