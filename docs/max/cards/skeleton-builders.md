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
| `SarfQuiz/Builders/ChoiceRule.swift` | each choice kind's pick and wrong-option count | the four choice builders, their tests |
| `SarfCore/Conjugation/ConjugationService+AsIfInForm.swift` | a root's derived noun as if in a form; the made-up root | the which-form question (S4.4) |
| `SarfCore/Tests/Fixtures/derived-nouns-as-if-in-form.json` | the JS made-up root's 4,482 nouns, with the roots hash | `DerivedNounAsIfInFormTests` |
| `web-prototype/tools/dump-derived-nouns-as-if-in-form.mjs` | writes and `--check`s that file | a person, after a lexicon or engine change |
| `Tests/…/ChoiceRuleTests` (SarfQuiz) | every field by name; each row against the JS's counts | |
| `Tests/…/DerivedNounAsIfInFormTests` (SarfCore) | the file fits the lexicon; every engine type matches the JS; the corpus and lafīf cases; the made-up form's facts | |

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
| The which-form question asks a public SarfCore function; the made-up form takes an object and has no bāb and no maṣdar | a public init on `Root`; the ف ع ل pattern; only the root's own forms | yes — S4.4 | `ConjugationService+AsIfInForm.swift`, decision 6 |
| Form I is a wrong form for a root with no Form I, as the JS | refuse it, as `IOS_PORT_PLAN.md:447` | yes — S4.4 | decision 7 |
| A parse sheet lists every reading the card grades right, the drawn cell's first | the drawn cell's alone; the doer's collapse only | yes — S4.5 | decision 8 |
| Each entry finds its own word; after a parse nil the run probes the draw itself | the run or dispatch always draws, and hands the parse maker the word | yes — S4.5, S4.7 | decision 9 |
| The fixture sits outside SarfCore's test target and is read from the test's path | a bundled test resource (breaks SarfCore's `Bundle.module` in tests) | no | decision 16, `MadeUpRootNouns.load()` |
| Decisions 10–15 on the page: internal builders, names after categories, a derived question's `wordSpec`, the pick card's verb conjugated, an empty row list stops, case order before a pick | as each row says | yes — S4.2–4.5 | page §f |

## Proof

- `swift test --package-path <worktree>/ios/Packages/SarfCore`: **371 tests in 76 suites pass** (362 at the base; 9
  new), with the base's one known issue. No warnings.
- `swift test --package-path <worktree>/ios/Packages/SarfQuiz`: **182 tests in 31 suites pass** (176 at the base; 6
  new), with the base's one known issue in `FixtureTests`. No warnings.
- App tests, `ios/tools/agent-app-test.sh <worktree>` on the agents' simulator, at `7883574`: **437 tests in 63 suites
  pass**, `TEST SUCCEEDED`. The only warnings are the App Intents metadata tool's and the base's one in
  `ChartPickersSection.swift:43`.
- `node web-prototype/test/smoke.mjs`: **502 passed, 0 failed**. `export-content.mjs --check`: **up to date**.
  `dump-meanings.mjs --check`: **up to date**. `dump-derived-nouns-as-if-in-form.mjs --check`: **up to date**: 166
  roots × 9 forms × 3 noun types = 4,482; 3,638 words, 2,152 of them in a form the root isn't used in; 844 nulls.
- No JS file under `web-prototype/js/` changed, so no parity snapshot was needed.
- Files: `ios/tools/unit-files.sh <worktree> 7266046` lists the seven files above, all new. No `wiring:` commit.
- The page's numbers come from scratch runs of the JS in `$TMPDIR/sprint-skeleton-builders/`: `probe-measure.mjs`
  (no made-up noun depends on the bāb, 0 of 2,604), `derived-form-measure.mjs` (1,486 which-form questions, 277 lost
  with the root's own forms only, 0 of 626 verbs with no citation), `fake-vs-pattern.mjs` (the ف ع ل pattern differs on
  418 + 664 of 11,888), `form-i-missing.mjs` (seven roots, 23 questions, Form I offered in 14), `readings-measure.mjs`
  (the widest pool's readings per cell). `bundle-clash/` is the scratch package that shows a test target's resources
  hide its module's. `sig-check/` shows the derived retry's signature compiles with a maker passed by name.
- My own breaks, one at a time, each put back (the checker's gate 2 is separate):

  | break | caught by |
  |---|---|
  | the made-up form takes no object | `aTypeOnItsEngineGivesTheMadeUpRootsNoun`, `aFormTheRootIsNotUsedInGivesThePatternsNoun`, `aRootWithNoFormIHasNoFormIMasdar`, `theMadeUpForm…` |
  | the made-up form takes the bāb `au` | `theMadeUpFormTakesAnObjectAndHasNoBabNoMasdarAndNoMeaning` (no noun changes, as measured) |
  | a form the root isn't used in gives nil | `aTypeOnItsEngineGivesTheMadeUpRootsNoun`, `aFormTheRootIsNotUsedInGivesThePatternsNoun`, `aRootWithNoFormIHasNoFormIMasdar` |
  | the made-up form has a maṣdar | `aTypeOnItsEngineGivesTheMadeUpRootsNoun`, `aTypeOnTheCorpusHasNounsOnlyInItsRootsOwnForms`, `aRootWithNoFormIHasNoFormIMasdar`, `theMadeUpForm…` |

**Not checked:** the six builder entries and makers are signatures on the page, not code, so nothing calls them yet.
Mithāl and nāqiṣ are compared with the JS only in the forms their roots are used in, until their engines are on. The
fixture is read from the source tree, so `DerivedNounAsIfInFormTests` runs under `swift test` on the Mac, where the
package tests run, and not from an app bundle.

## Checker found

*Written by the checker, not the writer.*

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
- **The plan's Wave 3 line** that S4.4 edits `WordPool.swift` no longer holds under this shape.
