import React from "react";
import { interpolate, Sequence, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { Caption } from "../../shared/Caption";
import { EndCard } from "../../shared/EndCard";
import { CALM_SPRING, EnterExit } from "../../shared/motion";
import { ReelFrame } from "../../shared/ReelFrame";
import { StepCounter } from "../../shared/StepCounter";
import { SENTENCE_TOP } from "./layout";
import { SWAPS } from "./swaps";
import {
  ALL_LIT_FRAMES,
  ALL_LIT_START,
  END_CARD_FRAMES,
  END_CARD_START,
  HOOK_FRAMES,
  STEP_FRAMES,
  STEPS_START,
  stepStart,
  SWAP_INTRO_FRAMES,
  SWAP_INTRO_START,
  SWAPS_START,
  swapStart,
} from "./timeline";
import { REVEAL_STEPS } from "./word";
import { WordStage } from "./WordStage";

export type OneWordProps = {
  showSafeAreaGuides: boolean;
};

const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;

/** One English line under the word: when it shows and what it says. */
type SentenceSpan = { start: number; end: number; sentence: string };

/**
 * The English line in every section. The last step's line stays on through
 * the all-lit moment and the swap introduction.
 */
const SENTENCES: readonly SentenceSpan[] = [
  ...REVEAL_STEPS.map((step, index) => ({
    start: stepStart(index),
    end: index + 1 < REVEAL_STEPS.length ? stepStart(index + 1) : SWAPS_START,
    sentence: step.sentence,
  })),
  ...SWAPS.map((swap, index) => ({
    start: swapStart(index),
    end: index + 1 < SWAPS.length ? swapStart(index + 1) : END_CARD_START,
    sentence: swap.sentence,
  })),
];

/**
 * Reel 3, "One word": يَسْتَغْفِرُونَ read piece by piece, from the root
 * outward, while the English it stands for builds up underneath; then three
 * of its pieces are swapped, one at a time, and the meaning follows.
 * Composition id `OneWord`.
 *
 * Used by: src/Root.tsx.
 */
export const OneWord: React.FC<OneWordProps> = ({ showSafeAreaGuides }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const stepIndex = Math.floor((frame - STEPS_START) / STEP_FRAMES);
  const showCounter = stepIndex >= 0 && stepIndex < REVEAL_STEPS.length;
  const stageOpacity =
    spring({ frame: frame - 8, fps, config: CALM_SPRING }) *
    interpolate(frame, [END_CARD_START - 12, END_CARD_START], [1, 0], clamp);

  return (
    <ReelFrame showSafeAreaGuides={showSafeAreaGuides}>
      <Sequence durationInFrames={HOOK_FRAMES} name="Hook">
        <EnterExit
          durationInFrames={HOOK_FRAMES}
          exitFrames={12}
          style={{ position: "absolute", top: 40, left: 0, right: 0 }}
        >
          <Caption variant="hook" style={{ fontSize: 100 }}>
            One Arabic word.
            <br />
            A whole sentence.
          </Caption>
        </EnterExit>
      </Sequence>

      <Sequence durationInFrames={END_CARD_START} name="Words" layout="none">
        <WordStage opacity={stageOpacity} />
      </Sequence>

      {SENTENCES.map(({ start, end, sentence }) => {
        const length = end - start - 6;
        return (
          <Sequence key={sentence} from={start + 6} durationInFrames={length} name={`Sentence: ${sentence}`}>
            <EnterExit
              durationInFrames={length}
              exitFrames={8}
              distance={24}
              style={{ position: "absolute", top: SENTENCE_TOP, left: 0, right: 0 }}
            >
              <Caption variant="meaning">{sentence}</Caption>
            </EnterExit>
          </Sequence>
        );
      })}

      <Sequence from={ALL_LIT_START + 18} durationInFrames={ALL_LIT_FRAMES - 18} name="Quran count">
        <EnterExit
          durationInFrames={ALL_LIT_FRAMES - 18}
          exitFrames={8}
          distance={24}
          style={{ position: "absolute", top: SENTENCE_TOP + 130, left: 0, right: 0 }}
        >
          <Caption variant="label">This verb appears 40 times in the Quran.</Caption>
        </EnterExit>
      </Sequence>

      {showCounter ? (
        <StepCounter
          current={stepIndex + 1}
          total={REVEAL_STEPS.length}
          style={{ position: "absolute", top: 20, left: 0 }}
        />
      ) : null}

      <Sequence from={SWAP_INTRO_START} durationInFrames={SWAP_INTRO_FRAMES + 6} name="Swap intro">
        <EnterExit
          durationInFrames={SWAP_INTRO_FRAMES + 6}
          exitFrames={10}
          style={{ position: "absolute", top: 40, left: 0, right: 0 }}
        >
          <Caption variant="line">
            Change one piece.
            <br />
            The meaning changes.
          </Caption>
        </EnterExit>
      </Sequence>

      <Sequence from={END_CARD_START} durationInFrames={END_CARD_FRAMES} name="End card">
        <EndCard durationInFrames={END_CARD_FRAMES} />
      </Sequence>
    </ReelFrame>
  );
};
