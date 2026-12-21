# Unit `onboarding`: the level question, the list, and when they show

Worktree `/Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-nsf-onboarding`, branch `u/nsf-onboarding`.
Read `docs/max/NSF_BRIEF.md` first, then look at `docs/max/nsf/mocks/y1100.png` and `y2200.png`. The model
(`Coverage`, `CoverageStore`, `StudentLevel`) and the design-system parts (`LevelCard`, `TopicCard`, `TickRow`,
`TickSection`, `ExampleWordsRow`) are already in your worktree; the addendum at the foot of this brief gives their
exact signatures. Call them; do not redefine them.

## The two screens (`Awzan/Features/StartingPoint/`)

**Where are you in ṣarf?** The wordmark, the title, three `LevelCard`s, "You can change this later.", Continue.

| Level | Word | Sentence |
|---|---|---|
| Beginner | كَتَبَ | I’m new to ṣarf, or still learning my first verb tables. |
| Intermediate | يُنْصَرُ | I know the past and present tables, and I’m working through the rest. |
| Advanced | اِسْتَفْعَلَ | I know the tables. I want to practise weak verbs and the mazīd fīhi forms. |

Nothing is picked at first, and Continue is off until one is. The three Arabic words are made by the conjugation
service or taken from the glossary where one of them is a pattern, not typed in.

**What have you covered?** Title, the line "You’re only asked what is picked here.", a list shaped by the level,
filled from `Coverage.startingPoint(for:)`, and Start. The student can press Start without touching it.

- **Beginner:** two `TopicCard`s with ticks, The past (ticked) and The present, each with its first three words;
  a Verbs card holding one pill, Common verbs, with three of them; a link "I’ve covered more", which shows the
  intermediate list filled with the intermediate starting point.
- **Intermediate:** a Charts `TickSection` with four rows: The past (Included, fixed), The present "with iʿrāb"
  (Included, fixed), The command, The passive. A Kinds of verb section: Sound ✓, Doubled ✓, Weak ○ (and Hamzated
  only if it is playable). A navigation row "Forms · Form I ›" that unfolds the forms grid in place.
- **Advanced:** the same three sections, everything ticked. Each heading has an All tick. Charts is folded to its
  summary line with "Customize ›" in the heading; Kinds of verb and Forms fold by a chevron. Forms is the two-column
  grid, I فَعَلَ to X اِسْتَفْعَلَ.

The Charts rows are a shorter list than the seven tables, on this screen only: "The present with iʿrāb" covers
`present` and `mansubAndMajzum`; "The passive" covers `passivePast` and `passivePresent`. `derivedNouns` has no row
here and keeps whatever the starting point gave it. Write this fold out as a table in this feature's own file.

Start is off, with a line saying what to tick, while nothing would be asked (no table, no verb, or no form).
Start saves through `CoverageStore` and lands on Home at its root.

## When they show

- First launch: the welcome, then its Start leads here instead of Home (`AppModel.leaveWelcome`). Level question,
  Continue, the list, Start, Home.
- A launch where the welcome was already left but no coverage is saved (someone updating): the level question shows
  at launch.
- `AppModel.holdGuidesBack()` (tests, screenshot launches) holds these back too, saving nothing.
- `AppModel.openCoverageList()` (More's row, Home's line, the sheet's link) opens the list as `.fromApp`: the
  advanced shape, filled with what is covered now, its button reading Done, and a link at the foot back to the
  level question ("Choose a different starting point").
- `RootView`: an overlay like the welcome's, the tabs hidden from VoiceOver under it, and the Practice tour waits
  until neither is up.
- More: a row "What you’ve covered" in the study section, and the debug page's forget-the-guides row also forgets
  the coverage, so the question shows again.

Model the visit explicitly (`CoverageVisit`, and the step the screen is on), the way `WelcomeVisit` and
`WelcomeModel` do; `CoverageVisit.atLaunch(…)` is the one place that decides.

## Tests and proof

The visit at launch for each case above; the list's rows to coverage and back for each level, including the two
folded rows and the fixed ones; Start off with nothing to ask; Done from `.fromApp` keeping what was not shown.
Screenshots: the level question (nothing picked, one picked), each of the three lists, the advanced list with a
section folded, light and dark, and the beginner list at the largest text size.

## Done when

A fresh install goes welcome → question → list → Home with the coverage saved, a second launch goes straight to
Home, More's row reopens the list, and your suites pass.
