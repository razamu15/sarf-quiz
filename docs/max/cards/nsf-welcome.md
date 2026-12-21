# nsf-welcome: the simplest example

Branch `u/nsf-welcome`, cut from `nsf` at beb1f6e0. The welcome's example is كَتَبُوا, asked as tense, gender, person
and number, with feminine picked beside it. The three steps' layout and animation are unchanged.

## What was built

| File | What |
|---|---|
| `SarfQuiz/Glossary/GenderPickExample.swift` (new) | كَتَبُوا: its place in the chart, its gender, person and number, the gender picked, `factKeys`, and the two words |
| `SarfQuiz/Glossary/IntroductionExample.swift` | keeps يَكْتُبُونَ only as the data SarfTips reads; its two unused functions are gone |
| `Awzan/Features/Welcome/WelcomeExample.swift` | built from `GenderPickExample`; each pill is the parse card's own chip label |
| `AppModel+Welcome.swift`, `WelcomeWording.swift` | `makeWelcomeModel()` uses `.katabu`; the new line under step 2 |
| `WelcomeModel.swift`, `WelcomeStep.swift`, `WelcomeStepView.swift` | doc comments only |

## Every sentence worded

| Where it shows | The words |
|---|---|
| Under step 2 | Pick its tense, gender, person and number. |

Read from the glossary and the engine, not typed: `past` · `masculine` · `3rd` · `plural`; You picked `feminine`
مُؤَنَّث كَتَبْنَ; It is `masculine` مُذَكَّر كَتَبُوا. More's subtitle, *What a drill asks, in three steps*, still fits and is
unchanged.

## Choices made

| Chose | Passed over | Where |
|---|---|---|
| A new type for the gender pick, `GenderPickExample` | Reshaping `IntroductionExample` itself. SarfTips' `irabTip(root:)` and its test read its iʿrāb fields, so that breaks a package outside this unit | `GenderPickExample.swift` |
| The old example kept, cut to its data, with a FUTURE FIX comment | Deleting it with the tip function | `IntroductionExample.swift` |
| The step's app layout: the word stands bare | The mock-up's box round the word, since the brief keeps the layout | `WelcomeStepView.swift`, unchanged |
| Voice is not among the facts, as in the mock-up | A fifth pill, maʿrūf | `GenderPickExample.factKeys` |

## Needs the owner

1. `IntroductionExample+IrabTip.swift` in SarfTips is used by no screen, only by a test in `TipLookupTests`. Remove it,
   the test and `IntroductionExample` together?

## Outside this unit, not edited

- **At the largest text size a gender label breaks mid-word** in step 3's columns ("feminin" / "e", "masculi" / "ne"):
  see `ax5-steps-light.png`. It is the known FUTURE FIX *a label at the largest text* in
  `DesignSystem/Components/WhySideBySide.swift`, which names "manṣū" / "b"; the Quiz screen's Explain card draws the
  same component.
- Doc comments that name `IntroductionExample` where `GenderPickExample` is now meant: `PickedWord.swift`,
  `PickedWord+Picking.swift`, `PickedWordPair.swift` (SarfQuiz Models).
- `product-spec/screens/07-welcome.md` (the word, the pills, the line, the acceptance list) and D-93's quoted line in
  `DECISIONS.md` still describe the old example.

## Tests run

| Command | Result |
|---|---|
| `swift test --package-path ios/Packages/SarfQuiz --filter GenderPickExampleTests` | 3 tests passed |
| `swift test --package-path ios/Packages/SarfTips --filter TipLookupTests` | 5 tests passed |
| `agent-app-test.sh` with WelcomeModelTests, WelcomeWordingTests, WelcomeIntroPhaseTests, WelcomeVisitTests | 17 tests in 4 suites passed |

`IntroductionExampleTests` became `GenderPickExampleTests`: it checks the facts and the word pair against a real parse
card that asks the doer as gender, person and number.

## Screenshots, in `nsf-welcome-shots/`

- `welcome-light.png`, `welcome-dark.png`: the app settled on its last beat. The four pills fit on one line.
- `welcome-ax5-light.png`: the app at the largest text, the top of the screen.
- `ax5-steps-light.png`, `ax5-steps-dark.png`: the three steps whole at the largest text, drawn off screen by a scratch
  test that is not committed, since the scripts can't scroll. The pills wrap onto three lines, none broken.

`agent-screen-shot.sh` holds the welcome back, so the app shots came from a scratch script that takes the same lock on
the same simulator, waits 14 s, and sets the appearance and text size as launch arguments, so nothing is saved.

## Not checked

- VoiceOver; the intro's movement (its code is unchanged); smaller phones; the whole app and SarfQuiz suites.
