import React from "react";
import { Composition } from "remotion";
import { loadReelFonts } from "./fonts";
import { JoiningCheck } from "./JoiningCheck";
import { OneWord } from "./reels/one-word/OneWord";
import { ONE_WORD_FRAMES } from "./reels/one-word/timeline";
import { QuranCount } from "./reels/quran-count/QuranCount";
import { QURAN_COUNT_FRAMES } from "./reels/quran-count/timeline";
import { ThreeLetters } from "./reels/three-letters/ThreeLetters";
import { THREE_LETTERS_FRAMES } from "./reels/three-letters/timeline";
import { VIDEO } from "./theme";

loadReelFonts();

/**
 * Every composition in the project. A new reel adds one `<Composition>` here.
 *
 * Used by: src/index.ts.
 */
export const RemotionRoot: React.FC = () => (
  <>
    <Composition
      id="ThreeLetters"
      component={ThreeLetters}
      durationInFrames={THREE_LETTERS_FRAMES}
      {...VIDEO}
      defaultProps={{ showSafeAreaGuides: false }}
    />
    <Composition
      id="QuranCount"
      component={QuranCount}
      durationInFrames={QURAN_COUNT_FRAMES}
      {...VIDEO}
      defaultProps={{ showSafeAreaGuides: false }}
    />
    <Composition
      id="OneWord"
      component={OneWord}
      durationInFrames={ONE_WORD_FRAMES}
      {...VIDEO}
      defaultProps={{ showSafeAreaGuides: false }}
    />
    <Composition id="JoiningCheck" component={JoiningCheck} durationInFrames={1} {...VIDEO} />
  </>
);
