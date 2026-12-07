You are one of two agents changing the Practice tab of the Awzan iOS app at the same time. Another agent is reworking the Practice page itself (the floating Start, the cards and the setup bar), and a third will merge your work afterwards. So you build **only new files**, plus the SarfQuiz rule files listed under **You own**. Don't edit any existing app file. If you find you need to, stop and say so in your report. Don't work around it.

## Set up (do this first)

The repo is `/Users/saad/Desktop/sarf-quiz-app`. Work only in a new worktree of your own:

```bash
cd /Users/saad/Desktop/sarf-quiz-app
git worktree add .claude/worktrees/u-pr-asks -b u/pr-asks main
```

From then on, every read, edit, build and test happens in `/Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-pr-asks`. Never edit the main folder, never switch its branch, never push. When you're done, commit on `u/pr-asks` only: one commit, message `This setup asks: the value a kind not asked always takes, and the block below the cards`.

Read these before writing code:
- `CLAUDE.md`, especially "Absence is a value" and "Never default or silently correct domain data".
- `~/.claude/CLAUDE.md`, the owner's coding rules: model the domain explicitly, never turn "unknown" into "probably this", naming, `Used by:` doc lines, files under ~400 lines.
- `product-spec/screens/03-practice.md`.
- In SarfQuiz: `Rules/Relevance.swift`, `Rules/Relevance+Decide.swift`, `Rules/RetiredRule.swift`, `Rules/RetirementReason.swift`, `Rules/LiveRule.swift`, `Rules/LiveRule+Pool.swift`, `Rules/ParseAxisRule.swift`, `Rules/QuestionRule.swift`, `Recount/CountedSetup.swift`, and the `ChartCellSummary` / `DerivedNounSummary` types that `LiveRule+Pool` counts.
- In the app, read but don't edit: `Features/Practice/PracticeSetupBarSection.swift` (how live and retired kinds are named today, via `judgementCategory.label` / `.shortLabel`), `Features/Practice/PracticeWording.swift`, `Features/Practice/PracticeModel.swift`.

## What the owner decided (from a reviewed mockup)

The reviewed mockups are in `/Users/saad/Desktop/sarf-quiz-app/.lavish/practice-feedback/practice-feedback.html`: section **R2**, version **M1 · chips**. Today's screenshots `today-asks-line.png` and `today-asks-open.png` show what this replaces.

"This setup asks" moves out of the pinned bar and becomes a block **below the three Practice cards**, scrolling with the page. It shows only while the More setting "Show what a setup asks" is on. The other agent and the merge handle that; you just build the block. The owner accepted that with the setting off, no count shows anywhere.

The block, top to bottom:
- **Header row.** "This setup asks" on the left, 17 pt semibold. The count on the right: the figure in the serif face, the unit muted (`≈ 1,400 words`). Use `PracticeWording.count(_:)`, and `PracticeWording.nothingInScope` for an empty setup. Don't copy their logic.
- **Asked row.** A small uppercase faint label "Asked" in a fixed column about 84 pt wide, so it never wraps. Then one chip per live kind, wrapping onto more lines: fill background, a ✓ in the correct colour, then the glossary label (Form · Tense · Who the doer can be …).
- **Not asked row.** The label "Not asked" in the same column. Then one chip per retired kind, outlined and muted: the kind's label, then **the value it always takes**, e.g. `Iʿrāb · always marfūʿ`, `Voice · always maʿrūf`, `Form · always I`, `Tense · always māḍī`.
- The block has a dashed outline in the strong line colour, with the cards' corner radius, so it doesn't read as a card that opens. It has no chevron and nothing to tap.
- No Not asked row when nothing is retired. When the setup gives no question, show the header only (`Nothing in scope`), with no rows; the other agent puts the "widen the selection" line by Start.
- VoiceOver reads the whole block as one element, e.g. "This setup asks: about 1,400 words. Asked: Form, Tense, Who the doer can be. Not asked: Iʿrāb, always marfūʿ; Voice, always maʿrūf."

### The part that needs care: "always X" is new data, and must never be guessed

Today a retired kind carries only a reason sentence (`RetiredRule.reason`, e.g. "only one voice reachable"). The owner wants the value instead. The pool already knows it: `LiveRule+Pool` retires a rule when the fact it counts takes fewer than two values. You make that value available beside the retired rules, without changing them (see rule 5).

Domain rules you must keep:
1. **Exactly one value** in the counted set → that value, typed by its fact: a `VerbForm`, a tense, a mood, a voice, a pronoun slot, a gender, a person, a number, a derived noun type, or a form for derived nouns. Use the existing domain types, not strings.
2. **Zero values** → no value (`nil`), never a stand-in. Example: the iʿrāb row with no muḍāriʿ ticked, because `cells.moods` only holds the muḍāriʿ's moods. The chip then shows the label and the rule's existing reason sentence instead of "always …", e.g. `Iʿrāb · iʿrāb needs the muḍāriʿ in more than one state`. Shorten that sentence only through a new wording entry, never by cutting the string.
3. **A value that holds only for some of the words must say so.**
   - Example: the setup has māḍī **and** muḍāriʿ, with only marfūʿ ticked. The iʿrāb row is retired with the single mood marfūʿ, but that's only true of the muḍāriʿ words; the māḍī ones are mabnī.
   - The model must carry that scope explicitly, e.g. the mood plus the tense it applies to, or a case that names it. Don't let the screen infer it from what else is ticked.
   - The chip then reads `Iʿrāb · muḍāriʿ always marfūʿ`. When the pool holds only muḍāriʿ cells, it reads `Iʿrāb · always marfūʿ`.
   - Check every `ChartCellFact` and `DerivedNounFact` for the same trap: is the counted set drawn from every cell, or only some? Write the answer for each one as a one-line doc comment where the value is made.
4. A row retired with `.noWordFitsEveryRow` is dropped during a session, never while counting Practice, so it has no value.
5. The change is **additive**:
   - **Leave `RetiredRule` exactly as it is**: same stored properties, same init, same `Hashable` meaning. `ios/AwzanTests/StatsWordingTests.swift` (an app test neither agent owns) builds one with two arguments, and SarfQuiz tests compare them with `==`.
   - Surface the value through a **new** type made from the count, e.g. a `NotAskedKind` (the retired rule, plus its value or nil, plus the scope when it has one), listed by a new member on `CountedSetup` or a new extension on `Relevance` that takes the pool.
   - Don't rename or remove `Relevance.liveCategories` or `Relevance.retired`. The app's current setup bar still reads them until the merge.
   - Don't change which rows are live or retired, or any question, count or grade.
   - Every existing SarfQuiz test, the parity tests included, must pass unchanged.

**Before you write code**, write a short model note in your report draft and stop to show it if you're unsure about anything: the new type(s), their cases, where the value is computed, and two or three worked examples, one of them the māḍī-plus-muḍāriʿ case above. Put the value in data, one case per fact. Don't scatter conditionals. A declarative table is the house style (see `ParseAxisRule`, `QuestionRule`).

Words for values come from the glossary terms the cards already use (`term.english`, giving `marfūʿ`, `maʿrūf`, `māḍī`, `I`). Put any new sentence, such as "always", the scoped form and the row labels, in a new wording file. Don't add to `PracticeWording`.

## You own (the only files you may edit or create)

**In SarfQuiz:**
- `ios/Packages/SarfQuiz/Sources/SarfQuiz/Rules/Relevance+Decide.swift` and `LiveRule+Pool.swift` (a shared helper that reads a fact's values is fine, as long as `isLive` keeps its answers), plus new files in `Rules/` for the value types. `RetiredRule.swift` and `RetirementReason.swift` are read-only.
- `ios/Packages/SarfQuiz/Sources/SarfQuiz/Recount/`, only to add a new member (or a new extension file) that lists the not-asked kinds with their values.
- New test files in `ios/Packages/SarfQuiz/Tests/SarfQuizTests/`. Edit an existing test file only to add cases, never to change an expectation.

**In the app, new files only:**
- `ios/Awzan/DesignSystem/Components/SetupAsksBlock.swift`: the view. It takes plain display data (strings and a count), not SarfQuiz types, so the gallery can show it with made-up data. It needs `Used by:`, previews in Paper and Night, a long setup that wraps, and an empty setup. Split into a second file (e.g. `SetupAsksBlockChip.swift`) if it nears 200 lines.
- `ios/Awzan/Features/Practice/PracticeSetupAsksSection.swift`: `struct PracticeSetupAsksSection: View` taking `model: PracticeModel`. It reads `model.counted`, maps it to the block's display data and draws `SetupAsksBlock`. The merge agent will put it under the cards in `PracticeScreen`. You don't.
- `ios/Awzan/Features/Practice/PracticeSetupAsksWording.swift`: every new sentence.
- New tests in `ios/AwzanTests/`, named `PracticeSetupAsksSectionTests.swift`, `SetupAsksBlockTests.swift` and so on. Test the mapping without drawing (pure functions on the section, as `PracticeSetupBarSection` does).

## You must not touch

- Any existing file in `ios/Awzan/` or `ios/AwzanTests/`. The other agent is reworking `PracticeScreen`, `PracticeWording`, `PracticeSetupBarSection`, every other Practice file, `ChipGroup`, `ScreenTitle` and all the `SetupBar*` / `RetiredQuestionKind` components. Don't reference the `SetupBar*` types or `RetiredQuestionKind` at all: the other agent may delete them.
- The gallery files, `docs/`, `product-spec/`, `design/`, `ios/Awzan.xcodeproj` (its groups are synchronized; new files need no project edit).

## How to check your work

- SarfQuiz: `cd <your worktree>/ios/Packages/SarfQuiz && swift test`. Run it all: the package is fast, and the parity tests are the proof nothing moved.
- App: `ios/tools/agent-app-test.sh /Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-pr-asks -only-testing:AwzanTests/PracticeSetupAsksSectionTests -only-testing:AwzanTests/SetupAsksBlockTests`. This script queues you behind other agents on the shared simulator.
- Cover these setups in the mapping tests:
  - today's first-open setup (Sound · I, II, X · māḍī + muḍāriʿ · maʿrūf · marfūʿ);
  - muḍāriʿ only with marfūʿ;
  - māḍī only (iʿrāb has no value);
  - the doer asked by gender, person and number;
  - a Write the word setup;
  - a derived-noun setup with one noun type;
  - an empty setup.

## What to report when you finish

Keep the report short:
- The commit hash on `u/pr-asks`.
- The model note: the types, their cases, and the worked examples.
- The files created and changed.
- Test counts: SarfQuiz total, plus your app classes.
- Every choice the owner didn't make, as "built on, not confirmed" lines. Chip wording for the no-value case and the scoped iʿrāb wording are two of these.
- Anything you'd log as a named future fix.
