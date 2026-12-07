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

/**
 * The radicals one site entry is filed under, or null with the reason.
 *
 * An entry can name two spellings ("عزو / عزي"). The one our lexicon already has
 * wins, written as we write it (the entry أدى gives our أدي). Otherwise the first
 * spelling that is a root wins; the entry's own names come before its search
 * spellings, which write a hamza as a bare alif (سال for سأل).
 *
 * `ourRootsBySpelling` maps an our-root's spelling, read the way radicalsOf reads
 * the site's, to our radicals: "ءدي" → ['أ', 'د', 'ي'].
 * Used by: parse.mjs.
 */
export function entryRadicalsOf(entry, ourRootsBySpelling) {
  const named = (entry.root ?? '').split('/').map((name) => name.trim()).filter((name) => name && !name.includes(' '));
  const spellings = [...named, ...(entry.searchableRoots ?? [])].map((spelling) => radicalsOf(spelling));
  const usable = spellings.filter((spelling) => spelling.radicals !== null);
  if (usable.length === 0) return { radicals: null, reason: spellings[0]?.reason ?? 'no-root-spelling' };
  const ours = usable.find((spelling) => ourRootsBySpelling.has(spelling.radicals.join('')));
  if (ours) return { radicals: [...ourRootsBySpelling.get(ours.radicals.join(''))], reason: null };
  return { radicals: usable[0].radicals, reason: null };
}

/**
 * Our roots keyed the way radicalsOf reads a spelling, so a site entry can find them.
 * Throws on one of ours that radicalsOf can't read, or two of ours that read the same.
 * Used by: parse.mjs, for entryRadicalsOf.
 */
export function ourRootsBySpellingOf(ourRoots) {
  const bySpelling = new Map();
  for (const { root } of ourRoots) {
    const { radicals, reason } = radicalsOf(root.join(''));
    if (radicals === null) throw new Error(`site-root: our root ${root.join('')} can't be read as a spelling (${reason})`);
    if (bySpelling.has(radicals.join(''))) throw new Error(`site-root: our roots ${bySpelling.get(radicals.join('')).join('')} and ${root.join('')} read the same`);
    bySpelling.set(radicals.join(''), root);
  }
  return bySpelling;
}
