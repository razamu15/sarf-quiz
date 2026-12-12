import { joinSegments } from "../../shared/arabic-segments";
import type { PiecedSegment } from "../../shared/PiecedWord";
import { BASE_WORD, segment, WORD_PIECE_IDS, type PieceLabel, type WordPieceId } from "./word";

/** The words this reel draws: the base word and one per swap. */
export type OneWordId = "base" | "oneMan" | "we" | "help";

/**
 * One swap: the word on screen turns into another by changing some of its
 * pieces. The changed pieces cross-fade; the rest stay exactly where they are.
 * - `changedPieces`: the pieces that differ; every other piece must be
 *   letter-for-letter the same in both words.
 * - `litPieces`: the pieces of the new word drawn in red.
 * - `bracket.onWord`: which word the bracket is measured in. "from" puts it
 *   where a piece was before it went.
 */
export type Swap = {
  from: OneWordId;
  to: OneWordId;
  changedPieces: readonly WordPieceId[];
  litPieces: readonly WordPieceId[];
  bracket: PieceLabel & { onWord: "from" | "to" };
  sentence: string;
};

/**
 * Every word, by id.
 *
 * Used by: WordStage.tsx, wordLooks.ts, JoiningCheck.tsx.
 */
export const ONE_WORD_WORDS: Readonly<Record<OneWordId, readonly PiecedSegment<WordPieceId>[]>> = {
  base: BASE_WORD,
  // يَسْتَغْفِرُ, he asks for forgiveness.
  oneMan: [
    segment("يَ", "presentPrefix"),
    segment("سْ", "seekingLetters"),
    segment("تَ", "seekingLetters"),
    segment("غْ", "root"),
    segment("فِ", "root"),
    segment("رُ", "root"),
  ],
  // نَسْتَغْفِرُ, we ask for forgiveness.
  we: [
    segment("نَ", "presentPrefix"),
    segment("سْ", "seekingLetters"),
    segment("تَ", "seekingLetters"),
    segment("غْ", "root"),
    segment("فِ", "root"),
    segment("رُ", "root"),
  ],
  // نَسْتَنْصِرُ, we ask for help.
  help: [
    segment("نَ", "presentPrefix"),
    segment("سْ", "seekingLetters"),
    segment("تَ", "seekingLetters"),
    segment("نْ", "root"),
    segment("صِ", "root"),
    segment("رُ", "root"),
  ],
};

/** Every word id. Used by: WordStage.tsx (measuring every word). */
export const ONE_WORD_IDS = Object.keys(ONE_WORD_WORDS) as OneWordId[];

/**
 * The piece every swap leaves alone, so each new word is placed with this
 * piece exactly where it was in the word before: سْتَ.
 *
 * Used by: WordStage.tsx.
 */
export const ALIGN_PIECE: WordPieceId = "seekingLetters";

/**
 * The three swaps, in order, each from the word the one before left on screen.
 *
 * Used by: timeline.ts, wordLooks.ts, WordStage.tsx, OneWord.tsx.
 */
export const SWAPS: readonly Swap[] = [
  {
    from: "base",
    to: "oneMan",
    changedPieces: ["pluralEnding"],
    litPieces: [],
    bracket: { onWord: "from", pieces: ["pluralEnding"], label: "no ending: one man", labelAnchor: "left" },
    sentence: "he asks for forgiveness",
  },
  {
    from: "oneMan",
    to: "we",
    changedPieces: ["presentPrefix"],
    litPieces: ["presentPrefix"],
    bracket: { onWord: "to", pieces: ["presentPrefix"], label: "we", labelAnchor: "right" },
    sentence: "we ask for forgiveness",
  },
  {
    from: "we",
    to: "help",
    changedPieces: ["root"],
    litPieces: ["root"],
    bracket: { onWord: "to", pieces: ["root"], label: "a different root: help", labelAnchor: "centre" },
    sentence: "we ask for help",
  },
];

const pieceText = (word: OneWordId, piece: WordPieceId): string =>
  joinSegments(ONE_WORD_WORDS[word].filter((s) => s.piece === piece));

// Fails loudly if the words are mistyped, a swap changes more than one piece
// or a piece it does not declare, or a swap moves the piece the words are lined up on.
const EXPECTED_TEXT: Record<OneWordId, string> = {
  base: "يَسْتَغْفِرُونَ",
  oneMan: "يَسْتَغْفِرُ",
  we: "نَسْتَغْفِرُ",
  help: "نَسْتَنْصِرُ",
};
for (const id of ONE_WORD_IDS) {
  if (joinSegments(ONE_WORD_WORDS[id]) !== EXPECTED_TEXT[id]) {
    throw new Error(`One word: "${id}" spells "${joinSegments(ONE_WORD_WORDS[id])}"`);
  }
}
for (const swap of SWAPS) {
  if (swap.changedPieces.length !== 1) {
    throw new Error(`One word: swap to "${swap.to}" changes ${swap.changedPieces.length} pieces; the reel says "Change one piece."`);
  }
  if (swap.changedPieces.includes(ALIGN_PIECE)) {
    throw new Error(`One word: swap to "${swap.to}" changes ${ALIGN_PIECE}, which words are lined up on`);
  }
  for (const piece of WORD_PIECE_IDS) {
    const same = pieceText(swap.from, piece) === pieceText(swap.to, piece);
    if (same === swap.changedPieces.includes(piece)) {
      throw new Error(`One word: swap to "${swap.to}" ${same ? "does not change" : "changes"} "${piece}"`);
    }
  }
}
