// Whether a parse row's right chips come from readings in two tenses, which the tips read off the card.

/**
 * A parse row whose right chips come from readings in two tenses: it takes more
 * than one chip, and the card's Tense row takes another tense besides the word's
 * own. أُكْتِبَ is past majhūl هُوَ and present maʿlūm manṣūb أَنَا, so its Voice
 * row takes both voices, its Iʿrāb row mabnī and manṣūb, its doer row هُوَ and أَنَا.
 *
 * The Tense row's right chips are the tenses whose charts in the pool spell the
 * word, the same readings the other rows' right chips come from.
 *
 * CHOICE: the row must take more than one chip. تَعَلَّمُوا is past and command,
 * both maʿlūm, so its Voice row takes maʿlūm alone and the one-tense tips are
 * true of it.
 *
 * ACCEPTED TRADE-OFF: read off the Tense row, so on بِعْنَ and زِدْنَ (4 cells) the
 * Voice row shows the two-tense tip, not voice-collapses-in-writing; both are true.
 *
 * Used by: tips.js, for the three two-tense tips and the tips that give one
 * tense's reason, which stay off such a row.
 */
export const readingsSpanTwoTenses = (q, a) => {
  if (q.response.mode !== 'parse') throw new Error(`tips: ${q.category} is not a parse card, so it has no Tense row`);
  const tenseRow = q.response.axes.find((r) => r.axis === 'tense');
  // A card with no Tense row is drawn from one tense, so no other tense spells its word.
  if (!tenseRow) return false;
  return a.expected.length > 1 && tenseRow.correct.some((t) => t !== q.identity.tense);
};
