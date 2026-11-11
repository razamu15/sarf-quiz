// Engine smoke test: run with `node test/smoke.mjs` from web-prototype/.
// Expected strings are hand-typed independently of the template constants,
// so agreement means both are almost certainly right.
//
// v2 note: the original 125 conjugation/meaning assertions carry over
// VERBATIM through a small (tense, voice, mood) → ChartID shim, proving the
// chart-first restructure did not change a single generated word. New v2
// assertions (charts, tables, multi-select, stream) follow at the bottom.

import {
  SLOTS, AMR_SLOTS, slotsFor as slotsForTense,
  FORM_IDS, BAB_IDS, DEFAULT_BAB, FATHA as FATHA_C, DAMMA as DAMMA_C,
  VERB_TYPE_IDS, VERB_TYPE_GROUP_IDS, groupOfVerbType, verbTypesInGroup,
  CHART_SHAPES, isValidShape, DERIVED_NOUN_TYPE_IDS,
  ABWAB, BAB_ID_LETTER, HARAKA_NAMES,
} from '../js/vocabulary.js';
import { MUDARI_PREFIX_HARAKA } from '../js/grammar/shared-grammar.js';
import { getConjugationData as salimData } from '../js/conjugation/salim-conjugator.js';
import { getConjugationData as mudaafData } from '../js/conjugation/mudaaf-conjugator.js';
import { ABWAB_LABELS, VERB_TYPE_INFO } from '../js/glossary.js';
import {
  LEXICON, classify, availableTypes, stockedTypes, CONTENT_GATE_IDS,
} from '../js/lexicon/lexicon-service.js';
import {
  conjugate as conjugateSpec, derivedNoun, waznOf as waznOfSpec,
  fullTable as fullTableSpec, availableCharts, enginedGroups,
  conjugates, hasPassive,
} from '../js/conjugation/conjugation-service.js';
import {
  verbMeaning as verbMeaningSpec, derivedNounMeaning, verbPhrase,
  MUDARI_PARTICLES, particlesFor, particleFor,
} from '../js/meaning-service.js';
import { readFileSync } from 'node:fs';
import { quizPlan, planCharts } from '../js/quiz/quiz-plan.js';
import { SETTINGS_SPEC, contentGate } from '../js/settings/settings.js';
import { state, resetPracticeFlow } from '../js/ui/state.js';
import { WIZARD_STEPS } from '../js/screens/practice-wizard.js';
import { vocabularyOf } from '../js/screens/results.js';
import { wordPool } from '../js/quiz/word-pool.js';
import { relevance, possibleQuestions } from '../js/quiz/relevance.js';
import { questionStream } from '../js/quiz/quiz-run.js';
import { grade } from '../js/quiz/grading.js';
import { isMultiSelect } from '../js/quiz/question.js';
import {
  derivativePickQuestion, derivativeKindQuestion, derivativeFormQuestion,
} from '../js/quiz/builders/derived.js';
import { PARSE_AXES, PARSE_AXIS_IDS, axisById } from '../js/quiz/parse-axes.js';
import { parseQuestion } from '../js/quiz/builders/parse.js';
import { seatHamzas } from '../js/conjugation/hamza-seating.js';
import { recordAnswer, startSession, rows as historyRows, deleteAll } from '../js/history/store.js';
import { TIPS, tipsFor } from '../js/tips/tips.js';
import { pastVoiceSigns } from '../js/tips/past-voice-signs.js';
import { QUESTION_RULES } from '../js/quiz/relevance.js';
import { clusters } from '../js/arabic-text.js';
import {
  buildDrill, DRILL_PRESETS, mazeedPreset, mazeedPresetAvailable,
  presetAvailable, WORDS_PER_DRILL,
} from '../js/quiz/drills.js';
import { MAZEED_IDS } from '../js/vocabulary.js';

// --- chart-id shim (TEST-LOCAL) --------------------------------------------
// The engine speaks ChartSpec + slot. This file's hand-typed expectations are
// keyed by chart id — that IS the notation of a paper table, and it is this
// file's vocabulary, so the ~290 assertions below stay unchanged.
//
// chartKey() and chartShape() USED to live in chart-spec.js. They were deleted
// from production: every consumer immediately undid the other's work (the quiz
// stamped a key onto a question and the Tables deep link decomposed it again
// three lines later), and a WordSpec now carries tense, voice and mood as three
// fields. They survive here, in the one place that genuinely wants a chart
// string, defined locally rather than exported for one caller.
/**
 * Build a chart spec from partial axes. TEST-LOCAL, and deliberately so: the
 * assertions below are written in the shorthand of a paper chart ("madi,
 * malum") and filling in the unmarked readings keeps them readable.
 *
 * Production has no such constructor any more. It used to, and it defaulted the
 * voice and the mood and then silently rewrote combinations that did not fit —
 * so a caller passing a manṣūb māḍī got a māḍī rather than an error, and
 * isValidShape() never saw the mistake. Convenience for a test is not the same
 * thing as a domain rule, which is why this lives here and nowhere else.
 */
const chartSpec = ({ root, formId, tense, voice = 'malum', mood }) => ({
  root, formId, tense,
  voice: tense === 'amr' ? 'malum' : voice,
  mood: tense === 'mudari' ? (mood ?? 'raf') : null,
});

const chartKey = ({ tense, voice, mood }) => (
  tense === 'amr' ? 'amr_malum'
    : tense === 'mudari' ? `mudari_${voice}_${mood ?? 'raf'}`
      : `madi_${voice}`);
const chartShape = (key) => CHART_SHAPES.find((sh) => chartKey(sh) === key) ?? null;
const specOf = (root, formId, chart) => ({ root, formId, ...chartShape(chart) });
const CHART_IDS = CHART_SHAPES.map(chartKey);
const slotsFor = (chart) => slotsForTense(chartShape(chart).tense);
const conjugateChart = (root, formId, chart, slot) => conjugateSpec(specOf(root, formId, chart), slot);
const fullTableChart = (root, formId, chart) => fullTableSpec(specOf(root, formId, chart));
const waznOfChart = (formId, chart, slot, bab) => waznOfSpec(specOf(null, formId, chart), slot, bab);
const verbMeaningChart = (root, formId, chart, slot) => verbMeaningSpec(specOf(root, formId, chart), slot);
const verbMeaningChart2 = (root, formId, chart, slot, particleId) =>
  verbMeaningSpec(specOf(root, formId, chart), slot, particleId);

// --- the content gate (TEST-LOCAL) -----------------------------------------
// availableTypes() takes its gate as an argument rather than reading `settings`
// (IOS_PORT_PLAN P1 — SarfCore cannot import the app's Settings). So the test
// writes the SHIPPED gate out: these assertions are about what v1 actually
// plays, not about what a flag happens to say in this process. If a gate is
// added, the literal below stops covering CONTENT_GATE_IDS and the assertion
// beside it fails rather than the new content silently reading as "off".
const SHIPPED_GATE = { mahmuz: false, lafif: false };
const PLAYABLE = availableTypes(SHIPPED_GATE);

// --- quiz helpers ----------------------------------------------------------
// The plan is a constructed object now and the pool is a thing you hold, so the
// two steps that every quiz assertion needs get one helper each.
const poolOf = (planLike) => wordPool(quizPlan(planLike), PLAYABLE);
const buildQuiz = (planLike) => {
  const pool = poolOf(planLike);
  const out = [];
  for (const q of questionStream(pool)) {
    out.push(q);
    if (out.length >= (planLike.count ?? 10)) break;
  }
  return out;
};
/** The engine's own word for a question's identity — used to check answers. */
const wordOf = (q) => conjugateChart(
  byRoot(q.identity.rootKey), q.identity.formId, chartKey(q.identity), q.identity.slot);
const correctOptions = (q) => q.response.options.filter((o) => q.response.correct.includes(o.valueKey));

// --- v1-compat shims: same call shapes as the old engine API ---------------
const conjugate = (root, formId, tense, voice, slot, mood = 'raf') =>
  conjugateSpec(chartSpec({ root, formId, tense, voice, mood }), slot);
const waznOf = (formId, tense, voice, slot, bab = 'au', mood = 'raf') =>
  waznOfSpec(chartSpec({ root: null, formId, tense, voice, mood }), slot, bab);
const verbMeaning = (root, formId, tense, voice, slot) =>
  verbMeaningSpec(chartSpec({ root, formId, tense, voice }), slot);
const fullTable = (root, formId, tense, voice) =>
  fullTableSpec(chartSpec({ root, formId, tense, voice }));

const byRoot = (letters) => LEXICON.find((r) => r.root.join('') === letters);

const kataba = byRoot('كتب');
const daraba = byRoot('ضرب');
const samia = byRoot('سمع');
const karuma = byRoot('كرم');
const hasiba = byRoot('حسب');
const fataha = byRoot('فتح');
const alima = byRoot('علم');
const qatala = byRoot('قتل');
const kasara = byRoot('كسر');
const ghafara = byRoot('غفر');
const jamaa = byRoot('جمع');
const qala = byRoot('قول');

const cases = [
  // Form I madi malum across the six abwāb + suffix behaviors.
  // 2mp ends in a bare mīm (كَتَبْتُم, no sukūn) throughout this file — a
  // deliberate convention, not a missing mark. See SHARED note in
  // grammar/shared-grammar.js; do not "restore" the sukūn here.
  [conjugate(kataba, 'I', 'madi', 'malum', '3ms'), 'كَتَبَ'],
  [conjugate(kataba, 'I', 'madi', 'malum', '3mp'), 'كَتَبُوا'],
  [conjugate(kataba, 'I', 'madi', 'malum', '3fs'), 'كَتَبَتْ'],
  [conjugate(kataba, 'I', 'madi', 'malum', '3fp'), 'كَتَبْنَ'],
  [conjugate(kataba, 'I', 'madi', 'malum', '2mp'), 'كَتَبْتُم'],
  [conjugate(kataba, 'I', 'madi', 'malum', '2fp'), 'كَتَبْتُنَّ'],
  [conjugate(kataba, 'I', 'madi', 'malum', '1p'), 'كَتَبْنَا'],
  [conjugate(samia, 'I', 'madi', 'malum', '3ms'), 'سَمِعَ'],
  [conjugate(karuma, 'I', 'madi', 'malum', '3ms'), 'كَرُمَ'],
  [conjugate(hasiba, 'I', 'madi', 'malum', '3ms'), 'حَسِبَ'],

  // Form I mudari across abwāb
  [conjugate(kataba, 'I', 'mudari', 'malum', '3ms'), 'يَكْتُبُ'],
  [conjugate(daraba, 'I', 'mudari', 'malum', '3ms'), 'يَضْرِبُ'],
  [conjugate(fataha, 'I', 'mudari', 'malum', '3ms'), 'يَفْتَحُ'],
  [conjugate(samia, 'I', 'mudari', 'malum', '3ms'), 'يَسْمَعُ'],
  [conjugate(karuma, 'I', 'mudari', 'malum', '3ms'), 'يَكْرُمُ'],
  [conjugate(hasiba, 'I', 'mudari', 'malum', '3ms'), 'يَحْسِبُ'],
  [conjugate(kataba, 'I', 'mudari', 'malum', '3mp'), 'يَكْتُبُونَ'],
  [conjugate(kataba, 'I', 'mudari', 'malum', '2fs'), 'تَكْتُبِينَ'],
  [conjugate(kataba, 'I', 'mudari', 'malum', '3fp'), 'يَكْتُبْنَ'],
  [conjugate(kataba, 'I', 'mudari', 'malum', '3md'), 'يَكْتُبَانِ'],
  [conjugate(kataba, 'I', 'mudari', 'malum', '1s'), 'أَكْتُبُ'],
  [conjugate(kataba, 'I', 'mudari', 'malum', '1p'), 'نَكْتُبُ'],

  // Form I majhul
  [conjugate(kataba, 'I', 'madi', 'majhul', '3ms'), 'كُتِبَ'],
  [conjugate(kataba, 'I', 'mudari', 'majhul', '3ms'), 'يُكْتَبُ'],

  // Form I amr (ḍamma vs kasra hamza)
  [conjugate(byRoot('نصر'), 'I', 'amr', 'malum', '2ms'), 'اُنْصُرْ'],
  [conjugate(daraba, 'I', 'amr', 'malum', '2ms'), 'اِضْرِبْ'],
  [conjugate(fataha, 'I', 'amr', 'malum', '2ms'), 'اِفْتَحْ'],
  [conjugate(kataba, 'I', 'amr', 'malum', '2mp'), 'اُكْتُبُوا'],
  [conjugate(kataba, 'I', 'amr', 'malum', '2fs'), 'اُكْتُبِي'],

  // Mazeed forms — madi/mudari/majhul
  [conjugate(alima, 'II', 'madi', 'malum', '3ms'), 'عَلَّمَ'],
  [conjugate(alima, 'II', 'mudari', 'malum', '3ms'), 'يُعَلِّمُ'],
  [conjugate(alima, 'II', 'madi', 'majhul', '3ms'), 'عُلِّمَ'],
  [conjugate(alima, 'II', 'mudari', 'majhul', '3ms'), 'يُعَلَّمُ'],
  [conjugate(alima, 'II', 'madi', 'malum', '3fp'), 'عَلَّمْنَ'],
  [conjugate(alima, 'II', 'amr', 'malum', '2ms'), 'عَلِّمْ'],
  [conjugate(qatala, 'III', 'madi', 'malum', '3ms'), 'قَاتَلَ'],
  [conjugate(qatala, 'III', 'mudari', 'malum', '3ms'), 'يُقَاتِلُ'],
  [conjugate(qatala, 'III', 'madi', 'majhul', '3ms'), 'قُوتِلَ'],
  [conjugate(karuma, 'IV', 'madi', 'malum', '3ms'), 'أَكْرَمَ'],
  [conjugate(karuma, 'IV', 'mudari', 'malum', '3ms'), 'يُكْرِمُ'],
  [conjugate(karuma, 'IV', 'amr', 'malum', '2ms'), 'أَكْرِمْ'],
  [conjugate(alima, 'V', 'madi', 'malum', '3ms'), 'تَعَلَّمَ'],
  [conjugate(alima, 'V', 'mudari', 'malum', '3ms'), 'يَتَعَلَّمُ'],
  [conjugate(byRoot('ظهر'), 'VI', 'madi', 'malum', '3ms'), 'تَظَاهَرَ'],
  [conjugate(byRoot('ظهر'), 'VI', 'mudari', 'malum', '3ms'), 'يَتَظَاهَرُ'],
  [conjugate(kasara, 'VII', 'madi', 'malum', '3ms'), 'اِنْكَسَرَ'],
  [conjugate(kasara, 'VII', 'mudari', 'malum', '3ms'), 'يَنْكَسِرُ'],
  [conjugate(jamaa, 'VIII', 'madi', 'malum', '3ms'), 'اِجْتَمَعَ'],
  [conjugate(jamaa, 'VIII', 'mudari', 'malum', '3ms'), 'يَجْتَمِعُ'],
  [conjugate(ghafara, 'X', 'madi', 'malum', '3ms'), 'اِسْتَغْفَرَ'],
  [conjugate(ghafara, 'X', 'mudari', 'malum', '3ms'), 'يَسْتَغْفِرُ'],
  [conjugate(ghafara, 'X', 'amr', 'malum', '2ms'), 'اِسْتَغْفِرْ'],
  [conjugate(ghafara, 'X', 'madi', 'majhul', '3ms'), 'اُسْتُغْفِرَ'],

  // Blocked combinations must be null
  [conjugate(kasara, 'VII', 'madi', 'majhul', '3ms'), null],   // lāzim form
  [conjugate(byRoot('جلس'), 'I', 'madi', 'majhul', '3ms'), null], // intransitive root
  [conjugate(byRoot('حمر'), 'IX', 'madi', 'malum', '3ms'), null], // IX recognition-only

  // Derived nouns
  [derivedNoun(kataba, 'I', 'ismFail'), 'كَاتِب'],
  [derivedNoun(kataba, 'I', 'ismMaful'), 'مَكْتُوب'],
  [derivedNoun(kataba, 'I', 'masdar'), 'كِتَابَة'],
  [derivedNoun(alima, 'II', 'ismFail'), 'مُعَلِّم'],
  [derivedNoun(alima, 'II', 'ismMaful'), 'مُعَلَّم'],
  [derivedNoun(alima, 'II', 'masdar'), 'تَعْلِيم'],
  [derivedNoun(qatala, 'III', 'masdar'), 'مُقَاتَلَة'],
  [derivedNoun(karuma, 'IV', 'masdar'), 'إِكْرَام'],
  [derivedNoun(alima, 'V', 'masdar'), 'تَعَلُّم'],
  [derivedNoun(kasara, 'VII', 'masdar'), 'اِنْكِسَار'],
  [derivedNoun(jamaa, 'VIII', 'masdar'), 'اِجْتِمَاع'],
  [derivedNoun(byRoot('حمر'), 'IX', 'masdar'), 'اِحْمِرَار'],
  [derivedNoun(ghafara, 'X', 'masdar'), 'اِسْتِغْفَار'],
  [derivedNoun(ghafara, 'X', 'ismFail'), 'مُسْتَغْفِر'],

  // Wazn rendering on ف-ع-ل
  [waznOf('II', 'madi', 'malum', '3ms'), 'فَعَّلَ'],
  [waznOf('X', 'mudari', 'malum', '3ms'), 'يَسْتَفْعِلُ'],
  [waznOf('I', 'madi', 'majhul', '3ms'), 'فُعِلَ'],

  // Fixture tables (ajwaf) — served through the service fallback
  [conjugate(qala, 'I', 'madi', 'malum', '3ms'), 'قَالَ'],
  [conjugate(qala, 'I', 'madi', 'malum', '3fp'), 'قُلْنَ'],
  [conjugate(qala, 'I', 'mudari', 'malum', '2fs'), 'تَقُولِينَ'],
  [conjugate(qala, 'I', 'amr', 'malum', '2ms'), 'قُلْ'],
  [conjugate(qala, 'I', 'madi', 'majhul', '3ms'), 'قِيلَ'],
  [conjugate(qala, 'I', 'mudari', 'majhul', '3ms'), 'يُقَالُ'],

  // Fixture tables (nāqiṣ — رمي)
  [conjugate(byRoot('رمي'), 'I', 'madi', 'malum', '3ms'), 'رَمَى'],
  [conjugate(byRoot('رمي'), 'I', 'madi', 'malum', '3mp'), 'رَمَوْا'],
  [conjugate(byRoot('رمي'), 'I', 'mudari', 'malum', '3ms'), 'يَرْمِي'],
  [conjugate(byRoot('رمي'), 'I', 'madi', 'majhul', '3ms'), 'رُمِيَ'],
  [conjugate(byRoot('رمي'), 'I', 'mudari', 'majhul', '3ms'), 'يُرْمَى'],
  [conjugate(byRoot('رمي'), 'I', 'amr', 'malum', '2ms'), 'اِرْمِ'],

  // manṣūb / majzūm (engine-generated for sālim)
  [conjugate(kataba, 'I', 'mudari', 'malum', '3ms', 'nasb'), 'يَكْتُبَ'],
  [conjugate(kataba, 'I', 'mudari', 'malum', '3ms', 'jazm'), 'يَكْتُبْ'],
  [conjugate(kataba, 'I', 'mudari', 'malum', '3mp', 'nasb'), 'يَكْتُبُوا'],
  [conjugate(kataba, 'I', 'mudari', 'malum', '3mp', 'jazm'), 'يَكْتُبُوا'],
  [conjugate(kataba, 'I', 'mudari', 'malum', '2fs', 'jazm'), 'تَكْتُبِي'],
  [conjugate(kataba, 'I', 'mudari', 'malum', '3fp', 'jazm'), 'يَكْتُبْنَ'],
  [conjugate(kataba, 'I', 'mudari', 'malum', '3md', 'nasb'), 'يَكْتُبَا'],
  [conjugate(alima, 'II', 'mudari', 'malum', '3ms', 'jazm'), 'يُعَلِّمْ'],
  [conjugate(kataba, 'I', 'mudari', 'majhul', '3ms', 'jazm'), 'يُكْتَبْ'],
  [conjugate(ghafara, 'X', 'mudari', 'malum', '1p', 'nasb'), 'نَسْتَغْفِرَ'],

  // manṣūb / majzūm (hand-authored iʿlāl fixtures)
  [conjugate(qala, 'I', 'mudari', 'malum', '3ms', 'nasb'), 'يَقُولَ'],
  [conjugate(qala, 'I', 'mudari', 'malum', '3ms', 'jazm'), 'يَقُلْ'],
  [conjugate(byRoot('رمي'), 'I', 'mudari', 'malum', '3ms', 'nasb'), 'يَرْمِيَ'],
  [conjugate(byRoot('رمي'), 'I', 'mudari', 'malum', '3ms', 'jazm'), 'يَرْمِ'],
  [conjugate(qala, 'I', 'mudari', 'majhul', '3ms', 'jazm'), 'يُقَلْ'], // engine reaches
                                                                      // past the 7 fixture charts

  // English meaning rendering
  [verbMeaning(kataba, 'I', 'madi', 'malum', '3ms'), 'he wrote'],
  [verbMeaning(kataba, 'I', 'madi', 'majhul', '3fs'), 'she was written'],
  [verbMeaning(alima, 'II', 'mudari', 'malum', '3fs'), 'she teaches / will teach'],
  [verbMeaning(alima, 'II', 'mudari', 'malum', '3mp'), 'they (m, 3+) teach / will teach'],
  [verbMeaning(alima, 'II', 'madi', 'majhul', '1s'), 'I was taught'],
  [verbMeaning(kataba, 'I', 'amr', 'malum', '2fs'), 'write! (you (f))'],
  [verbMeaning(byRoot('سلم'), 'I', 'madi', 'malum', '3mp'), 'they (m, 3+) were safe'],
  [verbMeaning(byRoot('سلم'), 'I', 'mudari', 'malum', '3ms'), 'he is safe / will be safe'],
  [verbMeaning(qala, 'I', 'madi', 'majhul', '3ms'), 'he was said'],
  [derivedNounMeaning(alima, 'II', 'ismFail'), 'one who teaches'],
  [derivedNounMeaning(kataba, 'I', 'ismMaful'), 'that which is written'],
  [derivedNounMeaning(kataba, 'I', 'masdar'), 'writing (the act itself)'],
];

let pass = 0, fail = 0;
const nfc = (s) => (typeof s === 'string' ? s.normalize('NFC') : s);
for (const [got, want] of cases) {
  if (nfc(got) === nfc(want)) { pass++; continue; }
  fail++;
  console.log(`FAIL: got ${JSON.stringify(got)} want ${JSON.stringify(want)}`);
  if (got && want) {
    console.log(`  got : ${[...got].map((c) => c.codePointAt(0).toString(16)).join(' ')}`);
    console.log(`  want: ${[...want].map((c) => c.codePointAt(0).toString(16)).join(' ')}`);
  }
}
console.log(`\nv1-parity: ${pass} passed, ${fail} failed`);

// Eyeball table: عَلَّمَ full madi
console.log('\nForm II madi (علم):', Object.values(fullTable(alima, 'II', 'madi', 'malum')).join(' | '));
console.log('Form I mudari (كتب):', Object.values(fullTable(kataba, 'I', 'mudari', 'malum')).join(' | '));

// ---------------------------------------------------------------------------
// v2 assertions
// ---------------------------------------------------------------------------
const check = (ok, label) => {
  if (ok) { pass++; } else { fail++; console.log(`FAIL: ${label}`); }
};

/**
 * The message a call throws, or null if it returns.
 *
 * Used by: the parse checks, for a row grade() or parseQuestion() must refuse.
 */
const errorOf = (fn) => {
  try { fn(); return null; } catch (e) { return e.message; }
};

// ---------------------------------------------------------------------------
// The two seams every future conjugator will lean on.
//
// Both exist so that adding ajwaf/nāqiṣ/mithāl is writing stems, not rewriting
// plumbing — so they get asserted directly rather than only through the engines.
// ---------------------------------------------------------------------------

// 1. The muḍāriʿ prefix ḥaraka is a FORM fact, shared by every verb type.
check(MUDARI_PREFIX_HARAKA.I.malum === FATHA_C, 'Form I maʿlūm prefix is fatḥa');
check(MUDARI_PREFIX_HARAKA.V.malum === FATHA_C, 'Form V maʿlūm prefix is fatḥa');
check(MUDARI_PREFIX_HARAKA.X.malum === FATHA_C, 'Form X maʿlūm prefix is fatḥa');
check(['II', 'III', 'IV'].every((f) => MUDARI_PREFIX_HARAKA[f].malum === DAMMA_C),
  'Forms II–IV take ḍamma on the maʿlūm prefix');
check(FORM_IDS.every((f) => MUDARI_PREFIX_HARAKA[f].majhul === DAMMA_C),
  'the majhūl prefix is ḍamma in every form, without exception');
// The rule it replaces: both engines used to carry their own copy per form.
check(FORM_IDS.every((f) => {
  const viaTable = MUDARI_PREFIX_HARAKA[f]?.malum;
  return viaTable === FATHA_C || viaTable === DAMMA_C;
}), 'every form resolves to a real ḥaraka');

// 2. Whether a bāb is consulted is read off the stem table's own shape: a
//    per-bāb chart is keyed by bāb, anything else is a plain template. ONE
//    reader serves every verb type's table — the table is the argument.
// A muḍāʿaf root carrying whatever bāb the case under test needs — the engine
// reads the bāb off the root, so varying it means varying the root.
// Both engines answer stem lookups through getConjugationData(spec), and the
// bāb is read off the root, so varying the bāb means varying the root.
const rootWith = (type, radicals, bab) => ({
  type, root: radicals, forms: { I: { bab, trans: true, masdar: null } },
});
const salimStem = (formId, tense, voice, bab) => salimData(
  chartSpec({ root: rootWith('salim', ['ن', 'ص', 'ر'], bab), formId, tense, voice }),
)?.stem ?? null;
const mudaafStemOf = (bab, tense, voice, slot) => mudaafData(
  chartSpec({ root: rootWith('mudaaf', ['م', 'د', 'د'], bab), formId: 'I', tense, voice }),
  slot,
)?.stem ?? null;

check(salimStem('I', 'madi', 'malum', 'ia') === salimStem('I', 'madi', 'malum', 'ii'),
  'ia and ii share a māḍī stem — both kasra on the ʿayn');
check(salimStem('I', 'madi', 'malum', 'uu') !== salimStem('I', 'madi', 'malum', 'au'),
  'uu and au differ in the māḍī — ḍamma vs fatḥa');
check(salimStem('I', 'mudari', 'malum', 'au') !== salimStem('I', 'mudari', 'malum', 'ai'),
  'au and ai differ in the muḍāriʿ — ḍamma vs kasra');
check(salimStem('I', 'madi', 'malum', null) === null,
  'Form I without a bāb is refused, not silently defaulted');
check(salimStem('I', 'madi', 'majhul', null) !== null,
  'the Form I majhūl neutralises the bāb, so it needs none');
check(salimStem('II', 'madi', 'malum', null) === salimStem('II', 'madi', 'malum', 'uu'),
  'a mazīd form ignores the bāb entirely — passing one changes nothing');
// The amr has no stems of its own any more — it reads the muḍāriʿ maʿlūm ones,
// so asking for one is asking for that.
check(salimStem('X', 'amr', 'malum', null) === salimStem('X', 'mudari', 'malum', null),
  'the amr reads the muḍāriʿ maʿlūm stem, having none of its own');
check(salimStem('nonsense', 'madi', 'malum', 'au') === null, 'an unknown form yields null');

// The same reader on the muḍāʿaf table answers DIFFERENTLY for the same
// (form, chart) — and that disagreement is the reason it reads the shape
// instead of consulting a list. Idghām costs the māḍī the vowel that told the
// abwāb apart, so all six collapse to مَدَّ; the muḍāriʿ keeps them (يَمُدُّ,
// يَفِرُّ) because the vowel survives by moving onto the fāʾ.
check(mudaafStemOf(null, 'madi', 'malum', '3ms') !== null,
  'the muḍāʿaf māḍī needs no bāb — idghām collapsed all six');
check(mudaafStemOf(null, 'mudari', 'malum', '3ms') === null
  && mudaafStemOf('au', 'mudari', 'malum', '3ms') !== mudaafStemOf('ai', 'mudari', 'malum', '3ms'),
  'the muḍāʿaf muḍāriʿ still distinguishes abwāb, so it still demands one');
check(mudaafStemOf(null, 'mudari', 'majhul', '3ms') !== null,
  'the muḍāʿaf muḍāriʿ majhūl neutralises the bāb, so it needs none');
check(mudaafStemOf('au', 'mudari', 'malum', '3fp') !== mudaafStemOf('au', 'mudari', 'malum', '3ms'),
  'nūn al-niswa makes the muḍāriʿ mabnī and opens the lām — a different stem');

// 3. The bāb vocabulary agrees with itself across the three places it appears.
check(BAB_IDS.length === 6 && BAB_IDS.every((b) => /^[aiu][aiu]$/.test(b)),
  'the six abwāb are vowel-pair strings');
check(BAB_IDS.every((b) => ABWAB_LABELS[b]), 'every bāb id has a display label');
check(Object.keys(ABWAB_LABELS).every((b) => BAB_IDS.includes(b)),
  'no display label names a bāb that does not exist');
check(BAB_IDS.every((b) => salimStem('I', 'madi', 'malum', b) && salimStem('I', 'mudari', 'malum', b)),
  'every bāb has both a māḍī and a muḍāriʿ Form I stem');
check(LEXICON.filter((r) => r.forms.I).every((r) => BAB_IDS.includes(r.forms.I.bab)),
  'every Form I root in the lexicon declares a real bāb');
check(BAB_IDS.includes(DEFAULT_BAB), 'the default bāb is one of the six');

// Verb-type classification agrees with every declared type (load validated it;
// assert classify directly too)
check(classify(['ك', 'ت', 'ب']) === 'salim', 'classify salim');
check(classify(['ق', 'و', 'ل']) === 'ajwaf_waw', 'classify ajwaf wāw');
check(classify(['ب', 'ي', 'ع']) === 'ajwaf_ya', 'classify ajwaf yāʾ');
check(classify(['ر', 'م', 'ي']) === 'naqis_ya', 'classify nāqiṣ yāʾ');
check(classify(['د', 'ع', 'و']) === 'naqis_waw', 'classify nāqiṣ wāw');
check(classify(['م', 'د', 'د']) === 'mudaaf', 'classify mudaaf');
check(classify(['أ', 'خ', 'ذ']) === 'mahmuz', 'classify mahmuz');
check(classify(['و', 'ع', 'د']) === 'mithal_waw', 'classify mithāl wāw');
check(classify(['ي', 'ق', 'ن']) === 'mithal_ya', 'classify mithāl yāʾ');
// A root that is both weak and hamzated is typed by its weakness — the harder
// rule, and the one that decides which engine runs.
check(classify(['ي', 'ء', 'س']) === 'mithal_ya', 'weak beats hamza in classification');

// Lafīf splits on where the two weak letters sit, not on which letter they are.
check(classify(['و', 'ق', 'ي']) === 'lafif_mafruq', 'classify lafīf mafrūq — و…ي, sound ʿayn between');
check(classify(['و', 'ف', 'ي']) === 'lafif_mafruq', 'وفى is mafrūq');
check(classify(['ط', 'و', 'ي']) === 'lafif_maqrun', 'classify lafīf maqrūn — the weak letters adjacent');
check(classify(['ر', 'و', 'ي']) === 'lafif_maqrun', 'روى is maqrūn');
// ...and unlike wāw/yāʾ, this split is one the STUDENT sees: mafrūq and maqrūn
// are named separately in the traditional grammar and told apart by name, so
// each is its own display group rather than folding into a shared "lafīf" chip.
check(groupOfVerbType('lafif_mafruq') === 'lafif_mafruq'
   && groupOfVerbType('lafif_maqrun') === 'lafif_maqrun',
  'the lafīf variants are their own display groups — the split reaches the user');
check(verbTypesInGroup('lafif_mafruq').join() === 'lafif_mafruq'
   && verbTypesInGroup('lafif_maqrun').join() === 'lafif_maqrun',
  'each lafīf group covers exactly its own engine type');

// The split is an ENGINE fact. Every split type folds back to the one name the
// user sees, and every group covers at least one engine type.
check(groupOfVerbType('ajwaf_waw') === 'ajwaf' && groupOfVerbType('ajwaf_ya') === 'ajwaf',
  'both ajwaf engine types present as "ajwaf" to the user');
check(groupOfVerbType('salim') === 'salim', 'unsplit types are their own group');
check(VERB_TYPE_GROUP_IDS.length === 8, 'the user chooses between eight type names — lafīf counts twice');
check(VERB_TYPE_IDS.every((t) => VERB_TYPE_GROUP_IDS.includes(groupOfVerbType(t))),
  'every engine type maps to a real display group');
check(VERB_TYPE_GROUP_IDS.every((g) => verbTypesInGroup(g).length >= 1),
  'every display group covers at least one engine type');
check(VERB_TYPE_GROUP_IDS.every((g) => VERB_TYPE_INFO[g]),
  'every display group has a label');
check(verbTypesInGroup('naqis').join() === 'naqis_waw,naqis_ya', 'nāqiṣ covers both weak letters');

// Lexicon content is typed granularly, and a type becomes playable the moment
// either an engine or a fixture table can produce words for it.
check(stockedTypes().includes('mithal_waw'), 'mithāl content is in the lexicon');
check(PLAYABLE.includes('mithal_waw') && PLAYABLE.includes('mithal_ya'),
  'mithāl is playable — MithalConjugator landed (Form I; mazīd tables still empty)');

// The mithāl wāw drops its wāw for a KASRA on the ʿayn, not for "anything but a
// ḍamma" — bāb `ia`'s fatḥa is *yafʿalu*'s own and never deleted anything. The
// engine deleted it anyway until this was caught against qutrub (96 cells,
// verification/output/mithal_waw_analysis.md §Pattern 3). One assertion per
// side of the rule, so a future edit to MITHAL_STEMS cannot quietly re-break it.
const wajila = byRoot('وجل');
check(conjugate(wajila, 'I', 'mudari', 'malum', '3ms') === 'يَوْجَلُ',
  'mithāl wāw bāb ia KEEPS its wāw — وَجِلَ يَوْجَلُ');
check(conjugate(wajila, 'I', 'mudari', 'malum', '2ms', 'jazm') === 'تَوْجَلْ',
  'وجل majzūm is تَوْجَلْ — the Qurʾānic form, 15:53 لَا تَوْجَلْ');
check(conjugate(byRoot('وصل'), 'I', 'mudari', 'malum', '3ms') === 'يَصِلُ',
  'mithāl wāw bāb ai DROPS its wāw — وَصَلَ يَصِلُ');
check(conjugate(byRoot('وجه'), 'I', 'mudari', 'malum', '3ms') === 'يَوْجُهُ',
  'mithāl wāw bāb uu keeps its wāw — وَجُهَ يَوْجُهُ');
// Stocked-but-unplayable is a REAL state, not a hypothetical: the lexicon
// carries lafīf and mahmūz roots while no LafifConjugator or MahmuzConjugator
// exists, so the two facts have come apart and the gate is doing live work
// rather than standing by. mithāl, ajwaf and nāqiṣ each passed through this
// same holding state and have since cleared it.
//
// Sorted alphabetically, because this compares against availableTypes() by
// value and the lexicon's own order is an authoring detail, not a fact.
// THE BOUNDARY ITSELF (IOS_PORT_PLAN P1). Two facts, both of which used to be
// unrepresentable because the gate was an import: that every declared gate has
// an answer, and that a missing answer fails loudly instead of reading as off.
check(CONTENT_GATE_IDS.every((id) => id in SHIPPED_GATE),
  'the test gate answers every gate the lexicon declares');
check(CONTENT_GATE_IDS.every((id) => typeof contentGate()[id] === 'boolean'),
  'settings/contentGate() answers every gate the lexicon declares');
check((() => { try { availableTypes({}); return false; } catch { return true; } })(),
  'an unanswered content gate throws — "unknown" never silently becomes "off"');
// THE GATE IS NOW LOAD-BEARING FOR MAHMŪZ, and this is the assertion that said
// it would be: it used to read "opening every gate changes nothing yet",
// pinned so that it would flip the moment an engine landed. MahmuzConjugator
// landed 2026-09-22, so mahmūz is engined-and-gated — the state the gate was
// built for — while lafīf is still engine-less and would not appear whatever
// the flag said.
{
  const opened = availableTypes({ mahmuz: true, lafif: true });
  check(opened.includes('mahmuz') && !PLAYABLE.includes('mahmuz'),
    'opening the mahmūz gate admits mahmūz — the engine exists and the flag alone holds it back');
  check(!opened.includes('lafif_mafruq') && !opened.includes('lafif_maqrun'),
    'opening the lafīf gate admits nothing — hasEngine() still excludes it, whatever the flag says');
}

// Stocked-but-unplayable now has TWO causes, and they are different facts:
// lafīf has no engine, mahmūz has one and is gated off. Both are absent from
// PLAYABLE; only one of them would appear if its flag were flipped.
const UNPLAYABLE = ['lafif_mafruq', 'lafif_maqrun', 'mahmuz'].sort();
check(stockedTypes().filter((t) => !PLAYABLE.includes(t)).sort().join() === UNPLAYABLE.join(),
  'exactly lafīf and mahmūz are stocked but unplayable under the shipped gate');
check(!enginedGroups().includes('lafif_mafruq') && !enginedGroups().includes('lafif_maqrun'),
  'both lafīf types are still engine-less, and nothing pretends otherwise');
check(enginedGroups().includes('mahmuz'),
  'mahmūz has an engine — B4, landed 2026-09-22; the flag is what keeps it out of quizzes');
check(PLAYABLE.includes('ajwaf_waw') && PLAYABLE.includes('ajwaf_ya'),
  'ajwaf is playable — AjwafConjugator landed, and it serves both weak letters');

// ---------------------------------------------------------------------------
// P1.4 — a bāb declares its two vowels
//
// vocabulary.js has always claimed the ids make the stem tables self-checking —
// "bāb `ia` must carry a kasra on the ʿayn in the māḍī and a fatḥa in the
// muḍāriʿ". ABWAB states that instead of implying it, and these two checks turn
// the claim into a test: the id's letters must agree with the declaration, and
// the English label in glossary (typed by hand, because that file imports
// nothing — ARCHITECTURE §8) must agree with both.
// ---------------------------------------------------------------------------
check(BAB_IDS.every((id) =>
  BAB_ID_LETTER[id[0]] === ABWAB[id].madiVowel
  && BAB_ID_LETTER[id[1]] === ABWAB[id].mudariVowel),
  'every bāb id spells the vowel pair it declares — the ids are self-checking, not a convention');
check(BAB_IDS.every((id) =>
  ABWAB_LABELS[id].en
    === `${HARAKA_NAMES[ABWAB[id].madiVowel]} / ${HARAKA_NAMES[ABWAB[id].mudariVowel]}`),
  'every bāb label names the vowels it declares — the one duplication glossary keeps cannot drift');
check(Object.keys(ABWAB).length === BAB_IDS.length,
  'ABWAB covers exactly the six abwāb');

// ---------------------------------------------------------------------------
// P1.2 — the two new doors on the conjugation service
//
// word-pool, drills and builders/derived used to import FORM_META from
// grammar/shared-grammar.js and read `.conjugable` themselves, reaching past
// the service into grammar data for a fact the service checks authoritatively
// (docs/ARCHITECTURE.md §7, "one known leak"). Now there is one reader.
// ---------------------------------------------------------------------------
check(conjugates('I') && conjugates('X') && !conjugates('IX'),
  'conjugates(): Form IX alone yields no words — it is recognition-only');
check(!conjugates('XI'),
  'conjugates(): a form outside the closed enum answers no, as the guard it replaces did');

// hasPassive is TWO facts and a caller needs both. Split, a screen would offer
// خَرَجَ a majhūl because Form I "has" one.
check(hasPassive(byRoot('نصر'), 'I'), 'hasPassive(): نصر is transitive in Form I');
check(!hasPassive(byRoot('خرج'), 'I'),
  'hasPassive(): خَرَجَ is intransitive — no majhūl, though the FORM has one');
check(!hasPassive(byRoot('كسر'), 'VII'),
  'hasPassive(): Form VII is لَازِم — no majhūl, though the VERB is transitive');
check(!hasPassive(byRoot('نصر'), 'IX'),
  'hasPassive(): a form the root is not used in has no voice at all');

// ---------------------------------------------------------------------------
// P1 — the boundaries themselves, read off the source
//
// Both preps exist so that an illegal reach becomes a COMPILE ERROR once the
// three Swift targets are real (IOS_PORT_PLAN Decision 2). JS has no such
// boundary, so the test is the boundary until the port lands — and this is the
// kind of invariant an edit breaks silently.
// ---------------------------------------------------------------------------
{
  const read = (f) => readFileSync(new URL(`../js/${f}`, import.meta.url), 'utf8');
  const imports = (f, what) => new RegExp(`^\\s*import[^;]*${what}`, 'm').test(read(f));

  // SarfCore and SarfQuiz cannot see the app's Settings.
  const belowSettings = [
    'lexicon/lexicon-service.js', 'lexicon/root.js', 'lexicon/roots.js',
    'quiz/word-pool.js', 'quiz/quiz-plan.js', 'quiz/drills.js', 'quiz/relevance.js',
    'quiz/quiz-run.js', 'quiz/grading.js', 'quiz/question.js', 'quiz/word-spec.js',
    'conjugation/conjugation-service.js', 'meaning-service.js',
  ];
  const leaks = belowSettings.filter((f) => imports(f, "settings/settings.js|from '\\.\\./settings"));
  check(leaks.length === 0,
    `P1.1: nothing in lexicon/, quiz/ or conjugation/ imports settings (${leaks.join(', ') || 'clean'})`);

  // FORM_META is grammar data. Only its own file and the service may read it.
  const formMetaReaders = [
    'quiz/word-pool.js', 'quiz/drills.js', 'quiz/builders/derived.js',
    'quiz/relevance.js', 'quiz/parse-axes.js', 'quiz/builders/parse.js', 'quiz/builders/produce.js',
    'quiz/builders/from-meaning.js',
  ].filter((f) => /FORM_META/.test(read(f)));
  check(formMetaReaders.length === 0,
    `P1.2: nothing in quiz/ reads FORM_META — conjugates()/hasPassive() own it (${formMetaReaders.join(', ') || 'clean'})`);
}

// Tables browser feed: full charts, correct row counts
check(Object.keys(fullTableChart(kataba, 'I', 'madi_malum')).length === 14, 'full madi table has 14 rows');
check(Object.keys(fullTableChart(kataba, 'I', 'amr_malum')).length === 6, 'amr table has 6 rows');
check(Object.keys(fullTableChart(qala, 'I', 'mudari_malum_raf')).length === 14, 'fixture table serves all 14 rows');
check(availableCharts(kataba, 'I').length === 9, 'kataba I has all nine charts');
check(availableCharts(byRoot('جلس'), 'I').length === 5, 'lāzim root has no majhūl charts');
check(availableCharts(qala, 'I').length === 9,
  'قول now serves all nine charts — the engine covers the two its fixtures never did');

// Multi-select doer: تَكْتُبُ is both "she" (3fs) and "you m" (2ms)
{
  const rendered = SLOTS.map((s) => conjugateChart(kataba, 'I', 'mudari_malum_raf', s));
  const target = conjugateChart(kataba, 'I', 'mudari_malum_raf', '3fs');
  const matches = SLOTS.filter((s, i) => rendered[i] === target);
  check(matches.length === 2 && matches.includes('3fs') && matches.includes('2ms'),
    'تَكْتُبُ renders identically for 3fs and 2ms');
}

// The doer ROW of a parse card must mark every matching pronoun correct, and
// its options must carry valueKeys. Same assertion as when doer was its own
// question — the row is where the rule lives now (D-72).
{
  let sawMulti = false;
  let allConsistent = true;
  for (let i = 0; i < 40 && !sawMulti; i++) {
    const drill = buildDrill(DRILL_PRESETS[0], PLAYABLE);
    for (const q of drill) {
      const row = q.response.axes.find((r) => r.axis === 'doer');
      if (!row) continue;
      const consistent = row.correct.every(
        (slot) => conjugateChart(byRoot(q.identity.rootKey), q.identity.formId,
          chartKey(q.identity), slot) === q.prompt.text,
      );
      allConsistent &&= consistent && row.correct.length >= 1
        && row.options.every((o) => 'valueKey' in o);
      if (row.correct.length > 1) sawMulti = true;
    }
  }
  check(allConsistent, 'every doer correct option really conjugates to the shown word');
  check(sawMulti, 'multi-answer doer rows occur (identical forms become extra answers)');
}

// Voice questions where both voices render the SAME word must mark BOTH correct.
// Two independent causes, one per verb type, so both are pinned: the muḍāʿaf's
// idghām swallows the ʿayn vowel (يُمَاسُّ) and the ajwaf's māḍī drops the ʿayn
// (خِفْتَ). A sound root must be unaffected and keep its single answer.
// THE EXPECTATION IS UNCHANGED from when this was voiceQuestion; only the thing
// under test moved. The rule is now the `voice` row of PARSE_AXES, and it is
// tested directly rather than through a builder — an axis row is a rule about a
// drawn word, and a hand-made drawn word is the smallest thing that exercises it.
{
  const bothVoices = poolOf({
    quizType: 'identify', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'],
    moods: ['raf'], forms: ['I', 'III'], types: ['salim', 'mudaaf', 'ajwaf_waw', 'ajwaf_ya'],
  });
  const voiceAxis = axisById('voice');
  const voiceCorrect = (rootKey, formId, tense, voice, mood, slot) => {
    const spec = { root: byRoot(rootKey), formId, tense, voice, mood };
    return voiceAxis.correctKeys(bothVoices, { spec, slot, word: conjugateSpec(spec, slot) });
  };

  const collapsed = [
    voiceCorrect('مسس', 'III', 'mudari', 'malum', 'raf', '3ms'),
    voiceCorrect('خوف', 'I', 'madi', 'malum', null, '2ms'),
    voiceCorrect('بيع', 'I', 'madi', 'majhul', null, '2ms'),
  ];
  check(collapsed.every((c) => c.length === 2 && c.includes('malum') && c.includes('majhul')),
    'a word written alike in both voices marks both voices correct');
  check(voiceAxis.select === 'many',
    'the voice row is multi-select, so a collapse has somewhere to be said');

  const distinct = [
    voiceCorrect('نصر', 'I', 'madi', 'malum', null, '3ms'),
    voiceCorrect('نصر', 'I', 'mudari', 'majhul', 'raf', '3ms'),
  ];
  check(distinct.every((c) => c.length === 1),
    'a word whose voices differ keeps exactly one right answer');
  check(distinct[0][0] === 'malum' && distinct[1][0] === 'majhul',
    'and it is the voice the word was drawn in');
}

// A word written alike in two forms marks BOTH forms correct, and the Form row
// stays one-pick, so either chip alone answers it. Form I's and Form IV's
// present passive are one word: يُكْتَبُ is كتب in both. Only forms the card
// offers count, and a word whose forms differ keeps its own alone.
{
  const iAndIv = poolOf({
    quizType: 'identify', tenses: ['mudari'], voices: ['malum', 'majhul'],
    moods: ['raf'], forms: ['I', 'IV'], types: ['salim'],
  });
  const iAndIi = poolOf({
    quizType: 'identify', tenses: ['mudari'], voices: ['malum', 'majhul'],
    moods: ['raf'], forms: ['I', 'II'], types: ['salim'],
  });
  const formAxis = axisById('form');
  const drawnAs = (formId, voice) => {
    const spec = { root: kataba, formId, tense: 'mudari', voice, mood: 'raf' };
    return { spec, slot: '3ms', word: conjugateSpec(spec, '3ms') };
  };
  const yuktabu = drawnAs('I', 'majhul');
  const bothForms = formAxis.correctKeys(iAndIv, yuktabu);
  check(yuktabu.word === 'يُكْتَبُ' && bothForms.length === 2 && bothForms.includes('I') && bothForms.includes('IV'),
    'يُكْتَبُ is Form I and Form IV alike, so both forms are correct');
  const yuktabuFromIv = drawnAs('IV', 'majhul');
  check(yuktabuFromIv.word === yuktabu.word && formAxis.correctKeys(iAndIv, yuktabuFromIv).join() === bothForms.join(),
    'and so whichever of the two forms it was drawn from');
  check(formAxis.correctKeys(iAndIi, yuktabu).join() === 'I',
    'only the forms the card offers count: with I and II, يُكْتَبُ is Form I alone');
  check(formAxis.correctKeys(iAndIv, drawnAs('I', 'malum')).join() === 'I',
    'يَكْتُبُ is spelt differently in Form IV, so it keeps Form I alone');
  check(formAxis.select === 'one', 'the Form row stays one-pick');

  const formRow = { axis: 'form', select: 'one', options: formAxis.options(iAndIv), correct: bothForms };
  const card = { response: { mode: 'parse', axes: [formRow] } };
  check(grade(card, { form: ['IV'] }).parts[0].correct && grade(card, { form: ['I'] }).parts[0].correct,
    'either form alone grades the Form row right');
  check(!grade(card, { form: ['I', 'IV'] }).parts[0].correct,
    'and both at once is no answer: a one-pick row takes one chip');
  const undeclared = { response: { mode: 'parse', axes: [{ ...formRow, select: undefined }] } };
  check(errorOf(() => grade(undeclared, { form: ['I'] }))?.includes('the form row must declare one pick or many'),
    'a parse row that declares neither pick throws, rather than be judged one way or the other');
}

// A word written alike in two tenses marks BOTH tenses correct, and the Tense
// row stays one-pick, so either chip alone answers it: تَكَاتَبُوا (كتب VI) is
// past هُمْ and command أَنْتُمْ. Only tenses the card offers count, in any chart
// of theirs the pool holds. The doer row names every reading's pronoun, so it
// wants هُمْ and أَنْتُمْ both.
{
  const pastAndCommand = poolOf({
    quizType: 'identify', tenses: ['madi', 'amr'], voices: ['malum'], moods: ['raf'], forms: ['VI'], types: ['salim'],
  });
  const pastAndPresent = poolOf({
    quizType: 'identify', tenses: ['madi', 'mudari'], voices: ['malum'], moods: ['raf'], forms: ['VI'], types: ['salim'],
  });
  const tenseAxis = axisById('tense');
  const doerAxis = axisById('doer');
  const drawnAs = (formId, tense, voice, mood, slot) => {
    const spec = { root: kataba, formId, tense, voice, mood };
    return { spec, slot, word: conjugateSpec(spec, slot) };
  };
  const takatabuPast = drawnAs('VI', 'madi', 'malum', null, '3mp');
  const takatabuCommand = drawnAs('VI', 'amr', 'malum', null, '2mp');
  const bothTenses = tenseAxis.correctKeys(pastAndCommand, takatabuPast);
  check(takatabuPast.word === 'تَكَاتَبُوا' && takatabuCommand.word === takatabuPast.word
    && bothTenses.join() === 'madi,amr' && tenseAxis.correctKeys(pastAndCommand, takatabuCommand).join() === 'madi,amr',
  'تَكَاتَبُوا is past and command alike, so both tenses are correct, whichever it was drawn as');
  check(tenseAxis.correctKeys(pastAndPresent, takatabuPast).join() === 'madi',
    'only the tenses the card offers count: with past and present, تَكَاتَبُوا is past alone');
  check(tenseAxis.correctKeys(pastAndCommand, drawnAs('VI', 'madi', 'malum', null, '3ms')).join() === 'madi',
    'تَكَاتَبَ is spelt differently in the command, so it keeps the past alone');
  // Any chart of the other tense counts: أُكْتِبَ, past passive هُوَ, is the
  // present active manṣūb أَنَا, but not in a quiz without naṣb.
  const ukItiba = drawnAs('IV', 'madi', 'majhul', null, '3ms');
  const withNasb = poolOf({
    quizType: 'identify', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'],
    moods: ['raf', 'nasb'], forms: ['IV'], types: ['salim'],
  });
  const rafOnly = poolOf({
    quizType: 'identify', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'],
    moods: ['raf'], forms: ['IV'], types: ['salim'],
  });
  check(ukItiba.word === 'أُكْتِبَ' && tenseAxis.correctKeys(withNasb, ukItiba).join() === 'madi,mudari'
    && tenseAxis.correctKeys(rafOnly, ukItiba).join() === 'madi',
  'a past passive spelt as a present active manṣūb is both tenses, but only where the card has naṣb');
  check(tenseAxis.select === 'one', 'the Tense row stays one-pick');

  const tenseRow = { axis: 'tense', select: 'one', options: tenseAxis.options(pastAndCommand), correct: bothTenses };
  const tenseCard = { response: { mode: 'parse', axes: [tenseRow] } };
  check(grade(tenseCard, { tense: ['madi'] }).parts[0].correct && grade(tenseCard, { tense: ['amr'] }).parts[0].correct
    && !grade(tenseCard, { tense: ['madi', 'amr'] }).parts[0].correct,
  'either tense alone grades the Tense row right, and both at once is no answer');

  // CHOICE (the doer): every reading names its pronoun, so the row wants both.
  const doerPast = doerAxis.correctKeys(pastAndCommand, takatabuPast);
  const doerCommand = doerAxis.correctKeys(pastAndCommand, takatabuCommand);
  check(doerPast.join() === '3mp,2mp' && doerCommand.join() === '2mp,3mp'
    && doerAxis.correctKeys(withNasb, ukItiba).join() === '3ms,1s',
  'the doer row names every tense\'s pronoun: تَكَاتَبُوا is هُمْ and أَنْتُمْ, أُكْتِبَ is هُوَ and أَنَا');
  const commandChips = doerAxis.options(pastAndCommand, takatabuCommand).map((o) => o.valueKey);
  check(commandChips.length === 4 && commandChips.includes('3mp') && commandChips.includes('2mp'),
    'drawn as the command, the doer row offers هُمْ, which the command has no cell for, among four chips');

  const live = relevance(pastAndCommand).live;
  const card = parseQuestion({ ...pastAndCommand, draw: () => takatabuPast }, live);
  check(card.feedback.meaning === 'they (m, 3+) wrote to one another'
    && card.feedback.explanation.endsWith('One written form, several readings: tense and who the doer is.'),
  `the sheet reads the drawn cell and names the Tense row as collapsed — ${card.feedback.explanation}`);
}

// A word spelt alike in two tenses: the Voice and Iʿrāb rows name every
// reading's value, as the doer row does. أُكْتِبَ (كتب IV) is past majhūl هُوَ,
// mabnī, and present maʿlūm manṣūb أَنَا, so its Voice wants both voices and its
// Iʿrāb mabnī and manṣūb. مُدَّ (مدد I) is past majhūl هُوَ and the command
// أَنْتَ, so its Voice wants both. Both rows stay select-all.
{
  const formIv = poolOf({
    quizType: 'identify', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'],
    moods: ['raf', 'nasb'], forms: ['IV'], types: ['salim'],
  });
  const formIvRafOnly = poolOf({
    quizType: 'identify', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'],
    moods: ['raf'], forms: ['IV'], types: ['salim'],
  });
  const doubled = poolOf({
    quizType: 'identify', tenses: ['madi', 'amr'], voices: ['malum', 'majhul'], moods: ['raf'], forms: ['I'],
    types: ['mudaaf'],
  });
  const voiceAxis = axisById('voice');
  const moodAxis = axisById('mood');
  const drawnAs = (root, formId, tense, voice, mood, slot) => {
    const spec = { root, formId, tense, voice, mood };
    return { spec, slot, word: conjugateSpec(spec, slot) };
  };
  const ukItibaPast = drawnAs(kataba, 'IV', 'madi', 'majhul', null, '3ms');
  const ukItibaPresent = drawnAs(kataba, 'IV', 'mudari', 'malum', 'nasb', '1s');
  check(ukItibaPast.word === 'أُكْتِبَ' && ukItibaPresent.word === ukItibaPast.word
    && [ukItibaPast, ukItibaPresent].every((d) => voiceAxis.correctKeys(formIv, d).join() === 'malum,majhul'),
  'أُكْتِبَ is past majhūl and present maʿlūm, so its Voice row wants both, whichever it was drawn as');
  check([ukItibaPast, ukItibaPresent].every((d) => moodAxis.correctKeys(formIv, d).join() === 'nasb,mabni'),
    'and its Iʿrāb row wants manṣūb and mabnī, whichever it was drawn as');
  check(voiceAxis.correctKeys(formIvRafOnly, ukItibaPast).join() === 'majhul'
    && moodAxis.correctKeys(formIvRafOnly, ukItibaPast).join() === 'mabni',
  'only a reading the card offers counts: in a quiz without naṣb, أُكْتِبَ is majhūl and mabnī alone');
  const madda = byRoot('مدد');
  const muddaPast = drawnAs(madda, 'I', 'madi', 'majhul', null, '3ms');
  const muddaCommand = drawnAs(madda, 'I', 'amr', 'malum', null, '2ms');
  check(muddaPast.word === 'مُدَّ' && muddaCommand.word === muddaPast.word
    && [muddaPast, muddaCommand].every((d) => voiceAxis.correctKeys(doubled, d).join() === 'malum,majhul'
      && moodAxis.correctKeys(doubled, d).join() === 'mabni'),
  'مُدَّ is past majhūl and the command, so its Voice row wants both, and its Iʿrāb mabnī alone');
  check(voiceAxis.select === 'many' && moodAxis.select === 'many', 'the Voice and Iʿrāb rows stay select-all');

  const live = relevance(formIv).live;
  const card = parseQuestion({ ...formIv, draw: () => ukItibaPresent }, live);
  const rowOf = (axis) => card.response.axes.find((r) => r.axis === axis);
  check(rowOf('tense').correct.join() === 'madi,mudari' && rowOf('mood').correct.join() === 'nasb,mabni'
    && rowOf('voice').correct.join() === 'malum,majhul' && rowOf('doer').correct.join() === '1s,3ms',
  'the four rows agree on أُكْتِبَ\'s two readings: past or present, manṣūb and mabnī, both voices, أَنَا and هُوَ');
  check(card.feedback.meaning === 'I will not dictate to'
    && card.feedback.explanation.endsWith('One written form, several readings: tense and iʿrāb and voice and who the doer is.'),
  `the sheet reads the drawn cell and names four rows as collapsed — ${card.feedback.explanation}`);
  check(!grade(card, { tense: ['madi'], mood: ['mabni'], voice: ['majhul'], doer: ['3ms'] }).correct
    && grade(card, { tense: ['madi'], mood: ['nasb', 'mabni'], voice: ['malum', 'majhul'], doer: ['3ms', '1s'] }).correct,
  'the past reading alone scores nothing: the card is right where every reading is picked');
}

// The iʿrāb row's mabnī chip — 🔒 D-75. Four cells in ten take no iʿrāb at all,
// and before the parse card those cells simply could not be asked about.
{
  const moodPool = poolOf({
    quizType: 'identify', tenses: ['madi', 'mudari', 'amr'], voices: ['malum'],
    moods: ['raf', 'nasb', 'jazm'], forms: ['I'], types: ['salim'],
  });
  const moodAxis = axisById('mood');
  const moodCorrect = (rootKey, tense, mood, slot) => {
    const spec = { root: byRoot(rootKey), formId: 'I', tense, voice: 'malum', mood };
    return moodAxis.correctKeys(moodPool, { spec, slot, word: conjugateSpec(spec, slot) });
  };
  check(moodCorrect('نصر', 'madi', null, '3ms').join() === 'mabni',
    'a māḍī is mabnī — it bears no iʿrāb');
  check(moodCorrect('نصر', 'amr', null, '2ms').join() === 'mabni',
    'an amr is mabnī too');
  check(moodCorrect('نصر', 'mudari', 'raf', '3fp').join() === 'mabni',
    'nūn al-niswa is mabnī even in the muḍāriʿ (SEEGAH_TYPES already said so)');
  check(moodCorrect('نصر', 'mudari', 'raf', '3ms').join() === 'raf',
    'a muʿrab muḍāriʿ in rafʿ answers rafʿ alone');
  // The whole reason the row is multi-select: نَصَرَا-shaped duals spell naṣb
  // and jazm identically, which single-select had to throw the cell away to
  // avoid. 46.4% of non-mabnī muḍāriʿ cells do this.
  const dual = moodCorrect('نصر', 'mudari', 'nasb', '3md');
  check(dual.includes('nasb') && dual.includes('jazm'),
    'a dual spells naṣb and jazm alike, so both are correct');
  check(moodAxis.options(moodPool).some((o) => o.valueKey === 'mabni'),
    'the mabnī chip is always offered — any cell may turn out to take no iʿrāb');

  // A mabnī muḍāriʿ's sheet: its mabnī chip names every mood the row offers,
  // so the chart it was drawn from is no fact about it. يَنْصُرْنَ drawn from
  // the manṣūb chart reads as the first of them, rafʿ, with no لَنْ to explain,
  // and its parse line says مَبْنِيّ. The pool hands parseQuestion the word.
  const live = relevance(moodPool).live;
  const cardFor = (tense, mood, slot) => {
    const spec = { root: byRoot('نصر'), formId: 'I', tense, voice: 'malum', mood };
    return parseQuestion({ ...moodPool, draw: () => ({ spec, slot, word: conjugateSpec(spec, slot) }) }, live);
  };
  const yansurna = cardFor('mudari', 'nasb', '3fp');
  check(live.some((a) => a.id === 'mood')
    && yansurna.response.axes.find((r) => r.axis === 'mood').correct.join() === 'mabni',
  'يَنْصُرْنَ is asked its iʿrāb, and it is mabnī');
  check(yansurna.feedback.meaning === 'they (f, 3+) help / will help',
    `a mabnī muḍāriʿ from the manṣūb chart reads in the first mood its chip names — ${yansurna.feedback.meaning}`);
  check(yansurna.feedback.explanation.includes('· مَعْلُوم · مَبْنِيّ · هُنَّ,'),
    `and its parse line says مَبْنِيّ, not مَنْصُوب — ${yansurna.feedback.explanation}`);
  const yansura = cardFor('mudari', 'nasb', '3ms');
  check(yansura.feedback.meaning === 'he will not help' && yansura.feedback.explanation.includes('· مَنْصُوب · هُوَ,'),
    'a muʿrab muḍāriʿ still reads and names its own mood');
  const nasarna = cardFor('madi', null, '3fp');
  check(nasarna.feedback.meaning === 'they (f, 3+) helped' && !nasarna.feedback.explanation.includes('مَبْنِيّ'),
    'nothing changes for the māḍī: its line names no iʿrāb');
  // With one mood the iʿrāb row is retired and no chip names the others, so
  // يَنْصُرْنَ in a naṣb-only quiz keeps its drawn chart's reading.
  const nasbOnly = poolOf({
    quizType: 'identify', tenses: ['mudari'], voices: ['malum'],
    moods: ['nasb'], forms: ['I'], types: ['salim'],
  });
  const nasbLive = relevance(nasbOnly).live;
  const nasbSpec = { root: byRoot('نصر'), formId: 'I', tense: 'mudari', voice: 'malum', mood: 'nasb' };
  const yansurnaNasbOnly = parseQuestion(
    { ...nasbOnly, draw: () => ({ spec: nasbSpec, slot: '3fp', word: conjugateSpec(nasbSpec, '3fp') }) }, nasbLive);
  check(!nasbLive.some((a) => a.id === 'mood') && yansurnaNasbOnly.feedback.meaning === 'they (f, 3+) will not help',
    `with no iʿrāb row a mabnī muḍāriʿ keeps its drawn chart's reading — ${yansurnaNasbOnly.feedback.meaning}`);
  // The row is asked only of a pool with two moods, so one offering no mood is a bug.
  const mabniAlone = { ...moodAxis, options: (pool) => moodAxis.options(pool).filter((o) => o.valueKey === 'mabni') };
  const spec = { root: byRoot('نصر'), formId: 'I', tense: 'mudari', voice: 'malum', mood: 'raf' };
  const drawYansurna = () => ({ spec, slot: '3fp', word: conjugateSpec(spec, '3fp') });
  check(errorOf(() => parseQuestion({ ...moodPool, draw: drawYansurna }, [mabniAlone]))
    ?.includes('يَنْصُرْنَ is a mabnī present on an iʿrāb row that offers no mood'),
  'a mabnī muḍāriʿ on an iʿrāb row that offers no mood throws');
}

// Drill shape: N words, ONE CARD EACH — 🔒 D-80. It used to be N words × the
// first three live kinds, with a "Word 3 / 5" tag so the screen could say which
// word you were still on. One word is one card now, so the count IS the word
// count and the tag is what the progress bar already shows.
for (const preset of DRILL_PRESETS.filter((p) => presetAvailable(p, PLAYABLE))) {
  const quiz = buildDrill(preset, PLAYABLE);
  const shapeOk = quiz.length === WORDS_PER_DRILL
    && quiz.every((q) => q.prompt.gloss && q.feedback.meaning
      && q.identity.rootKey && q.identity.verbType
      && q.response.mode === 'parse' && q.response.axes.length >= 1
      && q.response.axes.every((r) => r.correct.length >= 1
        && r.options.every((o) => 'valueKey' in o)));
  check(shapeOk, `drill ${preset.id}: exactly ${WORDS_PER_DRILL} parse cards`);
  check(quiz.every((q) => q.tag === undefined),
    `drill ${preset.id}: no bundle tag — one word is one card (D-80)`);
}
for (const formId of MAZEED_IDS.filter(mazeedPresetAvailable)) {
  const quiz = buildDrill(mazeedPreset(formId), PLAYABLE);
  check(quiz.length === WORDS_PER_DRILL
    && quiz.every((q) => q.identity.formId === formId), `mazeed drill ${formId}`);
}
check(!mazeedPresetAvailable('IX'), 'IX drill unavailable (recognition-only)');

// Fixed quiz + endless stream
{
  const plan = { forms: ['I', 'II', 'X'], types: ['salim'], count: 12 };
  const fixed = buildQuiz(plan);
  check(fixed.length === 12, 'fixed quiz delivers the requested count');

  const stream = questionStream(poolOf(plan));
  const drawn = [];
  for (const q of stream) { drawn.push(q); if (drawn.length >= 40) break; }
  check(drawn.length === 40, 'endless stream keeps producing (40 pulled)');
  // "Complete" means something different per response mode, which is the point
  // of the mode being carried: a parse card's answer key is per row.
  const hasAnswerKey = (q) => (q.response.mode === 'parse'
    ? q.response.axes.length >= 1 && q.response.axes.every((r) => r.correct.length >= 1)
    : q.response.correct.length >= 1);
  check(drawn.every((q) => q.category && q.prompt.text && hasAnswerKey(q)),
    'every streamed question is complete');
}

// ---------------------------------------------------------------------------
// Muḍāʿaf parity suite (phase P2)
//
// These charts are typed out by hand from the paper tables, independently of
// the templates in mudaaf-grammar.js. The engine ships only if it reproduces
// every cell — that is the promotion bar in the build plan, and this is it.
//
// The thing to check while reading: where each chart flips between the merged
// form (مَدَّ) and the unfolded one (مَدَدْتُ). It always flips exactly where
// the ending puts a sukūn on the lām.
// ---------------------------------------------------------------------------
const madd = byRoot('مدد');
const radd = byRoot('ردد');
const zalla = byRoot('ظلل');

const parity = (root, formId, chartId, expected, label) => {
  const table = fullTableChart(root, formId, chartId) ?? {};
  const slots = slotsFor(chartId);
  const wrong = slots.filter((s) => nfc(table[s]) !== nfc(expected[s]));
  check(wrong.length === 0,
    `${label}: ${wrong.map((s) => `${s} got ${table[s]} want ${expected[s]}`).join(', ')}`);
};

parity(madd, 'I', 'madi_malum', {
  '3ms': 'مَدَّ',     '3md': 'مَدَّا',      '3mp': 'مَدُّوا',
  '3fs': 'مَدَّتْ',   '3fd': 'مَدَّتَا',    '3fp': 'مَدَدْنَ',
  '2ms': 'مَدَدْتَ',  '2md': 'مَدَدْتُمَا', '2mp': 'مَدَدْتُم',
  '2fs': 'مَدَدْتِ',  '2fd': 'مَدَدْتُمَا', '2fp': 'مَدَدْتُنَّ',
  '1s': 'مَدَدْتُ',   '1p': 'مَدَدْنَا',
}, 'مدّ I māḍī maʿlūm');

parity(madd, 'I', 'madi_majhul', {
  '3ms': 'مُدَّ',     '3md': 'مُدَّا',      '3mp': 'مُدُّوا',
  '3fs': 'مُدَّتْ',   '3fd': 'مُدَّتَا',    '3fp': 'مُدِدْنَ',
  '2ms': 'مُدِدْتَ',  '2md': 'مُدِدْتُمَا', '2mp': 'مُدِدْتُم',
  '2fs': 'مُدِدْتِ',  '2fd': 'مُدِدْتُمَا', '2fp': 'مُدِدْتُنَّ',
  '1s': 'مُدِدْتُ',   '1p': 'مُدِدْنَا',
}, 'مدّ I māḍī majhūl');

parity(madd, 'I', 'mudari_malum_raf', {
  '3ms': 'يَمُدُّ',   '3md': 'يَمُدَّانِ',  '3mp': 'يَمُدُّونَ',
  '3fs': 'تَمُدُّ',   '3fd': 'تَمُدَّانِ',  '3fp': 'يَمْدُدْنَ',
  '2ms': 'تَمُدُّ',   '2md': 'تَمُدَّانِ',  '2mp': 'تَمُدُّونَ',
  '2fs': 'تَمُدِّينَ', '2fd': 'تَمُدَّانِ', '2fp': 'تَمْدُدْنَ',
  '1s': 'أَمُدُّ',    '1p': 'نَمُدُّ',
}, 'مدّ I muḍāriʿ maʿlūm rafʿ');

parity(madd, 'I', 'mudari_malum_nasb', {
  '3ms': 'يَمُدَّ',   '3md': 'يَمُدَّا',    '3mp': 'يَمُدُّوا',
  '3fs': 'تَمُدَّ',   '3fd': 'تَمُدَّا',    '3fp': 'يَمْدُدْنَ',
  '2ms': 'تَمُدَّ',   '2md': 'تَمُدَّا',    '2mp': 'تَمُدُّوا',
  '2fs': 'تَمُدِّي',  '2fd': 'تَمُدَّا',    '2fp': 'تَمْدُدْنَ',
  '1s': 'أَمُدَّ',    '1p': 'نَمُدَّ',
}, 'مدّ I muḍāriʿ maʿlūm naṣb');

// A MERGING form puts no sukūn on its lām in the majzūm: MUDAAF_ENDINGS gives
// the jazm the manṣūb row, so لَمْ يَمُدَّ rather than لَمْ يَمْدُدْ. Both are
// classical; this is the reading the engine commits to, which makes the majzūm
// table identical to the manṣūb one except for what governs it.
// Forms II and V are NOT merging forms and do take the sukūn — see the block
// below this root's charts.
parity(madd, 'I', 'mudari_malum_jazm', {
  '3ms': 'يَمُدَّ',   '3md': 'يَمُدَّا',    '3mp': 'يَمُدُّوا',
  '3fs': 'تَمُدَّ',   '3fd': 'تَمُدَّا',    '3fp': 'يَمْدُدْنَ',
  '2ms': 'تَمُدَّ',   '2md': 'تَمُدَّا',    '2mp': 'تَمُدُّوا',
  '2fs': 'تَمُدِّي',  '2fd': 'تَمُدَّا',    '2fp': 'تَمْدُدْنَ',
  '1s': 'أَمُدَّ',    '1p': 'نَمُدَّ',
}, 'مدّ I muḍāriʿ maʿlūm jazm — manṣūb row, no fakk');

parity(madd, 'I', 'mudari_majhul_raf', {
  '3ms': 'يُمَدُّ',   '3md': 'يُمَدَّانِ',  '3mp': 'يُمَدُّونَ',
  '3fs': 'تُمَدُّ',   '3fd': 'تُمَدَّانِ',  '3fp': 'يُمْدَدْنَ',
  '2ms': 'تُمَدُّ',   '2md': 'تُمَدَّانِ',  '2mp': 'تُمَدُّونَ',
  '2fs': 'تُمَدِّينَ', '2fd': 'تُمَدَّانِ', '2fp': 'تُمْدَدْنَ',
  '1s': 'أُمَدُّ',    '1p': 'نُمَدُّ',
}, 'مدّ I muḍāriʿ majhūl rafʿ');

// The amr IS the majzūm muḍāriʿ minus its prefix, so a merging form's amr
// follows its majzūm: merged with a fatḥa (مُدَّ) rather than unfolded on a
// sukūn (اُمْدُدْ). Both are classical; this is the reading MUDAAF_ENDINGS
// commits to. 2fp still unfolds — nūn al-niswa, exactly as in تَمْدُدْنَ — and
// takes back the hamzat al-waṣl its sākin opening needs.
parity(madd, 'I', 'amr_malum', {
  '2ms': 'مُدَّ',     '2md': 'مُدَّا',      '2mp': 'مُدُّوا',
  '2fs': 'مُدِّي',    '2fd': 'مُدَّا',      '2fp': 'اُمْدُدْنَ',
}, 'مدّ I amr');

// bāb 2 (ḍaraba): the merge hides a fatḥa in the past and a kasra in the
// present — both reappear on unfolding.
parity(zalla, 'I', 'madi_malum', {
  '3ms': 'ظَلَّ',     '3md': 'ظَلَّا',      '3mp': 'ظَلُّوا',
  '3fs': 'ظَلَّتْ',   '3fd': 'ظَلَّتَا',    '3fp': 'ظَلَلْنَ',
  '2ms': 'ظَلَلْتَ',  '2md': 'ظَلَلْتُمَا', '2mp': 'ظَلَلْتُم',
  '2fs': 'ظَلَلْتِ',  '2fd': 'ظَلَلْتُمَا', '2fp': 'ظَلَلْتُنَّ',
  '1s': 'ظَلَلْتُ',   '1p': 'ظَلَلْنَا',
}, 'ظلّ I māḍī maʿlūm (bāb 2)');

// ---------------------------------------------------------------------------
// Forms II and V take the sukūn the merging forms refuse.
//
// MUDAAF_ENDINGS gives the jazm the manṣūb row because a merged lām cannot
// carry a sukūn — but II and V never merge: their own shadda sits between the
// ʿayn and the lām (مُظَلِّل, مُتَرَدِّد), leaving the lām a free letter that
// takes a sukūn like any sound verb's. The endings carry a per-form override
// for exactly those two, and the amr inherits it by reading the majzūm row.
//
// Found by the qutrub cross-check at form II (verification/PLAN.md); 40 cells
// across five roots were writing a fatḥa where a sukūn belongs.
// ---------------------------------------------------------------------------
{
  const jazm = (rk, f, voice) =>
    conjugateChart(byRoot(rk), f, `mudari_${voice}_jazm`, '3ms');
  const amr = (rk, f) => conjugateChart(byRoot(rk), f, 'amr_malum', '2ms');

  const takesSukun = [
    [jazm('ظلل', 'II', 'malum'), 'يُظَلِّلْ'],
    [jazm('ظلل', 'II', 'majhul'), 'يُظَلَّلْ'],
    [amr('ظلل', 'II'), 'ظَلِّلْ'],
    [jazm('مرر', 'II', 'malum'), 'يُمَرِّرْ'],
    [jazm('ردد', 'V', 'malum'), 'يَتَرَدَّدْ'],
    [amr('ردد', 'V'), 'تَرَدَّدْ'],
    [jazm('حبب', 'V', 'malum'), 'يَتَحَبَّبْ'],
  ];
  for (const [got, want] of takesSukun) {
    check(nfc(got) === nfc(want),
      `a non-merging muḍāʿaf form takes the sukūn: got ${got} want ${want}`);
  }

  // The merging forms must be untouched by that override — this is the half a
  // fix like this breaks silently, since both readings look plausible in
  // isolation. Every form the lexicon declares except II and V.
  const keepsFatha = [
    [jazm('مدد', 'I', 'malum'), 'يَمُدَّ'],
    [amr('مدد', 'I'), 'مُدَّ'],
    [jazm('مدد', 'IV', 'malum'), 'يُمِدَّ'],
    [jazm('مدد', 'VIII', 'malum'), 'يَمْتَدَّ'],
    [jazm('مدد', 'X', 'malum'), 'يَسْتَمِدَّ'],
    [jazm('مسس', 'III', 'malum'), 'يُمَاسَّ'],
    [jazm('حبب', 'VI', 'malum'), 'يَتَحَابَّ'],
    [jazm('قدد', 'VII', 'malum'), 'يَنْقَدَّ'],
  ];
  for (const [got, want] of keepsFatha) {
    check(nfc(got) === nfc(want),
      `a merging muḍāʿaf form keeps the fatḥa: got ${got} want ${want}`);
  }
}

parity(zalla, 'I', 'mudari_malum_raf', {
  '3ms': 'يَظِلُّ',   '3md': 'يَظِلَّانِ',  '3mp': 'يَظِلُّونَ',
  '3fs': 'تَظِلُّ',   '3fd': 'تَظِلَّانِ',  '3fp': 'يَظْلِلْنَ',
  '2ms': 'تَظِلُّ',   '2md': 'تَظِلَّانِ',  '2mp': 'تَظِلُّونَ',
  '2fs': 'تَظِلِّينَ', '2fd': 'تَظِلَّانِ', '2fp': 'تَظْلِلْنَ',
  '1s': 'أَظِلُّ',    '1p': 'نَظِلُّ',
}, 'ظلّ I muḍāriʿ maʿlūm rafʿ (bāb 2)');

// Mazīd: the same rule, one layer out.
const mazeedCases = [
  [madd, 'VIII', 'madi_malum', '3ms', 'اِمْتَدَّ'],
  [madd, 'VIII', 'madi_malum', '1s', 'اِمْتَدَدْتُ'],
  [madd, 'VIII', 'mudari_malum_raf', '3ms', 'يَمْتَدُّ'],
  [madd, 'VIII', 'mudari_malum_raf', '3fp', 'يَمْتَدِدْنَ'],
  [madd, 'X', 'madi_malum', '3ms', 'اِسْتَمَدَّ'],
  [madd, 'X', 'madi_malum', '2ms', 'اِسْتَمْدَدْتَ'],
  [madd, 'X', 'mudari_malum_raf', '3ms', 'يَسْتَمِدُّ'],
  [madd, 'X', 'madi_majhul', '3ms', 'اُسْتُمِدَّ'],
  [madd, 'X', 'mudari_majhul_raf', '3ms', 'يُسْتَمَدُّ'],
  [radd, 'I', 'madi_malum', '3ms', 'رَدَّ'],
  [radd, 'I', 'madi_malum', '1s', 'رَدَدْتُ'],
  [radd, 'I', 'mudari_malum_raf', '3ms', 'يَرُدُّ'],
  [radd, 'VIII', 'madi_malum', '3ms', 'اِرْتَدَّ'],
  [radd, 'VIII', 'mudari_malum_raf', '3ms', 'يَرْتَدُّ'],
  [byRoot('حبب'), 'IV', 'madi_malum', '3ms', 'أَحَبَّ'],
  [byRoot('حبب'), 'IV', 'madi_malum', '1s', 'أَحْبَبْتُ'],
  [byRoot('حبب'), 'IV', 'mudari_malum_raf', '3ms', 'يُحِبُّ'],
  [byRoot('حبب'), 'IV', 'mudari_malum_raf', '3fp', 'يُحْبِبْنَ'],
  [byRoot('حبب'), 'IV', 'mudari_majhul_raf', '3ms', 'يُحَبُّ'],
  [byRoot('حبب'), 'IV', 'amr_malum', '2ms', 'أَحِبَّ'],   // merged, and Form IV keeps its hamzat al-qaṭʿ
  [byRoot('حبب'), 'IV', 'amr_malum', '2mp', 'أَحِبُّوا'],
];
for (const [root, formId, chart, slot, want] of mazeedCases) {
  const got = conjugateChart(root, formId, chart, slot);
  check(nfc(got) === nfc(want),
    `${root.root.join('')} ${formId} ${chart} ${slot}: got ${got} want ${want}`);
}

// Derived nouns: idghām applies wherever ʿayn and lām land adjacent, and
// conspicuously does not where the pattern separates them (مَمْدُود).
const derivedCases = [
  [madd, 'I', 'ismFail', 'مَادّ'],
  [madd, 'I', 'ismMaful', 'مَمْدُود'],
  [madd, 'I', 'masdar', 'مَدّ'],
  [madd, 'X', 'ismFail', 'مُسْتَمِدّ'],
  [madd, 'X', 'ismMaful', 'مُسْتَمَدّ'],
  [madd, 'X', 'masdar', 'اِسْتِمْدَاد'],
  [madd, 'VIII', 'ismFail', 'مُمْتَدّ'],
  [madd, 'VIII', 'masdar', 'اِمْتِدَاد'],
  [byRoot('حبب'), 'IV', 'ismFail', 'مُحِبّ'],
  [byRoot('حبب'), 'IV', 'ismMaful', 'مُحَبّ'],
];
for (const [root, formId, kind, want] of derivedCases) {
  const got = derivedNoun(root, formId, kind);
  check(nfc(got) === nfc(want),
    `${root.root.join('')} ${formId} ${kind}: got ${got} want ${want}`);
}

// Derived nouns for the four weak types (commit 27edeb5). Hand-typed, and picked so
// that every rule in the three new tables is pinned by at least one word:
// mithāl's three ḥaraka rules, ajwaf's hamza and its dropped ayn, nāqiṣ's three
// endings, and the two Form I ism mafʿūls that differ by lexicon type.
const weakDerivedCases = [
  // mithāl — fatḥa keeps the faa, ḍamma rewrites it to waw, kasra to yaa.
  [byRoot('وصل'), 'I', 'ismFail', 'وَاصِل'],
  [byRoot('وصل'), 'I', 'ismMaful', 'مَوْصُول'],     // fatḥa + waw stays a consonant
  [byRoot('وصل'), 'IV', 'ismFail', 'مُوصِل'],       // ḍamma + waw is a madd letter
  [byRoot('وصل'), 'IV', 'masdar', 'إِيصَال'],       // kasra rewrites it to a yaa
  [byRoot('وصل'), 'VIII', 'ismFail', 'مُتَّصِل'],   // the faa vanishes into the taa
  [byRoot('وصل'), 'VIII', 'masdar', 'اِتِّصَال'],
  [byRoot('يقن'), 'IV', 'ismFail', 'مُوقِن'],       // a YAA faa written as a waw
  [byRoot('يقن'), 'X', 'ismFail', 'مُسْتَيْقِن'],   // …but a fatḥa leaves it a yaa
  [byRoot('يقن'), 'X', 'masdar', 'اِسْتِيقَان'],
  [byRoot('يمن'), 'I', 'ismMaful', 'مَيْمُون'],

  // ajwaf — hamza between the alif and the kasra; the ayn dropped elsewhere.
  [byRoot('قول'), 'I', 'ismFail', 'قَائِل'],
  [byRoot('بيع'), 'I', 'ismFail', 'بَائِع'],
  [byRoot('قول'), 'I', 'ismMaful', 'مَقُول'],       // waw ayn ─┬ the ONE derived
  [byRoot('بيع'), 'I', 'ismMaful', 'مَبِيع'],       // yaa ayn ─┘ noun they split on
  [byRoot('خوف'), 'IV', 'ismFail', 'مُخِيف'],
  [byRoot('خوف'), 'IV', 'masdar', 'إِخَافَة'],      // the ayn drops, a taa marbuuta pays
  [byRoot('بيع'), 'VIII', 'ismFail', 'مُبْتَاع'],
  [byRoot('بيع'), 'VIII', 'ismMaful', 'مُبْتَاع'],  // deliberately the same word
  [byRoot('بيع'), 'VIII', 'masdar', 'اِبْتِيَاع'],
  [byRoot('نوم'), 'X', 'masdar', 'اِسْتِنَامَة'],

  // nāqiṣ — ـِي for the fāʿil, ـَى for the mafʿūl, ء on every ـَال maṣdar.
  [byRoot('رمي'), 'I', 'ismFail', 'رَامِي'],
  [byRoot('دعو'), 'I', 'ismFail', 'دَاعِي'],        // waw and yaa lāms agree here…
  [byRoot('رمي'), 'I', 'ismMaful', 'مَرْمِيّ'],     // …and part here, for the same
  [byRoot('دعو'), 'I', 'ismMaful', 'مَدْعُوّ'],     // reason as ajwaf's مَفْعُول
  [byRoot('قضي'), 'VIII', 'ismFail', 'مُقْتَضِي'],
  [byRoot('قضي'), 'VIII', 'ismMaful', 'مُقْتَضَى'],
  [byRoot('قضي'), 'VIII', 'masdar', 'اِقْتِضَاء'],
  [byRoot('قضي'), 'III', 'masdar', 'مُقَاضَاة'],    // the lām becomes an alif
  [byRoot('رضي'), 'IV', 'masdar', 'إِرْضَاء'],
  [byRoot('رضي'), 'VI', 'masdar', 'تَرَاضِي'],      // ḍamma → kasra before the yaa
  [byRoot('سعي'), 'X', 'ismFail', 'مُسْتَسْعِي'],
];
for (const [root, formId, kind, want] of weakDerivedCases) {
  const got = derivedNoun(root, formId, kind);
  check(nfc(got) === nfc(want),
    `${root.root.join('')} ${formId} ${kind}: got ${got} want ${want}`);
}

// Form VIII's infixed taa assimilates into a daal and no engine does that yet,
// so دعو must DECLINE rather than hand back اِدْتِعَاء. The neighbouring root
// proves the refusal is about the faa letter and not about Form VIII at large.
check(DERIVED_NOUN_TYPE_IDS.every((k) => derivedNoun(byRoot('دعو'), 'VIII', k) === null),
  'Form VIII declines where the taa would assimilate, rather than inventing a word');
check(derivedNoun(byRoot('قضي'), 'VIII', 'ismFail') !== null,
  'Form VIII still answers for a faa that does not assimilate');

// Every weak derived noun is clean Arabic — no unreplaced 1/2/3 from a template
// and nothing outside NFC. This is what catches a typo'd template that still
// happens to produce a plausible-looking word.
{
  let clean = true;
  const weak = ['mithal_waw', 'mithal_ya', 'ajwaf_waw', 'ajwaf_ya', 'naqis_waw', 'naqis_ya'];
  for (const root of LEXICON.filter((r) => weak.includes(r.type))) {
    for (const formId of Object.keys(root.forms)) {
      for (const kind of DERIVED_NOUN_TYPE_IDS) {
        const w = derivedNoun(root, formId, kind);
        if (w == null) continue;
        if (w !== w.normalize('NFC') || /[123]/.test(w) || !/^[ء-ٰٕ]+$/.test(w)) {
          clean = false;
          console.log(`  unclean derived: ${root.root.join('')} ${formId} ${kind} → ${w}`);
        }
      }
    }
  }
  check(clean, 'every weak-verb derived noun is clean NFC Arabic with no template digits');
}

// The gap B2 closed: before it, these four types produced ONLY their per-root
// Form I maṣādir. Pin that they now produce the other two kinds as well, so a
// table quietly reverting to {} fails here rather than in a dry quiz.
{
  const weak = ['mithal_waw', 'mithal_ya', 'ajwaf_waw', 'ajwaf_ya', 'naqis_waw', 'naqis_ya'];
  const missing = weak.filter((type) => !LEXICON.some((r) => r.type === type
    && Object.keys(r.forms).some((f) => derivedNoun(r, f, 'ismFail'))));
  check(missing.length === 0,
    `every weak type produces an ism fāʿil — missing: ${missing.join(', ')}`);
}

// ---------------------------------------------------------------------------
// Nāqiṣ mazīd, forms II–X (commit c11be1b). Hand-typed against قضي (a yaa lām) and
// دعو (a waw lām), which is the pairing that matters: in the mazīd forms they
// must conjugate ALIKE, and before these tables landed دعو had no mazīd at all.
// ---------------------------------------------------------------------------

// A ـِي form, whole. Form VIII is the one that exercises everything at once —
// a waṣl hamza, an infixed taa, and a kasra ayn that keeps the lām a real yaa.
parity(byRoot('قضي'), 'VIII', 'madi_malum', {
  '3ms': 'اِقْتَضَى',    '3md': 'اِقْتَضَيَا',      '3mp': 'اِقْتَضَوْا',
  '3fs': 'اِقْتَضَتْ',   '3fd': 'اِقْتَضَتَا',      '3fp': 'اِقْتَضَيْنَ',
  '2ms': 'اِقْتَضَيْتَ', '2md': 'اِقْتَضَيْتُمَا',  '2mp': 'اِقْتَضَيْتُم',
  '2fs': 'اِقْتَضَيْتِ', '2fd': 'اِقْتَضَيْتُمَا',  '2fp': 'اِقْتَضَيْتُنَّ',
  '1s': 'اِقْتَضَيْتُ',  '1p': 'اِقْتَضَيْنَا',
}, 'قضي VIII māḍī maʿlūm');

parity(byRoot('قضي'), 'VIII', 'mudari_malum_raf', {
  '3ms': 'يَقْتَضِي',    '3md': 'يَقْتَضِيَانِ',    '3mp': 'يَقْتَضُونَ',
  '3fs': 'تَقْتَضِي',    '3fd': 'تَقْتَضِيَانِ',    '3fp': 'يَقْتَضِينَ',
  '2ms': 'تَقْتَضِي',    '2md': 'تَقْتَضِيَانِ',    '2mp': 'تَقْتَضُونَ',
  '2fs': 'تَقْتَضِينَ',  '2fd': 'تَقْتَضِيَانِ',    '2fp': 'تَقْتَضِينَ',
  '1s': 'أَقْتَضِي',     '1p': 'نَقْتَضِي',
}, 'قضي VIII muḍāriʿ marfūʿ');

parity(byRoot('قضي'), 'VIII', 'madi_majhul', {
  '3ms': 'اُقْتُضِيَ',   '3md': 'اُقْتُضِيَا',      '3mp': 'اُقْتُضُوا',
  '3fs': 'اُقْتُضِيَتْ', '3fd': 'اُقْتُضِيَتَا',    '3fp': 'اُقْتُضِينَ',
  '2ms': 'اُقْتُضِيتَ',  '2md': 'اُقْتُضِيتُمَا',   '2mp': 'اُقْتُضِيتُم',
  '2fs': 'اُقْتُضِيتِ',  '2fd': 'اُقْتُضِيتُمَا',   '2fp': 'اُقْتُضِيتُنَّ',
  '1s': 'اُقْتُضِيتُ',   '1p': 'اُقْتُضِينَا',
}, 'قضي VIII māḍī majhūl');

// THE WAW LĀM, and the reason this block pairs دعو with قضي. A waw falling
// fourth or later after a fatḥa becomes a yaa, so دعو's mazīd is yaa all
// through — تَدَاعَيْتُ, and تَدَاعَى with alif maqṣūra. Writing radical 3 into
// these templates instead of a literal yaa produced تَدَاعَوْتُ and تَدَاعَا:
// well-formed, consistent, and not words. Form I is the control below.
parity(byRoot('دعو'), 'VI', 'madi_malum', {
  '3ms': 'تَدَاعَى',     '3md': 'تَدَاعَيَا',       '3mp': 'تَدَاعَوْا',
  '3fs': 'تَدَاعَتْ',    '3fd': 'تَدَاعَتَا',       '3fp': 'تَدَاعَيْنَ',
  '2ms': 'تَدَاعَيْتَ',  '2md': 'تَدَاعَيْتُمَا',   '2mp': 'تَدَاعَيْتُم',
  '2fs': 'تَدَاعَيْتِ',  '2fd': 'تَدَاعَيْتُمَا',   '2fp': 'تَدَاعَيْتُنَّ',
  '1s': 'تَدَاعَيْتُ',   '1p': 'تَدَاعَيْنَا',
}, 'دعو VI māḍī maʿlūm — the waw lām turns yaa in the mazīd');

// The control: in FORM I the same root keeps its waw, and its alif is the full
// one. If the rule above ever leaks into form 1, this goes red.
check(nfc(conjugateChart(byRoot('دعو'), 'I', 'madi_malum', '3ms')) === nfc('دَعَا'),
  'form I keeps the waw lām — دَعَا with a full alif, not دَعَى');
check(nfc(conjugateChart(byRoot('دعو'), 'I', 'madi_malum', '1s')) === nfc('دَعَوْتُ'),
  'form I keeps the waw lām in the mutaḥarrik slots too — دَعَوْتُ');

// A ـَى form: the mudari ends in an alif maqṣūra, so نصب reads exactly like رفع
// while a ـِي form takes the fatḥa. This is the split NAQIS_MAZEED_MUDARI_AYN
// exists for, and the mazīd forms have no bāb to read it off.
{
  const nasb = (rk, f) => nfc(conjugateChart(byRoot(rk), f, 'mudari_malum_nasb', '3ms'));
  const raf = (rk, f) => nfc(conjugateChart(byRoot(rk), f, 'mudari_malum_raf', '3ms'));
  check(nasb('قضي', 'VIII') === nfc('يَقْتَضِيَ'),
    `a ـِي mazīd takes the naṣb fatḥa: got ${nasb('قضي', 'VIII')}`);
  check(nasb('رضي', 'VI') === raf('رضي', 'VI'),
    `a ـَى mazīd cannot: naṣb must equal rafʿ, got ${nasb('رضي', 'VI')} vs ${raf('رضي', 'VI')}`);
  check(nasb('رضي', 'IV') === nfc('يُرْضِيَ'),
    `form IV is a ـِي form: got ${nasb('رضي', 'IV')}`);
}

// Jazm and the amr drop the weak letter, in the mazīd exactly as in form I.
{
  const cases = [
    ['قضي', 'VIII', 'mudari_malum_jazm', '3ms', 'يَقْتَضِ'],
    ['قضي', 'VIII', 'amr_malum', '2ms', 'اِقْتَضِ'],
    ['رضي', 'IV', 'amr_malum', '2ms', 'أَرْضِ'],          // form IV keeps its qaṭʿ hamza
    ['رضي', 'VI', 'mudari_malum_jazm', '3ms', 'يَتَرَاضَ'],
    ['سعي', 'X', 'amr_malum', '2ms', 'اِسْتَسْعِ'],
    ['قضي', 'III', 'amr_malum', '2ms', 'قَاضِ'],           // opens on a vowel: no waṣl hamza
  ];
  for (const [rk, f, chart, slot, want] of cases) {
    const got = conjugateChart(byRoot(rk), f, chart, slot);
    check(nfc(got) === nfc(want), `${rk} ${f} ${chart} ${slot}: got ${got} want ${want}`);
  }
}

// Form VII is lāzim and has no passive, exactly as the sound table says.
check(fullTableChart(byRoot('قضي'), 'VII', 'madi_majhul') == null,
  'nāqiṣ form VII has no majhūl chart');

// Every nāqiṣ form the lexicon DECLARES now conjugates. This is the assertion
// B1 exists to make true: before it, eleven declared forms produced nothing.
{
  const empty = [];
  for (const root of LEXICON.filter((r) => r.type.startsWith('naqis'))) {
    for (const formId of Object.keys(root.forms)) {
      const any = CHART_IDS.some((chart) => fullTableChart(root, formId, chart));
      if (!any) empty.push(`${root.root.join('')} ${formId}`);
    }
  }
  // دعو VIII is the one deliberate hole: its taa would assimilate (اِدَّعَى) and
  // no engine implements that yet, so the service declines rather than invent.
  check(empty.length === 1 && empty[0] === 'دعو VIII',
    `only دعو VIII should be empty, got: ${empty.join(', ') || '(none)'}`);
}

// Every nāqiṣ cell is clean NFC Arabic — no template digit survived into a word.
{
  let clean = true;
  for (const root of LEXICON.filter((r) => r.type.startsWith('naqis'))) {
    for (const formId of Object.keys(root.forms)) {
      for (const chart of CHART_IDS) {
        for (const slot of slotsFor(chart)) {
          const w = conjugateChart(root, formId, chart, slot);
          if (w == null) continue;
          if (w !== w.normalize('NFC') || /[123]/.test(w) || !/^[ء-ٰٕ]+$/.test(w)) {
            clean = false;
            console.log(`  unclean: ${root.root.join('')} ${formId} ${chart} ${slot} → ${w}`);
          }
        }
      }
    }
  }
  check(clean, 'every nāqiṣ cell is clean NFC Arabic with no template digits');
}

// The engine, not a fixture table, is serving these roots.
check(!madd.forms.I.manualTables && !radd.forms.I.manualTables,
  'muḍāʿaf roots carry no fixture tables — the engine is authoritative');

// Every muḍāʿaf cell is either valid NFC Arabic or null; never a crash, never
// a stray placeholder digit left over from a template.
{
  let clean = true;
  for (const root of LEXICON.filter((r) => r.type === 'mudaaf')) {
    for (const formId of Object.keys(root.forms)) {
      for (const chart of CHART_IDS) {
        for (const slot of slotsFor(chart)) {
          const w = conjugateChart(root, formId, chart, slot);
          if (w == null) continue;
          if (w !== w.normalize('NFC') || /[123]/.test(w) || !/^[ء-ٰٕ]+$/.test(w)) {
            clean = false;
            console.log(`  unclean: ${root.root.join('')} ${formId} ${chart} ${slot} → ${w}`);
          }
        }
      }
    }
  }
  check(clean, 'every muḍāʿaf cell is valid NFC Arabic with no template residue');
}

// ---------------------------------------------------------------------------
// Mahmūz parity suite (B4) — one chart per HAMZA POSITION
//
// The engine's promotion bar, same as every other type's: it ships only if it
// reproduces charts typed from the paper tables rather than derived from the
// templates. What makes mahmūz its own suite is that nothing here tests a STEM
// — every stem is the sālim one — so every cell below is really testing where
// the hamza sat, which is the whole of the type.
//
// Three roots, one per position of the hamza in the root, because the seating
// rules are position rules: أخذ (fāʾ), سأل (ʿayn), قرأ (lām).
// ---------------------------------------------------------------------------
const akhadha = byRoot('ءخذ');
const saala = byRoot('سءل');
const qaraa = byRoot('قرء');

// -- fāʾ-mahmūz: the hamza is initial in the māḍī, medial and sākin in the
//    muḍāriʿ, and swallowed by the 1s prefix ---------------------------------
parity(akhadha, 'I', 'madi_malum', {
  '3ms': 'أَخَذَ',     '3md': 'أَخَذَا',      '3mp': 'أَخَذُوا',
  '3fs': 'أَخَذَتْ',   '3fd': 'أَخَذَتَا',    '3fp': 'أَخَذْنَ',
  '2ms': 'أَخَذْتَ',   '2md': 'أَخَذْتُمَا',  '2mp': 'أَخَذْتُم',
  '2fs': 'أَخَذْتِ',   '2fd': 'أَخَذْتُمَا',  '2fp': 'أَخَذْتُنَّ',
  '1s': 'أَخَذْتُ',    '1p': 'أَخَذْنَا',
}, 'أخذ I māḍī maʿlūm — initial hamza, alif seat throughout');

parity(akhadha, 'I', 'mudari_malum_raf', {
  '3ms': 'يَأْخُذُ',     '3md': 'يَأْخُذَانِ',   '3mp': 'يَأْخُذُونَ',
  '3fs': 'تَأْخُذُ',     '3fd': 'تَأْخُذَانِ',   '3fp': 'يَأْخُذْنَ',
  '2ms': 'تَأْخُذُ',     '2md': 'تَأْخُذَانِ',   '2mp': 'تَأْخُذُونَ',
  '2fs': 'تَأْخُذِينَ',  '2fd': 'تَأْخُذَانِ',   '2fp': 'تَأْخُذْنَ',
  // THE CELL THIS WHOLE ENGINE IS FOR. Every other slot prefixes a plain
  // letter; 1s prefixes a hamza in front of a root that opens with one, and
  // the pair becomes a madd — أَ + ءْ → آ. One root, one slot, one rule.
  '1s': 'آخُذُ',         '1p': 'نَأْخُذُ',
}, 'أخذ I muḍāriʿ maʿlūm rafʿ — sākin hamza on an alif, and آخُذُ in the 1s');

parity(akhadha, 'I', 'madi_majhul', {
  '3ms': 'أُخِذَ',     '3md': 'أُخِذَا',      '3mp': 'أُخِذُوا',
  '3fs': 'أُخِذَتْ',   '3fd': 'أُخِذَتَا',    '3fp': 'أُخِذْنَ',
  '2ms': 'أُخِذْتَ',   '2md': 'أُخِذْتُمَا',  '2mp': 'أُخِذْتُم',
  '2fs': 'أُخِذْتِ',   '2fd': 'أُخِذْتُمَا',  '2fp': 'أُخِذْتُنَّ',
  '1s': 'أُخِذْتُ',    '1p': 'أُخِذْنَا',
}, 'أخذ I māḍī majhūl — an initial hamza takes an alif for ḍamma too');

check(nfc(conjugateChart(akhadha, 'I', 'mudari_majhul_raf', '1s')) === nfc('أُوخَذُ'),
  'أخذ 1s muḍāriʿ majhūl is أُوخَذُ — the same two-hamza rule, with ḍamma lengthening to a wāw');

// -- ʿayn-mahmūz: a sukūn in front never wins, so the hamza's own vowel decides
parity(saala, 'I', 'mudari_malum_raf', {
  '3ms': 'يَسْأَلُ',     '3md': 'يَسْأَلَانِ',   '3mp': 'يَسْأَلُونَ',
  '3fs': 'تَسْأَلُ',     '3fd': 'تَسْأَلَانِ',   '3fp': 'يَسْأَلْنَ',
  '2ms': 'تَسْأَلُ',     '2md': 'تَسْأَلَانِ',   '2mp': 'تَسْأَلُونَ',
  '2fs': 'تَسْأَلِينَ',  '2fd': 'تَسْأَلَانِ',   '2fp': 'تَسْأَلْنَ',
  '1s': 'أَسْأَلُ',      '1p': 'نَسْأَلُ',
}, 'سأل I muḍāriʿ maʿlūm rafʿ — the sīn is sākin, so the hamza\'s own fatḥa seats it');

parity(saala, 'I', 'madi_majhul', {
  '3ms': 'سُئِلَ',     '3md': 'سُئِلَا',      '3mp': 'سُئِلُوا',
  '3fs': 'سُئِلَتْ',   '3fd': 'سُئِلَتَا',    '3fp': 'سُئِلْنَ',
  '2ms': 'سُئِلْتَ',   '2md': 'سُئِلْتُمَا',  '2mp': 'سُئِلْتُم',
  '2fs': 'سُئِلْتِ',   '2fd': 'سُئِلْتُمَا',  '2fp': 'سُئِلْتُنَّ',
  '1s': 'سُئِلْتُ',    '1p': 'سُئِلْنَا',
}, 'سأل I māḍī majhūl — kasra beats the ḍamma in front of it: سُئِلَ, not سُؤِلَ');

// -- lām-mahmūz: the ending's own iʿrāb gets no vote, and the dual's alif
//    contracts with the seat ---------------------------------------------------
parity(qaraa, 'I', 'mudari_malum_raf', {
  '3ms': 'يَقْرَأُ',     '3md': 'يَقْرَآنِ',   '3mp': 'يَقْرَؤُونَ',
  '3fs': 'تَقْرَأُ',     '3fd': 'تَقْرَآنِ',   '3fp': 'يَقْرَأْنَ',
  '2ms': 'تَقْرَأُ',     '2md': 'تَقْرَآنِ',   '2mp': 'تَقْرَؤُونَ',
  '2fs': 'تَقْرَئِينَ',  '2fd': 'تَقْرَآنِ',   '2fp': 'تَقْرَأْنَ',
  '1s': 'أَقْرَأُ',      '1p': 'نَقْرَأُ',
}, 'قرأ I muḍāriʿ maʿlūm rafʿ — three seats in one chart: أ، آ، ؤ، ئ');

parity(qaraa, 'I', 'madi_majhul', {
  '3ms': 'قُرِئَ',     '3md': 'قُرِئَا',      '3mp': 'قُرِئُوا',
  '3fs': 'قُرِئَتْ',   '3fd': 'قُرِئَتَا',    '3fp': 'قُرِئْنَ',
  '2ms': 'قُرِئْتَ',   '2md': 'قُرِئْتُمَا',  '2mp': 'قُرِئْتُم',
  '2fs': 'قُرِئْتِ',   '2fd': 'قُرِئْتُمَا',  '2fp': 'قُرِئْتُنَّ',
  '1s': 'قُرِئْتُ',    '1p': 'قُرِئْنَا',
}, 'قرأ I māḍī majhūl');

// THE CANARY for the "look only backwards" rule on a final hamza. يَقْرَأُ keeps
// its alif seat in every mood because the rāʾ has fatḥa — if the ending's own
// ḥaraka ever gets a vote, rafʿ becomes يَقْرَؤُ and this goes red.
{
  const finals = ['mudari_malum_raf', 'mudari_malum_nasb', 'mudari_malum_jazm'];
  const got = finals.map((c) => nfc(conjugateChart(qaraa, 'I', c, '3ms')));
  check(got.join() === [nfc('يَقْرَأُ'), nfc('يَقْرَأَ'), nfc('يَقْرَأْ')].join(),
    `a final hamza reads only what is BEHIND it — got ${got.join(' ')}`);
}

// -- the amr, where the three positions come apart ---------------------------
{
  const amr = (rk) => nfc(conjugateChart(byRoot(rk), 'I', 'amr_malum', '2ms'));
  // 🔒 The three verbs whose amr drops the hamza outright (AMR_DROPS_FAA).
  check(amr('ءخذ') === nfc('خُذْ'), `أخذ amr is خُذْ — got ${amr('ءخذ')}`);
  check(amr('ءكل') === nfc('كُلْ'), `أكل amr is كُلْ — got ${amr('ءكل')}`);
  check(amr('ءمر') === nfc('مُرْ'), `أمر amr is مُرْ — got ${amr('ءمر')}`);
  // THE CONTROL. أذن is fāʾ-mahmūz on the same pattern and is NOT one of the
  // three: it keeps its hamza and takes a waṣl alif. If the drop ever becomes a
  // rule instead of a list, this goes red.
  check(amr('ءذن') === nfc('اِئْذَنْ'), `أذن keeps its hamza — got ${amr('ءذن')}`);
  check(amr('سءل') === nfc('اِسْأَلْ'), `سأل amr is اِسْأَلْ — got ${amr('سءل')}`);
  check(amr('قرء') === nfc('اِقْرَأْ'), `قرأ amr is اِقْرَأْ — got ${amr('قرء')}`);
}

// -- the mazīd forms, where the form's own hamza meets the root's ------------
{
  const cases = [
    ['ءخذ', 'III', 'madi_malum', '3ms', 'آخَذَ'],        // ءَ + ا contracts
    ['ءخذ', 'III', 'mudari_malum_raf', '3ms', 'يُؤَاخِذُ'], // ḍamma in front wins
    ['ءذن', 'IV', 'madi_malum', '3ms', 'آذَنَ'],          // the FORM's hamza + the root's
    ['ءذن', 'IV', 'madi_majhul', '3ms', 'أُوذِنَ'],
    ['ءذن', 'II', 'mudari_malum_raf', '3ms', 'يُؤَذِّنُ'],
    ['ءمن', 'IV', 'mudari_malum_raf', '3ms', 'يُؤْمِنُ'],
    ['ءمر', 'VI', 'madi_malum', '3ms', 'تَآمَرَ'],
    ['ءمر', 'X', 'madi_malum', '3ms', 'اِسْتَأْمَرَ'],
    ['ءمر', 'X', 'madi_majhul', '3ms', 'اُسْتُؤْمِرَ'],
    ['سءل', 'VI', 'madi_malum', '3ms', 'تَسَاءَلَ'],      // alif then alif-seat = bare
    ['قرء', 'IV', 'mudari_malum_raf', '3ms', 'يُقْرِئُ'],
    ['بدء', 'VIII', 'madi_malum', '3ms', 'اِبْتَدَأَ'],
    ['ملء', 'VIII', 'mudari_malum_raf', '3ms', 'يَمْتَلِئُ'],
    ['رءس', 'V', 'madi_majhul', '3ms', 'تُرُئِّسَ'],
  ];
  for (const [rk, f, chart, slot, want] of cases) {
    const got = conjugateChart(byRoot(rk), f, chart, slot);
    check(nfc(got) === nfc(want), `${rk} ${f} ${chart}: got ${got} want ${want}`);
  }
}

// -- the derived nouns take the same pass ------------------------------------
{
  const cases = [
    ['ءخذ', 'I', 'ismFail', 'آخِذ'],      // ءَ + ا again
    ['ءخذ', 'I', 'ismMaful', 'مَأْخُوذ'],
    ['سءل', 'I', 'ismFail', 'سَائِل'],     // kasra beats the long alif in front
    ['سءل', 'I', 'ismMaful', 'مَسْؤُول'],
    ['قرء', 'I', 'ismFail', 'قَارِئ'],
    ['قرء', 'I', 'ismMaful', 'مَقْرُوء'],  // a wāw madd forces the bare seat
    ['ءذن', 'II', 'ismFail', 'مُؤَذِّن'],
    ['ءمن', 'IV', 'ismFail', 'مُؤْمِن'],
  ];
  for (const [rk, f, kind, want] of cases) {
    const got = derivedNoun(byRoot(rk), f, kind);
    check(nfc(got) === nfc(want), `${rk} ${f} ${kind}: got ${got} want ${want}`);
  }
}

// Form VIII of أخذ is اِتَّخَذَ — the hamza becomes a tāʾ and merges with the
// form's own. The sālim template would give اِئْتَخَذَ, which is not a word, so
// the engine declines. Same posture as دعو VIII above: a hole that is stated,
// not a paradigm nobody says.
check(fullTableChart(akhadha, 'VIII', 'madi_malum') == null,
  'أخذ VIII is declined — اِتَّخَذَ is irregular and unwritten (UNWRITTEN_FORMS)');
check(derivedNoun(akhadha, 'VIII', 'ismFail') == null,
  'and its derived nouns are declined with it, rather than built on a stem that is wrong');

// يءس — a mithāl root that is ALSO hamzated, and typed by its weakness because
// that is the harder rule (classify()). So its hamza arrives at the MITHĀL
// engine, and the lexicon stores it bare: for 197 cells, 100% of the root, the
// engine wrote يَءِسَ. That was the last entry in KNOWN_CONJUGATION_ERRORS, and
// it was waiting on exactly the pass this engine brought.
{
  const yaisa = byRoot('يءس');
  check(nfc(conjugateChart(yaisa, 'I', 'madi_malum', '3ms')) === nfc('يَئِسَ'),
    `يءس seats its hamza — got ${conjugateChart(yaisa, 'I', 'madi_malum', '3ms')}`);
  check(nfc(conjugateChart(yaisa, 'I', 'madi_malum', '1s')) === nfc('يَئِسْتُ'),
    'and in the mutaḥarrik slots too');
  // The control: the muḍāriʿ's yāʾ is a LĪN letter, not a madd — fatḥa + yāʾ —
  // so the hamza after it reads a sukūn and takes its own fatḥa's alif.
  check(nfc(conjugateChart(yaisa, 'I', 'mudari_malum_raf', '3ms')) === nfc('يَيْأَسُ'),
    `يَيْأَسُ, not يَيْئَسُ — got ${conjugateChart(yaisa, 'I', 'mudari_malum_raf', '3ms')}`);
  check(nfc(derivedNoun(yaisa, 'I', 'ismFail')) === nfc('يَائِس'),
    'the derived nouns are seated with it');
  // After a long ī — a madd, not a līn — a hamza inside the word sits on a yāʾ.
  check(nfc(conjugateChart(yaisa, 'I', 'amr_malum', '2ms')) === nfc('اِيئَسْ'),
    `اِيئَسْ, not اِيءَسْ — got ${conjugateChart(yaisa, 'I', 'amr_malum', '2ms')}`);
  check(nfc(derivedNoun(yaisa, 'IV', 'masdar')) === nfc('إِيئَاس'),
    `إِيئَاس, not إِيءَاس — got ${derivedNoun(yaisa, 'IV', 'masdar')}`);
  // CHOICE: the hamza's own vowel doesn't matter there. No lexicon word has a
  // ḍamma or kasra one yet, so the pass is asked directly.
  check(nfc(seatHamzas('يَجِيءُونَ')) === nfc('يَجِيئُونَ'),
    `a ḍamma hamza after a long ī keeps its yāʾ too — got ${seatHamzas('يَجِيءُونَ')}`);
  check(nfc(seatHamzas('مَجِيءِهِ')) === nfc('مَجِيئِهِ'),
    `and so does a kasra one — got ${seatHamzas('مَجِيءِهِ')}`);
  // The control: at the end of the word the hamza after a long ī is bare,
  // whatever its ending.
  check(nfc(derivedNoun(byRoot('برء'), 'II', 'masdar')) === nfc('تَبْرِيء'),
    `تَبْرِيء, not تَبْرِيئ — got ${derivedNoun(byRoot('برء'), 'II', 'masdar')}`);
  check(nfc(seatHamzas('يَجِيءُ')) === nfc('يَجِيءُ'),
    `يَجِيءُ with a ḍamma ending, not يَجِيئُ — got ${seatHamzas('يَجِيءُ')}`);
  check(nfc(seatHamzas('يَجِيءَ')) === nfc('يَجِيءَ'),
    `and يَجِيءَ with a fatḥa one, not يَجِيئَ — got ${seatHamzas('يَجِيءَ')}`);
  check(nfc(seatHamzas('مَجِيءِ')) === nfc('مَجِيءِ'),
    `and مَجِيءِ with a kasra one, not مَجِيئِ — got ${seatHamzas('مَجِيءِ')}`);
  check(nfc(seatHamzas('بَرِيءْ')) === nfc('بَرِيءْ'),
    `and بَرِيءْ with a sukūn, not بَرِيئْ — got ${seatHamzas('بَرِيءْ')}`);
}

// THE GENERAL INVARIANT, and the one that catches the next يءس before a student
// does: every word ANY engine produces must already be seated. seatHamzas is
// idempotent on correct output, so a cell it would still change is a cell whose
// engine is not running the pass — which is what a hamzated ajwaf or nāqiṣ root
// would hit the day one is authored.
{
  let unseated = null;
  let checked = 0;
  for (const root of LEXICON) {
    for (const formId of Object.keys(root.forms)) {
      for (const chart of CHART_IDS) {
        for (const word of Object.values(fullTableChart(root, formId, chart) ?? {})) {
          checked++;
          if (nfc(seatHamzas(word)) !== nfc(word)) {
            unseated ??= `${root.root.join('')} ${formId} ${chart}: ${word} → ${seatHamzas(word)}`;
          }
        }
      }
    }
  }
  check(unseated === null,
    `every generated word is already seated (${checked} checked) — ${unseated}`);
}

// Every mahmūz cell is real Arabic: no bare 'ء' radical left unseated, no
// template residue. The canary for the seating pass silently not running.
{
  let leftover = null;
  for (const root of LEXICON.filter((r) => r.type === 'mahmuz')) {
    for (const formId of Object.keys(root.forms)) {
      for (const chart of CHART_IDS) {
        const table = fullTableChart(root, formId, chart);
        for (const word of Object.values(table ?? {})) {
          if (/[123]/.test(word)) leftover ??= `${root.root.join('')} ${formId} ${chart}: ${word}`;
        }
      }
    }
  }
  check(leftover === null, `no mahmūz cell carries template residue — ${leftover}`);
}

// ---------------------------------------------------------------------------
// The shared configuration: one plan, three quiz types
// ---------------------------------------------------------------------------

// tense × voice × iʿrāb → charts. Amr carries neither voice nor mood, so it
// contributes exactly one chart however many are ticked. planCharts returns
// shapes, so the expectations are read through the local chartKey — same charts.
const chartKeysFor = (plan) => planCharts(plan).map(chartKey).join();
check(chartKeysFor({ tenses: ['mudari'], voices: ['malum'], moods: ['raf', 'nasb'] }) ===
  'mudari_malum_raf,mudari_malum_nasb', 'charts: muḍāriʿ × maʿlūm × (rafʿ, naṣb)');
check(chartKeysFor({ tenses: ['madi', 'amr'], voices: ['malum', 'majhul'], moods: ['raf'] }) ===
  'madi_malum,madi_majhul,amr_malum', 'charts: amr ignores voice and mood');
check(chartKeysFor({ tenses: ['madi'], voices: ['majhul'], moods: [] }) === 'madi_majhul',
  'charts: iʿrāb is irrelevant to the past');

// A plan's charts really do constrain every quiz type drawn from it.
{
  const plan = {
    quizType: 'identify', tenses: ['madi'], voices: ['malum'], moods: [],
    forms: ['I'], types: ['salim'], count: 20,
  };
  const qs = buildQuiz(plan);
  check(qs.length === 20 && qs.every((q) => chartKey(q.identity) === 'madi_malum'),
    'identify honours the plan charts');
  check(qs.every((q) => q.category === 'parse'),
    'identify asks exactly one kind of question now — the parse card (D-72)');
  check(qs.every((q) => q.response.axes.every((r) => PARSE_AXIS_IDS.includes(r.axis))),
    'every row on a parse card is one of the five declared axes');
}

// ---------------------------------------------------------------------------
// Relevance: a question is dead when the property it asks about is constant
// across the pool the plan admits.
// ---------------------------------------------------------------------------
{
  const narrow = {
    quizType: 'identify', tenses: ['mudari'], voices: ['malum'], moods: ['raf'],
    forms: ['I'], types: ['salim'],
  };
  const narrowPool = poolOf(narrow);
  const r = relevance(narrowPool);
  const liveIds = r.live.map((k) => k.id);
  const deadIds = r.dead.map((k) => k.id);
  check(!liveIds.includes('tense') && deadIds.includes('tense'),
    'one tense selected → the tense axis is retired');
  check(!liveIds.includes('voice') && deadIds.includes('voice'),
    'one voice reachable → the voice axis is retired');
  check(!liveIds.includes('mood'), 'one iʿrāb state → the iʿrāb axis is retired');
  check(liveIds.includes('doer'), 'the doer axis survives — no plan can pin a pronoun');
  check(r.dead.every((k) => k.reason), 'every retired axis can say why');

  // …and a card really doesn't carry them. A retired axis is absent, not shown
  // and ignored: D-74 cuts the other way too.
  const qs = buildQuiz({ ...narrow, count: 40 });
  check(qs.length === 40 && qs.every((q) => q.response.axes.map((x) => x.axis).join() === 'doer'),
    'a one-form muḍāriʿ-only quiz asks the doer row and nothing else');

  // 🔒 D-72 — THE UNIT CHANGED. One parse card per word, so the count is the
  // pool's real cells, NOT cells × axes. Multiplying would count the same card
  // once per row and inflate the number 4–5×, which is why the Practice screen
  // says *words* for identify.
  check(possibleQuestions(narrowPool) === narrowPool.cells,
    'identify counts WORDS — one parse card per cell, never cells × axes');
  check(possibleQuestions(poolOf({ ...narrow, quizType: 'derived' }))
    === poolOf({ ...narrow, quizType: 'derived' }).cells
      * relevance(poolOf({ ...narrow, quizType: 'derived' })).live.length,
    'the other three types still count cells × live kinds');
}

// Widening a row brings a question back — the property the panel promises.
{
  const wide = {
    quizType: 'identify', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'],
    moods: ['raf', 'nasb'], forms: ['I', 'II'], types: ['salim'],
  };
  const ids = relevance(poolOf(wide)).live.map((k) => k.id);
  check(PARSE_AXIS_IDS.every((id) => ids.includes(id)),
    'a wide plan asks all five axes — form, tense, iʿrāb, voice and doer');
  check(ids.join() === PARSE_AXIS_IDS.join(),
    'and in card order, which is the order a word is read in');
}

// 🔒 D-76 — the bāb is no longer drilled. It used to be a sixth identify
// question that read the ʿayn's vowel off a citation (نَصَرَ يَنْصُرُ), which
// meant putting a muḍāriʿ on screen in a past-tense drill. It is now TAUGHT and
// not asked: every parse card's explanation names it.
{
  const pastOnly = poolOf({
    quizType: 'identify', tenses: ['madi'], voices: ['malum', 'majhul'], moods: [],
    forms: ['I'], types: ['salim'],
  });
  check(!relevance(pastOnly).live.some((k) => k.id === 'bab')
    && !relevance(pastOnly).dead.some((k) => k.id === 'bab'),
    'there is no bāb question any more, live or retired (D-76)');
  check(!('babs' in pastOnly.varies),
    'and the pool no longer counts abwāb — its only reader was that question');
  const card = buildQuiz({
    quizType: 'identify', tenses: ['madi'], voices: ['malum'], moods: [],
    forms: ['I'], types: ['salim'], count: 6,
  });
  check(card.every((q) => /follows|takes no bāb/.test(q.feedback.explanation)),
    'the bāb is taught in every parse card explanation instead');
}

// The same rule fixes quiz type 3: one form ticked, and "which form is this
// derivative from?" already has its answer.
{
  const one = { quizType: 'derived', forms: ['I'], types: ['salim'] };
  const many = { quizType: 'derived', forms: ['I', 'II', 'X'], types: ['salim'] };
  check(!relevance(poolOf(one)).live.some((k) => k.id === 'derivedForm'),
    'one form selected → the derived-form question is retired');
  check(relevance(poolOf(many)).live.some((k) => k.id === 'derivedForm'),
    'three forms selected → the derived-form question is live');
  check(buildQuiz({ ...one, count: 20 }).every((q) => q.category !== 'derivedForm'),
    'a single-form derived quiz never asks which form');
}

// Producing a word is never a coin flip, however narrow the plan.
{
  const narrowest = {
    quizType: 'produce', tenses: ['mudari'], voices: ['malum'], moods: ['raf'],
    forms: ['I'], types: ['salim'],
  };
  const narrowestPool = poolOf(narrowest);
  check(relevance(narrowestPool).live.length === 1 && relevance(narrowestPool).dead.length === 0,
    'write-the-word survives any configuration');
}

// Type 2: the word is the answer, not the prompt.
{
  const plan = {
    quizType: 'produce', tenses: ['mudari'], voices: ['malum'], moods: ['raf'],
    forms: ['I'], types: ['salim'], count: 10,
  };
  const qs = buildQuiz(plan);
  check(qs.length === 10, 'produce quiz delivers the requested count');
  check(qs.every((q) => q.response.mode === 'input' && q.response.accepted.length === 1
    && q.prompt.kind === 'spec' && q.prompt.radicals.length === 3),
    'every produce question carries a target spec and one accepted answer');
  check(qs.every((q) => q.response.accepted[0] === wordOf(q)),
    'the accepted answer is the engine\'s own string');

  const q = qs[0];
  const answer = q.response.accepted[0];
  check(grade(q, [answer]).correct, 'strict grading accepts the exact string');
  check(!grade(q, [answer.slice(0, -1)]).correct,
    'strict grading rejects a dropped final ḥaraka');

  // Divergence is reported in GRAPHEME CLUSTERS, not code units: a letter plus
  // its ḥaraka is one cluster, and an index into the raw string can land on a
  // bare diacritic with no letter attached — which is what the feedback used to
  // underline. Corrupting cluster 2 must be reported as cluster 2.
  const cl = clusters(answer);
  const corrupted = [...cl.slice(0, 2), 'X', ...cl.slice(3)].join('');
  const near = grade(q, [corrupted]);
  check(!near.correct && near.divergeAt === 2,
    'grading reports where the answer first diverged, by grapheme cluster');
  check(grade(q, [answer]).divergeAt === null,
    'a correct answer has no divergence index — null, not -1');
}

// Type 3: multiple choice, both shapes, Arabic-only options on the pick shape.
{
  const qs = buildQuiz({ quizType: 'derived', forms: ['I', 'II', 'X'], types: ['salim'], count: 30 });
  check(qs.length === 30 && qs.every((q) => q.response.mode === 'choice'),
    'derived questions are multiple choice');
  // The three shapes are told apart by CATEGORY now, not by matching prompt
  // prose — the category is the id of the rule that built the question.
  const picks = qs.filter((q) => q.category === 'derivedPick');
  const names = qs.filter((q) => q.category === 'derivedKind');
  check(picks.length > 0 && names.length > 0, 'derived interleaves both question shapes (3a + 3b)');
  check(picks.every((q) => q.response.options.every((o) => o.en === '')),
    '3a options carry no English — the label would name the answer');
  check(picks.every((q) => new Set(q.response.options.map((o) => o.ar)).size === q.response.options.length),
    '3a options are distinct — no accidental second right answer');
  check(names.every((q) => q.response.options.length === 3),
    '3b asks which derivative out of the three kinds');
  const forms = qs.filter((q) => q.category === 'derivedForm');
  check(forms.every((q) => q.response.correct.length === 1), '3b form question has exactly one answer');
  check(qs.every((q) => q.identity.derivedKind && q.identity.slot === null),
    'a derived identity names its kind and pins no ṣīghah');
}

// Which derivative, for a noun spelt as both participles. مُشْتَقّ is the ism
// fāʿil and the ism mafʿūl of اِشْتَقَّ, so either pick is right. It stays one
// pick: tick boxes would tell the student there are two answers.
{
  const shaqqa = byRoot('شقق');
  const qs = Array.from({ length: 40 }, () => derivativeKindQuestion(shaqqa, 'VIII'));
  const both = qs.filter((q) => q.prompt.text === 'مُشْتَقّ');
  const masdar = qs.filter((q) => q.prompt.text === 'اِشْتِقَاق');
  check(both.length > 0 && both.every((q) => q.response.correct.join() === 'ismFail,ismMaful'
      && q.response.options.length === 3 && !isMultiSelect(q)),
    'مُشْتَقّ asks which derivative with both participles right, in one pick');
  check(both.every((q) => grade(q, ['ismFail']).correct && grade(q, ['ismMaful']).correct
      && !grade(q, ['masdar']).correct),
    'either participle grades right for مُشْتَقّ, the maṣdar wrong');
  // The JS has no stop for a wrong count of picks, so the one-pick judge's count
  // is what grades both participles at once, or nothing picked, wrong.
  check(both.every((q) => !grade(q, ['ismFail', 'ismMaful']).correct && !grade(q, []).correct),
    'one pick for مُشْتَقّ: both participles at once grade wrong, and so does nothing picked');
  // The many-pick judge has no stop either, and no builder asks for many picks
  // today, so مُشْتَقّ is asked with tick boxes here: only the whole right set is right.
  // CHOICE: مُشْتَقّ's own question with its pick changed, not a choice question made by hand.
  const withTickBoxes = both.map((q) => ({ ...q, response: { ...q.response, select: 'many' } }));
  check(withTickBoxes.length > 0 && withTickBoxes.every((q) => grade(q, ['ismMaful', 'ismFail']).correct
      && !grade(q, ['ismFail']).correct && !grade(q, []).correct
      && !grade(q, ['ismFail', 'masdar']).correct && !grade(q, ['ismFail', 'ismMaful', 'masdar']).correct),
    'many picks for مُشْتَقّ: both participles grade right; one of them, nothing, or a set with the maṣdar grade wrong');
  check(both.every((q) => q.feedback.explanation
      === 'مُشْتَقّ is the اسْم فَاعِل and the اسْم مَفْعُول of اِشْتَقَّ يَشْتَقُّ.'),
    'the explanation names both participles');
  check(masdar.length > 0 && masdar.every((q) => q.response.correct.join() === 'masdar'),
    'its maṣdar, اِشْتِقَاق, has one right kind');
  // A choice that declares no pick is a builder's mistake: grading it would
  // have to guess one pick or many.
  const undeclared = { ...qs[0], response: { ...qs[0].response, select: undefined } };
  let threw = false;
  try { grade(undeclared, ['ismFail']); } catch { threw = true; }
  check(threw, 'grade() throws for a choice that declares no pick');
}

// The order a derived maker draws its random numbers in: its noun type from the
// first, then the forms it picks from, shuffled from the last position down,
// then the options. Handed the same numbers, it offers the same options, which
// is what a replay of its numbers rests on. Each is handed ⅙, so it picks the
// first of three noun types, the ism fāʿil, then ½ for every shuffle.
// CHOICE: ⅙ and ½, not a seed's numbers, so each option can be worked out by hand.
{
  const FIRST_OF_THREE = 0x2AAAAAAB;
  const HALF = 0x80000001;
  const replaying = (numbers, make) => {
    const real = Math.random;
    let used = 0;
    Math.random = () => numbers[used++] / 2 ** 32;
    try {
      return { question: make(), used };
    } finally {
      Math.random = real;
    }
  };
  const offers = (q, right, wrong) => q.response.correct.join() === right
    && q.response.options.length === wrong.length + 1
    && wrong.every((key) => q.response.options.some((o) => o.valueKey === key));
  const pick = replaying([FIRST_OF_THREE, ...Array(6).fill(HALF)],
    () => derivativePickQuestion(byRoot('خرج'), 'X'));
  check(pick.used === 7 && offers(pick.question, 'مُسْتَخْرِج', ['مُسْتَخْرَج', 'اِسْتِخْرَاج', 'خَارِج']),
    'pick the derivative, handed ½ for each shuffle, offers Form I\'s خَارِج against مُسْتَخْرِج');
  const form = replaying([FIRST_OF_THREE, ...Array(10).fill(HALF)],
    () => derivativeFormQuestion(byRoot('نصر'), 'I'));
  check(form.used === 11 && offers(form.question, 'I', ['II', 'III', 'VII']),
    'which form, handed ½ for each shuffle, offers II, III and VII against نَاصِر');
}

// ---------------------------------------------------------------------------
// Type 4: from the meaning. English in, one of four Arabic verbs out.
//
// The whole risk of this type is ambiguity in the OTHER direction from the doer
// question: several distinct words can share one English reading, and a prompt
// with two defensible answers is broken. These assertions are that guarantee.
// ---------------------------------------------------------------------------
{
  // Every mood selected on purpose — this is the configuration that would break
  // it if the mood collapse were missing.
  const plan = {
    quizType: 'fromMeaning', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'],
    moods: ['raf', 'nasb', 'jazm'], forms: ['I', 'II', 'IV'], types: ['salim'], count: 60,
  };
  const qs = buildQuiz(plan);
  check(qs.length === 60, 'fromMeaning quiz delivers the requested count');
  check(qs.every((q) => q.response.mode === 'choice' && q.quizType === 'fromMeaning'),
    'fromMeaning questions are multiple choice and carry their own quizType');
  check(qs.every((q) => q.prompt.meaning && q.prompt.meaning.length > 0),
    'every fromMeaning question states the meaning it is asking about');
  check(qs.every((q) => q.response.correct.length === 1 && !isMultiSelect(q)),
    'fromMeaning has exactly one right answer');
  check(qs.every((q) => correctOptions(q)[0].valueKey === wordOf(q)),
    'the correct option is the word the identity names');
  // The particle is PRESENTATION. valueKey stays the bare engine string, so a
  // stored answer names the word the engine produced and grading, history and
  // the stats breakdown are untouched by the fix below.
  check(qs.every((q) => q.response.options.every((o) => !o.valueKey.includes(' '))),
    'every valueKey is the bare word — the particle never reaches history');
  // The card must never carry the Arabic word — it is the answer. The type has
  // no field that could hold one, which is the point of a tagged prompt.
  check(qs.every((q) => q.prompt.kind === 'meaning' && q.prompt.text === undefined),
    'the meaning card structurally cannot show the answer');
  check(qs.every((q) => q.response.options.every((o) => o.en === '')),
    'fromMeaning options carry no English — it would restate the prompt');
  check(qs.every((q) => q.response.options.length >= 3 && q.response.options.length <= 4),
    'fromMeaning offers three or four options');

  // The two dedupe rules, stated separately because they catch different bugs.
  check(qs.every((q) => new Set(q.response.options.map((o) => o.ar)).size === q.response.options.length
    && new Set(q.response.options.map((o) => o.valueKey)).size === q.response.options.length),
  'fromMeaning options are distinct words — no duplicate button');

  // THE REGRESSION THIS FILE EXISTS TO CATCH (Aug 2026). The prompt renders a
  // governed muḍāriʿ through its particle, so the option must too — otherwise
  // "she will not be broken" sits above a bare تُكْسَرَ, which read as written
  // says "she will be broken", and the correct answer does not say what the
  // prompt says. It affected 65% of this type's questions.
  const governed = qs.filter((q) => q.identity.mood && q.identity.mood !== 'raf');
  check(governed.length > 0, 'the sample contains governed-muḍāriʿ answers at all');
  check(governed.every((q) => {
    const p = particleFor(q.identity.mood);
    return correctOptions(q)[0].ar === `${p.ar} ${wordOf(q)}`;
  }), 'a governed answer is shown WITH its particle, not bare');
  // And each distractor is voiced by its OWN mood: لَمْ تُكَسِّرْ may stand
  // beside لَنْ تُكْسَرَ, and telling those apart is the lesson.
  check(qs.every((q) => q.response.options.every((o) => {
    const bare = o.ar === o.valueKey;
    const voiced = MUDARI_PARTICLES.some((p) => o.ar === `${p.ar} ${o.valueKey}`);
    return bare || voiced;
  })), 'every option is either the bare word or that word behind one particle');

  // CONTAINMENT. The particle belongs exactly where the English reading is the
  // thing you match against, and that is this type alone. On the iʿrāb question
  // it would hand over the answer; on the produce cue card you are asked to
  // write the verb, with the mood named in a chip. Anyone wiring verbPhrase()
  // into another builder trips this.
  const leadingParticle = /^(لَنْ|لَمْ) /;
  const wordsShownBy = (quizType) => buildQuiz({ ...plan, quizType, count: 40 })
    .flatMap((q) => [q.prompt.text, ...(q.response.options ?? []).map((o) => o.ar),
      ...(q.response.accepted ?? [])].filter(Boolean));
  check(wordsShownBy('identify').every((w) => !leadingParticle.test(w)),
    'no identify question shows a particle — it would give the iʿrāb away');
  check(wordsShownBy('produce').every((w) => !leadingParticle.test(w)),
    'produce still asks for the bare verb, particle-free');
  check(qs.some((q) => q.response.options.some((o) => leadingParticle.test(o.ar))),
    'fromMeaning is the one type that does show them');
  // THE load-bearing assertion. For every distractor, walk every cell of the
  // same root that renders that exact word and confirm none of those readings
  // means what the prompt says. If one did, the question would have two
  // defensible answers and the user would be marked wrong for being right.
  const readings = (root, word) => {
    const out = [];
    for (const f of Object.keys(root.forms)) {
      for (const c of CHART_IDS) {
        for (const s of slotsFor(c)) {
          if (conjugateChart(root, f, c, s) === word) out.push(verbMeaningChart(root, f, c, s));
        }
      }
    }
    return out;
  };
  check(qs.every((q) => {
    const root = byRoot(q.identity.rootKey);
    const answerKey = correctOptions(q)[0].valueKey;
    return q.response.options.filter((o) => o.valueKey !== answerKey)
      .every((o) => !readings(root, o.valueKey).includes(q.prompt.meaning));
  }), 'no distractor can legitimately mean the prompt');

  // Every option must be a real cell of the same root, not filler.
  check(qs.every((q) => {
    const root = byRoot(q.identity.rootKey);
    return q.response.options.every((o) => readings(root, o.valueKey).length > 0);
  }), 'every distractor is a real conjugation of the same root');

  // The prompt is the engine's own meaning string for the answer cell.
  check(qs.every((q) => q.prompt.meaning === verbMeaningChart(
    byRoot(q.identity.rootKey), q.identity.formId, chartKey(q.identity), q.identity.slot)),
    'the prompt is the engine\'s meaning for the answer cell');
}

// ---------------------------------------------------------------------------
// Iʿrāb-aware meanings — the particle is what makes naṣb and jazm sayable.
//
// Without this, the three muḍāriʿ states all render "he helps" and a
// meaning-first question about iʿrāb is unanswerable. These assertions are the
// contract the whole fromMeaning type rests on.
// ---------------------------------------------------------------------------
{
  const nasara = byRoot('نصر');
  const m = (mood, slot = '3ms', voice = 'malum') =>
    verbMeaningChart(nasara, 'I', mood ? `mudari_${voice}_${mood}` : 'madi_malum', slot);

  check(m('raf') === 'he helps / will help', 'marfūʿ keeps the plain present/future reading');
  check(m('nasb') === 'he will not help', 'manṣūb is read through لَنْ — negated future');
  check(m('jazm') === 'he did not help', 'majzūm is read through لَمْ — negated PAST, not present');
  check(new Set([m('raf'), m('nasb'), m('jazm'), m(null)]).size === 4,
    'all three iʿrāb states and the māḍī are distinct in English');

  check(m('nasb', '3ms', 'majhul') === 'he will not be helped', 'naṣb majhūl negates the future passive');
  check(m('jazm', '3ms', 'majhul') === 'he was not helped', 'jazm majhūl negates the past passive');
  check(m('jazm', '3mp') === 'they (m, 3+) did not help', 'the particle reading carries the pronoun');

  // Stative verbs ("to be …") take the same treatment through their own branch.
  const salima = byRoot('سلم');
  if (salima) {
    check(verbMeaningChart(salima, 'I', 'mudari_malum_nasb', '3ms') === 'he will not be safe',
      'stative verbs negate through the particle too');
  }

  // The registry, not a hardcoded pair: this is what makes أَنْ/كَيْ/لَمَّا a
  // one-object change later.
  check(particlesFor('nasb').length >= 1 && particlesFor('nasb').every((p) => p.mood === 'nasb'),
    'particlesFor returns only particles that force that mood');
  check(particleFor('nasb').ar === 'لَنْ' && particleFor('jazm').ar === 'لَمْ',
    'the canonical particles are لَنْ for naṣb and لَمْ for jazm');
  check(particleFor('raf') === null, 'the marfūʿ is ungoverned — no particle');

  // verbPhrase — the Arabic sibling of verbMeaning. Same spec, same particle:
  // one gives the English, one gives the Arabic that says it.
  const phraseOf = (chart, slot, particleId) => {
    const spec = specOf(nasara, 'I', chart);
    return verbPhrase(spec, conjugateChart(nasara, 'I', chart, slot), particleId);
  };
  check(phraseOf('mudari_malum_nasb', '3ms') === 'لَنْ يَنْصُرَ',
    'verbPhrase voices a manṣūb muḍāriʿ through لَنْ');
  check(phraseOf('mudari_malum_jazm', '3ms') === 'لَمْ يَنْصُرْ',
    'verbPhrase voices a majzūm muḍāriʿ through لَمْ');
  check(phraseOf('mudari_malum_raf', '3ms') === 'يَنْصُرُ',
    'a marfūʿ muḍāriʿ is ungoverned, so verbPhrase leaves it bare');
  check(phraseOf('madi_malum', '3ms') === 'نَصَرَ',
    'the māḍī has no iʿrāb, so verbPhrase leaves it bare');
  // The MOOD wins over the requested particle, exactly as it does for the
  // English — asking for لَمْ on a manṣūb word must not produce لَمْ يَنْصُرَ.
  check(phraseOf('mudari_malum_nasb', '3ms', 'lam') === 'لَنْ يَنْصُرَ',
    'a particle that governs another mood falls back to the canonical one');
  // The two renderings read the particle off ONE owner, so they cannot disagree.
  check(verbMeaningChart2(nasara, 'I', 'mudari_malum_jazm', '3ms', 'lam') === 'he did not help'
    && phraseOf('mudari_malum_jazm', '3ms', 'lam') === 'لَمْ يَنْصُرْ',
  'the English and the Arabic name the same particle');
  check(MUDARI_PARTICLES.every((p) => p.id && p.ar && p.mood && typeof p.en === 'function'),
    'every registered particle declares an id, an Arabic form, its mood and a renderer');

  // Explicitly asking for a particle by id must beat the canonical default.
  check(verbMeaningChart2(nasara, 'I', 'mudari_malum_nasb', '3ms', 'lan') === 'he will not help',
    'a named particle renders that particle');
  check(verbMeaningChart2(nasara, 'I', 'mudari_malum_nasb', '3ms', 'lam') === 'he will not help',
    'a particle whose mood does not match is ignored, not misapplied');
}

// Now that iʿrāb is expressible, all three states really do get asked here.
{
  const qs = buildQuiz({
    quizType: 'fromMeaning', tenses: ['mudari'], voices: ['malum'],
    moods: ['raf', 'nasb', 'jazm'], forms: ['I'], types: ['salim'], count: 90,
  });
  const moods = new Set(qs.map((q) => q.identity.mood));
  check(moods.size === 3, 'fromMeaning now draws all three muḍāriʿ states');

  // Extra moods widen the pool rather than being collapsed away.
  const one = possibleQuestions(poolOf({ quizType: 'fromMeaning', tenses: ['mudari'], voices: ['malum'], moods: ['raf'], forms: ['I'], types: ['salim'] }));
  const all = possibleQuestions(poolOf({ quizType: 'fromMeaning', tenses: ['mudari'], voices: ['malum'], moods: ['raf', 'nasb', 'jazm'], forms: ['I'], types: ['salim'] }));
  check(all > one, 'selecting more iʿrāb states grows the fromMeaning pool');
}

// The count under Start is real: a narrow plan reports fewer than a wide one,
// and an impossible one reports zero.
{
  const narrow = possibleQuestions(poolOf({ quizType: 'produce', tenses: ['madi'], voices: ['malum'], moods: [], forms: ['I'], types: ['salim'] }));
  const wide = possibleQuestions(poolOf({ quizType: 'produce', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'], moods: ['raf', 'nasb', 'jazm'], forms: ['I'], types: ['salim'] }));
  check(narrow > 0 && wide > narrow, 'possibleQuestions grows with the selection');
  check(possibleQuestions(poolOf({ quizType: 'identify', tenses: ['amr'], voices: [], moods: [], forms: ['IX'], types: ['salim'] })) === 0,
    'possibleQuestions is 0 for a selection that can produce nothing');
}



// ---------------------------------------------------------------------------
// One engine per GROUP, not per data type.
//
// The waw/ya split exists in the lexicon and the enum so classification and
// history can be precise. It must NOT propagate into the engine layer: a single
// AjwafConjugator will serve both variants, reading the weak letter off the
// radicals. These assertions pin that boundary.
// ---------------------------------------------------------------------------
{
  check(enginedGroups().every((g) => VERB_TYPE_GROUP_IDS.includes(g)),
    'every registered engine handles a GROUP, never a granular type');
  check(!enginedGroups().some((g) => g.includes('_')),
    'no engine is registered under a waw/ya-split name');

  // Both قول (ajwaf_waw) and رمي (naqis_ya) resolve without an engine of their
  // own — through manual tables today, through one group engine tomorrow.
  const qala = byRoot('قول');
  check(conjugateChart(qala, 'I', 'madi_malum', '3ms') === 'قَالَ',
    'a granular type still routes correctly');

  // A muḍāʿaf root routes to the single MudaafConjugator via its group.
  check(conjugateChart(byRoot('مدد'), 'I', 'madi_malum', '3ms') === 'مَدَّ',
    'an unsplit type routes through the same group lookup');

  // نوم and دعو carry no manual tables of their own; they are playable purely
  // because their engines landed and read the bāb off the lexicon.
  check(conjugateChart(byRoot('نوم'), 'I', 'madi_malum', '3ms') === 'نَامَ',
    'an engine makes fixture-less weak content playable');
  check(conjugateChart(byRoot('دعو'), 'I', 'madi_malum', '3ms') === 'دَعَا',
    'the nāqiṣ engine writes a wāw root back as a full alif');
}

// ---------------------------------------------------------------------------
// Storage round trip.
//
// An Answer embeds its whole Question and is written to storage UNCHANGED — no
// projection, no flattening. That only holds if every field survives JSON, and
// one nearly didn't: `response.correct` began as a Set, and JSON.stringify turns
// a Set into {}. Every replayed session would have shown no correct option, and
// nothing else in the suite would have noticed.
// ---------------------------------------------------------------------------
{
  const qs = buildQuiz({
    quizType: 'identify', tenses: ['madi', 'mudari'], voices: ['malum'], moods: ['raf'],
    forms: ['I', 'II'], types: ['salim'], count: 12,
  });
  // Answer every row with exactly its correct keys.
  const allRight = (q) => Object.fromEntries(q.response.axes.map((r) => [r.axis, [...r.correct]]));
  const answers = qs.map((q) => grade(q, allRight(q)));
  check(answers.every((a) => a.correct), 'answering every row correctly grades the card correct');

  const revived = JSON.parse(JSON.stringify(answers));
  check(revived.every((a, i) => a.correct === answers[i].correct
    && a.parts.length === answers[i].parts.length
    && a.parts.every((p, j) => p.axis === answers[i].parts[j].axis
      && p.correct === answers[i].parts[j].correct
      && p.given.join() === answers[i].parts[j].given.join()
      && p.expected.join() === answers[i].parts[j].expected.join())),
  'a parse Answer survives the round trip to storage WITH its per-axis parts');
  // THE SAME HAZARD IN A NEW PLACE. `response.correct` began as a Set and
  // JSON.stringify turns a Set into {} — every replayed session would have shown
  // no correct option, and 304 green assertions did not notice. `parts[]` and
  // every row's `correct` are the new version of that risk.
  check(revived.every((a) => a.question.response.axes.length >= 1
    && a.question.response.axes.every((r) => Array.isArray(r.correct) && r.correct.length >= 1)),
  'every stored axis row keeps its answer key — a Set would serialise to {}');
  check(revived.every((a) => a.given === null && a.expected === null),
    'a parse Answer stores no flat given/expected — the answer is per row, and one flat list would be a second source of truth');
  check(revived.every((a) => a.question.prompt.kind && a.question.prompt.ask),
    'a stored question still knows what card it was and what it asked');
  check(revived.every((a) => a.question.response.axes.every((r) => r.options.length >= 1
    && r.options.every((o) => 'valueKey' in o))),
  'a stored card still carries the options every row offered — Q21 needs them');
  check(revived.every((a) => a.question.response.axes.every((r) => r.select === 'one' || r.select === 'many')),
    'and each row still says whether it was one-of or all-that-apply');

  // Every column the dashboard groups by is on the identity, so the store's
  // index is a spread rather than a lookup.
  const cols = ['rootKey', 'formId', 'verbType', 'bab', 'tense', 'voice', 'mood', 'slot', 'derivedKind'];
  check(revived.every((a) => cols.every((c) => c in a.question.identity)),
    'a stored identity carries every column the stats queries group by');
}

// ---------------------------------------------------------------------------
// A2 — the two Practice flows
//
// The exit criterion is "both flows produce an identical QuizPlan for the same
// choices". The strongest form of that is structural, not behavioural: NEITHER
// screen constructs a plan. Both mutate state.draft and practice.js makes the
// single draftPlan() call, so a wizard cannot write a field classic has no
// control for. The first check below reads the source to pin exactly that,
// because it is the kind of invariant a future edit breaks silently.
// ---------------------------------------------------------------------------
{
  const src = (f) => readFileSync(new URL(`../js/${f}`, import.meta.url), 'utf8');

  const flows = ['screens/practice-classic.js', 'screens/practice-wizard.js'];
  check(flows.every((f) => !/\bquizPlan\s*\(/.test(src(f))),
    'A2: neither Practice flow constructs a QuizPlan — only practice.js does');
  check(/draftPlan\(\)/.test(src('screens/practice.js')),
    'A2: practice.js owns the single draftPlan() call on the start path');
  // Matches an IMPORT, not a mention: the file's header comment explains at
  // length why it does not use the summary, and a bare substring test fails on
  // its own documentation.
  check(!/^\s*import[^;]*practice-summary/m.test(src('screens/practice-classic.js')),
    'A2: classic is untouched — it does not import the summary card');

  const ids = WIZARD_STEPS.map((s) => s.id);
  check(ids.length === 5 && new Set(ids).size === 5,
    'A2: WIZARD_STEPS is five pages with unique ids');
  check(ids.join() === 'type,verbs,charts,count,ready',
    'A2: the pages are in the roadmap order');

  const draft = (over) => ({
    quizType: 'identify', tenses: ['madi', 'mudari'], voices: ['malum'], moods: ['raf'],
    forms: ['I'], types: ['salim'], count: 10, ...over,
  });
  const visible = (d) => WIZARD_STEPS.filter((s) => s.applies(d)).map((s) => s.id);

  check(visible(draft()).length === 5,
    'A2: an identify plan walks all five pages');
  // A derived noun has no chart, so the whole page goes rather than showing
  // three rows that filter nothing.
  check(!visible(draft({ quizType: 'derived' })).includes('charts'),
    'A2: derived nouns skip the charts page entirely');
  check(visible(draft({ quizType: 'derived' })).length === 4,
    'A2: and the wizard is four pages long for them');
  // The amr loses ROWS, not the page — the accepted cost of five multi-field
  // pages over one page per field (product-spec D-42).
  check(visible(draft({ tenses: ['amr'] })).includes('charts'),
    'A2: an amr-only plan keeps the charts page — it loses rows, not the step');

  // Both flows read the same draft, so the same choices give the same plan
  // whichever screen made them. Frozen, so neither can edit it afterwards.
  const a = quizPlan(draft());
  const b = quizPlan(draft());
  check(JSON.stringify(a) === JSON.stringify(b) && Object.isFrozen(a),
    'A2: the same draft yields the same frozen plan, whichever flow wrote it');

  const flow = SETTINGS_SPEC.find((x) => x.id === 'practiceFlow');
  check(flow?.audience === 'user' && flow.default === 'classic'
    && flow.options?.map((o) => o.value).join() === 'classic,wizard',
  'A2: practiceFlow is a user setting with two options, defaulting to classic');

  state.practice.step = 'charts';
  state.practice.sample = { planKey: 'x', question: null };
  resetPracticeFlow();
  check(state.practice.step === 'type' && state.practice.sample === null,
    'A2: resetPracticeFlow sends the wizard back to page one and drops its memo');
}

// ---------------------------------------------------------------------------
// Recognition tips (product-spec D-28). The exit criteria are the assertions: a tip
// for every category, no tip on a correct answer, and pure functions of
// (question, answer).
// ---------------------------------------------------------------------------
{
  // The table itself: every entry complete, every id unique, every category real.
  const ids = TIPS.map((t) => t.id);
  check(new Set(ids).size === ids.length, 'every tip id is unique');
  check(TIPS.every((t) => t.id && t.category && typeof t.when === 'function'
    && typeof t.en === 'string' && t.en.length > 0),
  'every tip carries an id, a category, a when() and an en');

  // THE CATEGORY VOCABULARY HAS TWO LEVELS NOW (D-77, D-78): a parse card's
  // stats bucket is the AXIS, not the card, so an axis id is a tip category and
  // 'parse' is not. Everything else is still its rule's id.
  const categories = [
    ...PARSE_AXIS_IDS,
    ...QUESTION_RULES.filter((r) => r.quizType !== 'identify').map((r) => r.id),
  ];
  const stray = [...new Set(TIPS.map((t) => t.category))].filter((c) => !categories.includes(c));
  check(stray.length === 0, `tips name only real question categories — stray: ${stray.join(', ')}`);

  // EXIT CRITERION 1 — at least one tip registered for every category.
  const uncovered = categories.filter((c) => !TIPS.some((t) => t.category === c));
  check(uncovered.length === 0,
    `every question category has a tip — missing: ${uncovered.join(', ')}`);

  // Drive real quizzes and answer every question every possible wrong way. This
  // is the assertion that matters: a tip whose when() never matches is coverage
  // on paper only, and only a real answer stream can tell the difference.
  const plans = [
    { quizType: 'identify', tenses: ['madi', 'mudari', 'amr'], voices: ['malum', 'majhul'],
      moods: ['raf', 'nasb', 'jazm'], forms: ['I', 'II', 'IV', 'VIII', 'X'],
      types: ['salim', 'mudaaf', 'ajwaf_waw', 'naqis_ya', 'mithal_waw'], count: 10 },
    { quizType: 'derived', tenses: ['madi', 'mudari'], voices: ['malum'], moods: ['raf'],
      forms: ['I', 'II', 'IV', 'VIII', 'X'], types: ['salim', 'mudaaf'], count: 10 },
    { quizType: 'produce', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'],
      moods: ['raf', 'nasb', 'jazm'], forms: ['I', 'IV'], types: ['salim', 'naqis_ya'], count: 10 },
    { quizType: 'fromMeaning', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'],
      moods: ['raf', 'nasb', 'jazm'], forms: ['I', 'II'], types: ['salim'], count: 10 },
  ];

  const seenByCategory = {};
  let wrongAnswers = 0;
  let wrongWithoutTip = 0;
  let leftWithoutTip = 0;
  let tipsAfterCorrect = 0;
  let rightGradedWrong = 0;
  let impure = 0;
  // A many-pick row answered part right, counted apart for each way it can be.
  const partRight = {
    beside: { answers: 0, withoutTip: 0 },
    leftOut: { answers: 0, withoutTip: 0 },
  };

  /**
   * A wrong Voice row the owner left without a tip: a defective plural
   * (رَمَوْا · رُمُوا), which gets neither past tip, and Form VIII's merged doubled
   * majhūl (اُشْتُقَّ), which the doubled tip doesn't cover.
   *
   * Used by: the sweep below, which counts these apart.
   */
  const noTipDecided = (q, judgement) => judgement.axis === 'voice'
    && (pastVoiceSigns(q.identity) === 'defectivePluralNoKasra'
      || (pastVoiceSigns(q.identity) === 'doubledKasraInShadda' && q.identity.formId === 'VIII'));

  /**
   * A parse card answered right, as the screen can send it: a one-pick row
   * takes its first right chip (يُكْتَبُ's Form row is I and IV alike), a
   * many-pick row every right chip.
   *
   * CHOICE: the first right chip, where any one of them would do.
   *
   * Used by: wrongJudgements(), partRightJudgements() and rightJudgements() below.
   */
  const rightPicks = (q) => Object.fromEntries(q.response.axes.map(
    (r) => [r.axis, r.select === 'one' ? r.correct.slice(0, 1) : [...r.correct]]));

  /**
   * Every JUDGEMENT one question can produce by being answered wrongly.
   *
   * A parse card yields one per axis per wrong option: the card is asked five
   * ways at once, each way is judged separately (D-77), and each earns its own
   * remediation. The other rows are answered correctly so exactly one axis is
   * the subject — which is what tipsFor() is handed in the app too.
   */
  const wrongJudgements = (q) => {
    if (q.response.mode === 'parse') {
      const right = rightPicks(q);
      const out = [];
      for (const row of q.response.axes) {
        for (const o of row.options) {
          if (row.correct.includes(o.valueKey)) continue;
          const a = grade(q, { ...right, [row.axis]: [o.valueKey] });
          out.push(a.parts.find((p) => p.axis === row.axis));
        }
      }
      return out;
    }
    const wrongs = q.response.mode === 'choice'
      ? q.response.options.map((o) => o.valueKey)
        .filter((k) => !q.response.correct.includes(k)).map((k) => [k])
      : [['خطأ']];
    return wrongs.map((given) => grade(q, given));
  };

  /**
   * The part-right JUDGEMENTS of a parse card's many-pick rows, the other rows
   * right: each row's right chips with one wrong chip beside them, and, where a
   * row has several right chips, each one left out. None for other questions.
   */
  const partRightJudgements = (q) => {
    if (q.response.mode !== 'parse') return { beside: [], leftOut: [] };
    const judged = (row, keys) => grade(q, { ...rightPicks(q), [row.axis]: keys }).parts.find((p) => p.axis === row.axis);
    const many = q.response.axes.filter((r) => r.select === 'many');
    return {
      beside: many.flatMap((row) => row.options.map((o) => o.valueKey)
        .filter((k) => !row.correct.includes(k)).map((k) => judged(row, [...row.correct, k]))),
      leftOut: many.filter((row) => row.correct.length > 1).flatMap((row) =>
        row.correct.map((k) => judged(row, row.correct.filter((c) => c !== k)))),
    };
  };

  /**
   * Everything a fully-correct answer produces — an Answer, or its five parts.
   * A one-pick choice is answered once per right option: مُشْتَقّ by each
   * participle alone.
   */
  // CHOICE: every right option of a one-pick choice is swept, not only the first.
  const rightJudgements = (q) => {
    if (q.response.mode === 'parse') {
      const a = grade(q, rightPicks(q));
      return [a, ...a.parts];
    }
    if (q.response.mode === 'choice' && q.response.select === 'one') {
      return q.response.correct.map((key) => grade(q, [key]));
    }
    return [grade(q, q.response.mode === 'choice'
      ? [...q.response.correct] : [q.response.accepted[0]])];
  };

  for (const plan of plans) {
    const pool = wordPool(quizPlan(plan), PLAYABLE);
    let n = 0;
    for (const q of questionStream(pool)) {
      if (++n > 300) break;

      for (const judgement of wrongJudgements(q)) {
        const tips = tipsFor(q, judgement);
        wrongAnswers++;
        if (!tips.length && noTipDecided(q, judgement)) leftWithoutTip++;
        else if (!tips.length) wrongWithoutTip++;
        for (const t of tips) seenByCategory[t.category] = true;
        // Pure: the same pair must answer the same list, every time.
        if (JSON.stringify(tips.map((t) => t.id))
          !== JSON.stringify(tipsFor(q, judgement).map((t) => t.id))) impure++;
      }

      for (const judgement of rightJudgements(q)) {
        if (!judgement.correct) rightGradedWrong++;
        else if (tipsFor(q, judgement).length) tipsAfterCorrect++;
      }

      for (const [way, judgements] of Object.entries(partRightJudgements(q))) {
        for (const judgement of judgements) {
          partRight[way].answers++;
          if (!tipsFor(q, judgement).length && !noTipDecided(q, judgement)) partRight[way].withoutTip++;
        }
      }
    }
  }

  // EXIT CRITERION 2 — no tip fires on a correct answer, ever.
  check(tipsAfterCorrect === 0,
    `no tip fires on a correct answer — ${tipsAfterCorrect} did`);
  check(rightGradedWrong === 0,
    `every right answer the sweep gives grades right — ${rightGradedWrong} did not`);

  // مُشْتَقّ is both the ism fāʿil and the ism mafʿūl of اِشْتَقَّ, and the
  // stream draws it only now and then, so it is answered right here too: each
  // participle alone.
  const mushtaqq = Array.from({ length: 12 }, () => derivativeKindQuestion(byRoot('شقق'), 'VIII'))
    .filter((q) => q.prompt.text === 'مُشْتَقّ');
  const mushtaqqRight = mushtaqq.flatMap((q) => rightJudgements(q).map((judgement) => ({ q, judgement })));
  check(mushtaqq.length > 0 && mushtaqqRight.length === 2 * mushtaqq.length
      && mushtaqqRight.every(({ q, judgement }) => judgement.correct && !tipsFor(q, judgement).length),
    'either participle of مُشْتَقّ, picked alone, is a right answer with no tip');

  // EXIT CRITERION 3 — pure functions of (question, answer): no clock, no
  // randomness, no network. Called twice, they answer the same.
  check(impure === 0, `tipsFor is pure — ${impure} call(s) differed on a repeat`);

  // Every category not merely covered in the table, but actually reached.
  const neverFired = categories.filter((c) => !seenByCategory[c]);
  check(neverFired.length === 0,
    `every category fires a tip on a real wrong answer — silent: ${neverFired.join(', ')}`);

  // A wrong answer with no tip renders an empty slot. That is allowed by
  // design, but it should stay rare enough to notice if it regresses.
  check(wrongAnswers > 500, `the tip sweep exercised a real stream — ${wrongAnswers} wrong answers`);
  check(wrongWithoutTip === 0,
    `every wrong answer gets a tip — ${wrongWithoutTip} of ${wrongAnswers} got none,`
    + ` besides ${leftWithoutTip} Voice rows left without one on purpose`);

  // A many-pick row answered part right gets a tip too, each way round.
  const { beside, leftOut } = partRight;
  check(beside.answers > 0 && beside.withoutTip === 0,
    'every many-pick row answered with its right chips and a wrong one beside them gets a tip'
    + ` — ${beside.withoutTip} of ${beside.answers} got none`);
  check(leftOut.answers > 0 && leftOut.withoutTip === 0,
    `every many-pick row answered with a right chip left out gets a tip — ${leftOut.withoutTip} of ${leftOut.answers} got none`);
}

// A part-right iʿrāb row gets its own tip, each way round, on a real card. The
// sweep above meets a word both marfūʿ and manṣūb only now and then, so these
// draw from a pool full of them: يَنْسَى and يُرْمَى, whose alif takes no fatḥa.
// A second pool asks jazm, for a dual like يَكْتُبَا, manṣūb and majzūm alike.
{
  const naqisPool = wordPool(quizPlan({
    quizType: 'identify', tenses: ['mudari'], voices: ['malum', 'majhul'], moods: ['raf', 'nasb'],
    forms: ['I'], types: ['salim', 'naqis_ya'], count: 10,
  }), PLAYABLE);
  const jazmPool = wordPool(quizPlan({
    quizType: 'identify', tenses: ['mudari'], voices: ['malum', 'majhul'], moods: ['raf', 'nasb', 'jazm'],
    forms: ['I'], types: ['salim'], count: 10,
  }), PLAYABLE);
  /** The tips of the pool's first card whose iʿrāb row wants `wanted`, picked as `picked`; null if none is drawn. */
  const irabTips = (pool, wanted, picked) => {
    let n = 0;
    for (const q of questionStream(pool)) {
      if (++n > 300) break;
      const row = q.response.axes.find((r) => r.axis === 'mood');
      if (!row || row.correct.join() !== wanted.join()) continue;
      const right = Object.fromEntries(q.response.axes.map((r) => [r.axis, [...r.correct]]));
      const a = grade(q, { ...right, mood: picked });
      return tipsFor(q, a.parts.find((p) => p.axis === 'mood')).map((t) => t.id).join();
    }
    return null;
  };
  check(irabTips(naqisPool, ['raf'], ['raf', 'nasb']) === 'one-ending-one-irab',
    'a marfūʿ word picked marfūʿ and manṣūb gets the tip for a wrong state beside the right one');
  check(irabTips(naqisPool, ['raf', 'nasb'], ['raf']) === 'select-every-matching-irab',
    'a word both marfūʿ and manṣūb picked marfūʿ alone gets the tip for a right state left out');
  // Either right state may be the one left out, and mabnī may be the wrong state beside the right one.
  check(irabTips(naqisPool, ['raf', 'nasb'], ['nasb']) === 'raf-is-the-default,select-every-matching-irab',
    'a word both marfūʿ and manṣūb picked manṣūb alone gets the tip for a right state left out');
  check(irabTips(naqisPool, ['raf'], ['raf', 'mabni']) === 'mudari-is-murab,one-ending-one-irab',
    'a marfūʿ word picked marfūʿ and mabnī gets the tip for a wrong state beside the right one');
  // More picks than right states is not enough: the right one must be among them.
  check(irabTips(naqisPool, ['raf'], ['nasb', 'mabni']) === 'raf-is-the-default,mudari-is-murab',
    'a marfūʿ word picked manṣūb and mabnī gets no tip for a wrong state beside the right one');
  // Nor is one right state of two, whichever of them is left out.
  const tipsForOneRightStateOfTwo =
    'lam-is-jussive-in-form-past-in-meaning,raf-keeps-the-nun,nasb-against-jazm-is-the-last-haraka,mudari-is-murab';
  check(irabTips(jazmPool, ['nasb', 'jazm'], ['nasb', 'raf', 'mabni']) === tipsForOneRightStateOfTwo,
    'a word both manṣūb and majzūm picked manṣūb, marfūʿ and mabnī gets no tip for a wrong state beside the right ones');
  check(irabTips(jazmPool, ['nasb', 'jazm'], ['jazm', 'raf', 'mabni']) === tipsForOneRightStateOfTwo,
    'a word both manṣūb and majzūm picked majzūm, marfūʿ and mabnī gets no tip for a wrong state beside the right ones');
}

/**
 * The tips one row of a card gets, picked as given and every other row right,
 * as their ids joined.
 *
 * Used by: the two-tense tip and prefix tip checks below.
 */
const rowTips = (q, axis, picks) => {
  const right = Object.fromEntries(q.response.axes.map(
    (r) => [r.axis, r.select === 'one' ? r.correct.slice(0, 1) : [...r.correct]]));
  const part = grade(q, { ...right, [axis]: picks }).parts.find((p) => p.axis === axis);
  return tipsFor(q, part).map((t) => t.id).join();
};

// A row whose readings span two tenses gets a tip of its own, and the six tips
// that give one tense's reason stay off it. أُكْتِبَ (كتب IV) is past majhūl هُوَ
// and present maʿlūm manṣūb أَنَا, so its Voice, Iʿrāb and doer rows each take
// both readings' values. تَعَلَّمُوا (علم V) is past and command, both maʿlūm, so
// its Voice row takes maʿlūm alone and keeps the one-tense tip.
{
  const formIv = poolOf({
    quizType: 'identify', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'],
    moods: ['raf', 'nasb'], forms: ['IV'], types: ['salim'],
  });
  const cardOf = (pool, root, formId, tense, voice, mood, slot) => {
    const spec = { root, formId, tense, voice, mood };
    return parseQuestion({ ...pool, draw: () => ({ spec, slot, word: conjugateSpec(spec, slot) }) }, relevance(pool).live);
  };
  const past = cardOf(formIv, kataba, 'IV', 'madi', 'majhul', null, '3ms');
  const present = cardOf(formIv, kataba, 'IV', 'mudari', 'malum', 'nasb', '1s');
  const twoTenseTips = TIPS.filter((t) => t.id.startsWith('two-tense-'));
  check(past.prompt.text === 'أُكْتِبَ' && present.prompt.text === 'أُكْتِبَ'
    && twoTenseTips.map((t) => `${t.id}:${t.category}`).join()
      === 'two-tense-voice-row-takes-both:voice,two-tense-doer-row-takes-both:doer,two-tense-irab-row-takes-both:mood'
    && twoTenseTips.every((t) => t.en === 'These letters spell a word in another tense too, so this row takes what BOTH readings need.'
      && t.ar === 'أُكْتِبَ · لَنْ أُكْتِبَ'),
  'a two-tense tip for each row that names every reading, Voice, doer and Iʿrāb, in the same words');
  check(rowTips(past, 'voice', ['majhul']) === 'two-tense-voice-row-takes-both'
    && rowTips(past, 'voice', ['malum']) === 'two-tense-voice-row-takes-both,majhul-madi-first-and-last'
    && rowTips(present, 'voice', ['malum']) === 'two-tense-voice-row-takes-both',
  'أُكْتِبَ\'s Voice row gets its two-tense tip, and no tip of a maʿlūm māḍī, a majhūl muḍāriʿ or an idghām');
  check(rowTips(past, 'mood', ['nasb']) === 'two-tense-irab-row-takes-both'
    && rowTips(present, 'mood', ['mabni']) === 'two-tense-irab-row-takes-both'
    && rowTips(past, 'mood', ['nasb', 'mabni', 'raf']) === 'two-tense-irab-row-takes-both,raf-keeps-the-nun',
  'its Iʿrāb row gets its two-tense tip, and no tip saying it is mabnī alone or one ending among several');
  check(rowTips(past, 'doer', ['3ms']) === 'two-tense-doer-row-takes-both,select-every-matching-pronoun,read-both-ends-of-the-word',
    'its doer row gets its two-tense tip first, then the doer tips');
  const fiveAndCommand = poolOf({
    quizType: 'identify', tenses: ['madi', 'amr'], voices: ['malum', 'majhul'], moods: ['raf'], forms: ['V'],
    types: ['salim'],
  });
  const taallamu = cardOf(fiveAndCommand, byRoot('علم'), 'V', 'madi', 'malum', null, '3mp');
  check(taallamu.prompt.text === 'تَعَلَّمُوا'
    && taallamu.response.axes.find((r) => r.axis === 'tense').correct.join() === 'madi,amr'
    && rowTips(taallamu, 'voice', ['majhul']) === 'malum-madi-opens-on-a-fatha'
    && rowTips(taallamu, 'doer', ['3mp']).startsWith('two-tense-doer-row-takes-both,'),
  'تَعَلَّمُوا\'s Voice row takes maʿlūm alone, both readings agreeing, so it keeps the tip of a maʿlūm māḍī');
}

// A maʿlūm muḍāriʿ answered majhūl: in Forms II–IV both voices take a ḍamma on
// the prefix, so the tip there points to the vowel before the last letter, and
// the fatḥa-prefix tip keeps to Forms I and V–X. A majhūl answered maʿlūm in
// II–IV gets the same tip, ahead of the majhūl muḍāriʿ's.
{
  const present = poolOf({
    quizType: 'identify', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'], moods: ['raf'],
    forms: ['I', 'IV', 'X'], types: ['salim'],
  });
  const cardOf = (formId) => {
    const spec = { root: kataba, formId, tense: 'mudari', voice: 'malum', mood: 'raf' };
    return parseQuestion({ ...present, draw: () => ({ spec, slot: '3ms', word: conjugateSpec(spec, '3ms') }) },
      relevance(present).live);
  };
  const [yaktubu, yuktibu, yastaktibu] = ['I', 'IV', 'X'].map(cardOf);
  const formsTip = TIPS.find((t) => t.id === 'forms-ii-to-iv-damma-in-both-voices');
  check(yuktibu.prompt.text === 'يُكْتِبُ' && rowTips(yuktibu, 'voice', ['majhul']) === 'forms-ii-to-iv-damma-in-both-voices'
    && formsTip.category === 'voice' && formsTip.ar === 'يُكْتِبُ · يُكْتَبُ'
    && formsTip.en === 'In Forms II–IV both voices take a ḍamma on the prefix; the vowel before the last letter tells them apart: a kasra in the maʿlūm, a fatḥa in the majhūl.',
  'يُكْتِبُ (Form IV) answered majhūl gets the Forms II–IV tip, not the fatḥa-prefix one');
  check(yaktubu.prompt.text === 'يَكْتُبُ' && rowTips(yaktubu, 'voice', ['majhul']) === 'malum-prefix-is-fatha'
    && yastaktibu.prompt.text === 'يَسْتَكْتِبُ' && rowTips(yastaktibu, 'voice', ['majhul']) === 'malum-prefix-is-fatha',
  'يَكْتُبُ (Form I) and يَسْتَكْتِبُ (Form X) answered majhūl still get the fatḥa-prefix tip');
  // خرج has no Form I passive, so يُخْرَجُ is Form IV alone.
  const passive = { root: byRoot('خرج'), formId: 'IV', tense: 'mudari', voice: 'majhul', mood: 'raf' };
  const yukhraju = parseQuestion(
    { ...present, draw: () => ({ spec: passive, slot: '3ms', word: conjugateSpec(passive, '3ms') }) },
    relevance(present).live);
  check(yukhraju.prompt.text === 'يُخْرَجُ'
    && rowTips(yukhraju, 'voice', ['malum']) === 'forms-ii-to-iv-damma-in-both-voices,majhul-mudari-shows-twice',
  'يُخْرَجُ (Form IV majhūl) answered maʿlūm gets the Forms II–IV tip first, then the majhūl muḍāriʿ\'s');
}

// A maʿlūm māḍī answered majhūl: in Forms VII–X it opens on a kasra, so the tip
// there says the first vowel decides, and the fatḥa tip keeps to Forms I–VI.
// اِنْتَظَرَ (نظر VIII), since كتب has no Form VIII passive here.
{
  const past = poolOf({
    quizType: 'identify', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'], moods: ['raf'],
    forms: ['I', 'VIII'], types: ['salim'],
  });
  const cardOf = (root, formId) => {
    const spec = { root, formId, tense: 'madi', voice: 'malum', mood: null };
    return parseQuestion({ ...past, draw: () => ({ spec, slot: '3ms', word: conjugateSpec(spec, '3ms') }) },
      relevance(past).live);
  };
  const intazara = cardOf(byRoot('نظر'), 'VIII');
  const katabaFormI = cardOf(kataba, 'I');
  const kasraTip = TIPS.find((t) => t.id === 'forms-vii-to-x-past-opens-on-a-kasra');
  check(intazara.prompt.text === 'اِنْتَظَرَ' && rowTips(intazara, 'voice', ['majhul']) === 'forms-vii-to-x-past-opens-on-a-kasra'
    && kasraTip.category === 'voice' && kasraTip.ar === 'اِكْتَتَبَ · اُكْتُتِبَ'
    && kasraTip.en === 'In Forms VII–X the first vowel decides: a maʿlūm māḍī opens on a kasra, its majhūl on a ḍamma.',
  'اِنْتَظَرَ (Form VIII) answered majhūl gets the Forms VII–X tip, not the fatḥa one');
  check(katabaFormI.prompt.text === 'كَتَبَ' && rowTips(katabaFormI, 'voice', ['majhul']) === 'malum-madi-opens-on-a-fatha',
    'كَتَبَ (Form I) answered majhūl still gets the fatḥa tip');
}

// The two past tips keep to words whose voices carry the marks they name. A Form
// I hollow word gets its own tip where its voices are spelled apart, a merged
// doubled cell gets its own, and a defective plural gets neither.
{
  const past = poolOf({
    quizType: 'identify', tenses: ['madi'], voices: ['malum', 'majhul'], moods: ['raf'], forms: ['I'],
    types: ['salim', 'ajwaf_waw', 'ajwaf_ya', 'mudaaf', 'naqis_ya'],
  });
  const cardOf = (letters, voice, slot) => {
    const spec = { root: byRoot(letters), formId: 'I', tense: 'madi', voice, mood: null };
    return parseQuestion({ ...past, draw: () => ({ spec, slot, word: conjugateSpec(spec, slot) }) },
      relevance(past).live);
  };
  const tipOf = (id) => TIPS.find((t) => t.id === id);
  const hollowTip = tipOf('hollow-past-first-vowel-decides');
  const doubledTip = tipOf('doubled-past-damma-is-the-one-sign');
  check(hollowTip.category === 'voice' && hollowTip.ar === 'قَالَ · قِيلَ'
    && hollowTip.en === 'In a hollow verb the first vowel decides: the majhūl opens on a kasra, the maʿlūm on a fatḥa or a ḍamma.'
    && doubledTip.category === 'voice' && doubledTip.ar === 'مَدَّ · مُدَّ'
    && doubledTip.en === "In a doubled verb the kasra hides in the shadda, so the ḍamma on the first letter is the majhūl's one sign.",
  'the hollow and doubled past tips are voice tips, in the owner\'s words');
  const zurti = cardOf('زور', 'malum', '2fs');
  const zirti = cardOf('زور', 'majhul', '2fs');
  check(zurti.prompt.text === 'زُرْتِ' && zirti.prompt.text === 'زِرْتِ'
    && rowTips(zurti, 'voice', ['majhul']) === 'hollow-past-first-vowel-decides'
    && rowTips(zirti, 'voice', ['malum']) === 'hollow-past-first-vowel-decides',
  'زُرْتِ · زِرْتِ answered the wrong way round get the hollow tip, not the ḍamma-and-kasra ones');
  const bita = cardOf('بيع', 'malum', '2ms');
  check(bita.prompt.text === 'بِعْتَ' && rowTips(bita, 'voice', ['majhul']) === 'voice-collapses-in-writing',
    'بِعْتَ, spelled alike in both voices, gets the collapse tip and not the hollow one');
  const habba = cardOf('حبب', 'malum', '3ms');
  const hubba = cardOf('حبب', 'majhul', '3ms');
  const hubibtu = cardOf('حبب', 'majhul', '1s');
  check(habba.prompt.text === 'حَبَّ' && hubba.prompt.text === 'حُبَّ'
    && rowTips(habba, 'voice', ['majhul']) === 'doubled-past-damma-is-the-one-sign'
    && rowTips(hubba, 'voice', ['malum']) === 'doubled-past-damma-is-the-one-sign'
    && hubibtu.prompt.text === 'حُبِبْتُ' && rowTips(hubibtu, 'voice', ['malum']) === 'majhul-madi-first-and-last',
  'حَبَّ · حُبَّ get the doubled tip; حُبِبْتُ, unfolded, keeps the majhūl past\'s tip');
  const kutiba = cardOf('كتب', 'majhul', '3ms');
  check(kutiba.prompt.text === 'كُتِبَ' && rowTips(kutiba, 'voice', ['malum']) === 'majhul-madi-first-and-last',
    'كُتِبَ answered maʿlūm still gets the majhūl past\'s tip');
  const rumu = cardOf('رمي', 'majhul', '3mp');
  check(rumu.prompt.text === 'رُمُوا' && rowTips(rumu, 'voice', ['malum']) === ''
    && rowTips(cardOf('رمي', 'malum', '3mp'), 'voice', ['majhul']) === '',
  'رُمُوا · رَمَوْا, a defective plural, get no past voice tip either way round');
}

// Over every past cell with both voices, every verb type, pastVoiceSigns() says
// what the two spellings carry. A sound word's maʿlūm opens on a fatḥa (Forms
// I–VI) or a kasra (VII–X) and its majhūl on a ḍamma, with a kasra after; a
// hollow word's majhūl opens on a kasra and, spelled apart, its maʿlūm on a
// fatḥa or a ḍamma; a Forms I–VI merged doubled cell opens fatḥa · ḍamma with no
// kasra; every other class lacks one of the sound marks. The kasra test is a
// kasra on any letter after the first.
{
  const MARK = /[ً-ْٰ]/;
  const letterGroups = (w) => [...w].reduce((out, ch) => {
    if (MARK.test(ch) && out.length) out[out.length - 1] += ch; else out.push(ch);
    return out;
  }, []);
  const firstVowel = (w) => {
    const first = letterGroups(w)[0];
    if (first.startsWith('آ') || first.includes('َ')) return 'a';
    if (first.includes('ُ')) return 'u';
    return first.includes('ِ') ? 'i' : '-';
  };
  const kasraAfterFirst = (w) => letterGroups(w).slice(1).some((g) => g.includes('ِ'));
  const fathaForms = ['I', 'II', 'III', 'IV', 'V', 'VI'];
  const allTypes = new Set(availableTypes({ mahmuz: true, lafif: true }));
  let checked = 0;
  const wrong = [];
  for (const root of LEXICON.filter((r) => allTypes.has(r.type))) {
    for (const formId of Object.keys(root.forms ?? {})) {
      for (const slot of slotsForTense('madi')) {
        const spec = (voice) => ({ root, formId, tense: 'madi', voice, mood: null });
        const malum = conjugateSpec(spec('malum'), slot);
        const majhul = conjugateSpec(spec('majhul'), slot);
        if (!malum || !majhul) continue;
        checked++;
        const signs = pastVoiceSigns({ verbType: root.type, formId, tense: 'madi', slot });
        const soundMarks = firstVowel(malum) === (fathaForms.includes(formId) ? 'a' : 'i')
          && firstVowel(majhul) === 'u' && kasraAfterFirst(majhul);
        const holds = {
          dammaFirstKasraBeforeLast: soundMarks,
          hollowFirstVowel: !soundMarks && firstVowel(majhul) === 'i'
            && (malum === majhul || ['a', 'u'].includes(firstVowel(malum))),
          doubledKasraInShadda: !soundMarks && firstVowel(majhul) === 'u' && !kasraAfterFirst(majhul)
            && (!fathaForms.includes(formId) || firstVowel(malum) === 'a'),
          defectivePluralNoKasra: !soundMarks,
        }[signs];
        if (!holds) wrong.push(`${root.root.join('')} ${formId} ${slot} ${signs}: ${malum} · ${majhul}`);
      }
    }
  }
  check(checked > 4000 && wrong.length === 0,
    `every past word's voice signs match its spellings — ${wrong.length} of ${checked} differ: ${wrong.slice(0, 3).join(' | ')}`);
}

// ---------------------------------------------------------------------------
// The parse card's three load-bearing invariants — 🔒 D-72, D-74, D-77, D-78.
//
// Each of these is a property nothing on screen would reveal if it broke, and
// each corresponds to a decision that would otherwise quietly stop being true.
// ---------------------------------------------------------------------------
{
  const plan = {
    quizType: 'identify', tenses: ['madi', 'mudari'], voices: ['malum', 'majhul'],
    moods: ['raf', 'nasb'], forms: ['I', 'II', 'X'], types: ['salim'], count: 10,
  };
  const pool = poolOf(plan);
  const liveIds = relevance(pool).live.map((a) => a.id);

  // D-74 — AN AXIS THAT IS LIVE MAY NOT VANISH FROM A CARD. This is what the
  // joint draw exists for: the voice axis needs a word whose opposite voice
  // conjugates, and before the parse card each builder drew its own word and a
  // narrow pool simply produced fewer of some kinds.
  const cards = buildQuiz({ ...plan, count: 60 });
  check(cards.length === 60 && cards.every(
    (q) => q.response.axes.map((r) => r.axis).join() === liveIds.join()),
  'every drawn card carries EVERY live axis, in card order — none is dropped for one word');
  check(cards.every((q) => q.response.axes.every((r) => r.correct.length >= 1)),
    'and every row on every card has at least one correct answer');

  // D-77 — four right rows and one wrong is a WRONG CARD, and the four survive
  // as parts. The trade-off is named in grading.js; this is what pins it.
  const q = cards[0];
  const right = Object.fromEntries(q.response.axes.map((r) => [r.axis, [...r.correct]]));
  const oneOff = q.response.axes[0];
  const badKey = oneOff.options.map((o) => o.valueKey)
    .find((k) => !oneOff.correct.includes(k));
  const partial = grade(q, { ...right, [oneOff.axis]: [badKey] });
  check(partial.correct === false,
    'a card with one wrong row is a wrong card — the session score counts CARDS');
  check(partial.parts.filter((p) => p.correct).length === q.response.axes.length - 1,
    'and the rows that were right are still recorded right');
  check(partial.parts.find((p) => p.axis === oneOff.axis).given.join() === badKey,
    'the wrong row remembers what was actually picked — "you said X, it is Y" needs it');
  // A row left blank is an empty pick: wrong, never judged as its right chips.
  const { [oneOff.axis]: _leftBlank, ...everyOtherRow } = right;
  const blank = grade(q, everyOtherRow);
  const blankRow = blank.parts.find((p) => p.axis === oneOff.axis);
  check(!blank.correct && !blankRow.correct && blankRow.given.length === 0,
    'a row left blank is graded wrong, with nothing picked, and so is its card');

  // D-78 — ONE CARD, ONE ROW PER AXIS IN HISTORY. The fan-out is invisible until
  // the stats screens ship and is the step most likely to be "simplified" away;
  // it is what keeps Home's weakest-kind row (D-48) and Results' By-question
  // breakdown (D-49) alive. Assert the count so it cannot be quietly removed.
  deleteAll();
  startSession(plan, 'test');
  recordAnswer(partial);
  const written = historyRows();
  check(written.length === q.response.axes.length,
    `one parse card writes one history row per axis — ${written.length} of ${q.response.axes.length}`);
  check(written.map((r) => r.category).join() === liveIds.join(),
    'and each row is filed under its own AXIS, not under the card');
  check(written.filter((r) => r.correct).length === q.response.axes.length - 1,
    'each row carries its own correctness, not the card verdict');
  check(written.every((r) => r.rootKey === q.identity.rootKey && r.quizType === 'identify'),
    'and every row still carries the identity columns the dashboard groups by');
  deleteAll();
}

// A tip is about the confusion, not the word: the SAME question answered two
// different wrong ways should be able to produce different advice. This is the
// property that separates A3 from a per-category lookup table.
{
  const pool = wordPool(quizPlan({
    quizType: 'identify', tenses: ['mudari'], voices: ['malum', 'majhul'], moods: ['raf'],
    forms: ['I'], types: ['salim'], count: 10,
  }), PLAYABLE);
  let differed = false;
  let n = 0;
  for (const q of questionStream(pool)) {
    if (++n > 200 || differed) break;
    const row = q.response.axes.find((r) => r.axis === 'doer');
    if (!row || row.options.length < 3) continue;
    const right = Object.fromEntries(q.response.axes.map((r) => [r.axis, [...r.correct]]));
    const wrongs = row.options.map((o) => o.valueKey).filter((k) => !row.correct.includes(k));
    const sets = wrongs.map((k) => {
      const a = grade(q, { ...right, doer: [k] });
      return tipsFor(q, a.parts.find((p) => p.axis === 'doer')).map((t) => t.id).join();
    });
    if (new Set(sets).size > 1) differed = true;
  }
  check(differed,
    'one question answered two different wrong ways can yield different tips');
}

// Results' vocabulary is keyed on the root and the word as shown, so each
// written word is listed once and none is dropped (ledger D48): تَنْصُرُونَ (I)
// and تَسْتَنْصِرُونَ (X) are two entries; تَنْصُرُ as she and as you (m) is one,
// in its first place with the later reading.
{
  const pool = poolOf({
    quizType: 'identify', tenses: ['mudari'], voices: ['malum'], moods: ['raf'],
    forms: ['I', 'X'], types: ['salim'],
  });
  const live = relevance(pool).live;
  const answered = (formId, slot) => {
    const spec = { root: byRoot('نصر'), formId, tense: 'mudari', voice: 'malum', mood: 'raf' };
    const q = parseQuestion({ ...pool, draw: () => ({ spec, slot, word: conjugateSpec(spec, slot) }) }, live);
    return grade(q, Object.fromEntries(q.response.axes.map((r) => [r.axis, [...r.correct]])));
  };
  const youMen = answered('I', '2mp');
  const youMenSeek = answered('X', '2mp');
  const she = answered('I', '3fs');
  const you = answered('I', '2ms');
  const vocab = vocabularyOf([youMen, youMenSeek, she, you]);
  check(vocab.map((v) => v.word).join(' ') === 'تَنْصُرُونَ تَسْتَنْصِرُونَ تَنْصُرُ',
    `the vocabulary lists each written word once, another form its own — ${vocab.map((v) => v.word).join(' ')}`);
  check(vocab[2].meaning === you.question.feedback.meaning && she.question.prompt.text === you.question.prompt.text,
    'the same word asked again keeps its first place and takes the later meaning');
}

console.log(`\nTOTAL: ${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
