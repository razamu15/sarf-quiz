import { BRACKET_BELOW_CENTRE_EM } from "../../shared/PieceBrackets";

/**
 * Where things sit in "One word", in px inside the safe area (ReelFrame's
 * box, 900 × 1280).
 *
 * Used by: OneWord.tsx, WordStage.tsx, JoiningCheck.tsx (the word size).
 */

export const WORD_FONT_SIZE = 200;

/** Vertical centre of the word, from the top of the safe area. */
export const WORD_CENTRE_Y = 500;

/** Top of the brackets under the word, from the top of the safe area. */
export const BRACKET_TOP = WORD_CENTRE_Y + WORD_FONT_SIZE * BRACKET_BELOW_CENTRE_EM;

/** Top of the English line that builds up, from the top of the safe area. */
export const SENTENCE_TOP = 860;
