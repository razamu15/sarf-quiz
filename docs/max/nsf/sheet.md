# Unit `sheet`: adding a topic

Worktree `/Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-nsf-sheet`, branch `u/nsf-sheet`.
Read `docs/max/NSF_BRIEF.md` first, then look at `docs/max/nsf/mocks/y5500.png`. The model and the design-system
parts are already in your worktree; the addendum at the foot of this brief gives their exact signatures.
`Awzan/Features/Coverage/NotCoveredYetSheet.swift` is a stub with its final initialiser. Fill it in; do not change
the initialiser, because Home and Practice are being written against it at the same time.

## The sheet

Opened from a closed line on Practice (`.verbs` or `.tables`) and from Home's "Add ›" (`.tables`).

```
Not covered yet · tables
Add one when you’ve been taught it. It joins your quizzes straight away.

┌ The present   muḍāriʿ مُضَارِع                 [ Add ] ┐
│ يَكْتُبُ   يَكْتُبَانِ   يَكْتُبُونَ                      │
└────────────────────────────────────────────────────┘
⋯  5 more tables                        Tap to see them ›
See the whole list
```

- It shows **one** thing first: the next not-covered table in `CoveredTable`'s order, as a `TopicCard` with its
  first three words and Add. Under it, a row "N more tables" that unfolds the rest in place, each a `TopicCard`
  with Add. With one table left there is no such row. With none left the sheet says so in one line.
- **Add** covers the topic through `CoverageStore` at once. The card leaves the list and the next one takes its
  place; the sheet stays open so several can be added. Nothing has to be passed or unlocked.
- **`.verbs`** follows the same pattern, in this order: on common verbs, first "All sound verbs"; then each kind of
  verb that is playable and not covered, by its group (Doubled, Assimilated, Hollow, Defective, …) with three of
  its verbs as the words; then each offered form not covered, with its pattern (II فَعَّلَ). The title reads
  "Not covered yet · verbs".
- **See the whole list** calls `seeWholeList` after closing the sheet.
- The model decides what the sheet lists: a function from the coverage, the topic and the playable types to the
  cards in order, tested without a view. Adding goes through the coverage's own mutators, which already handle
  leaving the common set.
- The example words come from `CoverageExamples` for tables. For a kind of verb, take three verbs of that kind
  from the lexicon by its order; a kind with fewer shows fewer. Say on your card where they come from.

The order of the tables is the order of `CoveredTable`'s cases. It has not been checked against a syllabus; list it
on your card under *Needs the owner*.

## Tests and proof

What the sheet lists for the beginner and intermediate starting points on both topics, the list after each Add,
the last table, nothing left, and leaving the common set by adding a kind or a form. Screenshots: the tables sheet
for a beginner (folded, unfolded), the verbs sheet for a beginner and an intermediate, nothing left, light and
dark, and one at the largest text size. Your own preview or gallery entry is the way to draw it before Practice
and Home present it.

## Done when

The sheet lists the right topics in order for any coverage, Add saves and moves on, and your suites pass.
