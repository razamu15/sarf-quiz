import React from "react";
import { AbsoluteFill } from "remotion";
import { joinSegments, type ArabicSegment } from "./shared/arabic-segments";
import { PiecedWord } from "./shared/PiecedWord";
import type { PieceLook } from "./shared/piece-look";
import { ONE_WORD_IDS, ONE_WORD_WORDS, SWAPS } from "./reels/one-word/swaps";
import { stepStart as oneWordStepStart, swapStart } from "./reels/one-word/timeline";
import { wordLooksAt } from "./reels/one-word/wordLooks";
import { THREE_LETTERS_LOOKS } from "./reels/three-letters/WordSteps";
import { THREE_LETTERS_STEPS } from "./reels/three-letters/words";
import { COLORS, FONTS } from "./theme";

const FONT_SIZE = 100;

type CheckRow = {
  name: string;
  segments: readonly (ArabicSegment & { piece: string })[];
  looks: Readonly<Record<string, PieceLook>>;
};

/**
 * Every pieced word in the reels, in a look the reel shows it in: the
 * three-letters words with the root red, the one-word base word in its
 * first step (root lit, the rest dimmed), and each swap word as the swap
 * leaves it.
 */
const ROWS: readonly CheckRow[] = [
  ...THREE_LETTERS_STEPS.map((step) => ({ name: step.id, segments: step.segments, looks: THREE_LETTERS_LOOKS })),
  ...ONE_WORD_IDS.map((id) => {
    const swapIndex = SWAPS.findIndex((swap) => swap.to === id);
    const frame = swapIndex === -1 ? oneWordStepStart(0) + 50 : swapStart(swapIndex) + 40;
    return { name: id, segments: ONE_WORD_WORDS[id], looks: wordLooksAt(id, frame) };
  }),
];

const plainText: React.CSSProperties = {
  fontFamily: FONTS.arabic,
  fontSize: FONT_SIZE,
  lineHeight: 1.75,
  whiteSpace: "nowrap",
  textAlign: "center",
};

/**
 * A still for checking letter joining. Each row is one word: on the left the
 * word as the reel draws it (PiecedWord), laid exactly over the plain text
 * in gold, so a gold fringe is a shape that moved; on the right the plain
 * text in one span. Composition id `JoiningCheck`; not a reel.
 *
 * Used by: src/Root.tsx.
 */
export const JoiningCheck: React.FC = () => (
  <AbsoluteFill
    style={{ backgroundColor: COLORS.paper, padding: 40, flexDirection: "column", justifyContent: "space-around" }}
  >
    {ROWS.map((row) => (
      <div key={row.name} style={{ display: "flex", alignItems: "center" }}>
        <div style={{ position: "relative", flex: 1 }}>
          <div dir="rtl" style={{ ...plainText, color: COLORS.gold }}>
            {joinSegments(row.segments)}
          </div>
          <PiecedWord
            segments={row.segments}
            fontSize={FONT_SIZE}
            looks={row.looks}
            style={{ position: "absolute", inset: 0 }}
          />
        </div>
        <div dir="rtl" style={{ ...plainText, flex: 1, color: COLORS.ink }}>
          {joinSegments(row.segments)}
        </div>
      </div>
    ))}
  </AbsoluteFill>
);
