import React from "react";
import { spring, useCurrentFrame, useVideoConfig } from "remotion";
import { ArabicWord } from "../../shared/ArabicWord";
import { CALM_SPRING } from "../../shared/motion";
import { COLORS, FONTS } from "../../theme";
import { rowStart, UNLISTED_START } from "./timeline";
import { QURAN_WORDS, type QuranWord } from "./words";

const ROW_HEIGHT = 106;
const ARABIC_SIZE = 76;
const LATIN_SIZE = 46;
const ARABIC_BASELINE_LIFT = 24;
const COUNT_COLUMN_WIDTH = 170;
const ARABIC_COLUMN_WIDTH = 300;

/** Opacity and rise of a row that lands at `landFrame`. */
const useLanding = (landFrame: number): React.CSSProperties => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const land = spring({ frame: frame - landFrame, fps, config: CALM_SPRING, durationInFrames: 14 });
  return { opacity: land, transform: `translateY(${(1 - land) * 28}px)` };
};

const latin: React.CSSProperties = {
  fontFamily: FONTS.latin,
  fontSize: LATIN_SIZE,
  lineHeight: 1,
};

/** One row: its count on the left, its meaning, and the word on the right. */
const WordRow: React.FC<{ word: QuranWord; landFrame: number }> = ({ word, landFrame }) => (
  <div
    style={{
      ...useLanding(landFrame),
      height: ROW_HEIGHT,
      display: "flex",
      alignItems: "center",
    }}
  >
    <div style={{ ...latin, width: COUNT_COLUMN_WIDTH, color: COLORS.ink, fontVariantNumeric: "tabular-nums" }}>
      {word.quranCount}×
    </div>
    <div style={{ ...latin, flex: 1, color: COLORS.inkMuted, fontStyle: "italic" }}>{word.meaning}</div>
    {/* Raised so the Arabic baseline sits level with the English one. */}
    <div style={{ width: ARABIC_COLUMN_WIDTH, display: "flex", justifyContent: "flex-end", marginTop: -ARABIC_BASELINE_LIFT }}>
      <ArabicWord segments={word.segments} fontSize={ARABIC_SIZE} />
    </div>
  </div>
);

/**
 * The nine words stacking one per row as they land, then the line
 * "and a few rarer words". Its timings are whole-reel frames, so it takes
 * `sequenceStart`, the reel frame its Sequence starts on.
 *
 * Used by: QuranCount.tsx (the count section, under the running total).
 */
export const WordList: React.FC<{ sequenceStart: number }> = ({ sequenceStart }) => {
  const toLocal = (reelFrame: number): number => reelFrame - sequenceStart;
  return (
    <div>
      {QURAN_WORDS.map((word, index) => (
        <WordRow key={index} word={word} landFrame={toLocal(rowStart(index))} />
      ))}
      <UnlistedLine landFrame={toLocal(UNLISTED_START)} />
    </div>
  );
};

const UnlistedLine: React.FC<{ landFrame: number }> = ({ landFrame }) => (
  <div
    style={{
      ...useLanding(landFrame),
      ...latin,
      height: 56,
      display: "flex",
      alignItems: "center",
      paddingLeft: COUNT_COLUMN_WIDTH,
      color: COLORS.inkMuted,
      fontStyle: "italic",
    }}
  >
    and a few rarer words
  </div>
);
