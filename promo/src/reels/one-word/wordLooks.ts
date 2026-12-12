import { Easing, interpolate } from "remotion";
import { mixPieceLooks, PIECE_LOOKS, type PieceLook } from "../../shared/piece-look";
import { SWAPS, type OneWordId } from "./swaps";
import {
  ALL_LIT_START,
  LOOK_CHANGE_FRAMES,
  MORPH_FRAMES,
  STEPS_START,
  SWAP_INTRO_START,
  SWAPS_START,
  stepStart,
  swapStart,
} from "./timeline";
import { REVEAL_STEPS, WORD_PIECE_IDS, type WordPieceId } from "./word";

export type WordLooks = Readonly<Record<WordPieceId, PieceLook>>;

const looksFor = (lookOf: (piece: WordPieceId) => PieceLook): WordLooks =>
  Object.fromEntries(WORD_PIECE_IDS.map((piece) => [piece, lookOf(piece)])) as Record<
    WordPieceId,
    PieceLook
  >;

const HIDDEN = looksFor(() => PIECE_LOOKS.hidden);

/**
 * The base word's look in each phase before the swaps, with the frame the
 * phase starts: ink for the hook, one piece lit and the rest dimmed in each
 * step, all lit, then back to ink for the swaps.
 */
const BASE_PHASES: readonly { start: number; looks: WordLooks }[] = [
  { start: 0, looks: looksFor(() => PIECE_LOOKS.ink) },
  ...REVEAL_STEPS.map((step, index) => ({
    start: stepStart(index),
    looks: looksFor((piece) => (step.pieces.includes(piece) ? PIECE_LOOKS.lit : PIECE_LOOKS.dimmed)),
  })),
  { start: ALL_LIT_START, looks: looksFor(() => PIECE_LOOKS.lit) },
  { start: SWAP_INTRO_START, looks: looksFor(() => PIECE_LOOKS.ink) },
];

const ease = { extrapolateLeft: "clamp", extrapolateRight: "clamp", easing: Easing.inOut(Easing.cubic) } as const;

/** The base word before the swaps: each phase eased in from the one before. */
const baseLooksBeforeSwaps = (frame: number): WordLooks => {
  if (frame < STEPS_START) {
    return BASE_PHASES[0].looks;
  }
  // Phases are in start order, so the last one already started is current.
  const index = BASE_PHASES.filter((phase) => phase.start <= frame).length - 1;
  const phase = BASE_PHASES[index];
  const previous = BASE_PHASES[index - 1];
  const t = interpolate(frame, [phase.start, phase.start + LOOK_CHANGE_FRAMES], [0, 1], ease);
  return looksFor((piece) => mixPieceLooks(previous.looks[piece], phase.looks[piece], t));
};

/** A word's look once it is the word on screen: its lit pieces red, the rest ink. */
const restingLooks = (wordId: OneWordId): WordLooks => {
  const swap = SWAPS.find((s) => s.to === wordId);
  // The base word is only ever the "from" of a swap; it rests in ink.
  const litPieces = swap === undefined ? [] : swap.litPieces;
  return looksFor((piece) => (litPieces.includes(piece) ? PIECE_LOOKS.lit : PIECE_LOOKS.ink));
};

/**
 * Every piece's look in word `wordId` at `frame`. During a swap the old word
 * keeps its unchanged pieces (easing them to their colour in the new word)
 * and fades out its changed ones, while the new
 * word fades in only its changed ones; when the swap's cross-fade ends the
 * new word takes over whole. The unchanged pieces are the same letters in
 * the same place, so the hand-over does not show.
 *
 * Used by: WordStage.tsx (every word, every frame).
 */
export const wordLooksAt = (wordId: OneWordId, frame: number): WordLooks => {
  if (wordId === "base" && frame < SWAPS_START) {
    return baseLooksBeforeSwaps(frame);
  }
  const resting = restingLooks(wordId);
  const entering = SWAPS.findIndex((swap) => swap.to === wordId);
  const leaving = SWAPS.findIndex((swap) => swap.from === wordId);
  if (entering !== -1 && frame < swapStart(entering)) {
    return HIDDEN;
  }
  if (leaving !== -1 && frame >= swapStart(leaving)) {
    const t = morphProgress(leaving, frame);
    const changed = SWAPS[leaving].changedPieces;
    // An unchanged piece eases into its colour in the new word (نَ goes from red to ink).
    const next = restingLooks(SWAPS[leaving].to);
    return looksFor((piece) =>
      changed.includes(piece)
        ? { ...resting[piece], opacity: 1 - t }
        : t < 1
          ? mixPieceLooks(resting[piece], next[piece], t)
          : PIECE_LOOKS.hidden,
    );
  }
  if (entering !== -1) {
    const t = morphProgress(entering, frame);
    const changed = SWAPS[entering].changedPieces;
    return looksFor((piece) =>
      changed.includes(piece)
        ? { ...resting[piece], opacity: t }
        : t < 1
          ? PIECE_LOOKS.hidden
          : resting[piece],
    );
  }
  return resting;
};

/** How far swap `index`'s cross-fade has got at `frame`, 0 to 1. */
const morphProgress = (index: number, frame: number): number =>
  interpolate(frame, [swapStart(index), swapStart(index) + MORPH_FRAMES], [0, 1], ease);
