import React from "react";
import { Easing, interpolate, interpolateColors, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { Caption } from "../../shared/Caption";
import { CALM_SPRING } from "../../shared/motion";
import { COLORS, FONTS } from "../../theme";
import { PEAK_START, rowStart, TALLY_DELAY, TALLY_FRAMES, UNLISTED_START } from "./timeline";
import { QURAN_WORDS, UNLISTED_WORDS_QURAN_COUNT } from "./words";

const TOTAL_SIZE = 180;
/** Wide enough for three digits, so the label beside it never moves as the total grows. */
const TOTAL_WIDTH = 330;

/** How far one step of the count has run at `frame`, 0–1, for a step that lands at `landFrame`. */
const tallyProgress = (frame: number, landFrame: number): number =>
  interpolate(frame, [landFrame + TALLY_DELAY, landFrame + TALLY_DELAY + TALLY_FRAMES], [0, 1], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
    easing: Easing.out(Easing.cubic),
  });

/**
 * The running total at `frame`: every landed word's count, then the
 * unlisted rarer words, each counted up over a few frames once it lands.
 */
const runningTotalAt = (frame: number): number => {
  const listed = QURAN_WORDS.reduce(
    (sum, word, index) => sum + word.quranCount * tallyProgress(frame, rowStart(index)),
    0,
  );
  return Math.round(listed + UNLISTED_WORDS_QURAN_COUNT * tallyProgress(frame, UNLISTED_START));
};

/**
 * The running total above the list, read as one line: "844 times in the
 * Quran". Starts at 0; turns red and swells slightly when it reaches 854.
 * Its timings are whole-reel frames, so it takes `sequenceStart`, the reel frame its Sequence starts on.
 *
 * Used by: QuranCount.tsx (top of the count section).
 */
export const RunningTotal: React.FC<{ sequenceStart: number }> = ({ sequenceStart }) => {
  const frame = useCurrentFrame() + sequenceStart;
  const { fps } = useVideoConfig();
  const peak = spring({ frame: frame - PEAK_START, fps, config: CALM_SPRING, durationInFrames: 16 });
  return (
    <div style={{ display: "flex", alignItems: "baseline", justifyContent: "center", gap: 24 }}>
      <div
        style={{
          width: TOTAL_WIDTH,
          fontFamily: FONTS.latin,
          fontSize: TOTAL_SIZE,
          lineHeight: 1,
          fontWeight: 500,
          letterSpacing: "-0.03em",
          textAlign: "right",
          fontVariantNumeric: "tabular-nums",
          color: interpolateColors(peak, [0, 1], [COLORS.ink, COLORS.accent]),
          transform: `scale(${1 + 0.08 * peak})`,
          transformOrigin: "right bottom",
        }}
      >
        {runningTotalAt(frame)}
      </div>
      <Caption variant="label" style={{ fontSize: 52, textAlign: "left", whiteSpace: "nowrap" }}>
        times in the Quran
      </Caption>
    </div>
  );
};
