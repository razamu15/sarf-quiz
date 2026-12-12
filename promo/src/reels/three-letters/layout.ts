import { BRACKET_BELOW_CENTRE_EM } from "../../shared/PieceBrackets";

/**
 * Where things sit in "Three letters", in px inside the safe area
 * (ReelFrame's box, 900 × 1280).
 *
 * Used by: ThreeLetters.tsx, Hook.tsx, WordSteps.tsx.
 */

export const WORD_FONT_SIZE = 230;

/** Vertical centre of the word, from the top of the safe area. */
export const WORD_CENTRE_Y = 470;

/** Top of the brackets under the word, from the top of the safe area. */
export const BRACKET_TOP = WORD_CENTRE_Y + WORD_FONT_SIZE * BRACKET_BELOW_CENTRE_EM;

/** Top of the English meaning, from the top of the safe area. */
export const MEANING_TOP = 840;
