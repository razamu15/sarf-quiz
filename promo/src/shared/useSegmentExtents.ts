import { useLayoutEffect, useState, type RefObject } from "react";
import { cancelRender, continueRender, delayRender } from "remotion";
import { FONTS } from "../theme";

/**
 * Where one segment's letters sit, in px from the horizontal centre of the
 * word (negative is left of centre). The word is centred in its box, so
 * these hold whatever width the box has.
 */
export type SegmentExtent = {
  left: number;
  right: number;
};

/**
 * Measures where each segment of a rendered word sits, so a bracket can be
 * drawn under exactly those letters. Reads every element under `wordRef`
 * that has a `data-segment-index` attribute, once the Arabic font has
 * loaded, and holds the frame (delayRender) until it has. Returns null
 * until then.
 *
 * Joined letters share their join point, so neighbouring segments touch.
 *
 * Used by: PiecedWord.tsx (every pieced word in reels/one-word and reels/three-letters).
 */
export const useSegmentExtents = (
  wordRef: RefObject<HTMLElement | null>,
  fontSize: number,
  text: string,
): SegmentExtent[] | null => {
  const [extents, setExtents] = useState<SegmentExtent[] | null>(null);
  const [handle] = useState(() => delayRender("Measuring the letters of a pieced word"));

  useLayoutEffect(() => {
    let cancelled = false;
    document.fonts
      .load(`${fontSize}px ${FONTS.arabic}`, text)
      .then(() => {
        if (cancelled) {
          return;
        }
        const word = wordRef.current;
        if (word === null) {
          throw new Error("useSegmentExtents: the word is not mounted");
        }
        // offsetLeft and offsetWidth are layout px, unaffected by the Studio's
        // preview scaling. The box may not have its final width yet when this
        // runs, so only distances between the letters are kept.
        const spans = Array.from(word.querySelectorAll<HTMLElement>("[data-segment-index]"));
        const raw = spans
          .sort((a, b) => Number(a.dataset.segmentIndex) - Number(b.dataset.segmentIndex))
          .map((span) => ({ left: span.offsetLeft, right: span.offsetLeft + span.offsetWidth }));
        if (raw.length === 0 || raw.every((extent) => extent.right === extent.left)) {
          throw new Error(`useSegmentExtents: no letters measured (${raw.length} spans)`);
        }
        const centre =
          (Math.min(...raw.map((e) => e.left)) + Math.max(...raw.map((e) => e.right))) / 2;
        const measured = raw.map((e) => ({ left: e.left - centre, right: e.right - centre }));
        setExtents(measured);
        continueRender(handle);
      })
      .catch((error: unknown) => cancelRender(error));
    return () => {
      cancelled = true;
    };
  }, [wordRef, fontSize, text, handle]);

  return extents;
};
