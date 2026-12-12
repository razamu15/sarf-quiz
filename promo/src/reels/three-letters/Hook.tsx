import React from "react";
import { interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { ArabicWord } from "../../shared/ArabicWord";
import { Caption } from "../../shared/Caption";
import { CALM_SPRING, EnterExit } from "../../shared/motion";
import { WORD_CENTRE_Y } from "./layout";
import { HOOK_FRAMES } from "./timeline";
import { ROOT_LETTERS } from "./words";

/** Gap between the three separate root letters before they close up. */
const LETTER_GAP = 120;
const LETTER_SIZE = 250;

/**
 * The opening 3 s: "Three letters. One idea: help." and the root letters
 * ن ص ر standing apart in red. In the last frames the letters close up and
 * fade to paper, just before the first word fades in where they were.
 *
 * Used by: ThreeLetters.tsx (frame 0).
 */
export const Hook: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const closing = spring({ frame: frame - (HOOK_FRAMES - 22), fps, config: CALM_SPRING, durationInFrames: 16 });
  const lettersFade = interpolate(frame, [HOOK_FRAMES - 10, HOOK_FRAMES - 2], [1, 0], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });

  return (
    <>
      <EnterExit
        durationInFrames={HOOK_FRAMES}
        exitFrames={12}
        style={{ position: "absolute", top: 40, left: 0, right: 0 }}
      >
        <Caption variant="hook" style={{ fontSize: 100 }}>
          Three letters.
          <br />
          One idea: help.
        </Caption>
      </EnterExit>
      <div
        dir="rtl"
        style={{
          position: "absolute",
          left: 0,
          right: 0,
          top: WORD_CENTRE_Y,
          transform: "translateY(-50%)",
          display: "flex",
          justifyContent: "center",
          gap: LETTER_GAP * (1 - closing),
        }}
      >
        {ROOT_LETTERS.map((letter, index) => {
          const appear = spring({ frame: frame - 10 - index * 6, fps, config: CALM_SPRING });
          return (
            <ArabicWord
              key={letter}
              segments={[{ text: letter, isRoot: true }]}
              fontSize={LETTER_SIZE}
              rootOpacity={appear * lettersFade}
            />
          );
        })}
      </div>
    </>
  );
};
