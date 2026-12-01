// WHICH cells the comparison tests, and which wrong answer the student gave.
//
// Only coordinates are written here (root letters, form, tense, voice, mood,
// slot). Every word, label and fact is produced by the engine in cases.mjs.
//
// kind 'parse'        the student got one row of the "Parse the word" card wrong;
//                     `given` are the keys they picked on that row.
// kind 'produce'      a typed answer one ḥaraka off; `wrong` is 'closest' (the
//                     engine's nearest other word) or { bab } (same verb, other bāb).
// kind 'derived'      derivedPick / derivedKind / derivedForm questions.
// kind 'fromMeaning'  picked the word of another cell of the same root.
//
// The first six are deliberately varied, so `--cases 6` is a fair small sample.
//
// Used by: cases.mjs.

const cell = (root, formId, tense, voice, mood, slot) => ({ root, formId, tense, voice, mood, slot });

export const CASE_SPECS = [
  // 1 sālim, Form I, ambiguous spelling: تَكْتُبُ is "she" and "you (m)". Picked only one.
  { id: 'doer-taktubu', kind: 'parse', axis: 'doer', cell: cell('كتب', 'I', 'mudari', 'malum', 'raf', '2ms'), given: ['3fs'] },
  // 2 sālim, Form I, naṣb read as rafʿ.
  { id: 'mood-yansura', kind: 'parse', axis: 'mood', cell: cell('نصر', 'I', 'mudari', 'malum', 'nasb', '3ms'), given: ['raf'] },
  // 3 mithāl, Form I, typed answer one ḥaraka off (the final ḍamma typed as fatḥa).
  { id: 'produce-yaidu', kind: 'produce', cell: cell('وعد', 'I', 'mudari', 'malum', 'raf', '3ms'), wrong: 'closest' },
  // 4 sālim, Form II, read as Form IV.
  { id: 'form-qattala', kind: 'parse', axis: 'form', cell: cell('قتل', 'II', 'madi', 'malum', null, '3ms'), given: ['IV'] },
  // 5 derived noun: ism fāʿil of Form X picked as the ism mafʿūl.
  { id: 'derivedpick-mustaghfir', kind: 'derived', category: 'derivedPick', root: 'غفر', formId: 'X', derivedKind: 'ismFail', wrong: { kind: 'ismMaful' } },
  // 6 ajwaf, Form I, typed jazm with the wrong bāb vowel.
  { id: 'produce-yaqul-jazm', kind: 'produce', cell: cell('قول', 'I', 'mudari', 'malum', 'jazm', '3ms'), wrong: { bab: 'ai' } },

  // sālim
  { id: 'voice-duriba', kind: 'parse', axis: 'voice', cell: cell('ضرب', 'I', 'madi', 'majhul', null, '3ms'), given: ['malum'] },
  { id: 'tense-takatabu', kind: 'parse', axis: 'tense', cell: cell('كتب', 'VI', 'madi', 'malum', null, '3mp'), given: ['madi'] },
  { id: 'produce-yasma3u-bab', kind: 'produce', cell: cell('سمع', 'I', 'mudari', 'malum', 'raf', '3ms'), wrong: { bab: 'au' } },
  { id: 'produce-yastaghfiru', kind: 'produce', cell: cell('غفر', 'X', 'mudari', 'malum', 'raf', '3ms'), wrong: 'closest' },

  // muḍāʿaf
  { id: 'mood-yamudda', kind: 'parse', axis: 'mood', cell: cell('مدد', 'I', 'mudari', 'malum', 'jazm', '3ms'), given: ['nasb'] },
  { id: 'doer-madadta', kind: 'parse', axis: 'doer', cell: cell('مدد', 'I', 'madi', 'malum', null, '2ms'), given: ['2fs'] },
  { id: 'derivedkind-mushtaqq', kind: 'derived', category: 'derivedKind', root: 'شقق', formId: 'VIII', derivedKind: 'ismFail', givenKind: 'masdar' },

  // mithāl
  { id: 'form-ittasala', kind: 'parse', axis: 'form', cell: cell('وصل', 'VIII', 'madi', 'malum', null, '3ms'), given: ['V'] },
  { id: 'tense-sil-amr', kind: 'parse', axis: 'tense', cell: cell('وصل', 'I', 'amr', 'malum', null, '2ms'), given: ['mudari'] },

  // ajwaf
  { id: 'voice-bi3ta', kind: 'parse', axis: 'voice', cell: cell('بيع', 'I', 'madi', 'malum', null, '2ms'), given: ['malum'] },

  // nāqiṣ
  { id: 'mood-yad3u', kind: 'parse', axis: 'mood', cell: cell('دعو', 'I', 'mudari', 'malum', 'nasb', '3mp'), given: ['raf'] },
  { id: 'produce-rumita', kind: 'produce', cell: cell('رمي', 'I', 'madi', 'majhul', null, '2ms'), wrong: 'closest' },

  // mazīd derived noun, and meaning match in the majhūl muḍāriʿ
  { id: 'derivedform-mukatib', kind: 'derived', category: 'derivedForm', root: 'كتب', formId: 'III', derivedKind: 'ismFail', givenFormId: 'II' },
  { id: 'meaning-tunsaru', kind: 'fromMeaning', cell: cell('نصر', 'I', 'mudari', 'majhul', 'raf', '3fs'), wrongCell: cell('نصر', 'I', 'mudari', 'malum', 'raf', '3fs') },
];
