// A view with nothing to show, set in the answer sheet's details, that tells the sheet which UIKit scroll view holds them.

import SwiftUI

/// An empty UIKit view laid behind the answer sheet's details, inside their scroll view,
/// which hands itself to an AnswerSheetDetailsScroll so the sheet's drag can find that
/// scroll view. It takes no touches.
///
/// Used by: AnswerSheet, behind its details.
struct AnswerSheetDetailsScrollProbe: UIViewRepresentable {
    let detailsScroll: AnswerSheetDetailsScroll

    func makeUIView(context: Context) -> UIView {
        let probe = UIView()
        probe.isUserInteractionEnabled = false
        probe.backgroundColor = .clear
        detailsScroll.probe = probe
        return probe
    }

    func updateUIView(_ probe: UIView, context: Context) {
        detailsScroll.probe = probe
    }
}
