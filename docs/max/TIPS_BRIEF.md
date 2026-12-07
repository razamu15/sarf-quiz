# The tip rebuild: common brief

Every agent on the tip rebuild gets this page plus its own unit brief. The unit brief says what to build and wins
where the two differ. The design, with a worked Voice example, is
`/Users/saad/Desktop/sarf-quiz-app/.lavish/tip-matrix/tip-matrix.html` (read sections 2 to 8; it is not in your
worktree, so read it by that path).

## What is being built

The owner's words: the tips today are too long and read like AI slop. He wants a tip chosen by an easy lookup on the
mistake and the word, the same short rule for the same mistake across verbs, and a tip for each mistake on a card.

- **A tip is written once and named**: its sentence, its Arabic example, its id.
- **Each row of the parse card has its own file and its own lookup**, written as plain branches (no generic walker).
- **Each mistake has a grid with every cell written out.** A cell names a tip, says none, or splits by pronoun with
  all fourteen pronouns named. No rule order, no wildcards, no "first match". Duplicated cells are wanted: the file
  is the grid the owner audits.
- **A cell with nothing worded says none**, and the student sees no tip for that row. Never a filler.
- **One tip for every missed row**, in card order, no cap.
- **Swift only.** Nothing in `web-prototype/` is kept in step.

Ledger rows D111 to D116 in `docs/max/LEDGER.md` are these decisions.

## Tip wording (D115)

- The sign first, then what it means: "A ḍamma on the prefix means majhūl. Any other vowel means maʿrūf."
- Short. There is no size limit and no test on length, but one or two plain sentences is the aim.
- An exception opens with where it applies: "In Forms II, III and IV …", "In a hollow verb …".
- No capitals for emphasis, no dash asides, nothing about the question ("the trap", "what the question is testing").
- The app's own terms, as `Glossary/Terms.swift` spells them: maʿrūf (never maʿlūm), majhūl, marfūʿ, manṣūb, majzūm.
- One Arabic example that shows the sign, usually a pair: `يُكْتَبُ · يَكْتُبُ`.
- A tip says only what is true of every word its cells cover. Check each tip against real words from the engine
  (`ConjugationService`), never from memory. Where you are not sure a sentence holds for a verb type, write the cell
  as none and name it on your card under *Needs the owner*. A wrong tip is worse than a missing one.
- Every tip you word is a draft for the owner. List them all on your card.

## Decisions already made about where tips apply

The owner settled these for the old tips; the new tables keep the *where* and reword the *what*. Read the rows in
`docs/max/LEDGER.md`: D34, D69, D70, D72 to D77. In short:

- A row whose readings span two tenses (`أُكْتِبَ`) gets one tip of its own on Voice, Iʿrāb and the doer, and no
  other tip. The test for it stays the one in `TipTrigger.readingsSpanTwoTenses`.
- Forms II, III and IV: the muḍāriʿ prefix has a ḍamma in both voices.
- A past word whose voices do not carry the usual marks (hollow Form I, merged doubled cells, defective plurals)
  gets its own tip or none: see `Tips/PastVoiceSigns.swift` and D75 to D77.

The old table (`Tips/Tip+All.swift`, `Tip+QuestionKinds.swift`, `TipTrigger.swift`) is the record of where each old
tip fired. Read it for the cases to cover; do not carry its sentences over.

## Where you work

- Only in your worktree, named in your unit brief. Absolute paths; `git -C <worktree>` for git. Never touch the main
  checkout at `/Users/saad/Desktop/sarf-quiz-app` or another worktree. Never `git stash`. Never push.
- Bash in a worktree refuses long `&&` chains and heredocs. Write scripts to your scratch folder and run them with
  `bash <path>`, one plain command at a time.
- Scratch folder: `$TMPDIR/tipgrid-<unit>/`. Nothing scratch goes in the repo.
- Commit to your own branch, files staged by name, one idea per commit. Every commit message ends with a blank line
  and `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Touch only the files your unit brief names, plus new files in the folders it names. If you need another file
  changed, say so on your card and leave it.

## The house rules

`CLAUDE.md` and `docs/max/CHECKLIST.md`, all of it. The ones that bite here:

- **Mirror the data.** Plain branches in the table's order. No helper that wraps one lookup.
- **Absence is a value.** `nil` or `.none` means "nothing here", never a stand-in tip.
- **Comments are short**: what it is, a tiny Arabic example, then a `Used by:` line. No decision ids, no plan or
  unit names, no history, no "the old table did X" in the code.
- **Files under 400 lines**, one type per file, named after it. A long grid can take a file of its own.
- Names say the domain concept without context: `voiceMixedUpInMudari`, not `grid2`.

## Testing (D116)

Test only what you changed. Do not run the whole SarfQuiz suite, the SarfCore suite or the app suite; one agent
does that at the end.

| What | Command |
|---|---|
| Your SarfQuiz tests | `swift test --package-path <worktree>/ios/Packages/SarfQuiz --filter <YourSuiteName>` |
| The package builds | `swift build --package-path <worktree>/ios/Packages/SarfQuiz` |
| App tests (only if your brief says so) | `<worktree>/ios/tools/agent-app-test.sh <worktree> -only-testing:AwzanTests/<Suite>`, in the background; it waits its turn for the agents' simulator |

The agents' simulator is **Awzan Agents** (`0BEF86C1-E8E7-444C-85EF-6E11E0066962`). Never use another one.

## What you hand back

1. Commits on your branch.
2. A card at `docs/max/cards/<your-unit>.md`, committed last, with these headings: *What was built* (files, one
   line each), *Every tip worded* (id, sentence, example, the cells it sits in, in a table), *Cells written as none*
   (and why), *Needs the owner* (questions, doubts about a tip's truth), *Tests run* (the commands and their counts),
   *Not checked*.
3. A final message of under 300 words: the branch, what is done, what is not, the names of anything public that
   other units will call, and the questions for the owner.
