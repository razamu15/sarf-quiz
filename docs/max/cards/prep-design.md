# prep-design · shadow tokens, gallery benches, gallery screenshots

*Branch `u/prep-design` · merged into `max` at `<commit>` · kind: Prep*

## What it is

The token generator now writes the three shadows from `tokens.json` into `MidadShadow.swift`, along with a
`.midadShadow(_:in:)` modifier that draws the Paper or the Night layers behind a view, in the shape it is given. With
`--check` it writes nothing and fails if a committed token file is stale, and a test runs that check before every app
test run. The gallery now lists benches, one per family of components, and gained a shadow section. Which page
`AWZAN_GALLERY` asks for is a value the app tests check. `agent-gallery-shot.sh` builds a worktree, opens one gallery
page on the agents' simulator in light or dark, and saves a screenshot, all while holding the test script's lock. It
has a test of its own.

## Picture

```
design/midad/tokens.json  shadow.tokens: shadow-raised · shadow-sheet · focus-ring   (a CSS box-shadow per theme)
        │
        ▼  node ios/tools/generate-tokens.mjs [--check]
           css-values.mjs   px · colorComponents · shadowLayers(css): "x y blur [spread] #hex", throws on anything else
           generateTokenFiles() → Map(path → text) ──► write          (no flag)
                                                  └─► staleTokenFiles  (--check, and generate-tokens.test.mjs,
                                                                         which agent-app-test.sh runs first)
Tokens/MidadShadow.swift  (generated)
        MidadShadow { paper: [Layer], night: [Layer] }     Layer { x, y, blur, spread, color }
          .raised   .sheet   .focusRing
        View.midadShadow(_ shadow: MidadShadow?, in: some InsettableShape)
          └─ MidadShadowModifier  reads colorScheme → layers → behind the view:
               shape.inset(-spread).fill(color).offset(x, y).blur(blur / 2), last layer first,
               then the view's own shape cut out (CSS never draws a box-shadow under its box)

DesignSystemGallery
  page: Page  ◄── AWZAN_GALLERY unset → .everything
                  "type" | "colour" | "shadow" → .tokens(…)   "components" → .everyBench   <bench id> → .bench(id:)
                  anything else → fatalError naming Page.names
  ├─ ForEach TokenSection (type · colour · shadow), one exhaustive switch
  └─ benches: [GalleryBench]  ── GalleryBench(id: "tables-components", title:) { TablesComponentsBench() }
                                  a new family = Gallery/<Family>Bench.swift + one line here
  DesignSystemGalleryTests (AwzanTests): names pinned and distinct, each page shows what it names, none is blank

ios/tools/agent-gallery-shot.sh <worktree> <out.png> [light|dark] [page]
  lockf (the lock agent-app-test.sh takes) {
    xcodebuild build (Debug, the worktree's folder in Xcode's DerivedData) → boot → install
    → simctl ui appearance → launch with AWZAN_GALLERY=<page> → wait for two equal frames → app alive? → screenshot
  } → appearance put back
ios/tools/agent-gallery-shot.test.sh <worktree>   waits for the lock · saves a known page · saves nothing on a quit
```

## Builds on

`Midad` colours, spacing and radii; `TypeStyle`; the Tables components (`WordBar`, `RootTiles`, `Chip`, `FlowLayout`,
`SegmentedRow`, `SegmentHint`, `MidadButton`, `ParadigmList`), moved unchanged. The agents' simulator and lock from
`agent-app-test.sh`, in the version the orchestrator put on this branch (`30ecde0`).

## Files

| file | owns | used by |
|---|---|---|
| `ios/tools/css-values.mjs` | reading the CSS values `tokens.json` is written in: `px`, `colorComponents`, `shadowLayers` | `generate-tokens.mjs`, `generate-tokens.test.mjs` |
| `ios/tools/generate-tokens.mjs` | every token file as path → text; writing them, or `--check` | run by hand when `tokens.json` changes; `generate-tokens.test.mjs` |
| `ios/tools/generate-tokens.test.mjs` | the committed token files are current; what the shadow reader accepts and refuses | `agent-app-test.sh` (wiring), and by hand |
| `ios/Awzan/DesignSystem/Tokens/MidadShadow.swift` *(generated)* | `MidadShadow`, `MidadShadow.Layer`, the three shadows, `.midadShadow(_:in:)` | the gallery's shadow section; next, D3-0 (`RootTiles`, `WordBar`) |
| `ios/Awzan/DesignSystem/DesignSystemGallery.swift` | the page, `Page` (what `AWZAN_GALLERY` asks for), the bench list, the shadow section | `AppRoot`, in a debug build; `DesignSystemGalleryTests` |
| `ios/Awzan/DesignSystem/Gallery/GalleryBench.swift` | one family's id, title and view | `DesignSystemGallery.benches`, `DesignSystemGallery.Page` |
| `ios/Awzan/DesignSystem/Gallery/TablesComponentsBench.swift` | the Tables components wired with real state (moved) | `DesignSystemGallery.benches` |
| `ios/tools/agent-gallery-shot.sh` | a gallery screenshot on the agents' simulator | anyone who needs a Paper or Night picture of a gallery page; `agent-gallery-shot.test.sh` |
| `ios/tools/agent-gallery-shot.test.sh` | the shot script waits for the lock, saves a known page, and saves nothing when the app quits | by hand, after a change to the shot script |
| `ios/AwzanTests/DesignSystemGalleryTests.swift` *(wiring)* | the page names, and what each page shows | the app tests |
| `ios/tools/agent-app-test.sh` *(wiring, three lines)* | runs `generate-tokens.test.mjs` before the app tests | every app test run |

## Read these first

- `MidadShadowModifier.body(content:)` in `MidadShadow.swift` (its text is in `generateShadows()`): how one CSS layer
  becomes SwiftUI. The order is reversed, spread is a negative inset, blur is halved (an `ACCEPTED TRADE-OFF:`,
  reasoned and not measured), and the view's own shape is cut out of the shadow.
- `shadowLayers(css)` in `css-values.mjs`: the only parser. It throws on a layer it can't read, such as `inset` or
  `rgba()`, instead of guessing. `generate-tokens.test.mjs` lists nine it must refuse.
- `staleTokenFiles(files)` in `generate-tokens.mjs`: what `--check` and the token test compare. A file that differs,
  a missing file, and a colour set no token makes all count as stale.
- `DesignSystemGallery.Page`: `init?(named:)`, `names` and the two `shows(_:)`. That is where a family is reached by
  name, and what `DesignSystemGalleryTests` reads.
- `agent-gallery-shot.sh`: the re-exec under `lockf`, the wait for two equal frames, and the check that the app is
  still alive. Without that check, a crashed gallery would leave a still home screen that passes as settled.

## Choices to veto

| the choice | instead it could | built on? |
|---|---|---|
| The generator writes the shadow type and its modifier into `MidadShadow.swift`, alongside the values | a hand-written `ShadowStyle.swift` beside `TypeStyle.swift`, with the generator writing only the values. That file is outside this unit's list. | yes: D3-0 and every component that casts a shadow |
| Names: `MidadShadow.raised`, `.sheet`, `.focusRing`, used as `.midadShadow(.raised, in: shape)`, the way `.typeStyle(.caption)` reads. Not `ShadowStyle`, which SwiftUI already has. | `Midad.shadowRaised`, `Midad.shadowSheet`, `Midad.focusRing` beside `Midad.radiusMd` | yes: same |
| The modifier takes the shape to cast from (`in:`), just as a CSS box-shadow follows the border radius | SwiftUI's `.shadow(color:radius:x:y:)`, which follows the view's alpha and has no spread, so it can't draw the focus ring | yes |
| A CSS blur of B becomes `blur(radius: B / 2)`, taking SwiftUI's radius as the Gaussian's standard deviation, which CSS sets at B / 2. Reasoned, not measured. | radius B. `WordBar`'s hand-drawn shadow uses that (radius 2 for a 2px blur). `RootTiles` already uses B / 2 (radius 1). | yes: D3-0, which measures them |
| The shadow is cut out under the view's own shape, as CSS does | draw it under the whole view. That is simpler, but it shows through a view that isn't opaque. | no |
| The shadow takes `MidadShadow?`, and `nil` casts none, because `WordBar` and `RootTiles` only lift in one state | non-optional, with each caller wrapping it in a condition | no |
| Shadow colours are the literal hexes in `tokens.json`, not the named colours some of them equal (`#e0d8ca` is `line` Paper, `#f6f2ea` is `ground` Paper) | point at `Midad.line` or `Midad.ground` | no |
| The bench is `TablesComponentsBench`, with id `tables-components` | `tables`, which the removed Tables debug page used and `docs/notes/01-tables.md` still names | no |
| `AWZAN_GALLERY=components` still shows every bench, and a bench's id shows it alone | drop `components` | no |
| The script's appearance defaults to `light` and its page to `components` when they are left out | make both required | no |
| The script waits 2 s, then until two screenshots 1 s apart are byte-equal (at most 15 s more) | a fixed sleep | no |
| `agent-app-test.sh` runs the token test before the app tests (wiring), so every unit's gate 1 fails on a stale token file | a "Tokens up to date" row in `BRIEF.md`'s table, run by hand like `export-content.mjs --check` | no |
| The CSS readers move to `css-values.mjs`, which brings `generate-tokens.mjs` back under 400 lines (376) | keep them in the generator, at 415 lines | no |
| `Page.everything` stands for `AWZAN_GALLERY` unset | `Page?`, with `nil` meaning "show everything", as before | no |
| A name the gallery doesn't know is a `fatalError` | `assertionFailure` and then show everything, as before. The gallery only exists in a debug build, where both stop the app. | no |
| The gallery test pins today's names and checks that every name is distinct. It does not pin the whole list. | pin the whole list, so each new bench edits the test too | no |
| The shot script's test is run by hand | run it inside `agent-app-test.sh`, which adds about 40 s to every unit's gate 1 | no |

## Proof

- **Regenerating twice:** `node ios/tools/generate-tokens.mjs`, run twice on the final tree, printed `colours 20 ·
  type 16 · metrics 15 · shadows 3` both times, and `--check` then said `up to date`. The 22 files under
  `Assets.xcassets` and the five files under `Tokens/` have the same `shasum` before this round of fixes and after it,
  except `MidadShadow.swift`, whose diff is comment lines only. `git diff ea31643..HEAD` on `Resources`,
  `MidadColor`, `MidadType`, `MidadMetrics`, `TypeStyle`, `RootTiles` and `WordBar` is empty. The move to
  `css-values.mjs` left every generated file byte-identical.
- **`--check` by hand:** a hand edit to `MidadShadow.swift`, an extra `old.colorset`, and a deleted
  `ink.colorset/Contents.json` each printed `STALE: <that file>` and exited 1.
- **Token test:** `node ios/tools/generate-tokens.test.mjs`: 5 tests, 5 pass.
- **App tests:** `ios/tools/agent-app-test.sh <worktree>` on the final tree, with the wiring in place: the token test
  ran first (5 pass), then 108 tests in 7 suites passed, `** TEST SUCCEEDED **`. That is 102 before, plus the 6 in
  `DesignSystemGalleryTests`. The only warning is the existing one in `ChartPickersSection.swift:43`.
- **Shot test:** `ios/tools/agent-gallery-shot.test.sh <worktree>`: 3 of 3 `ok`, in 39 s. The simulator's appearance
  was `light` afterwards.
- **Screenshots**, re-shot on the final gallery with `agent-gallery-shot.sh` on Awzan Agents:
  - `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-prep-design/gallery-shadow-light.png`: Paper. Raised
    lifts the card edge faintly. The sheet has a `line` hairline over its rounded top and a soft shadow above. The
    focus ring is a 2 pt ground gap and then 2 pt of ink, following the corners.
  - `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-prep-design/gallery-shadow-dark.png`: Night. Raised is a
    hard 1 pt dark line under the card. The sheet has a dark hairline and a dark spread above. The ring is light.
  - `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-prep-design/gallery-tables-components-light.png` and
    `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-prep-design/gallery-tables-components-dark.png`: the
    moved bench.
  - Enlarged crops of the Paper ring and the raised edge, from the first round:
    `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-prep-design/crop-focus.png` and
    `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-prep-design/crop-raised.png`.
  - Nothing was tapped. These are static pages.
- **The checker's breaks, replayed on the fixes.** One at a time, each put back after. `git status` was clean after
  all of them.

  | # | Break | Caught by now |
  |---|---|---|
  | 1 | `tokens.json`: shadow-raised Paper `0 1px` → `0 3px`, not regenerated | token test: *every committed token file is what the generator writes* |
  | 3 | Generator: Paper and Night swapped | token test, the same |
  | 4 | Generator: drop `.reversed()` | token test, the same |
  | 5 | Generator: blur not halved | token test, the same |
  | 6 | Generator: spread is 1 when CSS leaves it out | token test: the same, plus two parser tests |
  | 7 | Parser returns a zero layer instead of throwing | token test: *a layer it cannot read is refused*. Re-run after the move to `css-values.mjs`. |
  | 8 | Hand edit to `MidadShadow.swift` | token test: *every committed token file…* |
  | 9 | `.bench(id)` shows every bench except that id | `eachPageShowsWhatItNames`, `noPageIsBlank` |
  | 10 | The `components` page is dropped | `eachNameAsksForItsPage`, `noPageIsBlank` |
  | 11 | The shadow section is dropped from the body | build error: `switch must be exhaustive` |
  | 13 | Bench id `tables-components` → `tables` | `pageNamesArePinned`, `eachNameAsksForItsPage` |
  | 14 | Script: the `lockf` re-exec is dropped | shot test: *it went ahead while another run held the lock*. I held the real lock around this run, so the unlocked script could not use the simulator during another agent's run. |
  | 15 | Script: the app-alive check is dropped | shot test: *a page the gallery doesn't know exited 0* |
  | new | A second bench pasted with the same id | `noTwoPagesShareAName`, `eachPageShowsWhatItNames` |
  | new | A bench whose id is `shadow` | `noTwoPagesShareAName`, `pageNamesArePinned`, `eachNameAsksForItsPage` |

  Breaks 2 and 12 were already build errors and the code they touch is unchanged, so I did not re-run them.

**Not checked:**
- The Xcode canvas previews were not opened.
- Dynamic Type sizes were not tried.
- The Tables bench is taller than one screen, so its screenshot cuts the paradigm list after the first row. That is a
  `FUTURE FIX:` in `agent-gallery-shot.sh`.
- The shadows were not compared side by side with the web design's CSS, so the B / 2 blur is reasoned, not measured.
- The sheet sample sits mid-page, not at the screen's bottom edge, where the real sheet goes.
- A section that is still listed but draws nothing (`case .shadow: EmptyView()`) fails no test. Only a screenshot
  shows it.
- No test checks that the shot script puts the simulator's appearance back. I checked it by hand after every run.
- The shot test is not run by any gate. Breaks 14 and 15 are caught only when someone runs it.

## Checker found

**Verdict: the gates pass, and nothing in the code is wrong. The weak spot is that almost no break fails a test.** The
fixes below are the writer's or yours. I changed no code.

**Gates, re-run by me on `7a21418`:**

- App tests, through `agent-app-test.sh`: 102 tests in 6 suites passed, `** TEST SUCCEEDED **`. That matches the card.
  The only warning is the existing one at `ChartPickersSection.swift:43`.
- Ran the generator twice. Both runs printed `colours 20 · type 16 · metrics 15 · shadows 3`, and `git status` stayed
  clean. The 22 files under `Assets.xcassets` have the same `shasum` before and after.
  `git diff ea31643..HEAD -- Resources MidadColor MidadType MidadMetrics TypeStyle` is empty. `RootTiles` and `WordBar`
  are unchanged.
- Re-shot the shadow page with `agent-gallery-shot.sh`. Paper:
  `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-prep-design/checker/clean-shadow-light.png`. Night:
  `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-prep-design/checker/clean-shadow-dark.png`. The break
  screenshots below sit in the same `checker/` folder. They match what the writer saw: the raised edge, the sheet's hairline and soft
  shadow, and the focus ring's ground gap and then ink. The writer's four PNGs are all at the paths on the card.
- Script failure paths: with no arguments it exits 1. With `grey` it exits 64. After every run the simulator's
  appearance was `light` again.

**Deliberate breaks (gate 2).** I made 15, one at a time. After each I ran the app tests, plus a regenerate or a shot
where that applies, then put the code back with `git checkout`. `git status --short` is empty after all of them.

| # | Break | Caught by |
|---|---|---|
| 1 | `tokens.json`: shadow-raised Paper `0 1px` → `0 3px` | Regenerating writes the new value. **No test.** App tests pass. If you don't regenerate, nothing notices. |
| 2 | Generator: stop stripping `shadow-` from names (`shadowRaised`) | App tests: build error at `DesignSystemGallery.swift:179` |
| 3 | Generator: Paper and Night values swapped | Only the regenerate diff. **No test.** |
| 4 | Generator: drop `.reversed()` in the modifier | Only the regenerate diff and the screenshot (the focus ring turns solid ink: `…/checker/crop-b4-focus.png`). **No test.** |
| 5 | Generator: blur not halved | Only the regenerate diff. **No test.** |
| 6 | Generator: spread is 1 when CSS leaves it out | Only the regenerate diff. **No test.** |
| 7 | Generator: the parser returns a zero layer instead of throwing | **Nothing.** With today's tokens the output is byte-identical. |
| 8 | Hand edit to `MidadShadow.swift` (opacity 0.059 → 0.159) | Only regenerating, which overwrites it. **No test.** |
| 9 | Gallery: `.bench(id)` shows every bench *except* that id | **Nothing.** The shot script saves a blank page and exits 0 (`…/checker/small-b9.png`). |
| 10 | Gallery: the `components` page is dropped | Only the shot script ("The app quit before the screenshot"). App tests pass. |
| 11 | Gallery: the shadow section is dropped from the body | **Nothing.** The shot script saves a blank page and exits 0. |
| 12 | `Gallery/GalleryBench.swift` deleted | App tests: build error, `cannot find type 'GalleryBench'` |
| 13 | Bench id `tables-components` → `tables` | Only the shot script, for the old id. App tests pass. |
| 14 | Script: the `lockf` re-exec is dropped | **Nothing.** While another process held the lock, the broken script ran to the end in 11 s. The intact one waited until I killed it at 12 s. |
| 15 | Script: the app-alive check is dropped | **Nothing.** `AWZAN_GALLERY=no-such-bench` saved the home screen and exited 0. |

Only 2 of 15 breaks fail a test, and both are compile errors. That fails checklist item 25. The missing tests are
findings 1 and 2.

**Findings**

1. **Medium: no automatic check that the generated tokens match `tokens.json`.** Items 25 and 30. "Regenerate, then
   `git status`" only works if someone runs it, so breaks 1, 3, 5, 6 and 8 get past every gate. `generate-tokens.mjs`
   is in this unit's list. It could take a `--check` flag, as `export-content.mjs` does: generate in memory, then fail
   on any difference. A Swift test pinning the `MidadShadow` values would need a file in `AwzanTests`, which is yours.
2. **Low: the parser's throw has no test (break 7).** A small fixture with a value it must refuse (`inset …`,
   `rgba(…)`, `0.5px`) would pin it. That fits the same `--check` work.
3. **Medium: the choices are not named in the code.** Item 22. The card lists 11 choices to veto, but the code has no
   named comment for any of them. This codebase's convention is `ACCEPTED TRADE-OFF:` (see `EngineBacking.swift`). The
   worst case is the blur. The generated comment says, as a fact, "A CSS blur length is twice the radius SwiftUI blurs
   by". The card says that is reasoned, not measured, and D3-0 builds on it. The literal shadow hexes (rather than
   `Midad.line` and `Midad.ground`) and the `destinationOut` cut-out have no comment saying they were choices.
4. **Low: the card is half wrong about the hand-drawn shadows.** The choice table and *Leaves for later* both say
   `RootTiles` and `WordBar` use radius = CSS blur, "so they will look sharper after". `WordBar.swift:98` does use
   radius 2 for the 2px blur. But `RootTiles.swift:105` uses radius 1, which is already B / 2. So D3-0 should expect
   only `WordBar` to sharpen.
5. **Low: `Used by:` lists something that isn't a call site.** Item 19. `midadShadow(_:in:)` says "and any component
   that floats over the page". `MidadShadow` names only the modifier, and leaves out the gallery's shadow section,
   which is what reads `.raised`, `.sheet` and `.focusRing`.
6. **Low: the gallery's pages are unguarded.** Items 17 and 25. The `AWZAN_GALLERY` names (`type`, `colour`, `shadow`,
   `components`, `tables-components`) are what later units' scripts and cards pass in, and nothing pins them (break
   13). Bench ids aren't checked for duplicates either. D3-0, D3a, D3b and D3c all add lines to the same list, so a
   pasted id is a likely merge slip, and `ForEach` misbehaves on duplicate ids. A blank page (breaks 9 and 11) passes
   the shot script.
7. **Low: deferred problems have no `FUTURE FIX`.** Item 23. *Leaves for later* lists two: a bench taller than one
   screen can't be shot whole, and no test pins the shadow values. Neither has a `FUTURE FIX:` comment in the code.
8. **Low: the script's header leans on sprint vocabulary.** Item 20. "Used by: component and screen units, for the
   Paper and Night screenshots on their card." `agent-app-test.sh` on `max` does the same.

**Scope.** The writer changed only files on the brief's list. The one other file is `ios/tools/agent-app-test.sh`,
from the orchestrator's commit `30ecde0`, and it is identical to `max` (`git diff max HEAD` on it is empty). The
writer's commits are one idea each, in reading order. The bench moved in its own commit: it is the old
`ComponentBench`, renamed, with the same body. The new file names are unique under `ios/Awzan`. No file is over 400
lines (generator 336, gallery 221).

**Checklist items checked:** 1, 2, 4, 7, 8, 10, 11, 12, 14, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 27, 28, 29, 30
and 31. Items 3, 5, 6, 9, 13, 15 and 26 don't apply, because this unit has no domain data, engine, plan or JS. There is
no JS twin to compare against. The brief I checked it against: shadows from all three tokens, both themes; one bench
per family plus a one-line list; a shadow section; and the script's simulator, lock, DerivedData, launch switch,
appearance and settle wait.

**Writer's answers** (second round, commits `bdd43c0` to `839624a`, then the `wiring:` commit):

- Writer: 1 fixed in `bdd43c0`. `generate-tokens.mjs --check` fails on any stale, missing or extra token file, and
  `generate-tokens.test.mjs` runs the same check as a test. The `wiring:` commit has `agent-app-test.sh` run it first,
  so breaks 1, 3, 4, 5, 6 and 8 now fail gate 1.
- Writer: 2 fixed in `bdd43c0`. Nine refusals are pinned, and break 7 fails them. The parser moved to `css-values.mjs`
  in `839624a`, and break 7 was re-run there.
- Writer: 3 fixed in `dddc4b1`, `4d50f1d` and `d45858f`. Each choice on the card is now a `CHOICE:` or
  `ACCEPTED TRADE-OFF:` comment where it applies. The blur comment says it was reasoned, not measured.
- Writer: 4 fixed on the card. Only `WordBar` should sharpen in D3-0.
- Writer: 5 fixed in `dddc4b1`.
- Writer: 6 fixed in `4d50f1d` and the `wiring:` commit. `DesignSystemGalleryTests` pins the names, checks that no two
  pages share a name, and checks that no page is blank. Break 11 is now a build error. The shot script still cannot
  tell a blank page itself; the test does that instead.
- Writer: 7 fixed in `d45858f`, with a `FUTURE FIX:` in `agent-gallery-shot.sh` for the page it can't scroll. The
  other deferred problem, that no test pins the shadows, is now fixed, so it needs no `FUTURE FIX`.
- Writer: 8 fixed in `agent-gallery-shot.sh`. The header of `agent-app-test.sh` is not this unit's to rewrite, so its
  `Used by:` line is left for the orchestrator.
- Writer: breaks 14 and 15 now fail `agent-gallery-shot.test.sh`, but no gate runs that test. It is a choice to veto.
- Writer: the `--check` work took `generate-tokens.mjs` to 415 lines. `839624a` moves the CSS readers out, which
  brings it to 376.

### Final pass, on `3781647`

**Verdict: pass. Every break that got through before now fails a test, and the gates pass.** Three small new
findings are below, all low. I changed no code.

**Gates, re-run by me:**

- Token test, on its own: 5 of 5 pass. `generate-tokens.mjs --check` printed `up to date`.
- App tests, through `agent-app-test.sh`: the token test ran first (5 pass), then 108 tests in 7 suites passed,
  `** TEST SUCCEEDED **`.
- Ran the generator twice. Both runs printed `colours 20 · type 16 · metrics 15 · shadows 3`. The 27 files under
  `Assets.xcassets` and `Tokens/` have the same `shasum` before and after, and `git status` stayed clean.
  `git diff ea31643..HEAD` on `Resources`, `MidadColor`, `MidadType`, `MidadMetrics`, `TypeStyle`, `RootTiles`,
  `WordBar`, `ios/Packages`, `web-prototype` and `design` is empty.
- `--check` by hand: a hand edit to `MidadShadow.swift` plus an extra `old.colorset` printed both as `STALE` and
  exited 1.
- With a hand-edited `MidadShadow.swift`, `agent-app-test.sh` exits 1 at the token test, before it builds anything.
  So a stale token now fails gate 1.
- Shot test, `agent-gallery-shot.test.sh`: 3 of 3 `ok`, in 19 s.
- Screenshots of the shadow page, re-shot on the final tree. Paper:
  `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-prep-design/checker2/shadow-light.png`. Night:
  `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-prep-design/checker2/shadow-dark.png`. Both show the raised
  edge, the sheet's hairline and soft shadow, and the focus ring. The Night ring is light. The simulator's appearance
  was `light` after every run.
- Package tests, which this unit doesn't touch: SarfCore passed 234 tests in 48 suites, and SarfQuiz passed 45 in 7.

**The breaks that got through before, re-run.** One at a time, each put back with `git checkout`. `git status` was
clean after all of them.

| # | Break | Caught by now |
|---|---|---|
| 1 | `tokens.json`: shadow-raised Paper `0 1px` → `0 3px`, not regenerated | token test: *every committed token file is what the generator writes* |
| 3 | Generator: Paper and Night swapped | token test, the same |
| 4 | Generator: drop `.reversed()` | token test, the same |
| 5 | Generator: blur not halved | token test, the same |
| 6 | `css-values.mjs`: spread is 1 when CSS leaves it out | token test: the same, plus *a layer with no spread has spread 0* and *layers keep their CSS order* |
| 7 | `css-values.mjs`: the parser returns a zero layer instead of throwing | token test: *a layer it cannot read is refused, not guessed* |
| 8 | Hand edit to `MidadShadow.swift` (opacity 0.059 → 0.159) | token test: *every committed token file…*, and `agent-app-test.sh` stops there |
| 9 | `.bench(id)` shows every bench except that id | app tests: `eachPageShowsWhatItNames`, `noPageIsBlank` |
| 10 | The `components` page is dropped | app tests: `eachNameAsksForItsPage`, `noPageIsBlank` |
| 11 | The shadow section is dropped from the body | build error: `switch must be exhaustive` |
| 13 | Bench id `tables-components` → `tables` | app tests: `pageNamesArePinned` and three more |
| 14 | Shot script: the `lockf` re-exec is dropped | shot test: *it went ahead while another run held the lock*. I held the real lock around this run. |
| 15 | Shot script: the app-alive check is dropped | shot test: *a page the gallery doesn't know exited 0* |
| new | A second bench pasted with the same id | app tests: `noTwoPagesShareAName`, `eachPageShowsWhatItNames` |
| new | The shadow section still listed but drawing `EmptyView()` | **Nothing.** The card already says so under *Not checked*. Only a screenshot shows it. |
| new | `staleTokenFiles` returns `[]` | **Nothing.** Token test passes. See new finding A. |
| new | `staleTokenFiles` ignores files no token makes (drops `extra`) | **Nothing.** See new finding A. |

Breaks 14 and 15 fail a test, but no gate runs that test. That is the last row under *Choices to veto*.

**Status of each finding:**

1. **Fixed** (`bdd43c0`, wiring). `--check` exists, the token test runs the same check, and `agent-app-test.sh` runs
   the token test first. Breaks 1, 3, 4, 5, 6 and 8 now fail gate 1.
2. **Fixed** (`bdd43c0`, `839624a`). Nine refusals are pinned, and break 7 fails them in `css-values.mjs`.
3. **Fixed** (`dddc4b1`, `4d50f1d`, `d45858f`). The eleven choices I listed are now `CHOICE:` or
   `ACCEPTED TRADE-OFF:` comments where they apply. The blur says "Reasoned, not measured". `CHOICE:` is a new marker:
   before this unit the code used only `ACCEPTED TRADE-OFF:` and `FUTURE FIX:`. If other units should use it too, it
   belongs in `CHECKLIST.md`. Six rows added to the card in this round are not all named in the code: see new finding B.
4. **Fixed** on the card. `RootTiles.swift:105` is radius 1 and `WordBar.swift:98` is radius 2, as the card now says.
   One addition for D3-0: "should look the same" holds in Paper only. In Night both components change, because today's
   hand-drawn shadow is `Midad.ink` at 6% (a faint light glow), and the token's Night layer is a hard black line at 35%.
5. **Fixed** (`dddc4b1`). The made-up call site is gone, and `MidadShadow` names the gallery's shadow section.
6. **Fixed** (`4d50f1d`, wiring). `DesignSystemGalleryTests` pins the names, rejects a repeated id, and finds a blank
   page. Breaks 9, 10 and 13 and the pasted id fail it, and break 11 is a build error. The writer's answer holds: the
   shot script still can't tell a blank page itself, and a section that draws `EmptyView()` gets through.
7. **Fixed** (`d45858f`). The `FUTURE FIX:` for the page that can't scroll is in `agent-gallery-shot.sh`. The other
   deferred problem, untested shadow values, is solved by finding 1, so it needs no `FUTURE FIX`.
8. **Answered.** The header of `agent-gallery-shot.sh` is fixed. `agent-app-test.sh` belongs to the orchestrator, so
   the writer left its header alone. That holds.

**New findings, all low:**

- **A. The stale check itself is untested** (items 25 and 30). If `staleTokenFiles` returns `[]`, or stops listing
  files no token makes, the token test still passes, so every later stale token would get through gate 1. The test only
  runs it against a tree that is already up to date. Three cases need no disk changes: pass the generated map with one
  text changed, with a path that doesn't exist, and with one real colour set removed, and expect each to be listed.
- **B. Four of the new choices are not named in the code** (item 22): `Page.everything` for an unset `AWZAN_GALLERY`,
  the `fatalError` for an unknown name, the gallery test pinning only today's names, and the shot test being run by
  hand. Each has a plain comment nearby, but none is marked as a choice. The wiring row and the move to
  `css-values.mjs` have no natural place in the code, which is fine.
- **C. Three doc comments have no `Used by:`** (item 19): `DesignSystemGallery.TokenSection`, `Page.init?(named:)` and
  `Page.names`.

**Scope.** Every commit touches only this unit's files, except the `wiring:` commit (`agent-app-test.sh` +3 lines,
the new `DesignSystemGalleryTests.swift`) and the orchestrator's `30ecde0`. Three new files sit beside listed ones in
`ios/tools`: `css-values.mjs`, `generate-tokens.test.mjs` and `agent-gallery-shot.test.sh`. They are new files, and no
shared file was edited outside the wiring commit, but they are not on the brief's list, so you may want to confirm
them. No file is over 400 lines (generator 376, gallery 247). The project picks up the new test file with no
`project.pbxproj` change.

**Checklist items checked:** 1, 2, 4, 7, 8, 10, 11, 12, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 27, 28, 29, 30 and
31, on the code since `812ca1f`. Items 3, 5, 6, 9, 13, 14, 15 and 26 don't apply, for the same reasons as before.

## Wiring

One `wiring: prep-design` commit, the last on the branch, with two changes outside this unit's list.

`ios/tools/agent-app-test.sh` runs the token test before the app tests:

```diff
diff --git a/ios/tools/agent-app-test.sh b/ios/tools/agent-app-test.sh
index e6993a1..40067ac 100755
--- a/ios/tools/agent-app-test.sh
+++ b/ios/tools/agent-app-test.sh
@@ -25,6 +25,9 @@ if [ -z "${AWZAN_HOLDS_SIMULATOR_LOCK:-}" ]; then
 fi
 shift
 
+# The token files must be what generate-tokens.mjs writes from tokens.json.
+node "$WORKTREE/ios/tools/generate-tokens.test.mjs"
+
 # A simulator that was never booted makes the test runner hang, so boot it and wait.
 xcrun simctl bootstatus "$AGENTS_SIMULATOR" -b > /dev/null
 
```

`ios/AwzanTests/DesignSystemGalleryTests.swift` is new. It is the only test of the gallery's pages, and the app tests
run it:

```diff
diff --git a/ios/AwzanTests/DesignSystemGalleryTests.swift b/ios/AwzanTests/DesignSystemGalleryTests.swift
new file mode 100644
index 0000000..9170f37
--- /dev/null
+++ b/ios/AwzanTests/DesignSystemGalleryTests.swift
@@ -0,0 +1,63 @@
+// The design-system gallery's pages: the names AWZAN_GALLERY accepts, and what
+// each page shows. Nothing here draws anything.
+
+import Testing
+@testable import Awzan
+
+@MainActor
+struct DesignSystemGalleryTests {
+    typealias Page = DesignSystemGallery.Page
+
+    /// What a page shows, by name, in the page's order.
+    private func shown(_ page: Page) -> [String] {
+        DesignSystemGallery.TokenSection.allCases.filter { page.shows($0) }.map(\.rawValue)
+            + DesignSystemGallery.benches.filter { page.shows($0) }.map(\.id)
+    }
+
+    // MARK: Names
+
+    /// Scripts pass these names in, so each is pinned as a literal. A new bench
+    /// adds its id after them.
+    @Test func pageNamesArePinned() {
+        #expect(Page.names.starts(with: ["type", "colour", "shadow", "components"]))
+        #expect(Page.names.contains("tables-components"))
+    }
+
+    /// A bench id that repeats another, or a token section's name, could never
+    /// be shown alone.
+    @Test func noTwoPagesShareAName() {
+        #expect(Set(Page.names).count == Page.names.count, "\(Page.names)")
+    }
+
+    @Test func eachNameAsksForItsPage() {
+        #expect(Page(named: "type") == .tokens(.type))
+        #expect(Page(named: "colour") == .tokens(.colour))
+        #expect(Page(named: "shadow") == .tokens(.shadow))
+        #expect(Page(named: "components") == .everyBench)
+        #expect(Page(named: "tables-components") == .bench(id: "tables-components"))
+    }
+
+    @Test func aNameTheGalleryDoesNotKnowIsNoPage() {
+        #expect(Page(named: "tables") == nil)
+        #expect(Page(named: "") == nil)
+    }
+
+    // MARK: What each page shows
+
+    @Test func eachPageShowsWhatItNames() {
+        let benchIDs = DesignSystemGallery.benches.map(\.id)
+        #expect(shown(.everything) == ["type", "colour", "shadow"] + benchIDs)
+        #expect(shown(.tokens(.type)) == ["type"])
+        #expect(shown(.tokens(.shadow)) == ["shadow"])
+        #expect(shown(.everyBench) == benchIDs)
+        #expect(shown(.bench(id: "tables-components")) == ["tables-components"])
+    }
+
+    /// Every name the gallery accepts shows something, so no screenshot is blank.
+    @Test func noPageIsBlank() throws {
+        for name in Page.names {
+            let page = try #require(Page(named: name), "\(name)")
+            #expect(!shown(page).isEmpty, "\(name)")
+        }
+    }
+}
```

One commit on the branch is not this unit's: `30ecde0` *infra: agent-app-test.sh from max* was put there by the
orchestrator. It matches `max`, so it drops out at rebase. The screenshot script follows that version: it builds in
Xcode's usual DerivedData, not `ios/DerivedData`, and takes the same lock variable, `AWZAN_HOLDS_SIMULATOR_LOCK`.

## Leaves for later

- **D3-0** moves `RootTiles` and `WordBar` onto `.midadShadow(.raised, in:)`. Each passes its rounded rectangle, and
  `nil` in the state that doesn't lift. `WordBar` blurs at radius 2 for the 2px blur today, so it will look sharper
  after. `RootTiles` already uses radius 1, which is B / 2, so it should look the same.
- **Each component unit** adds `Gallery/<Family>Bench.swift` and one line in `DesignSystemGallery.benches`.
  `DesignSystemGallery.swift` is a shared file, so that line goes in the unit's `wiring:` commit. D3-0, D3a, D3b and D3c
  all add to the same list, so the merges touch the same lines. `DesignSystemGalleryTests` needs no edit for a new
  bench: it checks the new id is distinct and its page is not blank. To shoot one family, run
  `agent-gallery-shot.sh <worktree> <out.png> light <bench id>`, then again with `dark`.
- **`FUTURE FIX:` in `agent-gallery-shot.sh`:** the script saves one screen and does not scroll, so a page taller than
  the screen is cut off. Keep a bench about one screen tall, or split it.
- **The token test reaches gate 1 only once the `wiring:` commit merges.** Until then, units cut from `max` don't run
  it. `BRIEF.md`'s table could name `node ios/tools/generate-tokens.mjs --check` beside `export-content.mjs --check`.
- **`agent-app-test.sh`'s header** still says "every sprint unit's gate 1 (docs/max/BRIEF.md)", which the checker
  flagged for this unit's script (finding 8). That file is the orchestrator's.
