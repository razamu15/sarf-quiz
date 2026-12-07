// A grid cell split by pronoun: the tip, or none, for each of the fourteen.

import SarfCore

// CHOICE: fourteen named fields, not a dictionary, so a split that leaves a
// pronoun out does not compile.
/// The tip for each pronoun slot of one grid cell. Nil means no tip for that
/// pronoun.
///
///     Form I muḍāʿaf, māḍī: هُوَ مَدَّ · مُدَّ → voiceDoubledDamma; أَنَا مَدَدْتُ · مُدِدْتُ → voiceDammaThenKasra
///
/// Used by: TipCell.byPronoun, the grids under Tables/.
struct TipsByPronoun: Hashable, Sendable {
    let p3ms: Tip?, p3md: Tip?, p3mp: Tip?
    let p3fs: Tip?, p3fd: Tip?, p3fp: Tip?
    let p2ms: Tip?, p2md: Tip?, p2mp: Tip?
    let p2fs: Tip?, p2fd: Tip?, p2fp: Tip?
    let p1s: Tip?, p1p: Tip?

    /// The tip for one pronoun, or nil for none.
    ///
    /// Used by: TipCell.tip(for:).
    func tip(for slot: PronounSlot) -> Tip? {
        switch slot {
        case .p3ms: return p3ms
        case .p3md: return p3md
        case .p3mp: return p3mp
        case .p3fs: return p3fs
        case .p3fd: return p3fd
        case .p3fp: return p3fp
        case .p2ms: return p2ms
        case .p2md: return p2md
        case .p2mp: return p2mp
        case .p2fs: return p2fs
        case .p2fd: return p2fd
        case .p2fp: return p2fp
        case .p1s:  return p1s
        case .p1p:  return p1p
        }
    }
}
