import { interpolateColors } from "remotion";
import { COLORS } from "../theme";

/**
 * How one piece of a pieced word is drawn at a frame.
 * - `accent`: 0 is ink, 1 is the accent red.
 * - `fade`: 0 is full strength, 1 is the paper colour. Dimming is a solid
 *   colour, not an opacity, so two dimmed pieces never darken where their
 *   joins overlap.
 * - `opacity`: shows or hides the piece's whole layer; used when one word
 *   turns into another.
 *
 * Used by: PiecedWord.tsx, reels/one-word and reels/three-letters (their looks).
 */
export type PieceLook = {
  accent: number;
  fade: number;
  opacity: number;
};

/** How far a dimmed piece fades toward the paper. */
const DIMMED_FADE = 0.78;

/**
 * The looks a piece rests in. `ink` and `lit` are the two full-strength
 * colours; `dimmed` is ink faded toward paper; `hidden` is not drawn.
 *
 * Used by: reels/one-word (steps, all-lit, swaps), reels/three-letters (root lit, additions ink).
 */
export const PIECE_LOOKS = {
  ink: { accent: 0, fade: 0, opacity: 1 },
  lit: { accent: 1, fade: 0, opacity: 1 },
  dimmed: { accent: 0, fade: DIMMED_FADE, opacity: 1 },
  hidden: { accent: 0, fade: 0, opacity: 0 },
} as const satisfies Record<string, PieceLook>;

const mix = (from: number, to: number, t: number): number => from + (to - from) * t;

/**
 * The look `t` of the way from `from` to `to` (t from 0 to 1).
 *
 * Used by: reels/one-word (easing between phases and during swaps).
 */
export const mixPieceLooks = (from: PieceLook, to: PieceLook, t: number): PieceLook => ({
  accent: mix(from.accent, to.accent, t),
  fade: mix(from.fade, to.fade, t),
  opacity: mix(from.opacity, to.opacity, t),
});

/** The solid text colour of a look. Used by: PiecedWord.tsx. */
export const pieceLookColor = (look: PieceLook): string =>
  interpolateColors(look.fade, [0, 1], [
    interpolateColors(look.accent, [0, 1], [COLORS.ink, COLORS.accent]),
    COLORS.paper,
  ]);
