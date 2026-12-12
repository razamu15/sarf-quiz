import React from "react";
import { Sequence, useCurrentFrame } from "remotion";
import { EnterExit } from "../../shared/motion";
import { PieceBrackets } from "../../shared/PieceBrackets";
import { PiecedWord, type PieceExtents } from "../../shared/PiecedWord";
import { extentOf, useMeasuredWords } from "../../shared/useMeasuredWords";
import { COLORS } from "../../theme";
import { BRACKET_TOP, WORD_CENTRE_Y, WORD_FONT_SIZE } from "./layout";
import { ALIGN_PIECE, ONE_WORD_IDS, ONE_WORD_WORDS, SWAPS, type OneWordId } from "./swaps";
import {
  ALL_LIT_FRAMES,
  ALL_LIT_START,
  MORPH_FRAMES,
  STEP_FRAMES,
  stepStart,
  SWAP_FRAMES,
  swapStart,
} from "./timeline";
import { wordLooksAt } from "./wordLooks";
import { REVEAL_STEPS, WORD_PIECE_IDS, type PieceLabel, type WordPieceId } from "./word";

type WordExtents = Readonly<Record<OneWordId, PieceExtents<WordPieceId>>>;

/**
 * Each word's horizontal shift from the centre: the base word is centred,
 * and every swap places its new word so the piece both words share (سْتَ)
 * sits exactly where it was.
 */
const wordOffsets = (extents: WordExtents): Record<OneWordId, number> => {
  const offsets: Partial<Record<OneWordId, number>> = { base: 0 };
  for (const swap of SWAPS) {
    const fromOffset = offsets[swap.from];
    if (fromOffset === undefined) {
      throw new Error(`One word: swap to "${swap.to}" starts from "${swap.from}", which is not on screen yet`);
    }
    offsets[swap.to] =
      fromOffset +
      extentOf(extents[swap.from], ALIGN_PIECE, swap.from).left -
      extentOf(extents[swap.to], ALIGN_PIECE, swap.to).left;
  }
  return offsets as Record<OneWordId, number>;
};

/**
 * Every word of the reel, in the safe area, and the brackets under them:
 * the base word through the hook, the steps and the all-lit moment, then the
 * swaps. All four words stay mounted (hidden ones are transparent) so each
 * is measured once, before the first frame.
 *
 * Used by: OneWord.tsx.
 */
export const WordStage: React.FC<{ opacity: number }> = ({ opacity }) => {
  const frame = useCurrentFrame();
  const { extents, measureWord } = useMeasuredWords<OneWordId, WordPieceId>(ONE_WORD_IDS);
  const offsets = extents === null ? null : wordOffsets(extents);

  return (
    <div style={{ position: "absolute", inset: 0, opacity }}>
      {ONE_WORD_IDS.map((id) => (
        <PiecedWord
          key={id}
          segments={ONE_WORD_WORDS[id]}
          fontSize={WORD_FONT_SIZE}
          looks={wordLooksAt(id, frame)}
          onMeasure={measureWord(id)}
          style={{
            position: "absolute",
            left: 0,
            right: 0,
            top: WORD_CENTRE_Y,
            transform: `translate(${offsets === null ? 0 : offsets[id]}px, -50%)`,
          }}
        />
      ))}
      {extents !== null && offsets !== null ? <StageBrackets extents={extents} offsets={offsets} /> : null}
    </div>
  );
};

const fill = { position: "absolute", inset: 0 } as const;

/** One labelled set of brackets under a word, entering and leaving with its Sequence. */
const LabelledBrackets: React.FC<{
  label: PieceLabel | null;
  pieces: readonly WordPieceId[];
  wordId: OneWordId;
  extents: WordExtents;
  offsets: Record<OneWordId, number>;
  durationInFrames: number;
  exitFrames: number | null;
}> = ({ label, pieces, wordId, extents, offsets, durationInFrames, exitFrames }) => (
  <EnterExit durationInFrames={durationInFrames} exitFrames={exitFrames} distance={16} style={fill}>
    <PieceBrackets
      extents={pieces.map((piece) => extentOf(extents[wordId], piece, wordId))}
      wordOffset={offsets[wordId]}
      top={BRACKET_TOP}
      label={label === null ? null : label.label}
      labelAnchor={label === null ? "centre" : label.labelAnchor}
      color={COLORS.accent}
    />
  </EnterExit>
);

/**
 * The brackets: the lit piece's bracket and label in each step, all four
 * brackets without labels once every piece is lit, and each swap's bracket
 * and label once its cross-fade is done.
 */
const StageBrackets: React.FC<{ extents: WordExtents; offsets: Record<OneWordId, number> }> = ({
  extents,
  offsets,
}) => (
  <>
    {REVEAL_STEPS.map((step, index) => (
      <Sequence key={index} from={stepStart(index) + 4} durationInFrames={STEP_FRAMES - 4} layout="none">
        <LabelledBrackets
          label={step}
          pieces={step.pieces}
          wordId="base"
          extents={extents}
          offsets={offsets}
          durationInFrames={STEP_FRAMES - 4}
          exitFrames={8}
        />
      </Sequence>
    ))}
    <Sequence from={ALL_LIT_START + 4} durationInFrames={ALL_LIT_FRAMES - 4} layout="none">
      <LabelledBrackets
        label={null}
        pieces={WORD_PIECE_IDS}
        wordId="base"
        extents={extents}
        offsets={offsets}
        durationInFrames={ALL_LIT_FRAMES - 4}
        exitFrames={8}
      />
    </Sequence>
    {SWAPS.map((swap, index) => {
      const from = swapStart(index) + MORPH_FRAMES - 4;
      const length = SWAP_FRAMES - (MORPH_FRAMES - 4);
      return (
        <Sequence key={swap.to} from={from} durationInFrames={length} layout="none">
          <LabelledBrackets
            label={swap.bracket}
            pieces={swap.bracket.pieces}
            wordId={swap.bracket.onWord === "from" ? swap.from : swap.to}
            extents={extents}
            offsets={offsets}
            durationInFrames={length}
            exitFrames={8}
          />
        </Sequence>
      );
    })}
  </>
);
