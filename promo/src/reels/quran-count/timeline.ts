import { QURAN_WORDS } from "./words";

/**
 * Frame timings of "Quran count" at 30 fps. Every start is a frame number
 * on the whole reel.
 *
 * Used by: QuranCount.tsx, WordList.tsx, RunningTotal.tsx, src/Root.tsx (total length).
 */
export const HOOK_FRAMES = 90; // 3 s

/** The count section: the running total, the nine rows, the last step to 854 and a hold on it. */
export const COUNT_START = HOOK_FRAMES;
/** Frames between the total appearing and the first row landing. */
const FIRST_ROW_DELAY = 20;
export const ROW_FRAMES = 40; // 1.33 s per word
export const ROWS_START = COUNT_START + FIRST_ROW_DELAY;
/** "and a few rarer words" lands one row-length after the ninth word. */
export const UNLISTED_START = ROWS_START + QURAN_WORDS.length * ROW_FRAMES;
/** Frames the total takes to count up after a row lands. */
export const TALLY_FRAMES = 18;
/** Frames after a row lands before the total starts counting. */
export const TALLY_DELAY = 4;
/** The total reaches 854 and turns red here. */
export const PEAK_START = UNLISTED_START + TALLY_DELAY + TALLY_FRAMES;
const PEAK_HOLD_FRAMES = 50;
export const COUNT_FRAMES = PEAK_START + PEAK_HOLD_FRAMES - COUNT_START;

export const CLOSING_LINE_START = COUNT_START + COUNT_FRAMES;
export const CLOSING_LINE_FRAMES = 105; // 3.5 s
export const END_CARD_START = CLOSING_LINE_START + CLOSING_LINE_FRAMES;
export const END_CARD_FRAMES = 90;
export const QURAN_COUNT_FRAMES = END_CARD_START + END_CARD_FRAMES;

/** Frame on which row `index` (0-based) starts landing. */
export const rowStart = (index: number): number => ROWS_START + index * ROW_FRAMES;
