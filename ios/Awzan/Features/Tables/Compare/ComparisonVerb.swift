// The verb the right-hand chart of a comparison is built on, when it is not the left's.

import SarfCore

/// Another verb from the lexicon, or the pattern فعل itself.
///
///     .lexicon(مدّ)   →   مَدَّ beside كَتَبَ
///     .wazn           →   فَعَلَ beside كَتَبَ
///
/// The pattern has no root of its own: it is built on ف ع ل in whatever form the
/// right side is in, with the left verb's bāb, so it follows a change of form.
///
/// Used by: ChartDelta (its verb), the comparison's presets and its Verb row.
enum ComparisonVerb: Hashable {
    case lexicon(Root)
    case wazn
}
