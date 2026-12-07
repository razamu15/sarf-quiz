// Which lexicon file a root belongs in. The lexicon is split the way
// js/lexicon/roots/*.js is: one file per verb type a student picks, with both
// lafīf types in one file.

import { groupOfVerbType } from '../../js/vocabulary.js';

/** The lexicon files, in the order roots.js concatenates them. Used by: merge.mjs. */
export const LEXICON_FILE_IDS = ['salim', 'mahmuz', 'mudaaf', 'mithal', 'ajwaf', 'naqis', 'lafif'];

const LEXICON_FILE_OF_GROUP = {
  salim: 'salim', mahmuz: 'mahmuz', mudaaf: 'mudaaf', mithal: 'mithal', ajwaf: 'ajwaf', naqis: 'naqis',
  lafif_mafruq: 'lafif', lafif_maqrun: 'lafif',
};

/**
 * The lexicon file for an engine verb type: 'ajwaf_waw' → 'ajwaf', 'lafif_maqrun' → 'lafif'.
 * Throws on a type no file holds.
 * Used by: merge.mjs, to place each root and to check each written root is where it belongs.
 */
export function lexiconFileOf(verbType) {
  const file = LEXICON_FILE_OF_GROUP[groupOfVerbType(verbType)];
  if (file === undefined) throw new Error(`lexicon-files: no lexicon file holds verb type "${verbType}"`);
  return file;
}
