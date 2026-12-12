import React from "react";
import { Sequence } from "remotion";
import { ArabicWord } from "../../shared/ArabicWord";
import { Caption } from "../../shared/Caption";
import { EndCard } from "../../shared/EndCard";
import { EnterExit } from "../../shared/motion";
import { ReelFrame } from "../../shared/ReelFrame";
import { COLORS, FONTS } from "../../theme";
import { Hook } from "./Hook";
import { RunningTotal } from "./RunningTotal";
import {
  CLOSING_LINE_FRAMES,
  CLOSING_LINE_START,
  COUNT_FRAMES,
  COUNT_START,
  END_CARD_FRAMES,
  END_CARD_START,
  HOOK_FRAMES,
} from "./timeline";
import { WordList } from "./WordList";
import { ROOT_LETTERS } from "./words";

export type QuranCountProps = {
  showSafeAreaGuides: boolean;
};

/** Top of the running total, low enough that it stays in the safe area when it swells at 854. */
const TOTAL_TOP = 20;
/** Top of the word list, from the top of the safe area; the running total sits above it. */
const LIST_TOP = 214;

/**
 * Reel 2, "Quran count": the root ع ل م occurs 854 times in the Quran.
 * Nine of its words land in a list, each adding its count to a running
 * total, every one with the same three red root letters. Composition id
 * `QuranCount`.
 *
 * Used by: src/Root.tsx.
 */
export const QuranCount: React.FC<QuranCountProps> = ({ showSafeAreaGuides }) => (
  <ReelFrame showSafeAreaGuides={showSafeAreaGuides}>
    <Sequence durationInFrames={HOOK_FRAMES} name="Hook">
      <Hook />
    </Sequence>

    <Sequence from={COUNT_START} durationInFrames={COUNT_FRAMES} name="Count">
      <EnterExit durationInFrames={COUNT_FRAMES} exitFrames={12} distance={0} style={{ position: "absolute", inset: 0 }}>
        <div style={{ position: "absolute", top: TOTAL_TOP, left: 0, right: 0 }}>
          <RunningTotal sequenceStart={COUNT_START} />
        </div>
        <div style={{ position: "absolute", top: LIST_TOP, left: 0, right: 0 }}>
          <WordList sequenceStart={COUNT_START} />
        </div>
        <div
          style={{
            position: "absolute",
            bottom: 0,
            left: 0,
            right: 0,
            fontFamily: FONTS.latin,
            fontSize: 30,
            lineHeight: 1.2,
            color: COLORS.inkFaint,
            textAlign: "center",
          }}
        >
          Counts: Quranic Arabic Corpus
        </div>
      </EnterExit>
    </Sequence>

    <Sequence from={CLOSING_LINE_START} durationInFrames={CLOSING_LINE_FRAMES} name="Closing line">
      <EnterExit
        durationInFrames={CLOSING_LINE_FRAMES}
        exitFrames={10}
        style={{
          position: "absolute",
          inset: 0,
          display: "flex",
          flexDirection: "column",
          justifyContent: "center",
        }}
      >
        <Caption variant="line">One root.</Caption>
        <Caption variant="line" style={{ marginTop: 48 }}>
          Learn its patterns,
          <br />
          and you recognise
          <br />
          all of them.
        </Caption>
        <div dir="rtl" style={{ display: "flex", justifyContent: "center", gap: 90, marginTop: 40 }}>
          {ROOT_LETTERS.map((letter) => (
            <ArabicWord key={letter} segments={[{ text: letter, isRoot: true }]} fontSize={160} />
          ))}
        </div>
      </EnterExit>
    </Sequence>

    <Sequence from={END_CARD_START} durationInFrames={END_CARD_FRAMES} name="End card">
      <EndCard durationInFrames={END_CARD_FRAMES} />
    </Sequence>
  </ReelFrame>
);
