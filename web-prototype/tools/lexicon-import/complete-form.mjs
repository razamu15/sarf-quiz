// When a merged form has every fact the app needs. Only complete forms are
// exported to the app.

/**
 * A stative first meaning ("to be safe") is conjugated with was/is/are and needs no `en`.
 * Used by: merge-root.mjs (whether `en` gets a row), isCompleteForm here.
 */
export const needsEn = (meanings) => !meanings[0].startsWith('to be ');

/**
 * True when a merged form has meanings, `trans`, an `en` unless its first meaning
 * is "to be ...", and for Form I a bāb and a maṣdar.
 *
 *   I: { bab: 'au', meanings: ['to write'], masdar: 'كِتَابَة', trans: true, en: {...} }  → complete
 *   II: { meanings: ['to make write'] }                                                 → not: no trans, no en
 *
 * Used by: merge.mjs (the report's complete-form counts), and the export to the app.
 */
export function isCompleteForm(formId, form) {
  if (!Array.isArray(form.meanings) || form.meanings.length === 0) return false;
  if (form.trans === undefined) return false;
  if (needsEn(form.meanings) && form.en === undefined) return false;
  if (formId === 'I' && (form.bab === undefined || form.masdar === undefined)) return false;
  return true;
}
