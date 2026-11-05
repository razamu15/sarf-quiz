// How an English verb agrees with each pronoun: was or were; am, is or are; writes or write.

import SarfCore

extension PronounSlot {
    /// The past of "to be" with this pronoun.
    ///
    ///     he was · I was · they two (m) were
    ///
    /// Used by: MeaningService (a past passive, a past stative), GoverningParticle's
    /// لَمْ readings.
    var pastOfBe: String {
        switch self {
        case .p3ms, .p3fs, .p1s:
            return "was"
        case .p3md, .p3mp, .p3fd, .p3fp, .p2ms, .p2md, .p2mp, .p2fs, .p2fd, .p2fp, .p1p:
            return "were"
        }
    }

    /// The present of "to be" with this pronoun.
    ///
    ///     I am · he is · you (m) are
    ///
    /// Used by: MeaningService (a present passive, a present stative).
    var presentOfBe: String {
        switch self {
        case .p1s:
            return "am"
        case .p3ms, .p3fs:
            return "is"
        case .p3md, .p3mp, .p3fd, .p3fp, .p2ms, .p2md, .p2mp, .p2fs, .p2fd, .p2fp, .p1p:
            return "are"
        }
    }

    /// Whether an English present takes its -s with this pronoun: he writes,
    /// they write.
    ///
    /// Used by: MeaningService (a present active).
    var presentTakesS: Bool {
        switch self {
        case .p3ms, .p3fs:
            return true
        case .p3md, .p3mp, .p3fd, .p3fp, .p2ms, .p2md, .p2mp, .p2fs, .p2fd, .p2fp, .p1s, .p1p:
            return false
        }
    }
}
