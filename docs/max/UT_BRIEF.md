# User-testing fixes: common brief

Every agent on the user-testing fixes gets this page plus its own unit brief. The unit brief says what to build and
wins where the two differ.

## What is being built

The owner watched people use the app and brought back five findings. He picked a design for each on a review page.
The page's mock-ups are in `/Users/saad/Desktop/sarf-quiz-app/.lavish/user-testing/` (not in your worktree, read it by
that path): `parts/*.html` are the mock-ups, `page.css` and `parts/quiz-extra.css` their styles, `shots/*.png` the app
as it is today. A mock-up shows the layout and the words; the app's own design system (`ios/Awzan/DesignSystem`,
`design/midad/`) decides sizes, colours and spacing. Where a mock-up and the design system differ, use the design
system and say so on your card.

His picks, as ledger rows in `docs/max/LEDGER.md` once merged, in short:

| | Pick |
|---|---|
| Home | Three doors: a Quick practice card, Build your own quiz, Look up a verb. Fewer words. The quotation stays. |
| Walkthrough | One welcome screen on first launch, and a guided first question. |
| "Parse" | Reads "Break down the word"; "Breakdown" on the Stats switch. The code keeps its names. |
| Wrong answers | A Why? button on each missed row of the card, opening the two words side by side with the tip. Behind a setting. The short sheet's note becomes a line that says to drag up. |
| Write the word | A label says the facts are the word to write, the facts are a labelled list, and the hint shows a vowelled word against a bare one. |
| Tables | The search opens empty as today. A second tap on the Tables tab goes back to the empty search. A verb with no majhūl shows it struck through with a tinted reason. |

## Where you work

- Only in your worktree, named in your unit brief. Absolute paths; `git -C <worktree>` for git. Never touch the main
  checkout at `/Users/saad/Desktop/sarf-quiz-app` (reading the mock-ups there is fine) or another worktree. Never
  `git stash`. Never push.
- Bash in a worktree refuses long `&&` chains and heredocs. Write scripts to your scratch folder and run them with
  `bash <path>`, one plain command at a time.
- Scratch folder: `$TMPDIR/ut-<unit>/`. Nothing scratch goes in the repo. Never put DerivedData under `~/Desktop`.
- Commit to your own branch, files staged by name, one idea per commit. Every commit message ends with a blank line
  and `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Stay inside the area your unit brief names. If you need a file outside it changed, say so on your card and leave it.
- `web-prototype/` is not touched. These are iOS changes only.

## The house rules

`CLAUDE.md` and `docs/max/CHECKLIST.md`, all of it. The ones that bite here:

- **User-facing words stay out of the data.** A renamed label changes the glossary or a wording file, never a type,
  a case or a stored value.
- **Absence is a value.** Nothing to show means the thing is not shown: no empty pop-up, no placeholder sentence, no
  guessed word. `nil` is never replaced by a plausible stand-in.
- **Mirror the data.** Plain branches or a table with every case written out. No generic walker, no helper that
  wraps one lookup.
- **Validate once.** `grade()` owns right and wrong; a screen never decides it. The conjugation service owns every
  conjugation precondition.
- **Wording lives in the wording files** (`QuizWording.swift`, `TablesWording.swift`, `HomeWording.swift`,
  `MoreWording.swift`, the SarfQuiz glossary), so it can be tested without drawing anything.
- **Comments are short**: what it is, a tiny Arabic example where it helps, then a `Used by:` line. No decision ids,
  no unit names, no history, nothing about the mock-ups or the review page in the code.
- **Files under 400 lines**, one type per file, named after it.
- A deferred problem is a `FUTURE FIX, <short name>:` comment plus a line on your card.
- Every sentence you word is a draft for the owner. Plain words, no dash asides, no capitals for emphasis. List them
  all on your card.
- Dynamic Type and dark mode: a new view must hold at the largest accessibility size and in both appearances. Look at
  how its neighbours do it.

## Testing

Test only what you changed. Do not run the whole SarfQuiz suite, the SarfCore suite or the app suite; one run does
that at the end.

| What | Command |
|---|---|
| Your SarfQuiz tests | `swift test --package-path <worktree>/ios/Packages/SarfQuiz --filter <YourSuiteName>` |
| The package builds | `swift build --package-path <worktree>/ios/Packages/SarfQuiz` |
| Your app tests | `<worktree>/ios/tools/agent-app-test.sh <worktree> -only-testing:AwzanTests/<Suite>`; it waits its turn for the agents' simulator, so run it in the background |
| A screenshot of a screen | `<worktree>/ios/tools/agent-screen-shot.sh` and `agent-gallery-shot.sh`; read each script's header for its arguments and the `AWZAN_TAB`, `AWZAN_QUIZ`, `AWZAN_GALLERY` launch switches |

The agents' simulator is **Awzan Agents** (`0BEF86C1-E8E7-444C-85EF-6E11E0066962`). Never use another one, and never
the booted iPhone 17 Pro. Another agent shares it through the scripts' lock, so do not hold it open between shots.

Update the tests that assert what you changed, and add tests for new rules (a model's rule, a wording function).
Take a screenshot of each screen you changed, in light and dark, and look at it before you report.

## What you hand back

1. Commits on your branch.
2. A card at `docs/max/cards/<your-unit>.md`, committed last, with these headings: *What was built* (files, one line
   each), *Every sentence worded* (a table: where it shows, the words), *Choices made* (what you chose, what you
   passed over, where it is in the code), *Needs the owner*, *Tests run* (commands and counts), *Not checked*. Put
   your screenshots in `docs/max/cards/<your-unit>-shots/` and name them on the card.
3. A final message of under 300 words: the branch, what is done, what is not, anything public other units will call,
   and the questions for the owner.
