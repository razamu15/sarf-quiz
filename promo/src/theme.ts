/**
 * The look shared by every reel: the Midād palette (ink on paper), the two
 * typefaces, the type sizes, the video format and the safe area.
 * Colours are copied from design/midad/tokens.css, paper theme.
 *
 * Used by: every file in src/shared and src/reels.
 */

/** Video format for TikTok / Instagram Reels. Used by: src/Root.tsx. */
export const VIDEO = {
  width: 1080,
  height: 1920,
  fps: 30,
} as const;

/**
 * Midād paper theme. `accent` is the design system's `--sign` rubric red,
 * the one colour it gives to letters; the reels use it for root letters.
 */
export const COLORS = {
  paper: "#f6f2ea", // --ground
  raised: "#fffdf8", // --raised
  line: "#e0d8ca", // --line
  ink: "#1d1a16", // --ink
  inkMuted: "#5f574c", // --ink-muted
  inkFaint: "#9a9084", // --ink-faint
  accent: "#b02e1c", // --sign
  gold: "#be9d60", // --select, the wordmark's gold
} as const;

/** Arabic is always Scheherazade New; Latin is always Newsreader. Loaded in src/fonts.ts. */
export const FONTS = {
  arabic: '"Scheherazade New", serif',
  latin: 'Newsreader, Georgia, serif',
} as const;

/**
 * Areas the TikTok / Reels interface draws over. Nothing important goes in
 * the top 220 px, the bottom 420 px, or the outer side margins.
 */
export const SAFE_AREA = {
  top: 220,
  bottom: 420,
  side: 90,
} as const;

/** Text sizes in px at 1080×1920. */
export const TYPE = {
  hook: { fontSize: 128, lineHeight: 1.1, fontWeight: 500 },
  line: { fontSize: 84, lineHeight: 1.2, fontWeight: 450 },
  meaning: { fontSize: 76, lineHeight: 1.2, fontWeight: 400 },
  label: { fontSize: 46, lineHeight: 1.3, fontWeight: 400 },
  counter: { fontSize: 48, lineHeight: 1, fontWeight: 400 },
} as const;
