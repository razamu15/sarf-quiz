import React from "react";
import { Caption } from "./Caption";
import type { SegmentExtent } from "./useSegmentExtents";

/**
 * Which way a label lines up with its brackets. A piece at the right edge
 * of the word has its label's right edge under the bracket's right edge, so
 * the label runs inward and stays on screen.
 *
 * Used by: PieceBrackets below, the word data of reels/one-word and reels/three-letters.
 */
export type LabelAnchor = "right" | "centre" | "left";

/** Top of the brackets below the centre of the word's text line, in em of the word. */
export const BRACKET_BELOW_CENTRE_EM = 0.75;

type PieceBracketsProps = {
  /** One bracket per extent, in px from the horizontal centre of the word. */
  extents: readonly SegmentExtent[];
  /** Horizontal shift of the word from the centre of this box, in px. */
  wordOffset: number;
  /** Top of the brackets, in px from the top of this box. */
  top: number;
  label: string | null;
  labelAnchor: LabelAnchor;
  color: string;
  style?: React.CSSProperties;
};

const BRACKET_HEIGHT = 24;
const STROKE = 5;
const LABEL_GAP = 14;
const END_INSET = 10;

/**
 * Upturned brackets under one or more pieces of a word, and one label
 * beneath them, lined up with the span of all the brackets. With no
 * extents the label sits alone, centred under the word. Fills its parent,
 * whose horizontal centre must be the centre the word is drawn around.
 *
 * Used by: reels/one-word (steps, all-lit, swaps), reels/three-letters (each step).
 */
export const PieceBrackets: React.FC<PieceBracketsProps> = ({
  extents,
  wordOffset,
  top,
  label,
  labelAnchor,
  color,
  style,
}) => {
  const brackets = extents.map((extent) => {
    // A narrow piece gets less inset, so its bracket still reads as one: ي is 51 px at 200 px.
    const inset = Math.min(END_INSET, (extent.right - extent.left) / 12);
    return { left: wordOffset + extent.left + inset, right: wordOffset + extent.right - inset };
  });
  const span =
    brackets.length === 0
      ? { left: wordOffset, right: wordOffset }
      : { left: Math.min(...brackets.map((b) => b.left)), right: Math.max(...brackets.map((b) => b.right)) };
  const labelTop = brackets.length === 0 ? top : top + BRACKET_HEIGHT + LABEL_GAP;

  return (
    <div style={{ position: "absolute", inset: 0, ...style }}>
      {brackets.map((bracket, index) => (
        <div
          key={index}
          style={{
            position: "absolute",
            top,
            left: fromCentre(bracket.left),
            width: bracket.right - bracket.left,
            height: BRACKET_HEIGHT,
            border: `${STROKE}px solid ${color}`,
            borderTop: "none",
            borderRadius: `0 0 ${STROKE * 2}px ${STROKE * 2}px`,
            boxSizing: "border-box",
          }}
        />
      ))}
      {label !== null ? (
        <div
          style={{
            position: "absolute",
            top: labelTop,
            whiteSpace: "nowrap",
            ...LABEL_POSITION[brackets.length === 0 ? "centre" : labelAnchor](span.left, span.right),
          }}
        >
          <Caption variant="label" style={{ color, fontSize: 52 }}>
            {label}
          </Caption>
        </div>
      ) : null}
    </div>
  );
};

/** Lines the label up with the brackets: right edge, centre, or left edge. */
const LABEL_POSITION: Record<LabelAnchor, (left: number, right: number) => React.CSSProperties> = {
  right: (_left, right) => ({ left: fromCentre(right), transform: "translateX(-100%)" }),
  centre: (left, right) => ({ left: fromCentre((left + right) / 2), transform: "translateX(-50%)" }),
  left: (left) => ({ left: fromCentre(left) }),
};

/** A CSS left for a point measured from the centre of the box. */
const fromCentre = (px: number): string => `calc(50% + ${px}px)`;
