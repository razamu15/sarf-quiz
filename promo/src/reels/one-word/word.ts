import { baseLetter, joinSegments } from "../../shared/arabic-segments";
import type { LabelAnchor } from "../../shared/PieceBrackets";
import type { PiecedSegment } from "../../shared/PiecedWord";

/**
 * The meaningful pieces of the words in this reel, named for what each adds.
 * - `presentPrefix`: يَ "he / they" or نَ "we", present tense.
 * - `seekingLetters`: سْ تَ, the pattern that adds "asking for it".
 * - `root`: غ ف ر "forgive", or ن ص ر "help".
 * - `pluralEnding`: و نَ, "they", a group of men.
 */
export type WordPieceId = "presentPrefix" | "seekingLetters" | "root" | "pluralEnding";

/** All the pieces, in the order the base word reads. Used by: wordLooks.ts, swaps.ts (checks). */
export const WORD_PIECE_IDS: readonly WordPieceId[] = [
  "presentPrefix",
  "seekingLetters",
  "root",
  "pluralEnding",
];

/** A label under some pieces of a word, and how it lines up with them. */
export type PieceLabel = {
  pieces: readonly WordPieceId[];
  label: string;
  labelAnchor: LabelAnchor;
};

/** One reveal step: the labelled piece and the English line once it is lit. */
export type RevealStep = PieceLabel & { sentence: string };

/** Builds a segment of a word in this reel. Used by: this file, swaps.ts. */
export const segment = (text: string, piece: WordPieceId): PiecedSegment<WordPieceId> => ({
  text,
  piece,
  isRoot: piece === "root",
});

/**
 * يَسْتَغْفِرُونَ, "they ask for forgiveness", in reading order (right to left).
 *
 * Used by: swaps.ts (the word the swaps start from), JoiningCheck.tsx.
 */
export const BASE_WORD: readonly PiecedSegment<WordPieceId>[] = [
  segment("يَ", "presentPrefix"),
  segment("سْ", "seekingLetters"),
  segment("تَ", "seekingLetters"),
  segment("غْ", "root"),
  segment("فِ", "root"),
  segment("رُ", "root"),
  segment("و", "pluralEnding"),
  segment("نَ", "pluralEnding"),
];

/**
 * The reveal order, from the root outward, and the English line each step
 * leaves on screen.
 *
 * Used by: timeline.ts, wordLooks.ts, OneWord.tsx, WordStage.tsx.
 */
export const REVEAL_STEPS: readonly RevealStep[] = [
  { pieces: ["root"], label: "the root: forgive", labelAnchor: "centre", sentence: "forgive" },
  { pieces: ["seekingLetters"], label: "asking for it", labelAnchor: "centre", sentence: "ask for forgiveness" },
  { pieces: ["presentPrefix"], label: "happening now: he / they", labelAnchor: "right", sentence: "he asks for forgiveness" },
  { pieces: ["pluralEnding"], label: "they, a group of men", labelAnchor: "left", sentence: "they ask for forgiveness" },
];

// Fails loudly if the base word is mistyped, the root is not غ ف ر, or a
// piece is revealed twice or never.
if (joinSegments(BASE_WORD) !== "يَسْتَغْفِرُونَ") {
  throw new Error(`One word: the base word spells "${joinSegments(BASE_WORD)}"`);
}
if (BASE_WORD.filter((s) => s.isRoot).map(baseLetter).join("") !== "غفر") {
  throw new Error("One word: the base word's root is not غ ف ر");
}
for (const piece of WORD_PIECE_IDS) {
  if (REVEAL_STEPS.filter((step) => step.pieces.includes(piece)).length !== 1) {
    throw new Error(`One word: piece "${piece}" must be revealed exactly once`);
  }
}
