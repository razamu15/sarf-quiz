import React from "react";
import { interpolate, Sequence, useCurrentFrame } from "remotion";
import { EnterExit } from "../../shared/motion";
import { PieceBrackets } from "../../shared/PieceBrackets";
import { PiecedWord, type PieceExtents } from "../../shared/PiecedWord";
import { PIECE_LOOKS, type PieceLook } from "../../shared/piece-look";
import { extentOf, useMeasuredWords } from "../../shared/useMeasuredWords";
import { COLORS } from "../../theme";
import { BRACKET_TOP, WORD_CENTRE_Y, WORD_FONT_SIZE } from "./layout";
import { CLOSING_LINE_START, stepStart, WORD_IN_FRAMES, WORD_OUT_FRAMES } from "./timeline";
import {
  THREE_LETTERS_STEPS,
  THREE_LETTERS_WORD_IDS,
  type ThreeLettersPieceId,
  type ThreeLettersWordId,
} from "./words";

/**
 * Root letters red, everything the pattern adds in ink. Nothing is ever
 * dimmed in this reel, so red always means "root".
 *
 * Used by: WordSteps below, JoiningCheck.tsx.
 */
export const THREE_LETTERS_LOOKS: Readonly<Record<ThreeLettersPieceId, PieceLook>> = {
  root: PIECE_LOOKS.lit,
  subjectEnding: PIECE_LOOKS.ink,
  presentPrefix: PIECE_LOOKS.ink,
  seekingLetters: PIECE_LOOKS.ink,
  participleMim: PIECE_LOOKS.ink,
  participleWaw: PIECE_LOOKS.ink,
};

const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;

/** Last frame (exclusive) of step `index`'s word. */
const stepEnd = (index: number): number =>
  index + 1 < THREE_LETTERS_STEPS.length ? stepStart(index + 1) : CLOSING_LINE_START;

/**
 * How visible word `index` is at `frame`: it fades in from paper at the
 * start of its step and out to paper at the end, so two words never overlap.
 */
const wordOpacity = (index: number, frame: number): number => {
  const start = stepStart(index);
  const end = stepEnd(index);
  return Math.min(
    interpolate(frame, [start, start + WORD_IN_FRAMES], [0, 1], clamp),
    interpolate(frame, [end - WORD_OUT_FRAMES, end], [1, 0], clamp),
  );
};

/**
 * The five words in the same place, one per step, each with the brackets
 * under its added letters and their label. Every word stays mounted (the
 * ones not showing are transparent) so each is measured once, before the
 * first frame.
 *
 * Used by: ThreeLetters.tsx.
 */
export const WordSteps: React.FC = () => {
  const frame = useCurrentFrame();
  const { extents, measureWord } = useMeasuredWords<ThreeLettersWordId, ThreeLettersPieceId>(
    THREE_LETTERS_WORD_IDS,
  );
  return (
    <>
      {THREE_LETTERS_STEPS.map((step, index) => (
        <PiecedWord
          key={step.id}
          segments={step.segments}
          fontSize={WORD_FONT_SIZE}
          looks={THREE_LETTERS_LOOKS}
          onMeasure={measureWord(step.id)}
          style={{
            position: "absolute",
            left: 0,
            right: 0,
            top: WORD_CENTRE_Y,
            transform: "translateY(-50%)",
            opacity: wordOpacity(index, frame),
          }}
        />
      ))}
      {extents !== null
        ? THREE_LETTERS_STEPS.map((step, index) => (
            <StepLabel key={step.id} index={index} extents={extents[step.id]} />
          ))
        : null}
    </>
  );
};

/** The brackets and label of step `index`, arriving just after its word and leaving with it. */
const StepLabel: React.FC<{ index: number; extents: PieceExtents<ThreeLettersPieceId> }> = ({
  index,
  extents,
}) => {
  const step = THREE_LETTERS_STEPS[index];
  const from = stepStart(index) + WORD_IN_FRAMES - 2;
  const length = stepEnd(index) - from;
  return (
    <Sequence from={from} durationInFrames={length} layout="none">
      <EnterExit
        durationInFrames={length}
        exitFrames={WORD_OUT_FRAMES}
        distance={16}
        style={{ position: "absolute", inset: 0 }}
      >
        <PieceBrackets
          extents={step.labelledPieces.map((piece) => extentOf(extents, piece, step.id))}
          wordOffset={0}
          top={BRACKET_TOP}
          label={step.label}
          labelAnchor={step.labelAnchor}
          color={COLORS.inkMuted}
        />
      </EnterExit>
    </Sequence>
  );
};

