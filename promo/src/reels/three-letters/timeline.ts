import { THREE_LETTERS_STEPS } from "./words";

/**
 * Frame timings of "Three letters" at 30 fps. Every start is a frame
 * number on the whole reel.
 *
 * Used by: ThreeLetters.tsx, Hook.tsx, WordSteps.tsx, src/Root.tsx (total length).
 */
export const HOOK_FRAMES = 90; // 3 s
export const STEP_FRAMES = 105; // 3.5 s per word
export const CLOSING_LINE_FRAMES = 78;
export const END_CARD_FRAMES = 90;

/**
 * A word fades out to paper over its last WORD_OUT_FRAMES, and the next
 * fades in over its first WORD_IN_FRAMES. The two never overlap.
 */
export const WORD_OUT_FRAMES = 6;
export const WORD_IN_FRAMES = 8;

export const STEPS_START = HOOK_FRAMES;
export const CLOSING_LINE_START = STEPS_START + THREE_LETTERS_STEPS.length * STEP_FRAMES;
export const END_CARD_START = CLOSING_LINE_START + CLOSING_LINE_FRAMES;
export const THREE_LETTERS_FRAMES = END_CARD_START + END_CARD_FRAMES;

/** First frame of step `index` (0-based). */
export const stepStart = (index: number): number => STEPS_START + index * STEP_FRAMES;
