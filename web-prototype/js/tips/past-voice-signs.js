// How a past word's two voices are told apart: the signs the voice tips name.

import { SEEGAH_TYPES } from '../vocabulary.js';

// The doubled forms whose merged majhūl past hides the kasra in the shadda:
// مُدَّ, اُمْتُدَّ. IV and X move it back onto the first radical (أُمِدَّ,
// اُسْتُمِدَّ), III and VI don't merge in the majhūl (مُودِدَ), II and V never
// merge, and VII has no majhūl.
const KASRA_IN_SHADDA_FORMS = ['I', 'VIII'];

/**
 * How a past word's maʿlūm and majhūl differ, read off its verb type, form and
 * slot. Null for a word that is not a past.
 *
 *   dammaFirstKasraBeforeLast   كَتَبَ · كُتِبَ     a ḍamma first, a kasra before the last
 *   hollowFirstVowel            قَالَ · قِيلَ       Form I hollow: the first vowel alone
 *   doubledKasraInShadda        مَدَّ · مُدَّ        a merged doubled cell
 *   defectivePluralNoKasra      رَمَوْا · رُمُوا    the kasra goes with the weak lām
 *
 * CHOICE: read off what the grammar declares, the verb type and the past slot's
 * ending class, not off the two spellings, which a tip can't write: it has the
 * question, not the conjugation service. Over every past cell with both voices,
 * the classes match what the spellings carry.
 *
 * Used by: the voice tips of the past, in tips.js.
 */
export function pastVoiceSigns(identity) {
  if (identity.tense !== 'madi') return null;
  const { verbType, formId, slot } = identity;
  // Form I's hollow ʿayn drops or turns to a long vowel, taking the ḍamma and the kasra with it.
  if ((verbType === 'ajwaf_waw' || verbType === 'ajwaf_ya') && formId === 'I') return 'hollowFirstVowel';
  // A sākin slot merges the ʿayn and the lām: مَدَّ, but مَدَدْتُ.
  if (verbType === 'mudaaf' && KASRA_IN_SHADDA_FORMS.includes(formId) && SEEGAH_TYPES.madi[slot] === 'sakin') {
    return 'doubledKasraInShadda';
  }
  // The weak lām drops before the plural's wāw, and the ʿayn takes its ḍamma.
  // CHOICE: the lafīf types too, by their weak lām, though no engine writes them yet.
  if (['naqis_waw', 'naqis_ya', 'lafif_mafruq', 'lafif_maqrun'].includes(verbType) && slot === '3mp') {
    return 'defectivePluralNoKasra';
  }
  return 'dammaFirstKasraBeforeLast';
}
