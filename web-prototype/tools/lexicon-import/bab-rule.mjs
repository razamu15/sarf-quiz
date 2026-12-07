// Works out a Form I verb's bāb from what the site prints beside it.
//
// The site gives the past in Latin letters, then the vowel of the present:
//
//   kataba u            →  au      كَتَبَ يَكْتُبُ
//   waʿada يعد yaʿidu    →  ai      وَعَدَ يَعِدُ
//   raḍiya a            →  ia      رَضِيَ يَرْضَى
//   qāla u              →  au      قَالَ يَقُولُ
//
// The lexicon stores the vowels as they are heard, so a hollow, doubled or
// ā-final past counts as fatḥa: its own vowel can't be heard.

import { BAB_IDS } from '../../js/vocabulary.js';

const SHORT_VOWEL = /[aiu]/g;

/** The past's ʿayn vowel, read from the transliterated past, or null. */
function pastVowel(past, verbTypeGroup) {
  if (verbTypeGroup === 'mudaaf' || verbTypeGroup === 'ajwaf') return 'a';
  // A verb with a weak last letter, whatever else it has, ends the same way.
  if (verbTypeGroup === 'naqis' || verbTypeGroup.startsWith('lafif')) {
    if (/iya$/.test(past)) return 'i';
    if (/uwa$/.test(past)) return 'u';
    if (/[āa]$/.test(past)) return 'a';
    return null;
  }
  // A sound past is C a C v C a: the second short vowel is the ʿayn's. The site
  // sometimes drops the last a ("šaṭab"), which changes nothing here.
  const vowels = past.match(SHORT_VOWEL) ?? [];
  const endsAsAPastDoes = vowels.length === 2 || (vowels.length === 3 && vowels[2] === 'a');
  if (!endsAsAPastDoes || vowels[0] !== 'a') return null;
  return vowels[1];
}

/** The present's vowels, in the site's order. Empty when it prints none. */
function presentVowels(afterPast) {
  // A weak-fāʾ verb prints the whole present: "يعد yaʿidu". Its ʿayn vowel is the last before the ending.
  const wholePresent = afterPast.match(/y\S*([aiu])[^aiuāīū\s]+u$/);
  if (wholePresent) return [wholePresent[1]];
  // A verb that is weak at both ends has no ending to drop: "يقي yaqī", "يوجى yaujā".
  const weakEndedPresent = afterPast.match(/y\S*([āīū])$/);
  if (weakEndedPresent) return [{ ā: 'a', ī: 'i', ū: 'u' }[weakEndedPresent[1]]];
  const letters = afterPast.split(/[\s,]+/).filter(Boolean);
  return letters.every((letter) => /^[aiu]$/.test(letter)) ? letters : [];
}

/**
 * The bāb the site's transliteration states, or null with the reason.
 *
 *   babFromSite('kataba u', 'salim')            →  { bab: 'au', otherReadings: [] }
 *   babFromSite('marra u a', 'mudaaf')          →  { bab: 'au', otherReadings: ['a'] }
 *   babFromSite('ḥaqida a, ḥaqada i', 'salim')  →  { bab: 'ia', otherReadings: ['ḥaqada i'] }
 *   babFromSite('nāma', 'ajwaf')                →  { bab: null, reason: 'no-present-vowel' }
 *
 * `notesBeforeMeaning` is the italic notes the site prints before the meaning
 * (`openingOf(...).italicNotes`), where some verbs keep their present vowel.
 *
 * Where the site prints a second present vowel or a second past, the first
 * makes the bāb and the rest are handed back as printed, so they can be flagged.
 *
 * Used by: parse.mjs.
 */
export function babFromSite(transliteration, verbTypeGroup, notesBeforeMeaning = []) {
  const text = transliteration.normalize('NFC').replace(/[\u200E\u200F]/g, '').replace(/\s+/g, ' ').trim();
  if (text === '') return { bab: null, reason: 'no-transliteration' };
  // "ḥaqida a, ḥaqada i" is two verbs' worth. A weak-fāʾ verb's own comma ("wahaba, يهب yahabu") is not.
  const [first, ...otherPasts] = /[ء-ي]/.test(text) ? [text] : text.split(/,\s*/);
  const [past, ...rest] = first.split(' ');
  const madi = pastVowel(past.replace(/,$/, ''), verbTypeGroup);
  if (madi === null) return { bab: null, reason: 'past-not-readable' };

  // A hollow or doubled verb prints its vowel in the meaning, after the "1st pers. perf." note:
  // "nāma" beside "(1st pers. perf. nimtu) a (naum) to sleep".
  const vowelNotes = notesBeforeMeaning.filter((note) => /^[aiu]$/.test(note));
  const otherPastNotes = notesBeforeMeaning.filter((note) => /^\S+ [aiu]$/.test(note));
  const beside = presentVowels(rest.join(' '));
  const [mudari, ...otherPresentVowels] = beside.length > 0 ? beside : vowelNotes;
  if (mudari === undefined) return { bab: null, reason: 'no-present-vowel' };

  const bab = madi + mudari;
  // فَعُلَ يَفْعِلُ and the like don't exist; such a pair is an OCR slip, not a seventh bāb.
  if (!BAB_IDS.includes(bab)) return { bab: null, reason: `not-a-bab:${bab}` };
  return { bab, otherReadings: [...otherPresentVowels, ...otherPasts, ...otherPastNotes] };
}
