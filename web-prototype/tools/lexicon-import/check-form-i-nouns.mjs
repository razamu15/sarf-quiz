// Checks the hand-picked Form I nouns: each is its root's letters on one of the noun's patterns.

const MARKS = /[\u064b-\u0652]/g;
/** Every seat a hamza can sit on, as the bare hamza. */
const bareHamza = (word) => word.replace(/[أإآؤئ]/g, 'ء');

/**
 * Whether the word's letters, after the opening mīm, are the root's.
 * A weak letter may show as another, or not at all: ميزان (وزن), مصفاة (صفو), مطار (طير).
 */
function lettersAreTheRoots(rootKey, word) {
  const letters = bareHamza(word.replace(MARKS, '')).slice(1);
  const weak = (letter) => 'وي'.includes(letter);
  const [fa, ayn, lam] = [...rootKey];
  const pattern = [
    weak(fa) ? '[وي]' : fa,
    weak(ayn) ? '[ويا]' : ayn,
    ayn === lam ? `ا?${lam}?` : weak(lam) ? '[اىوي]' : `ا?${lam}`,
  ].join('');
  return new RegExp(`^${pattern}ة?$`).test(letters);
}

function check(rootKey, word, opening, what) {
  if (!word.startsWith(opening)) throw new Error(`check-form-i-nouns: ${rootKey}: ${word} does not open like ${what}`);
  if (!lettersAreTheRoots(rootKey, word)) throw new Error(`check-form-i-nouns: ${rootKey}: ${word} is not its letters`);
}

/**
 * A verb's tool nouns, the one the quiz asks first: مِفْتَاح "key". Throws on one that does not
 * open with مِـ, is not the root's letters, or has no meaning.
 *
 * Used by: export-app-lexicon.mjs, test-form-i-nouns.mjs.
 */
export function checkToolNouns(rootKey, nouns) {
  if (nouns.length === 0) throw new Error(`check-form-i-nouns: ${rootKey}: leave the verb out when it has no tool noun`);
  for (const { word, meaning } of nouns) {
    check(rootKey, word, '\u0645\u0650', 'an ism āla');
    if (meaning.trim() === '') throw new Error(`check-form-i-nouns: ${rootKey}: ${word} has no meaning`);
  }
  return nouns;
}

/**
 * A verb's place noun, where the rule gives another: مَسْجِد. Throws as checkToolNouns does, for مَـ.
 *
 * Used by: export-app-lexicon.mjs, test-form-i-nouns.mjs.
 */
export function checkPlaceNoun(rootKey, word) {
  check(rootKey, word, '\u0645\u064e', 'an ism ẓarf');
  return word;
}
