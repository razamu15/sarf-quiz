import React from "react";
import { COLORS, FONTS, TYPE } from "../theme";

type StepCounterProps = {
  current: number;
  total: number;
  style?: React.CSSProperties;
};

/**
 * A quiet "3 / 9" progress counter with tabular figures, so the digits do
 * not shift as they change.
 *
 * Used by: reels/one-word (top-left corner of the safe area, during the four steps).
 */
export const StepCounter: React.FC<StepCounterProps> = ({ current, total, style }) => (
  <div
    style={{
      fontFamily: FONTS.latin,
      ...TYPE.counter,
      color: COLORS.inkMuted,
      fontVariantNumeric: "tabular-nums",
      ...style,
    }}
  >
    {current} / {total}
  </div>
);
