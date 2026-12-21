# Unit `home`: Quick practice on what is covered

Worktree `/Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-nsf-home`, branch `u/nsf-home`.
Read `docs/max/NSF_BRIEF.md` first, then look at `docs/max/nsf/mocks/y3300.png`. The model and the design-system
parts are already in your worktree; the addendum at the foot of this brief gives their exact signatures.

## What Home shows, by coverage

Only the Quick practice card and one line under it change. The wordmark, the rows and the quotation stay.

| Coverage | The card | The line under it |
|---|---|---|
| `nil` (never asked) | today's card, unchanged | none |
| covers everything | today's card: Sound · Weak · Mazīd, "Pick a set of verbs, then press Start." | "Covering everything ›" opens the list (`app.openCoverageList()`) |
| one table the mix asks | "The table you’ve covered." · the table's name · its first three words · Start | "1 of 7 tables covered · Add ›" opens the sheet on tables |
| several | "A mix of what you’ve covered." · a pill per table the mix asks · a line naming the verbs ("Sound and doubled verbs.") · Start | "3 of 7 tables covered · Add ›" |

- Start plays `coverage.quickPracticePlan(playableTypes:)` as `.coveredMix`. Find its words off the main thread the
  way the three drills' walks are found, re-walk when the coverage or the playable types change, and give the same
  "can't start" reasons.
- The card names only the tables the mix asks. `derivedNouns` is covered but is not a parse card, so it is counted
  in "N of 7" and not named on the card. If the only covered table is `derivedNouns`, say what the card shows on
  your card and pick the least surprising thing.
- The verbs line is worded from the coverage: "Common verbs.", "Sound verbs.", "Sound and doubled verbs.",
  "Sound, doubled and weak verbs." Use the first list's folds from SarfQuiz so Home and the list name kinds the
  same way. Forms beyond Form I are named too ("Forms I and II.") when any is covered.
- Make the state explicit: an enum for which card Home shows, decided in one place in `HomeModel`, tested without
  drawing. The screen switches on it.
- Home reads the coverage again whenever it changes: after the list's Start or Done, and after the sheet's Add.
- The last-drill read and the switch only matter for today's card; leave them as they are.

## Tests and proof

The card for each row of the table above; the plan Start plays for the beginner and intermediate starting points;
"N of 7"; the verbs line for each wording; a re-walk after the coverage changes. Screenshots of Home for the
beginner, intermediate and advanced starting points and for `nil`, light and dark, and the beginner at the largest
text size. A debug launch switch that sets a starting point for a screenshot is yours to add if none exists; say
so in your final message, since two other units need the same thing.

## Done when

Home shows the right card for each coverage, Start plays a quiz on what is covered, both lines open what they
should, and your suites pass.
