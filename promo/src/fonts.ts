import { loadFont } from "@remotion/fonts";
import { staticFile } from "remotion";

/**
 * Loads the three bundled fonts once, before any frame renders.
 * Newsreader is a variable font, so one file covers every weight.
 *
 * Used by: src/Root.tsx (called at module load).
 */
export const loadReelFonts = (): Promise<unknown> =>
  Promise.all([
    loadFont({
      family: "Scheherazade New",
      url: staticFile("fonts/ScheherazadeNew-Regular.ttf"),
      weight: "400",
    }),
    loadFont({
      family: "Newsreader",
      url: staticFile("fonts/Newsreader.ttf"),
      weight: "200 800",
      style: "normal",
    }),
    loadFont({
      family: "Newsreader",
      url: staticFile("fonts/Newsreader-Italic.ttf"),
      weight: "200 800",
      style: "italic",
    }),
  ]);
