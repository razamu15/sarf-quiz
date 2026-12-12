import React, { useEffect, useRef } from "react";
import { assertSegments, joinSegments, type ArabicSegment } from "./arabic-segments";
import { pieceLookColor, type PieceLook } from "./piece-look";
import { useSegmentExtents, type SegmentExtent } from "./useSegmentExtents";
import { FONTS } from "../theme";

/**
 * One segment of a pieced word and the piece it belongs to. A piece is a
 * group of letters coloured and shown together: in يَسْتَغْفِرُونَ the piece
 * `root` is غْ فِ رُ.
 *
 * Used by: PiecedWord.tsx, the word data of reels/one-word and reels/three-letters.
 */
export type PiecedSegment<P extends string> = ArabicSegment & { piece: P };

/**
 * Where each piece of a word sits, in px from the horizontal centre of the
 * word. A piece split in two (the root of مَنْصُور, around the و) has no
 * single extent and is null; a piece the word does not have is missing.
 */
export type PieceExtents<P extends string> = Readonly<Partial<Record<P, SegmentExtent | null>>>;

type PiecedWordProps<P extends string> = {
  segments: readonly PiecedSegment<P>[];
  fontSize: number;
  /** The look of every piece; pieces the word does not have are ignored. */
  looks: Readonly<Record<P, PieceLook>>;
  /** Called once, when the pieces have been measured. */
  onMeasure?: (extents: PieceExtents<P>) => void;
  style?: React.CSSProperties;
};

/** Line height of the word, with room above and below for the vowel marks. */
const LINE_HEIGHT = 1.75;

/**
 * A fully vowelled word, centred in its box, whose pieces are coloured,
 * dimmed and shown separately. The word is drawn once per piece, the copies
 * stacked exactly: each copy shows only its own piece's letters (the others
 * are transparent but still shaped, so every copy lines up). No letter ever
 * gets an opacity or transform, so the word stays joined.
 *
 * Used by: reels/one-word (WordStage), reels/three-letters (WordSteps), JoiningCheck.tsx.
 */
export const PiecedWord = <P extends string>({
  segments,
  fontSize,
  looks,
  onMeasure,
  style,
}: PiecedWordProps<P>): React.ReactElement => {
  assertSegments(segments);
  const wordRef = useRef<HTMLDivElement>(null);
  const segmentExtents = useSegmentExtents(wordRef, fontSize, joinSegments(segments));
  const onMeasureRef = useRef(onMeasure);
  onMeasureRef.current = onMeasure;
  useEffect(() => {
    if (segmentExtents !== null) {
      onMeasureRef.current?.(pieceExtents(segments, segmentExtents));
    }
  }, [segments, segmentExtents]);

  const layers = [...new Set(segments.map((segment) => segment.piece))];
  const textStyle: React.CSSProperties = {
    fontFamily: FONTS.arabic,
    fontSize,
    lineHeight: LINE_HEIGHT,
    whiteSpace: "nowrap",
    textAlign: "center",
  };

  return (
    <div dir="rtl" lang="ar" style={style}>
      <div ref={wordRef} style={{ position: "relative" }}>
        {layers.map((piece, layerIndex) => {
          const look = looks[piece];
          // The first copy sets the box size; the rest lie exactly on top of it.
          const isFirstLayer = layerIndex === 0;
          return (
            <div
              key={piece}
              aria-hidden={!isFirstLayer}
              style={{
                ...textStyle,
                color: pieceLookColor(look),
                opacity: look.opacity,
                position: isFirstLayer ? "relative" : "absolute",
                inset: isFirstLayer ? undefined : 0,
                // A lit piece is drawn over an ink or dimmed one where their joins touch.
                zIndex: look.accent > 0.5 ? 2 : 1,
              }}
            >
              {segments.map((segment, index) => (
                <span
                  key={index}
                  data-segment-index={isFirstLayer ? index : undefined}
                  style={segment.piece === piece ? undefined : { color: "transparent" }}
                >
                  {segment.text}
                </span>
              ))}
            </div>
          );
        })}
      </div>
    </div>
  );
};

/** Each piece's extent, from its first to its last letter; null if other letters come between. */
const pieceExtents = <P extends string>(
  segments: readonly PiecedSegment<P>[],
  segmentExtents: readonly SegmentExtent[],
): PieceExtents<P> => {
  const extents: Partial<Record<P, SegmentExtent | null>> = {};
  for (const piece of new Set(segments.map((segment) => segment.piece))) {
    const indices = segments.flatMap((segment, index) => (segment.piece === piece ? [index] : []));
    const isOneRun = indices[indices.length - 1] - indices[0] === indices.length - 1;
    const own = indices.map((index) => segmentExtents[index]);
    extents[piece] = isOneRun
      ? { left: Math.min(...own.map((e) => e.left)), right: Math.max(...own.map((e) => e.right)) }
      : null;
  }
  return extents;
};
