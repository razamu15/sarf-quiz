// Checks the rules that read the site's data: cleaning, root spelling and bāb.
//
//   node tools/lexicon-import/test.mjs
//
// Each case is a real string from the site's file.

import assert from 'node:assert/strict';
import { babFromSite } from './bab-rule.mjs';
import { masdarHintsOf, meaningsOf, openingOf, plain, quizHeadOf } from './clean-text.mjs';
import { entryRadicalsOf, ourRootsBySpellingOf, radicalsOf } from './site-root.mjs';

let checked = 0;
const same = (actual, expected, what) => {
  assert.deepEqual(actual, expected, what);
  checked += 1;
};

// --- plain ---------------------------------------------------------------
same(plain('<i>katb</i>,  \u06BEـ\u200E s. th.'), 'katb, هـ s. th.', 'tags, marks and the site\'s \u06BE');

// --- openingOf: what counts as a verb ------------------------------------
const kataba = openingOf('(<i>katb</i>, كتبة\u200E <i>kitba</i>) to write, pen (\u06BEـ\u200E s. th.); to compose');
same(kataba.isVerb, true, 'a meaning that opens with its maṣdars');
same(kataba.bracketGroups, ['katb, كتبة kitba'], 'the maṣdar bracket');
same(kataba.senses, 'to write, pen (هـ s. th.); to compose', 'the senses');

same(openingOf(') not to comprehend (عن of s. th.)').isVerb, false, '"not to" is not a plain "to" sense');
same(openingOf(') to be unaware').senses, 'to be unaware', 'a stray closing bracket in front');
same(openingOf('falcon').isVerb, false, 'a noun');
same(openingOf('a small weight equal to 3.51g').isVerb, false, 'a noun whose gloss contains "to"');
same(openingOf('pl. –<i>āt</i> telephone').isVerb, false, 'a noun with its plural');

const nama = openingOf('(1st pers. perf. <i>nimtu</i>) <i>a </i>(<i>naum</i>, نيام\u200E <i>niyām</i>) to sleep; to go to bed');
same(nama.isVerb, true, 'a hollow verb with its first-person note');
same(nama.italicNotes, ['a'], 'the present vowel printed before the meaning');
same(masdarHintsOf(nama.bracketGroups), [
  { arabic: null, transliteration: 'naum' },
  { arabic: 'نيام', transliteration: 'niyām' },
], 'maṣdars, without the grammar note');

// --- meaningsOf ----------------------------------------------------------
same(meaningsOf('to write, pen (هـ s. th.); to compose; كتب الكتاب to draw up the contract'), {
  meanings: ['to write', 'to write, pen', 'to compose'],
  firstSense: 'to write, pen',
  takesDirectObject: true,
}, 'object brackets go, idioms are cut, a direct object is noticed, the quiz head comes first');
same(meaningsOf('to learn, study (هـ s. th., على under s. o.), على العلم درس (ʿilm) to study under a teacher; to thresh'), {
  meanings: ['to learn', 'to learn, study'],
  firstSense: 'to learn, study',
  takesDirectObject: true,
}, 'an idiom that runs on inside the first sense ends the list');
same(meaningsOf('to come to s. o.’s (ل) aid; to gain a victory (على over)'), {
  meanings: ['to come to someone’s aid', 'to gain a victory'],
  firstSense: 'to come to someone’s aid',
  takesDirectObject: null,
}, 'a preposition is not a direct object, and silence is not "intransitive"');
same(meaningsOf('to help; to help').meanings, ['to help'], 'a repeated sense is kept once');
same(meaningsOf('falcon'), { meanings: [], firstSense: null, takesDirectObject: null }, 'no sense, no first sense');

// --- quizHeadOf ----------------------------------------------------------
same(quizHeadOf('to write, pen, write down'), 'to write', 'cut at the first comma');
same(quizHeadOf('to write'), null, 'no comma, no head: the sense is not repeated');
same(quizHeadOf('to give (to s. o., something), to hand over'), 'to give (to s. o., something)', 'a comma inside brackets is not a cut');
same(quizHeadOf('to, from'), null, 'a head must be a whole "to ..." phrase');
same(quizHeadOf('to be, come, go, or act, before someone'), null, 'a bare "to be" is no meaning');
same(quizHeadOf('to take, or seek to take, fire'), null, 'a comma that opens an aside is not a list');
same(meaningsOf('to purge (med.), relieve').meanings[0], 'to purge', 'a usage tag is dropped');

// --- radicalsOf ----------------------------------------------------------
same(radicalsOf('اخذ').radicals, ['ء', 'خ', 'ذ'], 'an opening alif is a hamza');
same(radicalsOf('سأل').radicals, ['س', 'ء', 'ل'], 'a seated hamza');
same(radicalsOf('مد').radicals, ['م', 'د', 'د'], 'a doubled root written with two letters');
same(radicalsOf('سال').reason, 'not-a-root-spelling', 'an alif in the middle is not a radical');
same(radicalsOf('ترجم').reason, 'not-three-letters', 'four letters');

// --- entryRadicalsOf -----------------------------------------------------
const ourSpellings = ourRootsBySpellingOf([{ root: ['ع', 'ز', 'ي'] }, { root: ['أ', 'د', 'ي'] }, { root: ['و', 'ص', 'ي'] }]);
same(entryRadicalsOf({ root: 'عزو / عزي', searchableRoots: ['عزو', 'عزي'] }, ourSpellings).radicals, ['ع', 'ز', 'ي'],
  'an entry naming two spellings is filed under the one we have');
same(entryRadicalsOf({ root: 'كنو / كني', searchableRoots: ['كنو', 'كني'] }, ourSpellings).radicals, ['ك', 'ن', 'و'],
  'neither is ours: the first spelling, as before');
same(entryRadicalsOf({ root: 'أدى', searchableRoots: ['ادى'] }, ourSpellings).radicals, ['أ', 'د', 'ي'],
  'a hamza on its seat finds ours, written as we write it');
same(entryRadicalsOf({ root: 'وصو', searchableRoots: ['وصو'] }, ourSpellings).radicals, ['و', 'ص', 'و'],
  'the wāw spelling alone is never remapped to our yāʾ one');
same(entryRadicalsOf({ root: 'ترجم', searchableRoots: [] }, ourSpellings), { radicals: null, reason: 'not-three-letters' }, 'no usable spelling');
assert.throws(() => ourRootsBySpellingOf([{ root: ['أ', 'د', 'ي'] }, { root: ['ء', 'د', 'ي'] }]), /read the same/);

// --- babFromSite ---------------------------------------------------------
same(babFromSite('kataba u', 'salim'), { bab: 'au', otherReadings: [] }, 'sound');
same(babFromSite('šaṭab u', 'salim').bab, 'au', 'a past printed without its last vowel');
same(babFromSite('wa‘ada يعد ya‘idu', 'mithal').bab, 'ai', 'weak fāʾ, whole present printed');
same(babFromSite('waqā يقي yaqī', 'lafif_mafruq').bab, 'ai', 'weak at both ends');
same(babFromSite('raḍiya a', 'naqis').bab, 'ia', 'defective, kasra past');
same(babFromSite('qāla u', 'ajwaf').bab, 'au', 'hollow');
same(babFromSite('nāma', 'ajwaf', ['a']).bab, 'aa', 'hollow, vowel printed before the meaning');
same(babFromSite('marra u a', 'mudaaf'), { bab: 'au', otherReadings: ['a'] }, 'a second present vowel is handed back');
same(babFromSite('ḥaqida a, ḥaqada i', 'salim'), { bab: 'ia', otherReadings: ['ḥaqada i'] }, 'a second past is handed back');
same(babFromSite('nāma', 'ajwaf'), { bab: null, reason: 'no-present-vowel' }, 'no vowel anywhere');
same(babFromSite('', 'salim'), { bab: null, reason: 'no-transliteration' }, 'nothing printed');
same(babFromSite('baṭu’a i', 'salim').reason, 'not-a-bab:ui', 'a pair that is no bāb is refused');

console.log(`lexicon-import: ${checked} checks passed`);
