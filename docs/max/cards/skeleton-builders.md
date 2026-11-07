# skeleton-builders · the question-builder shape skeleton

*Branch `u/skeleton-builders` · base `7266046` · kind: Skeleton, with one SarfCore function · merged at `<commit>` (I
fill this in at merge)*

## Needs the owner

- **Read the page's decisions** before S4.2–4.5 start: [`docs/max/skeletons/question-builders.md`](../skeletons/question-builders.md),
  section f. Decisions 6, 7 and 8 change what a student sees.
- **Decision 7 goes against a line in the plan.** `IOS_PORT_PLAN.md:447` says a root with no Form I gives "no decoy
  from this form". The default offers Form I, as the JS does, because no derived noun reads the bāb: 0 of 2,604 made-up
  nouns change with it, so nothing is guessed. Refusing it costs 14 questions one option and makes none unaskable.
- **Decision 8: a parse sheet can list six readings.** Every reading the card grades right, as the spec asks, is six
  for one cell in ten on the widest pool (a dual, manṣūb and majzūm), and twelve at most. Is a list that long what the
  sheet should show, or only the doer's collapse (three at most)?
- **One file outside my folders:** `web-prototype/tools/dump-derived-nouns-as-if-in-form.mjs`, new, the fixture's
  generator, beside `dump-meanings.mjs`. Nothing existing was edited.
- **The fixture is not a bundled resource.** It sits in a new `ios/Packages/SarfCore/Tests/Fixtures/`, outside the
  test target, and the test reads it from its own path, as the chart audit reads `docs/`. A SarfCore test target with
  resources gets its own `Bundle.module`, and every test that reads `roots.json` or the corpus would stop finding them
  (tried in scratch). So `Package.swift` is untouched.
- **The quiz-run skeleton, running beside this one,** should call the six entries as section e names them. If the two
  pages name them differently, one changes at merge.
- **When R4 and R6 switch mithāl and nāqiṣ on,** `aTypeOnItsEngineGivesTheMadeUpRootsNoun` starts comparing their
  roots with the JS. A failure there means the new engine writes a different noun in a form its roots aren't used in.
  R7 is different: see *Leaves for later*.
- **Two doc lines outside my files.** `Root.init(radicals:verbType:forms:)` and `RootForm.init(bab:…)` say they are
  for "the reference root, test roots". The made-up root in `ConjugationService.root(_:asIfInForm:)` is a third
  caller. This unit only creates files, so both lines want "the made-up root" added at merge.
- **`ChoiceRule` lost its `category`** in the fix round: nothing but its own test read it, since each builder reads
  its row by name. Veto it under *Choices to veto* if you want it back.

## What it is

The shape S4.2–4.5 write against: a builder per kind, as an entry dispatch calls and a maker the tests call; `nil`
when a word can't carry the question; nothing shared but `singleCorrect` and the existing owners of wording; each
choice kind's pick and option count in `ChoiceRule`. And the one piece of logic: `ConjugationService.derivedNoun(_:
asIfInForm:type:)`, which the which-form question needs because Swift can't build the JS's made-up root.
**The page to read is [`docs/max/skeletons/question-builders.md`](../skeletons/question-builders.md).**

## Picture

```
 dispatch ─▶ <kind>Question(from: pool, using:)        entry: finds its word
               produce · fromMeaning · parse   pool.draw(meeting:)
               derivedPick · derivedKind · derivedForm   derivedQuestionFromSomeVerb, 60 verbs
           ─▶ <kind>Question(about: word, in: pool, using:) ─▶ Question?      maker: asks about it
                 ChoiceRule.<kind>   one pick · 2…3 wrong options
                 singleCorrect · ParseAxisRule.row(for:in:using:) · MeaningService · the glossary
                 derivedForm ─▶ pool.conjugation.derivedNoun(root, asIfInForm: F, type:)
                                  its own noun in a form it is used in, else the pattern on its letters,
                                  as if the verb took an object, with no bāb and no maṣdar
```

## Builds on

`Question`, `Prompt`, `Response`, `AnswerOption`, `AxisRow`, `Feedback`, `QuestionCategory`, `SelectionRule`,
`RandomSource` and `singleCorrect`'s signature (the Question and Answer skeleton). `WordPool`, `DrawnWord`,
`DrawRequirement`, `DerivedNoun`, `ParseAxisRule`, `Relevance` (the pool skeleton). The glossary and `MeaningService`
(S4.1). From SarfCore: `ConjugationService`, `Root`, `RootForm`, `RootInForm`, `LexiconService`, `engineBacking`.

## Files

| file | owns | used by |
|---|---|---|
| `docs/max/skeletons/question-builders.md` | the reading page | you, S4.2–4.6 |
| `SarfQuiz/Builders/ChoiceRule.swift` | each choice kind's pick and how many wrong options it shows | the four choice builders, their tests |
| `SarfCore/Conjugation/ConjugationService+AsIfInForm.swift` | a root's derived noun as if in a form; the made-up root | the which-form question (S4.4) |
| `SarfCore/Tests/Fixtures/derived-nouns-as-if-in-form.json` | the JS made-up root's 4,482 nouns, with the roots hash | `DerivedNounAsIfInFormTests` |
| `web-prototype/tools/dump-derived-nouns-as-if-in-form.mjs` | writes and `--check`s that file | a person, after a lexicon or engine change |
| `Tests/…/ChoiceRuleTests` (SarfQuiz) | every field by name; each row against the JS's counts | |
| `Tests/…/DerivedNounAsIfInFormTests` (SarfCore) | the file fits the lexicon; every engine type matches the JS; the corpus and lafīf cases; the made-up form's facts; the stop on a form the root is used in | |

## Read these first

1. **The page, section f**: nine decisions, then seven shorter ones.
2. **The page, section d, "What each builder puts in its Question"**: the contract the four units share, one column
   each.
3. **`ConjugationService.derivedNoun(_:asIfInForm:type:)`** and `root(_:asIfInForm:)`: the made-up form's facts, in
   one line.
4. **`ChoiceRule`**: four rows. Check them against `questions.md:85–91`.

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| A free function per kind, named after its category; no builder protocol | a protocol with a type per kind; static functions on `Question` | yes — S4.2–4.6 | page §e, decision 1 |
| Each builder is an entry (finds its word) and a maker (asks about a given word) | makers only, with dispatch drawing; entries only | yes — S4.2–4.6 | decision 2 |
| A builder that can't says `nil`; every retry budget stays where the JS has it | a typed reason; `throws`; builders that never give up | yes — S4.2–4.7 | decision 3 |
| No shared option or wording helper: options written out with `AnswerOption`'s init, sentences in each builder's file | `wordOption`/`chip` makers; one wording file; a wording file per builder | yes — S4.2–4.5 | decision 4 |
| `ChoiceRule`: each choice kind declares its pick and its wrong-option count, counted as wrong options | numbers in each builder; fields on `QuestionRule` | yes — S4.3, S4.4 | `ChoiceRule.swift`, decision 5 |
| `ChoiceRule` has no `category`: a builder reads its kind's row by name | a `category` on each row, as `QuestionRule` has, read only by its test | yes — S4.3, S4.4 | `ChoiceRule.swift`, decision 5 |
| The count is one field, `wrongOptionRange`: the fewest wrong options a kind is asked with, and the most it shows | `wrongOptionCount`, as first written; two fields, `fewestWrongOptions` and `mostWrongOptions` | yes — S4.3, S4.4 | `ChoiceRule.wrongOptionRange` |
| The which-form question asks a public SarfCore function; the made-up form takes an object and has no bāb and no maṣdar | a public init on `Root`; the ف ع ل pattern; only the root's own forms | yes — S4.4 | `ConjugationService+AsIfInForm.swift`, decision 6 |
| Form I is a wrong form for a root with no Form I, as the JS | refuse it, as `IOS_PORT_PLAN.md:447` | yes — S4.4 | decision 7 |
| A parse sheet lists every reading the card grades right, the drawn cell's first | the drawn cell's alone; the doer's collapse only | yes — S4.5 | decision 8 |
| Each entry finds its own word; after a parse nil the run probes the draw itself | the run or dispatch always draws, and hands the parse maker the word | yes — S4.5, S4.7 | decision 9 |
| The fixture sits outside SarfCore's test target and is read from the test's path | a bundled test resource (breaks SarfCore's `Bundle.module` in tests) | no | decision 16, `MadeUpRootNouns.load()` |
| ACCEPTED TRADE-OFF: the made-up form's gloss is `""`, because `RootForm` needs one. The made-up root stays internal, so its tests can read its facts and its stop | `fileprivate`, with its facts pinned through `derivedNoun` alone; that loses the facts test and the stop's test | no | `ConjugationService.root(_:asIfInForm:)` |
| The stop's exit test reads the process's error output for the stop's own message, so a stop for any other reason fails it | `processExitsWith: .failure` alone, as `QuestionRuleTests` has it | no | `aMadeUpEntryStopsOnAFormTheRootIsUsedIn` |
| Decisions 10–15 on the page: internal builders, names after categories, a derived question's `wordSpec`, the pick card's verb conjugated, an empty row list stops, case order before a pick | as each row says | yes — S4.2–4.5 | page §f |

## Proof

*After fix round 1, at `2d1ebdd`:*

- `swift test --package-path <worktree>/ios/Packages/SarfCore`: **372 tests in 76 suites pass** (362 at the base; 10
  new, the stop's exit test among them), with the base's one known issue. No warnings.
- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **181 tests in 31 suites pass** (176 at the base; 5
  new, one fewer than before the fix round, since `category` and its test went), with the base's one known issue in
  `FixtureTests`. No warnings.
- App tests, `ios/tools/agent-app-test.sh <worktree>` on the agents' simulator: **437 tests in 63 suites pass**,
  `TEST SUCCEEDED`. The only warnings are the App Intents metadata tool's.
- `node web-prototype/test/smoke.mjs`: **502 passed, 0 failed**. `export-content.mjs --check`: **up to date**.
  `dump-meanings.mjs --check`: **up to date**. `dump-derived-nouns-as-if-in-form.mjs --check`: **up to date**: 166
  roots × 9 forms × 3 noun types = 4,482; 3,638 words, 2,152 of them in a form the root isn't used in; 844 nulls.
- No JS file under `web-prototype/js/` changed, so no parity snapshot was needed.
- Files: `ios/tools/unit-files.sh <worktree> 7266046` lists the seven files above and this card, all new. No
  `wiring:` commit.
- The page's numbers come from scratch runs of the JS in `$TMPDIR/sprint-skeleton-builders/`: `probe-measure.mjs`
  (no made-up noun depends on the bāb, 0 of 2,604), `derived-form-measure.mjs` (1,486 which-form questions, 277 lost
  with the root's own forms only, 0 of 626 verbs with no citation), `fake-vs-pattern.mjs` (the ف ع ل pattern differs on
  418 + 664 of 11,888), `form-i-missing.mjs` (seven roots, 23 questions, Form I offered in 14), `readings-measure.mjs`
  (the widest pool's readings per cell). `bundle-clash/` is the scratch package that shows a test target's resources
  hide its module's. `sig-check/` shows the derived retry's signature compiles with a maker passed by name. In the
  fix round: `fix1-split.mjs` splits the 664 by why the JS has no noun (507 no object, 151 an assimilating fāʾ, 6
  ءخذ's Form VIII), and `fix1-measure.mjs` counts the questions each root with no Form I asks (10, 3, 2, 3, 5, 0, 0).
- My own breaks, one at a time, each put back (the checker's gate 2 is separate):

  | break | caught by |
  |---|---|
  | the made-up form takes no object | `aTypeOnItsEngineGivesTheMadeUpRootsNoun`, `aFormTheRootIsNotUsedInGivesThePatternsNoun`, `aRootWithNoFormIHasNoFormIMasdar`, `theMadeUpForm…` |
  | the made-up form takes the bāb `au` | `theMadeUpFormTakesAnObjectAndHasNoBabNoMasdarAndNoMeaning` (no noun changes, as measured) |
  | a form the root isn't used in gives nil | `aTypeOnItsEngineGivesTheMadeUpRootsNoun`, `aFormTheRootIsNotUsedInGivesThePatternsNoun`, `aRootWithNoFormIHasNoFormIMasdar` |
  | the made-up form has a maṣdar | `aTypeOnItsEngineGivesTheMadeUpRootsNoun`, `aTypeOnTheCorpusHasNounsOnlyInItsRootsOwnForms`, `aRootWithNoFormIHasNoFormIMasdar`, `theMadeUpForm…` |
  | fix round: the `precondition` in `root(_:asIfInForm:)` deleted | `aMadeUpEntryStopsOnAFormTheRootIsUsedIn`: `.failure → .exitCode(0)` |
  | fix round: the stop's message changed | `aMadeUpEntryStopsOnAFormTheRootIsUsedIn`, on the error output |

**Not checked:** the six builder entries and makers are signatures on the page, not code, so nothing calls them yet.
Mithāl and nāqiṣ are compared with the JS only in the forms their roots are used in, until their engines are on. The
fixture is read from the source tree, so `DerivedNounAsIfInFormTests` runs under `swift test` on the Mac, where the
package tests run, and not from an app bundle. The stop's exit test runs only there too: the iOS simulator has no exit
tests. A changed made-up noun for a type still on the corpus (the checker's break 20b) fails only the generator's
`--check`, until R4 and R6 put mithāl and nāqiṣ on their engines.

## Checker found

*By the checker: first pass at `8a7015b`, recheck after fix round 1 at `3d2d84c`. The checker changed no code.
Everything below is reported, not fixed.*

`git status --short` was empty before the first break of each pass and empty after the last. Every break was put back
by copying the file saved before it, and checked with `git status`.

### Final state of each finding

Nothing is open. The one medium finding is fixed, and so are the six low ones.

| # | finding | severity | final state |
|---|---|---|---|
| 1 | the stop in `ConjugationService.root(_:asIfInForm:)` is not pinned (break 14) | **medium**: a missing test | **fixed**: `aMadeUpEntryStopsOnAFormTheRootIsUsedIn`, an exit test inside `#if os(macOS)`. Break 14 now fails it. |
| 2 | the made-up form's `gloss: ""` is the stand-in checklist 1 forbids, with no `ACCEPTED TRADE-OFF:` | low | **fixed**: an `ACCEPTED TRADE-OFF:` at the line, and a row under *Choices to veto* that says why the root stays internal |
| 3 | the page's account of the 664 in decision 6(b) is wrong | low, the page only | **fixed**: the page now says 507 + 157, which is right. My first-pass split was wrong (see below). Decision 7 now says five roots. |
| 4 | `ChoiceRule.category` is read only by its own test | low, for the owner | **fixed**: dropped. The card names it under *Needs the owner* and *Choices to veto*, so you can veto it. |
| 5 | `wrongOptionCount` holds a range, not a count | low, a name | **fixed**: `wrongOptionRange`. The old name is gone from the code, the tests and the page. |
| 6 | a lafīf engine (R7) would fail two tests here; *Leaves for later* names only R4 and R6 | low | **fixed**: `FUTURE FIX, lafīf engine` above `aTypeWithNoEngineHasNoNoun`, and an R7 line under *Leaves for later* |
| 7 | `Root.init` and `RootForm.init` now have a caller their docs don't list, and the card doesn't say so | low | **fixed**: under *Needs the owner* and *Leaves for later*, for the merge, since those files aren't the unit's |

**Finding 3: the writer's numbers are right and mine were not.** On the first pass I put every ism mafʿūl in a form
the root has into "no object", whether or not that form took one. This time a new script tagged each of the 664 with
every reason that fits it. 504 are an own form that takes no object, and 3 more are that and also Form VIII with an
assimilating fāʾ. 151 are only the assimilating fāʾ (58 ism fāʿil, 58 maṣdar, 35 ism mafʿūl), and 6 are ءخذ's Form
VIII. So 504 + 3 = 507 and 151 + 6 = 157, as the page now says. The four I had in the wrong place are ism mafʿūl in
Form VIII of دعو and ءخذ. Both roots have their own Form VIII, and it takes an object. They have no noun only because
the JS writes none there. Decision 7, root by root: شرك 10, حمر 3, صلو 2, لبي 3, أدي 5, وصي 0, وري 0. That is 23 from
five roots, as the page now says. The writer wrote a reply to this finding inside *Checker found*. The brief leaves
that heading to the checker, so I folded the reply into this note.

### Round 1 breaks: each one at a time, each put back

I re-made the two breaks that no Swift test caught, then made four new ones next to the fixes.

| # | break | caught by |
|---|---|---|
| 14, again | the `precondition` in `root(_:asIfInForm:)` deleted | `aMadeUpEntryStopsOnAFormTheRootIsUsedIn`: `.failure → .exitCode(0)` |
| 20b, again | fixture: وجب III ism fāʿil مُوَاجِب → مُوَاجَب (a made-up form, a type on the corpus) | **no Swift test**: 372 pass. `--check` says STALE. *Not checked* names it, with the reason: mithāl is compared with the JS only in its roots' own forms until R4 is on. |
| N1 | the made-up form's gloss `""` → `"made up"` | `theMadeUpFormTakesAnObjectAndHasNoBabNoMasdarAndNoMeaning`, on `iii.gloss == ""` |
| N2 | the stop narrowed to own forms that take an object: `root.forms[form]?.isTransitive != true` | `aMadeUpEntryStopsOnAFormTheRootIsUsedIn`. خرج's Form I takes no object, so the narrowed stop lets it through. |
| N3 | `ChoiceRule.derivedKind` picks `.many` | `everyChoiceKindTakesOnePick`, on the row-by-row line that replaced the loop |
| N4 | fixture: a lafīf noun, وصي II ism fāʿil `null` → مُوَصٍّ | `aTypeWithNoEngineHasNoNoun`, on the check against the file. `--check` says STALE too. |

The stop's test pins one root, خرج, and one form. That is as much as the pool skeleton's exit test pins, and it is
enough for a stop that only gets reached once `derivedNoun`'s guard has already let the call through.

### Round 1 gates, re-run at `3d2d84c`

- SarfCore: **372 tests in 76 suites pass**, with the base's one known issue. No `warning:` lines. The exit test runs
  and passes.
- SarfQuiz: **181 tests in 31 suites pass**, with the base's one known issue in `FixtureTests`. No `warning:` lines.
- App tests with `agent-app-test.sh`, on the agents' simulator: **437 tests in 63 suites pass, `TEST SUCCEEDED`**.
  No `warning:` lines in the log.
- `smoke.mjs`: **502 passed, 0 failed**. `export-content.mjs --check`, `dump-meanings.mjs --check` and
  `dump-derived-nouns-as-if-in-form.mjs --check`: **up to date** (4,482 nouns; 3,638 words, 2,152 made up; 844 nulls).
- `unit-files.sh <worktree> 7266046`: the same eight files, all new. No `wiring:` commit. The fix-round diff
  (`0619893..3d2d84c`) touches only the unit's own six files. Nothing under `web-prototype/js/` or `ios/Awzan`
  changed, so no parity snapshot is due.
- The page's file lengths (41 and 47 lines) match the files.

**Checklist on the fix-round diff.** 1, 22: the empty gloss is an `ACCEPTED TRADE-OFF:` at its line and a row on the
card. 11: both code files are under 50 lines. 16: `wrongOptionRange` says what it holds. 18, 19: `Used by:` on
`root(_:asIfInForm:)` now names its tests, and `ChoiceRule`'s doc names its rows. 20: the new comments carry no plan
references or history. `ChoiceRule`'s `CHOICE:` line says why a row has no category, which is the choice itself. 23:
`FUTURE FIX, lafīf engine` is in the test and under *Leaves for later*. 24: the exit test is Swift Testing, in the
test's own file. 25: every break is caught, or named under *Not checked*. 27, 28: staged by name, only the unit's
files.

### First pass: findings

**1. Medium: the stop is not pinned.** If the `precondition` in `root(_:asIfInForm:)` is deleted, all 371 SarfCore
tests still pass (break 14). Its only caller checks first, so nothing reaches it today. But it is a stop, and the pool
skeleton pinned its stop with an exit test inside `#if os(macOS)` (`QuestionRuleTests.aParseRuleStopsWhenItsCategoryIsRead`).
This one can be pinned the same way: the closure loads خرج itself and asks for Form I, which خرج is used in. Without
the test, a later edit could make the made-up path overwrite a root's own form, and nothing would say so.

**2. Low: `gloss: ""`.** Checklist 1 says no `""`. `RootForm.gloss` is not optional, so the made-up form must carry
something, and nothing reads it: the page's section d says so. But the made-up `Root` is internal to all of SarfCore,
not private to this file, so a later caller inside SarfCore could hand it to something that does read the gloss. The
line has an inline comment, not an `ACCEPTED TRADE-OFF:` comment (checklist 22), and the card's choices don't name it.
Either name it as a trade-off, or keep the made-up root `fileprivate` and pin its facts through `derivedNoun` alone.

**3. Low, the page only: decision 6(b)'s 664.** I re-measured with my own script. The totals hold: 1,082 = 418 + 664.
But the page says all 664 are "forms the root uses without an object for an ism mafʿūl". Only 511 are. The other 153
are Form VIII with an assimilating fāʾ (120 ism fāʿil or maṣdar, 33 ism mafʿūl), where the JS has no noun and the
ف ع ل pattern has one. The decision still stands. One clause is wrong. Smaller: decision 7 says the seven rootless-Form-I
roots "can ask 23" questions. They do, but only five ask any: وصي and وري are lafīf and have no nouns. (The 511 +
153 split here was mine, and it was wrong. The final-state note above has the right one.)

**4. Low, for the owner: `ChoiceRule.category` has no reader.** Section d traces it to question 19, "one tap or a
Check, and how many wrong options?". The other two fields answer that. Each builder reads its rule by name
(`ChoiceRule.fromMeaning`), and there is no `all` list or lookup by category, so only `eachRuleIsForItsOwnKind` reads
it. The brief says a field nobody asks for does not exist. Either drop it, or name the consumer that will look a rule
up by category (dispatch or the Quiz model, if either will).

**5. Low, a name: `wrongOptionCount: ClosedRange<Int>`.** The field is a range: the fewest a kind can be asked with,
and the most it shows. Its doc says so, but the name says one number. `ChoiceRule.derivedKind.wrongOptionCount ==
2...2` reads oddly. A name like `wrongOptionRange` would say what it holds.

**6. Low: R7.** If lafīf ever gets an engine, `aTypeWithNoEngineHasNoNoun` fails on `#expect(!unbuilt.isEmpty)`,
and `aTypeOnItsEngineGivesTheMadeUpRootsNoun` compares the new engine's nouns with the file's nulls, because the JS
has no lafīf engine to dump. *Leaves for later* names R4 and R6 but not R7.

**7. Low: two docs outside the unit.** `Root.init(radicals:verbType:forms:)` and `RootForm.init(bab:…)` say they are
for "the reference root, test roots". The made-up root is a third caller. The unit may only create files, so it
couldn't fix them. It should be under *Needs the owner* or *Leaves for later*. It is under neither.

### First pass: 22 breaks, one at a time, each put back

20 fail a Swift test. One (20b) fails only the generator's `--check`, as *Not checked* already says. One (14) fails
nothing: finding 1.

| # | break | caught by |
|---|---|---|
| 1 | fixture: نصر II ism fāʿil مُنَصِّر → مُنَصَّر | `aTypeOnItsEngineGivesTheMadeUpRootsNoun` |
| 2 | fixture: وجب I ism fāʿil, its own form on the corpus, changed | `aTypeOnTheCorpusHasNounsOnlyInItsRootsOwnForms` |
| 3 | generator: the made-up form takes no object | `dump-derived-nouns-as-if-in-form.mjs --check`: STALE |
| 4 | `ChoiceRule.derivedPick` needs one wrong option, not two | `theDerivedKindsWrongOptionCounts` |
| 5 | `ChoiceRule.derivedForm`'s category is `.derivedKind` | `eachRuleIsForItsOwnKind` |
| 6 | `ChoiceRule.fromMeaning` picks `.many` | `everyChoiceKindTakesOnePick`, `aRuleIsItsKindItsPickAndItsWrongOptionCount` |
| 7 | `ChoiceRule.derivedKind` shows up to three wrong | `theDerivedKindsWrongOptionCounts` (two expectations) |
| 8 | the field `wrongOptionCount` renamed | the tests stop building |
| 9 | `ChoiceRule.fromMeaning` shows up to four wrong | `theFormAndMeaningKindsWrongOptionCounts`, `aRuleIsItsKind…` |
| 10 | the made-up root is routed as sālim | `aTypeWithNoEngineHasNoNoun` (236), `aTypeOnTheCorpus…` (725), `aTypeOnItsEngine…` |
| 11 | the made-up root loses the root's own forms | `theMadeUpFormTakesAnObjectAndHasNoBabNoMasdarAndNoMeaning` only |
| 12 | the made-up path always asks the ism fāʿil | `aRootWithNoFormIHasNoFormIMasdar`, `aFormTheRootIsNotUsedIn…`, `aTypeOnItsEngine…` |
| 13 | the made-up path always asks Form II | `aFormTheRootIsNotUsedIn…`, `aRootWithNoFormI…`, `aTypeOnTheCorpus…` (508), `aTypeOnItsEngine…` |
| 14 | the `precondition` in `root(_:asIfInForm:)` deleted | **nothing**: 371 pass (finding 1) |
| 15 | the made-up form takes no object | `theMadeUpForm…`, `aRootWithNoFormI…`, `aTypeOnItsEngine…`, `aFormTheRootIsNotUsedIn…` |
| 16 | the made-up form has a maṣdar | `theMadeUpForm…`, `aTypeOnItsEngine…`, `aRootWithNoFormI…`, `aTypeOnTheCorpus…` |
| 17 | a form the root is used in gives nil | `aFormTheRootIsUsedInGivesItsOwnNoun`, `aTypeOnItsEngine…`, `aTypeOnTheCorpus…` (598) |
| 18 | fixture key `rootsHash` renamed | five tests: `DecodingError.keyNotFound` |
| 19 | fixture: the last root's line dropped | `theFileHasEveryRootEveryAskedFormAndEveryNounType` |
| 20b | fixture: وجب III ism fāʿil, a made-up form on the corpus, changed | **no Swift test**; `--check`: STALE. Declared under *Not checked*; closes when R4 is on |
| 21 | the `derivedKind` rule dropped | the tests stop building |
| 22 | fixture: خرج's type `salim` → `sound` | `theFileHasEveryRootEveryAskedFormAndEveryNounType` |

Break 11 is caught by one test only, the facts test, because no noun reads another form. That is enough.

### First pass: gates, re-run at `8a7015b`

- SarfCore: **371 tests in 76 suites pass**, with the base's one known issue. No `warning:` lines.
- SarfQuiz: **182 tests in 31 suites pass**, with the base's one known issue in `FixtureTests`. No `warning:` lines.
- App tests with `agent-app-test.sh`, on the agents' simulator: **437 tests in 63 suites, `TEST SUCCEEDED`**.
- `smoke.mjs`: **502 passed, 0 failed**. `export-content.mjs --check`, `dump-meanings.mjs --check` and
  `dump-derived-nouns-as-if-in-form.mjs --check`: **up to date** (4,482 nouns; 3,638 words, 2,152 made up; 844 nulls).
- `unit-files.sh <worktree> 7266046` lists eight files, all new: the card's seven and the card. No `wiring:` commit.
  Nothing under `web-prototype/js/` or `ios/Awzan` changed, so no parity snapshot is due.
- The derived retry's signature in section e builds as written, with `derivedPickQuestion(about:in:using:)` passed by
  name (scratch, Swift 6.3.3, `-swift-version 6`).

### First pass: the page's numbers, re-measured

With my own scripts in scratch, not the writer's: 1,486 which-form questions; 11,888 forms weighed; 277 lost with the
root's own forms only (18.6%); 23 questions from roots with no Form I, Form I a different noun in 14, none below two
without it; 2,604 made-up nouns. The generator with the bāb set to nothing, `au`, `ai`, `ia`, `ii`, `uu`, or a
nonsense id writes the same file, so no made-up noun reads the bāb. Decision 8's counts I re-ran with the writer's
`readings-measure.mjs`: the same, and they add up to 54,566.

### First pass: checked against the brief, the spec and the JS

- **The brief's list.** Every section a–f is there. All four consumers are covered, and all four named decisions,
  with the derived-noun function and its JS-matched tests. Two files sit outside the named folders, the generator and
  the fixture. The card names both under *Needs the owner*. `Package.swift` is untouched; decision 16's reason holds,
  since `TestResources.resource(_:)` reads `Bundle.module` through `@testable import SarfCore`.
- **The JS.** `derivedNoun(_:asIfInForm:type:)` matches `derived.js:102–113` and `conjugation-service.js:283–297`
  in effect. It adds one form where the JS fills all of them, and gives no bāb where the JS gives `au`. The fixture
  proves no noun changes. `ChoiceRule`'s rows match `derived.js:51–52`, `:82`, `:113–114` and `from-meaning.js:42`,
  `:78`. Section d's table matches each JS builder's prompt, options and feedback. Decisions 13 and 14 depart from the
  JS on purpose and say so.
- **The spec.** `ChoiceRule` matches `questions.md:85–91` and `02-quiz.md:109`. Decision 8 follows `02-quiz.md:207–210`,
  and the Q&A skeleton left the collapses to this unit (its decision 2), so ledger D6 isn't reopened. The plan's
  property tests (`IOS_PORT_PLAN.md:395–406`) are owed by S4.5 and S3.2 between them.
- **The skeletons it builds on.** Every name in sections b and e exists in the approved Swift or the pool skeleton's
  signatures: `singleCorrect(_:among:using:)`, `WordPool.conjugation`, `pool.candidates`, `DrawnWord.wordSpec`,
  `WordPosition.derivedNoun(type:)`, `ParseAxisRule.row(for:in:using:)`, `Relevance(of:)`, `MeaningService`'s three
  functions, `ConjugationService.citation`. Section e's file ownership gives no two Wave 3 units the same file.
- **The card.** Its numbers match my runs. Its files match the script. Its own breaks are real: I repeated two of
  them (15, 16), with the same tests failing.

**Checklist, item by item.** 1: finding 2. 2: no bāb is guessed; `isTransitive: true` is a `CHOICE:`, and only
compared, never shown. 3: the function is on `ConjugationService`. 4, 5: hold; the fixture's types are granular. 6: no
authored data touched. 7, 8, 10: `ChoiceRule` is four rows; no helper wraps a lookup. 9: n/a. 11: one type per file;
both code files under 50 lines. 12: no display text in SarfCore; `ChoiceRule` imports nothing. 13, 15: n/a. 14: a new
function, matched to the JS by the fixture. 16: findings 4 and 5. 17: no raw values or `Codable` keys in shipped code;
the fixture's keys are pinned by its decode (break 18). 18, 19: every file has its line and every doc its `Used by:`;
the test's `RootLine` has no `Used by:`, a nit. 20: no JS or plan references in the sources; the tests cite `derived.js`
lines for expected values, which is allowed. 21: holds. 22: three `CHOICE:`s and one `ACCEPTED TRADE-OFF:`, all on the
card; finding 2 is the gap. 23: the `FUTURE FIX, mabnī reading` is owed by S4.5 and on the card. 24: Swift Testing,
one file per thing. 25: finding 1. 26: the fixture is a test fixture with a generator and a `--check`, like the corpus,
not a parity dump. 27, 28: files staged by name; no shared file touched. 29: tests run where the brief says. 30: the
fixture changes only through its generator. 31: n/a. 32: n/a, no engine.

## Wiring

None.

## Leaves for later

- **S4.2–4.5:** the six entries, the six makers, `parseReadings` and the derived retry in section e, each unit in its
  own files, with the property tests listed under it.
- **S4.4:** decision 7, if you choose to refuse Form I: one condition in `derivedFormQuestion(about:in:using:)`.
- **S4.5:** adds `FUTURE FIX, mabnī reading` in `parseReadings`: a mabnī muḍāriʿ is read through its drawn chart's
  particle, so يَنْصُرْنَ from the manṣūb chart reads "they (f, 3+) will not help" with no لَنْ on the card. The JS does
  the same.
- **The quiz-run skeleton:** dispatch's `switch` calls the six entries; after a parse nil, the run probes the draw one
  requirement short and calls the entry again with fewer rows (decision 9).
- **R4, R6:** once on, their roots join the engine comparison here; nothing to change in this unit's files.
- **R7:** `FUTURE FIX, lafīf engine` in `DerivedNounAsIfInFormTests`. The JS has no lafīf engine, so the fixture
  holds only nulls for lafīf. Once lafīf has an engine in the JS and in Swift, regenerate the fixture and delete
  `aTypeWithNoEngineHasNoNoun`. A Swift lafīf engine on before that fails both it and
  `aTypeOnItsEngineGivesTheMadeUpRootsNoun`.
- **At merge:** `Root.init(radicals:verbType:forms:)` and `RootForm.init(bab:…)` name the made-up root among their
  callers (*Needs the owner*).
- **The plan's Wave 3 line** that S4.4 edits `WordPool.swift` no longer holds under this shape.
