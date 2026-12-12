/**
 * One base letter of an Arabic word together with its vowel marks, and
 * whether that letter is a root letter. نَصَرَ is three segments: نَ صَ رَ.
 *
 * Used by: ArabicWord.tsx and PiecedWord.tsx (rendering), every reel's word data.
 */
export type ArabicSegment = {
  text: string;
  isRoot: boolean;
};

// Arabic combining marks: tanwīn, ḥarakāt, shadda, sukūn, superscript alif.
const MARK = /[ً-ٰٟ]/u;

/**
 * Throws unless every segment is exactly one base letter followed only by
 * marks. Catches a word typed into the wrong segments before it renders.
 *
 * Used by: ArabicWord.tsx and PiecedWord.tsx, on every render.
 */
export const assertSegments = (segments: readonly ArabicSegment[]): void => {
  if (segments.length === 0) {
    throw new Error("ArabicWord: a word needs at least one segment");
  }
  for (const segment of segments) {
    const chars = Array.from(segment.text);
    const baseLetters = chars.filter((ch) => !MARK.test(ch));
    if (baseLetters.length !== 1 || MARK.test(chars[0])) {
      throw new Error(
        `ArabicWord: segment "${segment.text}" must be one base letter followed by its marks`,
      );
    }
  }
};

/** The base letter of a segment, marks removed. Used by: the root checks in every reel's word data. */
export const baseLetter = (segment: ArabicSegment): string =>
  Array.from(segment.text).filter((ch) => !MARK.test(ch)).join("");

/**
 * The whole word as one string.
 *
 * Used by: the spelling checks in reels/one-word and reels/three-letters, PiecedWord.tsx
 * (the text to load the font for), JoiningCheck.tsx (the plain-text copy).
 */
export const joinSegments = (segments: readonly ArabicSegment[]): string =>
  segments.map((segment) => segment.text).join("");
