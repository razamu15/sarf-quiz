# tips-editor: the page for seeing and editing the tips

Start it with `node ios/Packages/SarfTips/Editor/serve.mjs` (or the `tip-editor` entry in `.claude/launch.json`) and
open <http://localhost:4175>. `serve.mjs <folder> <port>` opens another copy of the book.

![The pronoun matrix](tips-editor-shots/pronoun-light.png)
![The form matrix](tips-editor-shots/form-light.png)
![The voice matrix, dark](tips-editor-shots/voice-dark.png)

## What was built

All in `ios/Packages/SarfTips/Editor/`. Plain JavaScript, no dependency, no build step, every file under 180 lines.

| | |
|---|---|
| `shared/axes.js`, `places.js` | What a tip can depend on; finding one box of the book and its opposite |
| `shared/book.js` | The edits: change, write, use another, take out, split, join, same sentence elsewhere |
| `shared/validate.js` | The README's rules, run by the page and by the server |
| `words.mjs` | Example words from the prototype's engine |
| `serve.mjs` | Serves the page, reads and writes the book |
| `page/` | The page |
| `test/book.test.mjs` | 14 tests |

## How it works

- A piece is grey (to check), green (checked), dashed red (no tip) or gold. Gold is the tip that is open, everywhere
  it is used, so what an edit changes is on screen before it is made.
- One solid piece means one tip for every word. A square with more than one tip is drawn in pieces.
- Keys: arrows move, Return checks the tip and goes to the next unchecked one, `N` skips to it, `E` edits, `/` finds,
  Command-Return saves, Command-Z undoes.
- Shift-click picks several boxes, and one tip then goes into all of them.

## Choices to look at

- **The opposite mistake.** The tick is on when both hold the same tip now, and off when they differ. Today's
  one-sided tips mostly differ, and always-on would write over a different tip without asking. He can tick it.
- **An example left empty** is saved as `null`.
- **A tip nothing uses any more** is taken out of `tips.json` in the same save, and the notice says so.
- **Splitting** leaves a kind with no tip only where no verb at all has it (Form IX, lafīf). Elsewhere every box keeps
  the tip, because the imported words may reach boxes the prototype's words don't.
- `checked.json` appears beside `serve.mjs` the first time a tip is checked. It should be committed.

## Found on the way

- `number-anti-antunna-both` is in `tips.json` and no cell uses it. The server lets problems that were already there
  stay, so saving works, but the Swift check will stop on it.
- `voice` and `irab` have 127 and 126 boxes with words and no tip. Some may be deliberate.

## Tests run

- `node --test ios/Packages/SarfTips/Editor/test/book.test.mjs`: 14 pass.
- The page, in the built-in browser on a copy of the book, at 1440x900 and 1200x800, light and dark: every matrix and
  the other tips, an edit, a split with its own tip, a missing tip filled in with its opposite, one sentence changed in
  8 tips, several boxes at once, another tip, a join, undo, and a save after the file had changed on disk. The git
  diff of the copy was only the edit each time, and nothing after an undo.
- The pronoun matrix with 225 made-up tips, many of them split, to see it at the size that is coming.
- The server refuses other files, a book that breaks a rule, a stale save and any other host name.

## Not checked

- Safari and Firefox. It was driven in Chromium only.
- The form and tense matrices in dark. A script looked for overlap and sideways scroll in every matrix at both sizes,
  in light.
- With the Swift package, which another unit is building.
