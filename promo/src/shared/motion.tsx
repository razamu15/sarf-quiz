import React from "react";
import { spring, useCurrentFrame, useVideoConfig } from "remotion";

/** A calm spring with no overshoot. Used by: every animation in the reels. */
export const CALM_SPRING = { damping: 200 } as const;

type EnterExitOptions = {
  /** Frames the element is on screen, counted from its own frame 0. */
  durationInFrames: number;
  /** Frames to wait before entering. */
  enterDelay?: number;
  /** Frames the exit takes, ending at `durationInFrames`; `null` means it never exits. */
  exitFrames: number | null;
  /** Pixels the element rises while entering and keeps rising while leaving. */
  distance?: number;
};

/**
 * Opacity and a small vertical drift for an element that springs in and
 * eases out, relative to the current Sequence.
 *
 * Used by: EnterExit below.
 */
export const useEnterExit = ({
  durationInFrames,
  enterDelay = 0,
  exitFrames,
  distance = 36,
}: EnterExitOptions): { opacity: number; transform: string } => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const enter = spring({ frame: frame - enterDelay, fps, config: CALM_SPRING });
  const exit =
    exitFrames === null
      ? 0
      : spring({
          frame: frame - (durationInFrames - exitFrames),
          fps,
          config: CALM_SPRING,
          durationInFrames: exitFrames,
        });
  const offset = (1 - enter) * distance - exit * distance;
  return { opacity: enter * (1 - exit), transform: `translateY(${offset}px)` };
};

type EnterExitProps = EnterExitOptions & {
  children: React.ReactNode;
  style?: React.CSSProperties;
};

/**
 * Wraps a block so it springs in and eases out. Put it inside a `<Sequence>`
 * and pass that Sequence's length as `durationInFrames`.
 *
 * Used by: EndCard.tsx, every reel (hook lines, meanings, brackets and labels, closing lines).
 */
export const EnterExit: React.FC<EnterExitProps> = ({ children, style, ...options }) => {
  const motion = useEnterExit(options);
  return <div style={{ ...style, ...motion }}>{children}</div>;
};
