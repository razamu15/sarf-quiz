import { SWAPS } from "./swaps";
import { REVEAL_STEPS } from "./word";

/**
 * Frame timings of "One word" at 30 fps. Every start is a frame number on
 * the whole reel.
 *
 * Used by: OneWord.tsx, WordStage.tsx, wordLooks.ts, src/Root.tsx (total length).
 */
export const HOOK_FRAMES = 90; // 3 s
export const STEP_FRAMES = 105; // 3.5 s per piece
export const ALL_LIT_FRAMES = 84;
/** "Change one piece. The meaning changes." */
export const SWAP_INTRO_FRAMES = 54;
export const SWAP_FRAMES = 78; // 2.6 s per swap
export const END_CARD_FRAMES = 90;

/** Frames a piece takes to change colour and brightness. */
export const LOOK_CHANGE_FRAMES = 12;
/** Frames the changed pieces take to cross-fade at the start of a swap. */
export const MORPH_FRAMES = 14;

export const STEPS_START = HOOK_FRAMES;
export const ALL_LIT_START = STEPS_START + REVEAL_STEPS.length * STEP_FRAMES;
export const SWAP_INTRO_START = ALL_LIT_START + ALL_LIT_FRAMES;
export const SWAPS_START = SWAP_INTRO_START + SWAP_INTRO_FRAMES;
export const END_CARD_START = SWAPS_START + SWAPS.length * SWAP_FRAMES;
export const ONE_WORD_FRAMES = END_CARD_START + END_CARD_FRAMES;

/** First frame of reveal step `index` (0-based). */
export const stepStart = (index: number): number => STEPS_START + index * STEP_FRAMES;

/** First frame of swap `index` (0-based). */
export const swapStart = (index: number): number => SWAPS_START + index * SWAP_FRAMES;
