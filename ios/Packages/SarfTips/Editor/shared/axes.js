// What a tip can depend on inside a square, and what is already settled before you look inside.
// Runs in the page and in the server.

export const SLOTS = ['3ms', '3md', '3mp', '3fs', '3fd', '3fp', '2ms', '2md', '2mp', '2fs', '2fd', '2fp', '1s', '1p'];
export const COMMAND_SLOTS = ['2ms', '2md', '2mp', '2fs', '2fd', '2fp'];

/** The slots whose present-tense verb is mabnī: يَكْتُبْنَ, تَكْتُبْنَ. */
export const MABNI_SLOTS = ['3fp', '2fp'];

/** Every value of each axis, in the order the book writes them. */
export const AXIS_VALUES = {
  naqis: ['ordinary', 'naqis'],
  verbType: ['salim', 'mahmuz', 'mudaaf', 'mithal_waw', 'mithal_ya', 'ajwaf_waw', 'ajwaf_ya', 'naqis_waw', 'naqis_ya',
    'lafif_mafruq', 'lafif_maqrun'],
  form: ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'],
  voice: ['malum', 'majhul'],
  tense: ['madi', 'mudari', 'amr'],
  mood: ['raf', 'nasb', 'jazm'],
  pronoun: SLOTS,
};

const TYPES_BY_NAQIS = {
  ordinary: ['salim', 'mahmuz', 'mudaaf', 'mithal_waw', 'mithal_ya', 'ajwaf_waw', 'ajwaf_ya'],
  naqis: ['naqis_waw', 'naqis_ya'],
};

/** What each of the other tables settles about the word. A table not named here settles nothing. */
const TABLE_FACTS = {
  voiceOfAnAmr: { tense: 'amr', voice: 'malum' },
  irabSeveralRight: { tense: 'mudari' },
  endingInMadi: { tense: 'madi' },
  endingInMarfu: { tense: 'mudari', mood: 'raf' },
  endingInMansub: { tense: 'mudari', mood: 'nasb' },
  endingInMajzum: { tense: 'mudari', mood: 'jazm' },
  endingInAmr: { tense: 'amr', voice: 'malum' },
  vowelsInMadiMaruf: { tense: 'madi', voice: 'malum' },
  vowelsInMadiMajhul: { tense: 'madi', voice: 'majhul' },
  vowelsInMudariMaruf: { tense: 'mudari', voice: 'malum' },
  vowelsInMudariMajhul: { tense: 'mudari', voice: 'majhul' },
  vowelsInAmr: { tense: 'amr', voice: 'malum' },
  formOfIsmFail: { noun: 'ismFail' },
  formOfIsmMaful: { noun: 'ismMaful' },
  formOfMasdar: { noun: 'masdar' },
  participlesMixedUp: { noun: 'ismFail' },
  masdarAndParticipleMixedUp: { noun: 'masdar' },
  ismZarfAndIsmFailMixedUp: { noun: 'ismZarf', form: 'I' },
  ismZarfAndIsmMafulMixedUp: { noun: 'ismZarf', form: 'I' },
  ismZarfAndMasdarMixedUp: { noun: 'ismZarf', form: 'I' },
  ismZarfAndIsmAlaMixedUp: { noun: 'ismZarf', form: 'I' },
  ismAlaAndAnotherMixedUp: { noun: 'ismAla', form: 'I' },
};

/**
 * What is known about the word from where the square sits, before looking inside it.
 * The square "was VIII, picked V" in the past gives { tense: 'madi', form: 'VIII' }.
 *
 * Used by: book.js, for splits; the panel, for the words it asks for.
 */
export function settledOutside(place) {
  if (place.table) return { ...TABLE_FACTS[place.table] };
  const facts = place.tense === null ? {} : { tense: place.tense };
  if (place.matrix === 'pronoun') facts.pronoun = place.was;
  if (place.matrix === 'form') facts.form = place.was;
  if (place.matrix === 'voice') facts.voice = place.was;
  if (place.matrix === 'tense') facts.tense = place.was;
  if (place.matrix === 'irab' && place.was !== 'mabni') facts.mood = place.was;
  return facts;
}

/** The values a split names, given what is already settled: inside nāqiṣ, only the two nāqiṣ types. */
export function valuesOfSplit(axis, facts) {
  if (axis === 'verbType' && facts.naqis) return TYPES_BY_NAQIS[facts.naqis];
  return AXIS_VALUES[axis];
}

/** The axes that can still tell two words apart here. A command has one voice, and only the present has a mood. */
export function axesStillOpen(facts) {
  if (facts.noun) return ['verbType', 'form'].filter((axis) => !(axis in facts) && !(axis === 'verbType' && facts.naqis));
  return ['naqis', 'verbType', 'form', 'voice', 'tense', 'mood', 'pronoun'].filter((axis) => {
    if (axis in facts) return false;
    if (axis === 'naqis') return !facts.verbType;
    if (axis === 'voice') return facts.tense !== 'amr';
    if (axis === 'mood') return facts.tense === 'mudari';
    return true;
  });
}
