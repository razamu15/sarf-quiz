import { useCallback, useEffect, useState } from "react";
import { continueRender, delayRender } from "remotion";
import type { PieceExtents } from "./PiecedWord";
import type { SegmentExtent } from "./useSegmentExtents";

/**
 * Collects the measured piece extents of every word a reel draws, keyed by
 * the reel's word ids, and holds the frame (delayRender) until all of them
 * are in. Pass `measureWord(id)` as each PiecedWord's `onMeasure`.
 * `extents` is null until every word has been measured.
 *
 * Used by: reels/one-word (WordStage), reels/three-letters (WordSteps).
 */
export const useMeasuredWords = <K extends string, P extends string>(
  wordIds: readonly K[],
): {
  extents: Readonly<Record<K, PieceExtents<P>>> | null;
  measureWord: (wordId: K) => (extents: PieceExtents<P>) => void;
} => {
  const [measured, setMeasured] = useState<Partial<Record<K, PieceExtents<P>>>>({});
  const [handle] = useState(() => delayRender("Measuring every word of the reel"));
  const isComplete = wordIds.every((id) => measured[id] !== undefined);

  useEffect(() => {
    if (isComplete) {
      continueRender(handle);
    }
  }, [isComplete, handle]);

  const measureWord = useCallback(
    (wordId: K) => (extents: PieceExtents<P>) =>
      setMeasured((previous) => ({ ...previous, [wordId]: extents })),
    [],
  );

  return {
    extents: isComplete ? (measured as Record<K, PieceExtents<P>>) : null,
    measureWord,
  };
};

/**
 * The extent of `piece` in a measured word. Throws if the word does not
 * have the piece, or has it in two parts, since nothing can be drawn under it.
 *
 * Used by: reels/one-word and reels/three-letters (placing brackets and aligning words).
 */
export const extentOf = <P extends string>(
  extents: PieceExtents<P>,
  piece: P,
  wordName: string,
): SegmentExtent => {
  const extent = extents[piece];
  if (extent === undefined || extent === null) {
    throw new Error(`${wordName}: piece "${piece}" is ${extent === null ? "not one run of letters" : "missing"}`);
  }
  return extent;
};
