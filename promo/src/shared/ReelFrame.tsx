import React from "react";
import { AbsoluteFill } from "remotion";
import { COLORS, SAFE_AREA } from "../theme";

type ReelFrameProps = {
  children: React.ReactNode;
  /** Tints the areas the app interfaces cover, for checking a layout. */
  showSafeAreaGuides: boolean;
};

/**
 * The paper ground of a reel. Children are laid out inside the safe area:
 * an absolutely positioned box clear of the top 220 px, the bottom 420 px
 * and the side margins.
 *
 * Used by: every reel composition.
 */
export const ReelFrame: React.FC<ReelFrameProps> = ({ children, showSafeAreaGuides }) => (
  <AbsoluteFill style={{ backgroundColor: COLORS.paper }}>
    <div
      style={{
        position: "absolute",
        top: SAFE_AREA.top,
        bottom: SAFE_AREA.bottom,
        left: SAFE_AREA.side,
        right: SAFE_AREA.side,
      }}
    >
      {children}
    </div>
    {showSafeAreaGuides ? <SafeAreaGuides /> : null}
  </AbsoluteFill>
);

const guide: React.CSSProperties = {
  position: "absolute",
  left: 0,
  right: 0,
  backgroundColor: "rgba(176, 46, 28, 0.12)",
};

const SafeAreaGuides: React.FC = () => (
  <>
    <div style={{ ...guide, top: 0, height: SAFE_AREA.top }} />
    <div style={{ ...guide, bottom: 0, height: SAFE_AREA.bottom }} />
    <div style={{ ...guide, top: SAFE_AREA.top, bottom: SAFE_AREA.bottom, left: 0, right: "auto", width: SAFE_AREA.side }} />
    <div style={{ ...guide, top: SAFE_AREA.top, bottom: SAFE_AREA.bottom, right: 0, left: "auto", width: SAFE_AREA.side }} />
  </>
);
