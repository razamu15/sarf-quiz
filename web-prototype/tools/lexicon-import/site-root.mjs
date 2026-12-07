// Turns a root as the site spells it into the three radicals our lexicon uses.

const HAMZA_SEATS = /[أإآؤئ]/g;
const ARABIC_LETTER = /^[ء-ي]$/;

/**
 * Our three radicals for one of the site's root spellings, or null with the reason.
 *
 *   "اخذ" → ء خ ذ      (the site writes an opening hamza as a bare alif)
 *   "سأل" → س ء ل      (a hamza is always ء in our roots, whatever its seat)
 *   "مد"  → م د د      (the site writes a doubled root with two letters)
 *
 * Used by: parse.mjs.
 */
export function radicalsOf(siteRoot) {
  const letters = [...siteRoot
    // Invisible direction marks, vowel marks and the stretching line are not letters.
    .replace(/[\u200E\u200F\u064B-\u0652\u0640]/g, '')
    .replace(/\u06BE/g, 'ه')
    .replace(HAMZA_SEATS, 'ء')
    .replace(/ى/g, 'ي')
    .replace(/^ا/, 'ء')];
  if (letters.some((letter) => !ARABIC_LETTER.test(letter))) return { radicals: null, reason: 'not-arabic-letters' };
  if (letters.length === 2) return { radicals: [letters[0], letters[1], letters[1]], reason: null };
  if (letters.length !== 3) return { radicals: null, reason: 'not-three-letters' };
  // An alif or tāʾ marbūṭa is never a radical; such a spelling is a noun or a loanword.
  if (letters.some((letter) => letter === 'ا' || letter === 'ة')) return { radicals: null, reason: 'not-a-root-spelling' };
  return { radicals: letters, reason: null };
}
