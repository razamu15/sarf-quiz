# Abwab promo reels

Short vertical videos for TikTok and Instagram Reels, made with
[Remotion](https://www.remotion.dev) 4, React and TypeScript.
1080×1920, 30 fps, no audio. Nothing here is part of the app build.

## Where this stands (2026-12-11): read this first

Three trial reels exist, all silent, rendered to `out/` (which is gitignored, so
re-render after a fresh checkout). Nothing in `promo/` is committed.

| Reel | Composition | Length | State |
|---|---|---|---|
| "One Arabic word. A whole sentence." | `OneWord` | 32.4 s | Second version. The owner's favourite execution. |
| "Three letters. One idea: help." | `ThreeLetters` | 26.1 s | Rebuilt in the one-word style. Not yet reviewed by the owner. |
| "This root appears 854 times in the Quran." | `QuranCount` | 24.6 s | First version, untouched since. |

### What the owner has said

- He wants educational reels: an Arabic word on screen, a hook, then the word
  changing shape to show how meaning changes, ending on "this is ṣarf, practise
  it in Abwab".
- He likes the **one-word execution**: pieces of the word lit in turn, a bracket
  and a label under each, the English meaning building up. New reels should use it.
- He likes the **three-letters content** (the root ن ص ر).
- Do not announce a number of words ("9 words"): it reads as a limit. Nine
  words was too many; five is the current count.
- Remotion and code only. Do not use Higgsfield.
- Implementation goes to subagents; the main agent plans and reviews.

### Not done

- **The owner has not watched the second versions.** His reaction to them is the next input.
- **Nobody has watched any reel played through.** Every check so far was on single frames.
- **No audio.** No voice-over, music or sound effects.
- **No app footage.** The end card is the wordmark and a line; no screen recording of the app.
- **Not tested on a phone or uploaded anywhere.**

### Known rough spots

- `OneWord`, last swap (نَسْتَغْفِرُ to نَسْتَنْصِرُ): a small dark-red patch shows where ت
  meets the new root for about half a second.
- `OneWord`: after the first swap the word sits right of centre, because each
  word stays lined up with the one before.
- Brackets under one narrow letter (ي, نَ) are small.
- `QuranCount`: the Arabic column is tight, tails come close to the row below.
  It also still uses the older list style, not the one-word style.
- Root letters are in the app's red. Inside the app red marks the added
  letters, so the reels reverse the app's convention. Changing it is one line,
  `COLORS.accent` in `src/theme.ts`.

### Facts that were checked, and how

Quran counts come from the Quranic Arabic Corpus root pages
(`corpus.quran.com/qurandictionary.jsp?q=Elm`, `nSr`, `gfr`), read on 2026-12-08:

- ع ل م: 854 times, in 14 derived forms. Per word: عَلِمَ 382, عَلِيم 163, عِلْم 105,
  عَالَمِين 73, أَعْلَم 49, عَلَّمَ 41, عَالِم 18, مَعْلُوم 11, Form V verb 2.
- ن ص ر: 158 times, in 10 derived forms.
- غ ف ر: 234 times; the Form X verb (ask forgiveness) 40 times.

Any new statistic needs the same check before it goes on screen.

Two corrections to keep: نَصَرْتُ is "I helped" (not "he helped me"), and نَصَّرَ
means "to make someone Christian", so it is not used as an example.

### Ideas not built yet

- **One pattern, many roots:** كَاتِب, عَالِم, نَاصِر, حَاكِم on the doer pattern.
- **"English: helped. Arabic: 14."** The past-tense table filling in cell by cell.
- **Quiz format:** a word, a three-second timer, then the answer, like the app's parse card.
- **`QuranCount` redone in the one-word style.**

### Sensible next steps

1. Get the owner's reaction to the two second versions.
2. Watch each reel through and fix pacing and the rough spots above.
3. Decide on audio (voice-over, music) and add it.
4. Put app footage on the end card.

## Run it

```bash
cd promo
npm install
npx remotion studio                 # preview and scrub every composition
npx tsc --noEmit                    # typecheck
```

Render a reel:

```bash
npm run render:three-letters    # npx remotion render ThreeLetters out/three-letters.mp4 --codec=h264
npm run render:quran-count      # npx remotion render QuranCount out/quran-count.mp4 --codec=h264
npm run render:one-word         # npx remotion render OneWord out/one-word.mp4 --codec=h264
```

Render one frame (to check a layout by eye):

```bash
npx remotion still ThreeLetters out/stills/step4.png --frame=460
npx remotion still ThreeLetters out/stills/guides.png --frame=460 --props='{"showSafeAreaGuides":true}'
```

`out/` and `node_modules/` are git-ignored.

## Compositions

| id | what | length |
|---|---|---|
| `ThreeLetters` | Reel 1. "Three letters. One idea: help." The root ن ص ر in five words (نَصَرَ, نَصَرْتُ, يَنْصُرُ, اِسْتَنْصَرَ, مَنْصُور), root always red, the added letters in ink with a bracket and a label saying what they add, the meaning below. Ends "The root carries the idea. The pattern does the rest." | 783 frames, 26.1 s |
| `QuranCount` | Reel 2. The root ع ل م occurs 854 times in the Quran: nine of its words land in a list and add their counts to a running total, then "a few rarer words" make up the rest. | 737 frames, 24.6 s |
| `OneWord` | Reel 3. يَسْتَغْفِرُونَ read piece by piece, from the root out (غ ف ر, then سْتَ, then يَ, then ونَ), while the English builds up to "they ask for forgiveness". Then "Change one piece. The meaning changes.": three swaps, one piece each (يَسْتَغْفِرُ, نَسْتَغْفِرُ, نَسْتَنْصِرُ), where only the changed piece cross-fades. | 972 frames, 32.4 s |
| `JoiningCheck` | Not a reel. One still: every `PiecedWord` word of ThreeLetters and OneWord, drawn as the reel draws it over a gold plain-text copy (a gold fringe means a moved shape, left) and as plain text (right). | 1 frame |

## Layout

```
src/
  index.ts            registerRoot
  Root.tsx            every <Composition>; a new reel adds one here
  theme.ts            colours, fonts, type sizes, video format, safe area
  fonts.ts            loads the three fonts in public/fonts
  JoiningCheck.tsx    the joining still
  shared/             pieces every reel uses
  reels/three-letters/
    words.ts          the five words, their pieces, meanings and labels
    timeline.ts       frame numbers for every section
    layout.ts         word size and positions
    Hook.tsx          "Three letters. One idea: help." and the root letters apart
    WordSteps.tsx     the words, one per step, fading through paper, with brackets and labels
    ThreeLetters.tsx  the composition
  reels/quran-count/
    words.ts          the nine words, their meanings and Quran counts, and the root total
    timeline.ts       frame numbers for every section
    Hook.tsx          ع ل م apart and "This root appears 854 times in the Quran."
    RunningTotal.tsx  the total that counts up as each word lands
    WordList.tsx      the rows (count, meaning, word) and "and a few rarer words"
    QuranCount.tsx    the composition
  reels/one-word/
    word.ts           the pieces, the base word and the reveal order
    swaps.ts          the three swap words and what each swap changes
    timeline.ts       frame numbers for every section
    layout.ts         word size and positions
    wordLooks.ts      every piece's colour, dimming and visibility in every word at every frame
    WordStage.tsx     the four words, lined up on سْتَ, and their brackets
    OneWord.tsx       the composition
public/
  fonts/              Scheherazade New, Newsreader, Newsreader Italic (+ OFL licences)
  Abwab.png           the wordmark, transparent background
```

## Look

`src/theme.ts` holds the Midād paper theme, copied from `design/midad/tokens.css`:
paper `#f6f2ea`, ink `#1d1a16`, muted ink `#5f574c`, faint ink `#9a9084`, and the
accent `#b02e1c` (the design's `--sign` rubric red), used for root letters.
Arabic is always Scheherazade New at regular weight (never bold it: a weight change
breaks joining). Latin is Newsreader. No gradients, shadows or emoji.

## Shared components (`src/shared/`)

| | what | use it like |
|---|---|---|
| `ArabicSegment` (`arabic-segments.ts`) | One base letter plus its vowel marks, and whether it is a root letter. | `{ text: "صَ", isRoot: true }` |
| `ArabicWord` | A vowelled word, right to left, root letters in the accent, the rest in ink. `rootOpacity` and `addedOpacity` fade the two groups separately. Throws if a segment is not one letter plus marks. | `<ArabicWord segments={word} fontSize={230} addedOpacity={0.5} />` |
| `Caption` | Newsreader text in one of four styles: `hook`, `line`, `meaning` (italic), `label` (muted). | `<Caption variant="meaning">he helped</Caption>` |
| `EnterExit`, `useEnterExit` (`motion.tsx`) | Springs a block in (fade + small rise) and eases it out at the end of its Sequence. `exitFrames={null}` means it stays. | `<Sequence durationInFrames={60}><EnterExit durationInFrames={60} exitFrames={8}>…</EnterExit></Sequence>` |
| `ReelFrame` | The paper ground. Children are laid out inside the safe area. `showSafeAreaGuides` tints the covered areas. | wrap the whole composition |
| `StepCounter` | A quiet "3 / 4". | `<StepCounter current={3} total={4} />` |
| `PiecedWord`, `PiecedSegment` | A vowelled word whose pieces (groups of letters) are coloured, dimmed and shown separately: one stacked copy of the word per piece. Reports where each piece sits through `onMeasure`. | `<PiecedWord segments={word} fontSize={200} looks={looks} onMeasure={measureWord("base")} />` |
| `PieceLook`, `PIECE_LOOKS` (`piece-look.ts`) | How a piece is drawn: `accent` (ink to red), `fade` (toward paper, a solid colour), `opacity` (show or hide the layer). `ink`, `lit`, `dimmed`, `hidden`. | `{ root: PIECE_LOOKS.lit, ending: PIECE_LOOKS.ink }` |
| `useMeasuredWords`, `extentOf` | Collects every word's piece positions and holds the frame until all are in. | `const { extents, measureWord } = useMeasuredWords(WORD_IDS)` |
| `PieceBrackets` | Upturned brackets under one or more pieces and one label under them. Positions are from the word's centre. | `<PieceBrackets extents={[root]} wordOffset={0} top={650} label="the root" labelAnchor="centre" color={COLORS.accent} />` |
| `useSegmentExtents` | Measures where each letter of a rendered word sits. Used inside `PiecedWord`. | |
| `EndCard` | "This is ṣarf: Arabic morphology.", the Abwab wordmark, "Practise ṣarf in Abwab." Fills its parent; does not exit. | `<Sequence from={…} durationInFrames={90}><EndCard durationInFrames={90} /></Sequence>` |

### Safe area

The TikTok and Reels interfaces cover the top 220 px and bottom 420 px, and the
side buttons sit near the right edge. `ReelFrame` places its children in a box
from y = 220 to y = 1500 and x = 90 to x = 990, so a reel positions things
relative to that box and never thinks about the covered areas. Check a frame
with `--props='{"showSafeAreaGuides":true}'`.

### Writing Arabic words

- Type Arabic as real characters, never as `\u` escapes.
- Split a word into one segment per base letter, each carrying its own marks:
  اِسْتَنْصَرَ is `اِ سْ تَ نْ صَ رَ`. Mark root letters with `isRoot: true`;
  nothing guesses them.
- Colour changes inside a word are safe: Chrome shapes the spans as one
  connected word (checked in `JoiningCheck`, no zero-width joiners needed).
- Do not put `opacity`, `transform` or `display: inline-block` on a single
  segment: that can split the word. Fade through `rootOpacity` / `addedOpacity`.
- After adding words, add them to `JoiningCheck` or render a still and compare.
- To colour more than two groups of letters, stack one copy of the word per group,
  each showing only its own letters. Dim a group with a solid colour (ink mixed toward
  paper), not opacity: two half-transparent copies darken where their joins overlap.
  `shared/PiecedWord.tsx` does this.
- To place something under particular letters, use the measured extents
  (`PiecedWord`'s `onMeasure`, collected by `useMeasuredWords`). They are relative to the
  word's centre, because the word box can still be zero width when the renderer first
  lays it out.
- To turn one word into another, draw both, stacked: the old word keeps its unchanged
  pieces and fades out its changed ones while the new word fades in only its changed
  ones, then the new word takes over whole. This needs the unchanged pieces to be the
  same letters in the same shapes; line the words up on a piece both share
  (`reels/one-word/WordStage.tsx`). When no piece keeps its shape (a vowel mark on the
  root changes, for example), fade the old word out to paper before the new one comes in
  (`reels/three-letters/WordSteps.tsx`).

## Adding a reel

1. Make `src/reels/<name>/` with its own data file, timeline and composition
   component, built from `ReelFrame`, `PiecedWord` (or `ArabicWord`), `PieceBrackets`,
   `Caption`, `EnterExit` and `EndCard`.
2. Register it in `src/Root.tsx` with `{...VIDEO}` and
   `defaultProps={{ showSafeAreaGuides: false }}`.
3. Add its words to `JoiningCheck`. Render stills of the hook, a few middle frames,
   a mid-transition frame and the end card, open them, then render the mp4 to
   `out/<name>.mp4` and add a `render:<name>` script to package.json.
