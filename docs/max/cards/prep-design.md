# prep-design · shadow tokens, gallery benches, gallery screenshots

*Branch `u/prep-design` · merged into `max` at `<commit>` · kind: Prep*

## What it is

The token generator now writes the three shadows from `tokens.json` into `MidadShadow.swift`, along with a
`.midadShadow(_:in:)` modifier that draws the Paper or the Night layers behind a view, in the shape it is given. The
gallery now lists benches, one per family of components. What it had moved, unchanged, into `TablesComponentsBench`,
and it gained a shadow section. `agent-gallery-shot.sh` builds a worktree, opens one gallery page on the agents'
simulator in light or dark, and saves a screenshot, all while holding the test script's lock.

## Picture

```
design/midad/tokens.json  shadow.tokens: shadow-raised · shadow-sheet · focus-ring   (a CSS box-shadow per theme)
        │
        ▼  node ios/tools/generate-tokens.mjs        shadowLayers(css): "x y blur [spread] #hex", throws on anything else
Tokens/MidadShadow.swift  (generated)
        MidadShadow { paper: [Layer], night: [Layer] }     Layer { x, y, blur, spread, color }
          .raised   .sheet   .focusRing
        View.midadShadow(_ shadow: MidadShadow?, in: some InsettableShape)
          └─ MidadShadowModifier  reads colorScheme → layers → behind the view:
               shape.inset(-spread).fill(color).offset(x, y).blur(blur / 2), last layer first,
               then the view's own shape cut out (CSS never draws a box-shadow under its box)

DesignSystemGallery                                  AWZAN_GALLERY = type | colour | shadow | components | <bench id>
  ├─ type · colour · shadow   (token sections; shadow calls .midadShadow on three samples)
  └─ benches: [GalleryBench]  ── GalleryBench(id: "tables-components", title:) { TablesComponentsBench() }
                                  a new family = Gallery/<Family>Bench.swift + one line here

ios/tools/agent-gallery-shot.sh <worktree> <out.png> [light|dark] [page]
  lockf (the lock agent-app-test.sh takes) {
    xcodebuild build (Debug, the worktree's folder in Xcode's DerivedData) → boot → install
    → simctl ui appearance → launch with AWZAN_GALLERY=<page> → wait for two equal frames → screenshot
  } → appearance put back
```

## Builds on

`Midad` colours, spacing and radii; `TypeStyle`; the Tables components (`WordBar`, `RootTiles`, `Chip`, `FlowLayout`,
`SegmentedRow`, `SegmentHint`, `MidadButton`, `ParadigmList`), moved unchanged. The agents' simulator and lock from
`agent-app-test.sh`, in the version the orchestrator put on this branch (`30ecde0`).

## Files

| file | owns | used by |
|---|---|---|
| `ios/tools/generate-tokens.mjs` | reading the shadow tokens and writing `MidadShadow.swift`, beside the colours, type and metrics it already wrote | run by hand when `tokens.json` changes |
| `ios/Awzan/DesignSystem/Tokens/MidadShadow.swift` *(generated)* | `MidadShadow`, `MidadShadow.Layer`, the three shadows, `.midadShadow(_:in:)` | the gallery's shadow section; next, D3-0 (`RootTiles`, `WordBar`) and anything that floats |
| `ios/Awzan/DesignSystem/DesignSystemGallery.swift` | the page, the `AWZAN_GALLERY` switch, the bench list, the shadow section | `AppRoot`, in a debug build |
| `ios/Awzan/DesignSystem/Gallery/GalleryBench.swift` | one family's id, title and view | `DesignSystemGallery.benches` |
| `ios/Awzan/DesignSystem/Gallery/TablesComponentsBench.swift` | the Tables components wired with real state (moved) | `DesignSystemGallery.benches` |
| `ios/tools/agent-gallery-shot.sh` | a gallery screenshot on the agents' simulator | component and screen units, for their Paper and Night proof |

## Read these first

- `MidadShadowModifier.body(content:)` in `MidadShadow.swift` (its text is in `writeShadows()`): how one CSS layer
  becomes SwiftUI. The order is reversed, spread is a negative inset, blur is halved, and the view's own shape is cut
  out of the shadow.
- `shadowLayers(css)` in `generate-tokens.mjs`: the only parser. It throws on a layer it can't read, such as `inset` or
  `rgba()`, instead of guessing.
- `DesignSystemGallery.benches` and `DesignSystemGallery.only`: where a family is added, and what `AWZAN_GALLERY`
  accepts. An unknown value fails an assertion.
- `agent-gallery-shot.sh`: the re-exec under `lockf`, the wait for two equal frames, and the check that the app is
  still alive. Without that check, a crashed gallery would leave a still home screen that passes as settled.

## Choices to veto

| the choice | instead it could | built on? |
|---|---|---|
| The generator writes the shadow type and its modifier into `MidadShadow.swift`, alongside the values | a hand-written `ShadowStyle.swift` beside `TypeStyle.swift`, with the generator writing only the values. That file is outside this unit's list. | yes: D3-0 and every component that casts a shadow |
| Names: `MidadShadow.raised`, `.sheet`, `.focusRing`, used as `.midadShadow(.raised, in: shape)`, the way `.typeStyle(.caption)` reads. Not `ShadowStyle`, which SwiftUI already has. | `Midad.shadowRaised`, `Midad.shadowSheet`, `Midad.focusRing` beside `Midad.radiusMd` | yes: same |
| The modifier takes the shape to cast from (`in:`), just as a CSS box-shadow follows the border radius | SwiftUI's `.shadow(color:radius:x:y:)`, which follows the view's alpha and has no spread, so it can't draw the focus ring | yes |
| A CSS blur of B becomes `blur(radius: B / 2)`, because a CSS blur length is twice the Gaussian radius | radius B. The hand-drawn shadows in `RootTiles` and `WordBar` use that, so they are twice as soft as the tokens. | yes: D3-0, which measures them |
| The shadow is cut out under the view's own shape, as CSS does | draw it under the whole view. That is simpler, but it shows through a view that isn't opaque. | no |
| The shadow takes `MidadShadow?`, and `nil` casts none, because `WordBar` and `RootTiles` only lift in one state | non-optional, with each caller wrapping it in a condition | no |
| Shadow colours are the literal hexes in `tokens.json`, not the named colours some of them equal (`#e0d8ca` is `line` Paper, `#f6f2ea` is `ground` Paper) | point at `Midad.line` or `Midad.ground` | no |
| The bench is `TablesComponentsBench`, with id `tables-components` | `tables`, which the removed Tables debug page used and `docs/notes/01-tables.md` still names | no |
| `AWZAN_GALLERY=components` still shows every bench, and a bench's id shows it alone | drop `components` | no |
| The script's appearance defaults to `light` and its page to `components` when they are left out | make both required | no |
| The script waits 2 s, then until two screenshots 1 s apart are byte-equal (at most 15 s more) | a fixed sleep | no |

## Proof

- **Regenerating twice:** `node ios/tools/generate-tokens.mjs`, run twice, printed `colours 20 · type 16 · metrics 15 ·
  shadows 3` both times. `git status` was clean after. The 22 files under `Assets.xcassets` have the same `shasum`
  before this unit and after it. No other generated file changed (`git diff ea31643 -- Resources MidadColor MidadType
  MidadMetrics` is empty).
- **Build:** `xcodebuild build` (Debug, generic iOS Simulator) succeeded after the tokens commit and after the
  gallery split. The screenshot runs built the final tree. The only warning is the existing one in
  `ChartPickersSection.swift:43`.
- **App tests:** `ios/tools/agent-app-test.sh <worktree>` passed: 102 tests in 6 suites, `** TEST SUCCEEDED **`. That
  run was on the final Swift. This unit adds and changes no test.
- **Screenshots**, with `agent-gallery-shot.sh` on Awzan Agents:
  - `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-prep-design/gallery-shadow-light.png`: Paper. Raised
    lifts the card edge faintly. The sheet has a `line` hairline over its rounded top and a soft shadow above. The
    focus ring is a 2 pt ground gap and then 2 pt of ink, following the corners.
  - `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-prep-design/gallery-shadow-dark.png`: Night. Raised is a
    hard 1 pt dark line under the card. The sheet has a dark hairline and a dark spread above. The ring is light.
  - `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-prep-design/gallery-tables-components-light.png` and
    `…-dark.png`: the moved bench, the same as before the split.
  - Enlarged crops of the Paper ring and the raised edge:
    `/var/folders/73/p0sv8n114w3czqth95rrxp9h0000gn/T/sprint-prep-design/crop-focus.png` and `crop-raised.png`.
  - Nothing was tapped. These are static pages.
- **The script's failure paths:** `grey` as the appearance exits 64 with the usage line. No arguments exits 1 with the
  usage line. `AWZAN_GALLERY=no-such-bench` makes the gallery's assertion stop the app, and the script says *"The app
  quit before the screenshot. Is AWZAN_GALLERY=no-such-bench a page the gallery knows?"* and saves no PNG. After every
  run the simulator's appearance was `light` again.
- **Deliberate breaks:** the writer made none (that is the checker's gate 2). What catches what:
  - A break in the generator, or a hand edit to a generated file, shows up as a diff when you run
    `node ios/tools/generate-tokens.mjs && git -C <worktree> status --short`.
  - A break in the modifier (dropping `.reversed()`, the blend-mode cut-out or the `/ 2`) is caught only by a
    screenshot. No app test covers the gallery or the shadows.

**Not checked:**
- The Xcode canvas previews were not opened.
- Dynamic Type sizes were not tried.
- The Tables bench is taller than one screen, so its screenshot cuts the paradigm list after the first row.
- The shadows were not compared side by side with the web design's CSS, so the B / 2 blur is reasoned, not measured.
- The sheet sample sits mid-page, not at the screen's bottom edge, where the real sheet goes.
- No test pins the `MidadShadow` values to `tokens.json`. A test file in `AwzanTests` is outside this unit's list.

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

## Wiring

None. The brief lists every file this unit changes, including `generate-tokens.mjs` and `DesignSystemGallery.swift`.
One commit on the branch is not this unit's: `30ecde0` *infra: agent-app-test.sh from max* was put there by the
orchestrator. It matches `max`, so it drops out at rebase. The screenshot script follows that version: it builds in
Xcode's usual DerivedData, not `ios/DerivedData`, and takes the same lock variable, `AWZAN_HOLDS_SIMULATOR_LOCK`.

## Leaves for later

- **D3-0** moves `RootTiles` and `WordBar` onto `.midadShadow(.raised, in:)`. Each passes its rounded rectangle, and
  `nil` in the state that doesn't lift. Their hand-drawn shadows use radius = CSS blur, so they will look sharper after.
- **Each component unit** adds `Gallery/<Family>Bench.swift` and one line in `DesignSystemGallery.benches`.
  `DesignSystemGallery.swift` is a shared file, so that line goes in the unit's `wiring:` commit. D3-0, D3a, D3b and D3c
  all add to the same list, so the merges touch the same lines. To shoot one family, run
  `agent-gallery-shot.sh <worktree> <out.png> light <bench id>`, then again with `dark`.
- **A bench taller than one screen can't be shot whole.** The script doesn't scroll. Keep a bench about one screen tall,
  or split it.
- **No test pins the shadow values.** The check is "regenerate, then no diff". A Swift test reading `tokens.json` would
  need a file in `AwzanTests`.
- No `FUTURE FIX` comments were added.
