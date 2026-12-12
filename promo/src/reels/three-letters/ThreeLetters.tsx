import React from "react";
import { Sequence } from "remotion";
import { Caption } from "../../shared/Caption";
import { EndCard } from "../../shared/EndCard";
import { EnterExit } from "../../shared/motion";
import { ReelFrame } from "../../shared/ReelFrame";
import { Hook } from "./Hook";
import { MEANING_TOP } from "./layout";
import {
  CLOSING_LINE_FRAMES,
  CLOSING_LINE_START,
  END_CARD_FRAMES,
  END_CARD_START,
  HOOK_FRAMES,
  stepStart,
  WORD_IN_FRAMES,
  WORD_OUT_FRAMES,
} from "./timeline";
import { WordSteps } from "./WordSteps";
import { THREE_LETTERS_STEPS } from "./words";

export type ThreeLettersProps = {
  showSafeAreaGuides: boolean;
};

/**
 * Reel 1, "Three letters": the root ن ص ر in five words, root letters always
 * red, each word's added letters bracketed with what they add, and the
 * meaning below. Composition id `ThreeLetters`.
 *
 * Used by: src/Root.tsx.
 */
export const ThreeLetters: React.FC<ThreeLettersProps> = ({ showSafeAreaGuides }) => (
  <ReelFrame showSafeAreaGuides={showSafeAreaGuides}>
    <Sequence durationInFrames={HOOK_FRAMES} name="Hook">
      <Hook />
    </Sequence>

    <Sequence durationInFrames={CLOSING_LINE_START} name="Words" layout="none">
      <WordSteps />
    </Sequence>

    {THREE_LETTERS_STEPS.map((step, index) => {
      const from = stepStart(index) + WORD_IN_FRAMES;
      const end = index + 1 < THREE_LETTERS_STEPS.length ? stepStart(index + 1) : CLOSING_LINE_START;
      return (
        <Sequence key={step.id} from={from} durationInFrames={end - from} name={`Meaning: ${step.meaning}`}>
          <EnterExit
            durationInFrames={end - from}
            exitFrames={WORD_OUT_FRAMES}
            distance={24}
            style={{ position: "absolute", top: MEANING_TOP, left: 0, right: 0 }}
          >
            <Caption variant="meaning">{step.meaning}</Caption>
          </EnterExit>
        </Sequence>
      );
    })}

    <Sequence from={CLOSING_LINE_START} durationInFrames={CLOSING_LINE_FRAMES} name="Closing line">
      <EnterExit
        durationInFrames={CLOSING_LINE_FRAMES}
        exitFrames={10}
        style={{ position: "absolute", top: 300, left: 0, right: 0 }}
      >
        <Caption variant="line">
          The root carries
          <br />
          the idea.
        </Caption>
      </EnterExit>
      <EnterExit
        durationInFrames={CLOSING_LINE_FRAMES}
        enterDelay={14}
        exitFrames={10}
        style={{ position: "absolute", top: 600, left: 0, right: 0 }}
      >
        <Caption variant="line">
          The pattern
          <br />
          does the rest.
        </Caption>
      </EnterExit>
    </Sequence>

    <Sequence from={END_CARD_START} durationInFrames={END_CARD_FRAMES} name="End card">
      <EndCard durationInFrames={END_CARD_FRAMES} />
    </Sequence>
  </ReelFrame>
);
