import React from "react";
import { AbsoluteFill, Img, staticFile } from "remotion";
import { Caption } from "./Caption";
import { EnterExit } from "./motion";

type EndCardProps = {
  /** Length of the Sequence the card sits in. */
  durationInFrames: number;
};

/**
 * The closing card every reel ends on: what ṣarf is, the Abwab wordmark,
 * and the call to practise. Fills its parent, which should be the safe-area
 * box of ReelFrame. It does not exit; the reel ends on it.
 *
 * Used by: every reel (its last 3 s).
 */
export const EndCard: React.FC<EndCardProps> = ({ durationInFrames }) => (
  <AbsoluteFill
    style={{
      flexDirection: "column",
      alignItems: "center",
      justifyContent: "center",
      gap: 96,
    }}
  >
    <EnterExit durationInFrames={durationInFrames} exitFrames={null}>
      <Caption variant="line">
        This is ṣarf:
        <br />
        Arabic morphology.
      </Caption>
    </EnterExit>
    <EnterExit durationInFrames={durationInFrames} enterDelay={10} exitFrames={null}>
      <Img src={staticFile("Abwab.png")} style={{ width: 720, display: "block" }} />
    </EnterExit>
    <EnterExit durationInFrames={durationInFrames} enterDelay={20} exitFrames={null}>
      <Caption variant="line" style={{ fontStyle: "italic" }}>
        Practise ṣarf in Abwab.
      </Caption>
    </EnterExit>
  </AbsoluteFill>
);
