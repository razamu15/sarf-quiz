import React from "react";
import { spring, useCurrentFrame, useVideoConfig } from "remotion";
import { ArabicWord } from "../../shared/ArabicWord";
import { Caption } from "../../shared/Caption";
import { CALM_SPRING, EnterExit } from "../../shared/motion";
import { COLORS, FONTS } from "../../theme";
import { HOOK_FRAMES } from "./timeline";
import { ROOT_LETTERS, ROOT_QURAN_COUNT } from "./words";

/** The hook's 854: the largest thing on screen. */
const HOOK_NUMBER_SIZE = 400;

/**
 * The opening 3 s: the root letters ع ل م standing apart, then
 * "This root appears 854 times in the Quran." with 854 at full size.
 *
 * Used by: QuranCount.tsx (frame 0).
 */
export const Hook: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  return (
    <EnterExit
      durationInFrames={HOOK_FRAMES}
      exitFrames={12}
      distance={0}
      style={{
        position: "absolute",
        inset: 0,
        display: "flex",
        flexDirection: "column",
        alignItems: "center",
        justifyContent: "center",
      }}
    >
      <div dir="rtl" style={{ display: "flex", justifyContent: "center", gap: 110, marginBottom: 60 }}>
        {ROOT_LETTERS.map((letter, index) => (
          <ArabicWord
            key={letter}
            segments={[{ text: letter, isRoot: true }]}
            fontSize={170}
            rootOpacity={spring({ frame: frame - index * 5, fps, config: CALM_SPRING })}
          />
        ))}
      </div>
      <EnterExit durationInFrames={HOOK_FRAMES} enterDelay={14} exitFrames={null}>
        <Caption variant="line">This root appears</Caption>
        <div
          style={{
            fontFamily: FONTS.latin,
            fontSize: HOOK_NUMBER_SIZE,
            lineHeight: 1,
            fontWeight: 500,
            letterSpacing: "-0.03em",
            color: COLORS.ink,
            textAlign: "center",
            fontVariantNumeric: "tabular-nums",
            margin: "16px 0 8px",
          }}
        >
          {ROOT_QURAN_COUNT}
        </div>
        <Caption variant="line">times in the Quran.</Caption>
      </EnterExit>
    </EnterExit>
  );
};
