# Home

> **Job:** answer *"what do I do now?"* in one glance. One card starts a drill or a mix of what the student has covered, two rows lead on, and a third row appears once there is something to review.
> **Tab:** Home · **Design:** `guide/06-home-results.md`, components *HomeScreen · DrillCard · Quote*. *(The design's StatStrip no longer belongs to Home: D-83.)*

<table>
<tr>
<td align="center"><img src="../../design/midad/screenshots/01-home.png" width="235"><br><sub><b>01</b> · Paper</sub></td>
<td align="center"><img src="../../design/midad/screenshots/15-home-night.png" width="235"><br><sub><b>15</b> · Night</sub></td>
</tr>
</table>

**These screenshots show Home as it was before 2026-12-06.** The screen was changed that day after user testing (D-83):
the stat strip and the hero drill card are gone, and a Quick practice card with a switch and three one-line rows take their place.
The text below is right, not the pixels. The quotation and the tab bar are as drawn.

**The Quick practice card depends on what the student has covered** (2026-12-21, [below](#the-card-by-what-is-covered)). Everything else on Home is the same for everyone.

---

## Anatomy, top to bottom

| # | Element | What it is |
|---|---|---|
| 1 | **Wordmark** | The app's wordmark. Its name, as a screen reader says it, is in `AppWording.name`. |
| 2 | **One sentence** | `The best way to learn ṣarf`, in the reading style (serif italic). Always shown. |
| 3 | **Quick practice** *(card)* | For a student who has covered everything, or was never asked; the others are [below](#the-card-by-what-is-covered). Title **Quick practice** · the line `Pick a set of verbs, then press Start.` · a three-way switch **Sound · Weak · Mazīd**, each segment 56pt tall with its Arabic (سَالِم · مُعْتَلّ · مَزِيد فِيه) under the English · full-width primary **Start**. No word count, no question-type pill. |
| 4 | **Three doors, as rows** | One line each, with an icon: **Build your own quiz** (Practice tab) · **Look up a verb** (Tables tab) · **See my weak spots** (Stats). The last is shown only under the conditions below. |
| 5 | **Quote** | Arabic in Naskh 26px, translation in the serif italic, source small. **Typography, not a card** — no box, no coloured edge, no tap target. |
| 6 | **Tab bar** | System `TabView`; Home selected. |

The sections below the wordmark and sentence (the card, the rows, the quote) are `space6` (24pt) apart; the wordmark and sentence keep `space4`.

There is no streak, week count, accuracy or Weakest question on Home any more. They belong to Stats (D-83).

## The card, by what is covered

What "covered" means, and the seven tables, are in [`08-starting-point.md`](08-starting-point.md).

<table>
<tr>
<td align="center"><img src="../../docs/max/cards/nsf-home-shots/home-beginner-light.png" width="200"><br><sub>one table</sub></td>
<td align="center"><img src="../../docs/max/cards/nsf-home-shots/home-intermediate-light.png" width="200"><br><sub>several tables</sub></td>
<td align="center"><img src="../../docs/max/cards/nsf-home-shots/home-advanced-light.png" width="200"><br><sub>everything</sub></td>
</tr>
</table>

| Covered | The line under the title | In the card | Under Start |
|---|---|---|---|
| Never asked | Pick a set of verbs, then press Start. | the switch of three drills | nothing |
| Everything | the same | the same | **Covering everything ›** opens the [whole list](08-starting-point.md#opened-from-the-app) |
| One table | The table you’ve covered. | the table's name and its first three words | **1 of 7 tables covered · Add ›** opens the [sheet](09-not-covered-yet.md) on tables |
| Several tables | A mix of what you’ve covered. | the tables' names, with no words, then one line naming the verbs | **3 of 7 tables covered · Add ›** opens the sheet on tables |
| Every table, but not every verb or form | A mix of what you’ve covered. | as several tables | **7 of 7 tables covered · Add verbs ›** opens the sheet on verbs |
| Derived nouns and no other table | A mix of what you’ve covered. | no table named | as one table. Start is off (see *Behaviour*) |

- **Start gives one mix** of everything covered: five words, *Break down the word*, drawn from the covered tables, verbs and forms (Q-35). It is saved as `coveredMix` and called **What you’ve covered** in Results and History.
- **Derived nouns are counted and not asked.** They sit in no chart, so the card does not name them. The count under Start includes them.
- **The line naming the verbs** reads *Common verbs.*, *Sound and doubled verbs.* or *Sound, doubled and weak verbs.* Weak verbs covered in part are named by kind: *Sound and hollow verbs.* Forms beyond Form I follow: *Forms I and II.*, *Every form.* The one-table card has no such line.
- **A beginner's quiz** asks the past of a common verb, so its card asks Gender, Person and Number (D-105).

## The three drills

A student who has covered everything, or was never asked, has these.

The switch on the Quick practice card picks one of three drills. Home drills are **always quiz type "Break down the word"** (D-14, renamed by D-79 and D-82) — writing and derived nouns are a deliberate choice in Practice.
All three are one `Plan` with `tenses: [māḍī, muḍāriʿ]` and `moods: [marfūʿ]`. Sound verbs and Weak verbs deal `voices: [maʿrūf]`; **Mazīd fīhi deals both voices**, so its cards have a Voice row (D-94).

| Drill | Switch, drawn · spoken | Verb types | Forms |
|---|---|---|---|
| **Sound verbs** (سَالِم) | `Sound` over سَالِم · Sound verbs | sālim, muḍāʿaf | I |
| **Weak verbs** (مُعْتَلّ) | `Weak` over مُعْتَلّ · Weak verbs | ajwaf, nāqiṣ, mithāl | I |
| **Mazīd fīhi** (مَزِيد فِيه, the derived forms II–X, shuffled) | `Mazīd` over مَزِيد فِيه · Mazīd fīhi | every playable type | II–X |

- The card prints **no description** of the drill and no count; the switch's word and its Arabic are all it says (D-83). The glossary's full name is what a screen reader says.
- Verb types are stored as **engine types** (`ajwaf_waw`, `ajwaf_ya`); the group names above are expanded once, at the point a user's choice becomes a plan (D-33).
  Carrying a group name into plan data once silently killed this very drill.
- A preset intersects with the playable verb types, so a flagged-off type (mahmūz, lafīf) contributes nothing instead of emptying the plan.

🔒 **D-80** **A drill is five words and five parse cards.** One word is one question now, so the *bundle* — the first three
live per-word kinds applied to one word, `forWord()`, `QUESTIONS_PER_WORD`, the `Word i of N` tag — **dissolves**, and with it
the wrinkle that a word supporting only two kinds contributed two. Words never repeat within a drill. The QuizBar reads `2 of 5`.

The workload is roughly unchanged: five words × ~4 axes, against the old five words × three questions.

The one piece of the old bundle that **survives**, because it was never about bundling: about half the drawn words are flipped
to the majhūl, **and only when both voices exist**, so the choice of chart never gives the Voice row away. Under D-74 that is no
longer a drill trick but the general rule — *an axis that is live must be askable of every word drawn.*

🔒 **D-83** Home is **three doors**, not a hero drill, a list and a strip: one card to start now, one row to build a quiz, one to look a verb up, and a third to review once there is history.
The old hero card and its Start-list were *one hero drill and a quiet list* (D-47, now superseded) so that the first screen was not three Start buttons; the card with a switch keeps that, with one Start.

## What left Home

The stat strip is **gone from Home** (D-83). The day streak, the week's count, the accuracy and the Weakest question row (with the ≈20-answer floor, D-48) were all queries over stored answers (D-55); the queries stay and are listed in [`reference/history-and-stats.md`](../reference/history-and-stats.md) for Stats to use.
Nothing on Home is a number any more, so *"No drills yet"* is no longer a Home state, and neither is Q-08's accuracy question (it moves with the number to Stats).
The quotation is the only thing on Home that does not lead anywhere.

## The rows

| Row | Icon | Leads to | Shown |
|---|---|---|---|
| **Build your own quiz** | `slider.horizontal.3` | the Practice tab, as a tap on the tab bar finds it | always |
| **Look up a verb** | `tablecells` | the Tables tab, as a tap on the tab bar finds it | always |
| **See my weak spots** | `chart.bar` | the Stats page (the Stats and History page opened on Stats), **pushed over Home** (the Home tab stays selected; Back returns to Home) | only when the page itself is offered **and** at least one answer is saved |

- 🔒 **D-91** *The Stats page is on for everyone*, so the weak spots row shows as soon as one answer is saved. The row still follows the page's own gate (the developer lever `detailedStats`, on in every build): with the lever off the row and the page go together.
- A count of saved answers that could not be read shows no row. Home cannot say there is anything to see; More's row still opens the page.
- One-line rows keep the 64pt minimum. At the first accessibility size the switch stops growing (so words stay whole) and the row icon stops growing at the largest standard size.

## Behaviour

- **Start** → build the session from the drill the switch is on, or the mix of what is covered, and present the quiz cover. There is no drill-detail screen.
- **The switch's starting drill** 🔒 D-83: the drill the **latest drill session** played; **Sound verbs** if no drill has been played, and also if the last drill could not be read. Because the card says nothing about the last drill, the unread case is shown as the no-drill case.
  The switch moves **only when a new drill was played**: a student's pick survives leaving Home and coming back, and a drill played since moves it. *(This settles Q-05, which asked what the hero was when the last session was not a preset: the switch follows the last **drill**, and a custom, endless or replayed session does not move it, and neither does a mix of what is covered.)*
- **Start when the drill cannot start:** Start is off with one line under it, **`None of this drill's verbs can be drawn yet.`** (no verb type of the drill is playable) or **`This drill could not make a question.`**
  On the card for what is covered the lines are **`Quick practice asks verb tables. Add one to start.`** (only derived nouns are covered), **`None of the verbs you’ve covered can be drawn yet.`** and **`What you’ve covered could not make a question.`**
- **The card follows a change at once:** a topic added from its sheet, or a change made on the whole list.
- **Quote:** one of 14 in `quotes.json`, picked at random each time Home is shown, its kind named (Qurʾān · Ḥadīth · Athar · Said by). Bundled, so it cannot fail to load.
  ⚠️ Every reference must be **verified against a primary source before release** — the file says so itself.
- **The first launch** shows the [welcome screen](07-welcome.md) over Home once (D-84), then the [level question and the list](08-starting-point.md). The list's Start lands on Home at its root.

## States

| State | Shows |
|---|---|
| First run, no history | Wordmark, sentence, Quick practice for what was just covered (the three drills, on **Sound**, for an advanced student), rows *Build your own quiz* and *Look up a verb*, quote. |
| History | The same, plus *See my weak spots* (D-91). |
| History, the Stats page turned off on the debug page | As the first run; the row is absent. |
| A drill cannot build questions | Must never happen in v1. **Guard:** a startup test that every shipped preset yields ≥1 question — the Weak-verbs drill was silently dead for weeks because it "failed safe". If it ever fails: Start is off, one line saying why. |

## Data

**Reads:** what the student has covered; `DRILL_PRESETS`; the latest drill session's preset; whether any answer is stored; whether the Stats page is offered; `quotes.json`.
**Writes:** nothing itself; the sheet it opens saves a topic added. **Starts:** a `QuizRun` (mode = preset id, or `coveredMix`).

## Acceptance

- [ ] Exactly one primary button on screen; the other doors are one-line rows.
- [ ] Fresh install, advanced: the switch is on **Sound**, two rows show, and no number or percentage appears anywhere.
- [ ] Beginner: the card shows *The past* with كَتَبَ كَتَبَا كَتَبُوا and *1 of 7 tables covered · Add*, and Start asks only past words of common verbs.
- [ ] Intermediate: the card names three tables and says *Sound and doubled verbs.*
- [ ] Never asked: the card is the three drills with no line under Start.
- [ ] The switch starts on the last drill played, keeps a student's pick across a tab switch, and moves when a new drill is played.
- [ ] *See my weak spots* is absent with no answers saved, and absent when the Stats page is not offered.
- [ ] Each row lands where the table says; *See my weak spots* pushes Stats over Home and Back returns to Home.
- [ ] Each of the three drills produces ≥1 question against the shipped lexicon (automated).
- [ ] A drill is **exactly 5 questions**, one per word; no `Word i of N` tag appears anywhere.
- [ ] The switch reads `Sound · Weak · Mazīd`, each with its Arabic under it, and a screen reader reads *Sound verbs*, *Weak verbs*, *Mazīd fīhi*.
- [ ] At the largest accessibility size the switch's words stay whole and the rows wrap by word.
- [ ] Night renders with `midad-night` tokens; no hard-coded colours.
- [ ] Every Arabic string wrapped in an isolate.
