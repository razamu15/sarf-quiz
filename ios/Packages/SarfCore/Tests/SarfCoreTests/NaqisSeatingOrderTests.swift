// The nāqiṣ engine's last step, on a made-up root: the weak letter is spelled, then the hamzas are seated.

import Testing
@testable import SarfCore

private func scalars(_ text: String?) -> [UInt32]? {
    text.map { $0.unicodeScalars.map(\.value) }
}

// CHOICE: its own file, with the engine called directly: NaqisEngineTests is at the line limit, and
// the service adds nothing to the engine's last step.
@Suite("Nāqiṣ engine: the weak letter, then the seats")
struct NaqisSeatingOrderTests {
    /// Fatḥa + و is spelled ا first, and the seats then join the hamza before it into a madda: بَأَا
    /// becomes بَآ. No lexicon root has a hamza before a wāw lām, so this one is made up; بَآ is the
    /// JS engine's word for the same letters.
    @Test func theWeakLetterIsSpelledBeforeTheSeats() {
        let root = testRoot("بءو", .naqisWaw, forms: [.i: false], bab: .au)
        let got = NaqisConjugator().conjugate(ConjugationSpec(root: root, form: .i, shape: .madiMalum), slot: .p3ms)
        #expect(scalars(got) == scalars(Templates.norm("بَآ")))
    }
}
