import React from "react";
import { COLORS, FONTS, TYPE } from "../theme";

/**
 * The Latin text styles of the reels.
 * - `hook`: the big opening line.
 * - `line`: a closing or statement line.
 * - `meaning`: an English meaning under an Arabic word, in italic.
 * - `label`: a small muted note.
 */
export type CaptionVariant = "hook" | "line" | "meaning" | "label";

const VARIANT_STYLES: Record<CaptionVariant, React.CSSProperties> = {
  hook: { ...TYPE.hook, color: COLORS.ink, letterSpacing: "-0.015em" },
  line: { ...TYPE.line, color: COLORS.ink, letterSpacing: "-0.01em" },
  meaning: { ...TYPE.meaning, color: COLORS.ink, fontStyle: "italic" },
  label: { ...TYPE.label, color: COLORS.inkMuted },
};

type CaptionProps = {
  variant: CaptionVariant;
  children: React.ReactNode;
  style?: React.CSSProperties;
};

/**
 * Centred Newsreader text in one of the reel text styles.
 *
 * Used by: EndCard.tsx, PieceBrackets.tsx (labels), every reel (hooks, meanings, notes,
 * closing lines).
 */
export const Caption: React.FC<CaptionProps> = ({ variant, children, style }) => (
  <div
    style={{
      fontFamily: FONTS.latin,
      textAlign: "center",
      ...VARIANT_STYLES[variant],
      ...style,
    }}
  >
    {children}
  </div>
);
