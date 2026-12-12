import { baseLetter, type ArabicSegment } from "../../shared/arabic-segments";

/**
 * One word built on ع ل م, what it means, and how many times it occurs in
 * the Quran (counts from the Quranic Arabic Corpus).
 *
 * Used by: WordList.tsx (the rows), RunningTotal.tsx (the sum), timeline.ts (row count).
 */
export type QuranWord = {
  segments: readonly ArabicSegment[];
  meaning: string;
  quranCount: number;
};

/** The root every word is built on, in reading order. */
export const ROOT_LETTERS = ["ع", "ل", "م"] as const;

/** Occurrences of the root ع ل م in the Quran, every word form together. */
export const ROOT_QURAN_COUNT = 854;

const root = (text: string): ArabicSegment => ({ text, isRoot: true });
const added = (text: string): ArabicSegment => ({ text, isRoot: false });

/** The nine words in the order they arrive, most frequent first. Used by: WordList.tsx, RunningTotal.tsx. */
export const QURAN_WORDS: readonly QuranWord[] = [
  { segments: [root("عَ"), root("لِ"), root("مَ")], meaning: "he knew", quranCount: 382 },
  { segments: [root("عَ"), root("لِ"), added("ي"), root("م")], meaning: "All-Knowing", quranCount: 163 },
  { segments: [root("عِ"), root("لْ"), root("م")], meaning: "knowledge", quranCount: 105 },
  {
    segments: [root("عَ"), added("ا"), root("لَ"), root("مِ"), added("ي"), added("ن")],
    meaning: "the worlds",
    quranCount: 73,
  },
  { segments: [added("أَ"), root("عْ"), root("لَ"), root("م")], meaning: "knows best", quranCount: 49 },
  { segments: [root("عَ"), root("لَّ"), root("مَ")], meaning: "he taught", quranCount: 41 },
  { segments: [root("عَ"), added("ا"), root("لِ"), root("م")], meaning: "one who knows", quranCount: 18 },
  {
    segments: [added("مَ"), root("عْ"), root("لُ"), added("و"), root("م")],
    meaning: "known",
    quranCount: 11,
  },
  { segments: [added("تَ"), root("عَ"), root("لَّ"), root("مَ")], meaning: "he learned", quranCount: 2 },
];

const listedCount = QURAN_WORDS.reduce((sum, word) => sum + word.quranCount, 0);

/**
 * Occurrences of the root in words not listed, shown as "and a few rarer
 * words". 854 − 844 = 10.
 *
 * Used by: RunningTotal.tsx (the last step of the count).
 */
export const UNLISTED_WORDS_QURAN_COUNT = ROOT_QURAN_COUNT - listedCount;

// Fails loudly if a word's root letters are not exactly ع ل م in order.
for (const word of QURAN_WORDS) {
  const rootLetters = word.segments.filter((s) => s.isRoot).map(baseLetter);
  if (rootLetters.join("") !== ROOT_LETTERS.join("")) {
    throw new Error(`Quran count: "${word.meaning}" has root letters ${rootLetters.join(" ")}`);
  }
}
// The listed words must leave something for "a few rarer words".
if (UNLISTED_WORDS_QURAN_COUNT <= 0) {
  throw new Error(`Quran count: listed words sum to ${listedCount}, not below ${ROOT_QURAN_COUNT}`);
}
