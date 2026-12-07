// What a segmented row draws: the selected segment lifts off its track, and a
// disabled one is struck through only when asked.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct SegmentedRowTests {
    /// `.raised` darkens the track just under the selected segment. The same row is
    /// drawn twice, with the first segment selected and then the second, and the
    /// track under the first segment compared.
    @Test func theSelectedSegmentCastsAShadowOnItsTrack() throws {
        for size in SegmentedRowSize.allCases {
            let firstSelected = try RenderedView(row(selecting: "madi", size: size))
            let secondSelected = try RenderedView(row(selecting: "mudari", size: size))
            // Under the first segment, clear of its rounded corner, half a point below it.
            let point = CGPoint(x: size.trackPadding + 12, y: firstSelected.size.height - size.trackPadding + 0.5)
            let lifted = firstSelected.pixel(at: point)
            let flat = secondSelected.pixel(at: point)
            #expect(lifted.red < flat.red - 3, "\(size): \(lifted) against \(flat)")
        }
    }

    /// The strike is asked for, and shows only while the segment is disabled.
    @Test func aDisabledSegmentIsStruckThroughOnlyWhenAskedFor() {
        #expect(!Segment("majhul", english: "majhūl", disabledReason: "no").isStruckThrough)
        #expect(Segment("majhul", english: "majhūl", disabledReason: "no", disabledLook: .struckThrough).isStruckThrough)
        #expect(!Segment("majhul", english: "majhūl", disabledLook: .struckThrough).isStruckThrough)
        #expect(!Segment("majhul", english: "majhūl").isStruckThrough)
    }

    private func row(selecting tense: String, size: SegmentedRowSize) -> some View {
        SegmentedRow([
            Segment("madi", english: "Past"),
            Segment("mudari", english: "Present"),
        ], selection: .constant(tense), size: size)
    }
}
