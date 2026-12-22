# Unit `welcome`: the simplest example

Worktree `/Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-nsf-welcome`, branch `u/nsf-welcome`.
Read `docs/max/NSF_BRIEF.md` first, and look at `docs/max/nsf/mocks/y1.png`.

## What changes

The welcome screen's three steps keep their layout and animation. Only the example changes, so a student who knows
one table can follow it:

| Step | Today | Now |
|---|---|---|
| 1 Read an Arabic verb | يَكْتُبُونَ | كَتَبُوا |
| 2 Break it down | "Pick its tense, iʿrāb and pronoun." · present · marfūʿ · they (m, 3+) | "Pick its tense, gender, person and number." · past · masculine · 3rd · plural |
| 3 Learn from every mistake | You picked manṣūb يَكْتُبُوا / It is marfūʿ يَكْتُبُونَ | You picked feminine كَتَبْنَ / It is masculine كَتَبُوا |

The word is كتب, Form I, past maʿrūf, they (m, 3+). The wrong pick is on the Gender row: feminine, which makes
كَتَبْنَ. Only the gender differs between the two words.

## How

- `SarfQuiz/Glossary/IntroductionExample.swift` is built around an iʿrāb pick. Reshape it around the pick the new
  example makes, a gender picked on the doer's split rows. Find how the parse card asks the doer as gender, person
  and number (`DoerQuestionStyle`, `DoerFacts`, `OptionKey`, `PickedWord.picking`) and make the pair of words the
  way the Explain card makes it for such a pick, not by hand.
- The fact labels are the chips' own labels from the glossary (past, masculine, 3rd, plural), in the order the
  parse card asks them. No label is typed into the welcome's files.
- `WelcomeExample`, `AppModel.makeWelcomeModel()`, `WelcomeWording.breakItDownLine`, More's "How it works" subtitle
  if it no longer fits, and every doc comment that names the old word.
- Remove the old example if nothing else uses it. If the tips or anything else reads it, keep it and say where.
- Do not touch `leaveWelcome`; another unit changes where Start leads.

## Tests and proof

Update `IntroductionExampleTests`, `WelcomeModelTests`, `WelcomeWordingTests` and any other test that pins the old
word. Screenshot the welcome screen settled on its last beat, light and dark, and at the largest text size; the
four fact pills must fit or wrap cleanly.

## Done when

The welcome shows كَتَبُوا with the four pills and the feminine and masculine pair, your suites pass, and the card
lists every sentence worded.
