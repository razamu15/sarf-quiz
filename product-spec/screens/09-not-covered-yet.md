# Not covered yet

> **Job:** when a teacher covers something new, let the student add it in one tap, from the place they need it.
> **Presented as:** a bottom sheet over Home or Practice, as tall as what it holds. **Design:** ❌ none in the design system. Built from the page the owner approved on 2026-12-21 (`.lavish/new-student-flow/`), with Midād's parts.
> **What "covered" means:** [`08-starting-point.md`](08-starting-point.md).

<table>
<tr>
<td align="center"><img src="../../docs/max/cards/nsf-sheet-shots/not-covered-tables.png" width="200"><br><sub>tables, for a beginner</sub></td>
<td align="center"><img src="../../docs/max/cards/nsf-sheet-shots/not-covered-verbs-unfolded.png" width="200"><br><sub>verbs, unfolded</sub></td>
<td align="center"><img src="../../docs/max/cards/nsf-sheet-shots/not-covered-nothing-left.png" width="200"><br><sub>nothing left</sub></td>
</tr>
</table>

These are pictures of the built sheet, not mock-ups.

---

## Where it opens from

| From | Opens on |
|---|---|
| Practice, *Which verbs*, the line **Not covered yet · more verbs, 8 forms** | verbs |
| Practice, *Which charts*, the line **Not covered yet · 6 tables** | tables |
| Home, **1 of 7 tables covered · Add** | tables |
| Home, **7 of 7 tables covered · Add verbs** | verbs |

A student who was never asked, or who has covered everything, has no way to it.

## Anatomy, top to bottom

| # | Element | What it is |
|---|---|---|
| 1 | **Title** and **Done** | `Not covered yet · tables` or `Not covered yet · verbs`. Done takes the sheet down. |
| 2 | **One line** | `Add one when you’ve been taught it. It joins your quizzes straight away.` |
| 3 | **The next topic** | 🔒 **D-152** One card with its name, its term, its words and **Add**. |
| 4 | **The rest** | One row that counts them: `5 more tables`, `4 more kinds of verb and 8 forms`. Under it, *Tap to see them*. A tap unfolds a card for each below the row, and another tap folds them. Not shown when nothing is left behind the first card. |
| 5 | **See the whole list** | Takes the sheet down, then opens the [list of what is covered](08-starting-point.md#opened-from-the-app). |

## What it offers, in order

| Topic | Order | Each card shows |
|---|---|---|
| **Tables** | the past, the present, manṣūb and majzūm, the command, the past passive, the present passive, derived nouns, less those covered | the table's first three words |
| **Verbs** | sound, doubled, assimilated, hollow, defective, then Forms II to VIII and X, less those covered | three verbs of the kind, or a form's pattern (فَعَّلَ) |

- For a student on the common verbs the first verbs card is **All sound verbs**, with three verbs that are not in the common set.
- Verbs here are the five kinds one by one. *Weak* as one row belongs to the list only (D-147).
- The order is a default nobody has checked against a syllabus (Q-37). It locks nothing: every topic is behind the row.

## Add

1. The topic is covered and saved at once. Nothing has to be passed first.
2. Home's card and Practice's cards follow. On Practice the new topic is **ticked**.
3. The sheet stays open and shows the next topic. Two quick taps add one topic.
4. Adding a kind of verb or a form moves a student off the common verbs to all sound verbs as well (Q-31).

**When nothing is left** the line reads *Nothing left to add. You’ve covered every table.* or *Nothing left to add. You’ve covered every kind of verb and every form.*, and there is no card.

There is no way to take a topic out here. That is the whole list's job.

## Acceptance

- [ ] A beginner's tables sheet shows *The present* with يَكْتُبُ يَكْتُبَانِ يَكْتُبُونَ, and *5 more tables*.
- [ ] Add covers the topic once, however fast it is tapped, and the next card takes its place.
- [ ] A table added from Practice is ticked on Practice's card when the sheet comes down.
- [ ] *See the whole list* opens the list once, after the sheet is down.
- [ ] With nothing left the sheet says so and has no Add.
- [ ] A screen reader hears *Added: The present* after an Add.
