// What one drag on the answer sheet moves, sample by sample: the sheet between its two heights, or the details' scroll.

import CoreGraphics

/// Follows one finger on the answer sheet and says what it moves: the sheet, between
/// short and tall, or the details' own scroll. It is fed the finger's travel, down
/// positive, and how far the details under the finger are scrolled, and it is pure, so
/// a drag can be played to it sample by sample.
///
///     on the head or the bar, either way            the sheet
///     a short sheet, anywhere, up                   the sheet, opening
///     tall, on details at their top, down           the sheet, closing
///     tall, on details, up                          the details, scrolling
///     tall, on details scrolled down, down          the details, back to their top;
///                                                   then the sheet, from that point on
///
/// The sheet goes no further than its other height, and no further than where it rests
/// the other way. Let go, it settles at its other height once the release would carry
/// it past halfway there (SheetDrag.settlesAtOtherStop), and back where it rests short
/// of that. A drag the system cancels puts it back where it rests.
///
/// CHOICE: once the sheet has the drag it keeps it to the end, so a finger that turns
/// back up after closing a tall sheet opens it again rather than scrolling the details.
///
/// Used by: AnswerSheetPan, which feeds it a UIKit pan; AnswerSheetDragTrackerTests.
struct AnswerSheetDragTracker: Equatable {
    /// What the finger moves.
    enum Mover: Equatable {
        /// The details' scroll view; the sheet stays where it rests.
        case details
        /// The sheet, which follows the finger's travel past `from`, where it took over.
        case sheet(from: CGFloat)
    }

    /// What a release does to the sheet.
    enum Release: Equatable {
        /// Nothing: the details had the drag.
        case untouched
        /// It settles back where it rests.
        case back
        /// It settles at its other height.
        case otherHeight
    }

    /// Whether the sheet rests tall, so its other height is down, or short, up.
    let restsTall: Bool
    /// How far apart the two heights are, in points; more than 0.
    let travel: CGFloat
    private(set) var mover: Mover
    /// The finger's travel at the last sample, to tell which way it is going.
    private var lastTranslation: CGFloat

    /// A drag that has just started.
    ///
    /// - Parameters:
    ///   - translation: the finger's travel so far, down positive.
    ///   - detailsScrolledBy: how far the details under the finger are scrolled from
    ///     their top; nil when the finger is not on details that scroll.
    init(restsTall: Bool, travel: CGFloat, translation: CGFloat, detailsScrolledBy: CGFloat?) {
        precondition(travel > 0, "a sheet whose two heights are one can't be dragged")
        self.restsTall = restsTall
        self.travel = travel
        lastTranslation = translation
        // On details that scroll, the details keep the drag unless it pulls them down from their top.
        if let scrolled = detailsScrolledBy, !(translation > 0 && scrolled <= 0) {
            mover = .details
        } else {
            mover = .sheet(from: translation)
        }
    }

    /// The finger has moved. The sheet takes the drag over from the details when the
    /// finger is going down and they are back at their top.
    ///
    /// - Returns: true when the sheet took the drag over at this sample, so the details'
    ///   scroll is to be stopped at their top.
    mutating func move(translation: CGFloat, detailsScrolledBy: CGFloat?) -> Bool {
        defer { lastTranslation = translation }
        guard mover == .details, translation > lastTranslation, let scrolled = detailsScrolledBy, scrolled <= 0
        else { return false }
        mover = .sheet(from: translation)
        return true
    }

    /// How far the sheet stands from where it rests at this travel of the finger, down
    /// positive; 0 while the details have the drag.
    ///
    ///     rests tall, travel 240, took over at 10, finger at 130    →  120
    ///     rests short, travel 240, took over at -10, finger at -400  →  -240
    func sheetOffset(translation: CGFloat) -> CGFloat {
        guard case .sheet(let from) = mover else { return 0 }
        let offset = translation - from
        return restsTall ? min(max(offset, 0), travel) : min(max(offset, -travel), 0)
    }

    /// What a drag the system cancels does: the sheet goes back where it rests.
    func cancel() -> Release {
        mover == .details ? .untouched : .back
    }

    /// What letting go here does, at the finger's speed, down positive.
    func release(translation: CGFloat, velocity: CGFloat) -> Release {
        guard case .sheet = mover else { return .untouched }
        let otherStop = restsTall ? travel : -travel
        let settles = SheetDrag.settlesAtOtherStop(translation: sheetOffset(translation: translation),
                                                   velocity: velocity, otherStop: otherStop)
        return settles ? .otherHeight : .back
    }
}
