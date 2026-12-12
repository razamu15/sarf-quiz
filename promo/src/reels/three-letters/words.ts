import { baseLetter, joinSegments } from "../../shared/arabic-segments";
import type { LabelAnchor } from "../../shared/PieceBrackets";
import type { PiecedSegment } from "../../shared/PiecedWord";

/**
 * The pieces of the words in "Three letters": the root, and each kind of
 * letter the patterns add.
 * - `root`: ن ص ر, "help".
 * - `subjectEnding`: تُ of نَصَرْتُ, "I".
 * - `presentPrefix`: يَ of يَنْصُرُ, present tense.
 * - `seekingLetters`: اِ سْ تَ of اِسْتَنْصَرَ, "asking for it".
 * - `participleMim`, `participleWaw`: مَ and و of مَنْصُور, "the one it is done to".
 */
export type ThreeLettersPieceId =
  | "root"
  | "subjectEnding"
  | "presentPrefix"
  | "seekingLetters"
  | "participleMim"
  | "participleWaw";

/** The words of the reel, named for their meaning. */
export type ThreeLettersWordId = "helped" | "iHelped" | "helps" | "askedForHelp" | "helpedOne";

/**
 * One step of the reel: a word, its meaning, and the label for what the
 * pattern adds. `labelledPieces` get a bracket each and share the one
 * label; when it is empty the label sits alone under the word.
 */
export type ThreeLettersStep = {
  id: ThreeLettersWordId;
  segments: readonly PiecedSegment<ThreeLettersPieceId>[];
  text: string;
  meaning: string;
  labelledPieces: readonly ThreeLettersPieceId[];
  label: string;
  labelAnchor: LabelAnchor;
};

/** The root, in reading order. Used by: Hook.tsx, this file (checks). */
export const ROOT_LETTERS = ["ن", "ص", "ر"] as const;

const root = (text: string): PiecedSegment<ThreeLettersPieceId> => ({ text, piece: "root", isRoot: true });
const added = (text: string, piece: Exclude<ThreeLettersPieceId, "root">): PiecedSegment<ThreeLettersPieceId> => ({
  text,
  piece,
  isRoot: false,
});

/**
 * The five words, in the order they are shown.
 *
 * Used by: timeline.ts, WordSteps.tsx, ThreeLetters.tsx, JoiningCheck.tsx.
 */
export const THREE_LETTERS_STEPS: readonly ThreeLettersStep[] = [
  {
    id: "helped",
    segments: [root("نَ"), root("صَ"), root("رَ")],
    text: "نَصَرَ",
    meaning: "he helped",
    labelledPieces: [],
    label: "the root, as a verb",
    labelAnchor: "centre",
  },
  {
    id: "iHelped",
    segments: [root("نَ"), root("صَ"), root("رْ"), added("تُ", "subjectEnding")],
    text: "نَصَرْتُ",
    meaning: "I helped",
    labelledPieces: ["subjectEnding"],
    label: "I",
    labelAnchor: "centre",
  },
  {
    id: "helps",
    segments: [added("يَ", "presentPrefix"), root("نْ"), root("صُ"), root("رُ")],
    text: "يَنْصُرُ",
    meaning: "he helps",
    labelledPieces: ["presentPrefix"],
    label: "now",
    labelAnchor: "centre",
  },
  {
    id: "askedForHelp",
    segments: [
      added("اِ", "seekingLetters"),
      added("سْ", "seekingLetters"),
      added("تَ", "seekingLetters"),
      root("نْ"),
      root("صَ"),
      root("رَ"),
    ],
    text: "اِسْتَنْصَرَ",
    meaning: "he asked for help",
    labelledPieces: ["seekingLetters"],
    label: "asking for it",
    labelAnchor: "centre",
  },
  {
    id: "helpedOne",
    segments: [added("مَ", "participleMim"), root("نْ"), root("صُ"), added("و", "participleWaw"), root("ر")],
    text: "مَنْصُور",
    meaning: "the one who is helped",
    labelledPieces: ["participleMim", "participleWaw"],
    label: "the one it is done to",
    labelAnchor: "centre",
  },
];

/** Every word id, for measuring. Used by: WordSteps.tsx. */
export const THREE_LETTERS_WORD_IDS = THREE_LETTERS_STEPS.map((step) => step.id);

// Fails loudly if a word is mistyped, its root letters are not exactly ن ص ر
// in order, or a root letter is given a bracket (red always means root).
for (const step of THREE_LETTERS_STEPS) {
  if (joinSegments(step.segments) !== step.text) {
    throw new Error(`Three letters: "${step.meaning}" spells "${joinSegments(step.segments)}", not "${step.text}"`);
  }
  const rootLetters = step.segments.filter((s) => s.isRoot).map(baseLetter).join("");
  if (rootLetters !== ROOT_LETTERS.join("")) {
    throw new Error(`Three letters: "${step.meaning}" has root letters ${rootLetters}`);
  }
  if (step.labelledPieces.includes("root")) {
    throw new Error(`Three letters: "${step.meaning}" brackets the root; brackets mark added letters`);
  }
}
