import React from "react";
import { COLORS, FONTS } from "../theme";
import { assertSegments, type ArabicSegment } from "./arabic-segments";

type ArabicWordProps = {
  segments: readonly ArabicSegment[];
  fontSize: number;
  /** 0–1. Fades the root letters; 1 when omitted. */
  rootOpacity?: number;
  /** 0–1. Fades the added letters (every segment that is not a root letter); 1 when omitted. */
  addedOpacity?: number;
  style?: React.CSSProperties;
};

type Layer = "root" | "added";

/**
 * A fully vowelled Arabic word, right to left, with root letters in the
 * accent colour and added letters in ink. Each segment is its own span but
 * the word stays one line of text, so Chrome shapes it as one connected word.
 *
 * The word is drawn twice, stacked exactly: once showing only the root
 * letters, once showing only the added letters (the others are transparent
 * but still shaped, so both copies line up). Each copy fades with its own
 * `opacity`, so a fading word never darkens where its letters overlap.
 *
 * Used by: reels/three-letters (the hook's root letters), reels/quran-count (the hook's
 * root letters and the word rows).
 */
export const ArabicWord: React.FC<ArabicWordProps> = ({
  segments,
  fontSize,
  rootOpacity = 1,
  addedOpacity = 1,
  style,
}) => {
  assertSegments(segments);
  const textStyle: React.CSSProperties = {
    fontFamily: FONTS.arabic,
    fontSize,
    // Room above and below for the vowel marks; nothing clips them.
    lineHeight: 1.75,
    whiteSpace: "nowrap",
    textAlign: "center",
  };
  const renderLayer = (layer: Layer): React.ReactNode =>
    segments.map((segment, index) => {
      const inLayer = segment.isRoot === (layer === "root");
      const color = segment.isRoot ? COLORS.accent : COLORS.ink;
      return (
        <span key={index} style={{ color: inLayer ? color : "transparent" }}>
          {segment.text}
        </span>
      );
    });

  return (
    <div dir="rtl" lang="ar" style={{ ...style }}>
      <div style={{ position: "relative" }}>
        <div style={{ ...textStyle, opacity: addedOpacity }}>{renderLayer("added")}</div>
        {/* Root letters on top, so a half-faded added letter never darkens the join it shares with one. */}
        <div style={{ ...textStyle, opacity: rootOpacity, position: "absolute", inset: 0 }} aria-hidden>
          {renderLayer("root")}
        </div>
      </div>
    </div>
  );
};
