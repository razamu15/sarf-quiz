# Starting point

> **Job:** find out where the student is in ṣarf and what they have covered, so every other screen offers and asks only that.
> **Presented as:** a full screen over the tabs, with the tabs hidden from VoiceOver while it is up. Two steps: the level question, then the list. **Design:** ❌ none in the design system. Built from the page the owner approved on 2026-12-21 (`.lavish/new-student-flow/`), with Midād's parts.
> **Its other half:** adding one topic later, in [`09-not-covered-yet.md`](09-not-covered-yet.md).

<table>
<tr>
<td align="center"><img src="../../docs/max/cards/nsf-onboarding-shots/level-picked-light.png" width="180"><br><sub>the level question</sub></td>
<td align="center"><img src="../../docs/max/cards/nsf-onboarding-shots/list-beginner-light.png" width="180"><br><sub>beginner's list</sub></td>
<td align="center"><img src="../../docs/max/cards/nsf-onboarding-shots/list-intermediate-light.png" width="180"><br><sub>intermediate's list</sub></td>
<td align="center"><img src="../../docs/max/cards/nsf-onboarding-shots/list-advanced-light.png" width="180"><br><sub>advanced's list</sub></td>
</tr>
</table>

These are pictures of the built screens, not mock-ups. They were taken before the first launch's *Back* was added.

🔒 **D-141** There are no lesson-based levels and nothing is locked. The app keeps one list of what the student has covered. They add each topic when they have been taught it.

---

## Step 1 · Where are you in ṣarf?

| # | Element | What it is |
|---|---|---|
| 1 | **Wordmark** | As Home draws it. |
| 2 | **Title** | `Where are you in ṣarf?` |
| 3 | **Three cards** | One is picked at a time. Each has a name, one Arabic word and one sentence. |
| 4 | **Line over the button** | `You can change this later.` |
| 5 | **Continue** | Primary, pinned to the foot. Off until a card is picked. Nothing is picked at first. |

🔒 **D-143** The words on the cards:

| Card | Word | Sentence |
|---|---|---|
| **Beginner** | كَتَبَ | I’m new to ṣarf, or still learning my first verb tables. |
| **Intermediate** | يُنْصَرُ | I know the past and present tables, and I’m working through the rest. |
| **Advanced** | اِسْتَفْعَلَ | I know the tables. I want to practise weak verbs and the mazīd fīhi forms. |

🔒 **D-142** The answer only picks what the list starts with. After it, no screen names a level, and every screen goes by what is ticked.

| Starting point | Tables | Verbs | Forms |
|---|---|---|---|
| Beginner | the past | the common verbs | I |
| Intermediate | the past, the present, manṣūb and majzūm | sound, doubled | I |
| Advanced | all seven | every kind | I to VIII, and X |

## Step 2 · What have you covered?

The title, the line `You’re only asked what is picked here.`, the rows, and **Start** pinned to the foot. The list is already filled in, so the student can press Start without touching it.

**The rows depend on the level** (🔒 D-144, D-145, D-146):

| | Beginner | Intermediate | Advanced |
|---|---|---|---|
| **Charts** | Two big cards, **The past** (ticked) and **The present**, each with its first three words | Four rows. **The past** and **The present** (*with iʿrāb*) say *Included* and can't be unticked. **The command** and **The passive** can be ticked | The same four rows, all ticked, folded to *Past · Present · Command · Passive* behind **Customize** |
| **Kinds of verb** | A **Verbs** card holding one pill, **Common verbs** كَتَبَ نَصَرَ خَرَجَ. Nothing to choose | Sound and Doubled ticked, Weak not | All ticked, open |
| **Forms** | Not shown | One row, **Forms** *Form I*, that opens the grid in place | The grid of nine, two to a line, all ticked, open |
| **All tick** | none | none | one on each section |
| **Folding** | none | only Forms | every section |
| **At the foot** | the link **I’ve covered more** | none | none |

- **The passive is one row.** It covers the past passive and the present passive.
- **There is no row for derived nouns.** The list never changes whether they are covered (Q-38).
- 🔒 **D-147** **Weak is one row** for assimilated, hollow and defective verbs. Practice still picks each on its own.
- 🔒 **D-148** The four chart rows are for this list only. Home, Practice's closed line and the sheet count the seven tables in [§ The seven tables](#the-seven-tables).
- **I’ve covered more** swaps the beginner's list for the intermediate one, filled with the intermediate starting point.
- **All** ticks every row of its section, or unticks them when all are ticked.
- **A folded section** shows one line naming what is ticked in it, or *None picked*.
- **Start is off while a quiz could ask nothing.** A line over it says what to tick: *Pick at least one chart.*, *Pick at least one kind of verb.* or *Pick at least one form.*
- **Back** goes from the list to the level question (Q-36).

**Start** saves the list and lands on Home at its root.

## Opened from the app

The same list opens over any tab from three places: More's **What you’ve covered**, Home's **Covering everything**, and **See the whole list** on the [Not covered yet](09-not-covered-yet.md) sheet.

It always has the advanced shape, filled with what is covered now. These things differ from the first time:

| Part | Behaviour |
|---|---|
| Button | **Done**. It saves the changes and leaves the student on the screen they came from. |
| Link at the foot | **Choose a different starting point** opens the level question. From there a new list ends in **Start**, which replaces what was saved. **Back** returns to the list with its ticks kept. |
| A row covered in part | Unticked, with a small line saying which part: *marfūʿ only*, *manṣūb and majzūm only*, *past only*, *present only*, *Hollow only*. A tap covers the rest. |
| A student on the common verbs | A first row, **Common verbs**, says *Included*. Ticking a kind of verb replaces it. Unticking that kind again brings it back while Form I is the only form. |

## When it shows

| Launch | What shows |
|---|---|
| Fresh install | The [welcome](07-welcome.md), then its Start leads here, then Home |
| The welcome was left before, and nothing is saved here (someone updating) | The level question, at launch |
| Something is saved | Neither. Home, as before |
| A debug launch that opens a given tab or quiz | Neither, and nothing is saved |

If the app is closed before Start, nothing was saved and the question shows again at the next launch. The Practice tour waits until neither this screen nor the welcome is up.

## The seven tables

One table is one thing a teacher teaches. These are the seven, in the order the app offers them (Q-37). Every example is كتب.

| # | Name | Term | First words | What it adds to a quiz |
|---|---|---|---|---|
| 1 | The past | māḍī مَاضٍ | كَتَبَ كَتَبَا كَتَبُوا | māḍī, maʿrūf |
| 2 | The present | muḍāriʿ مُضَارِع | يَكْتُبُ يَكْتُبَانِ يَكْتُبُونَ | muḍāriʿ, maʿrūf, marfūʿ |
| 3 | Manṣūb and majzūm | مَنْصُوب وَمَجْزُوم | يَكْتُبَ يَكْتُبْ يَكْتُبُوا | muḍāriʿ, maʿrūf, manṣūb and majzūm |
| 4 | The command | amr أَمْر | the first three of its chart, from اُكْتُبْ | amr |
| 5 | The past passive | māḍī majhūl مَاضٍ مَجْهُول | the first three of its chart, from كُتِبَ | māḍī, majhūl |
| 6 | The present passive | muḍāriʿ majhūl مُضَارِع مَجْهُول | the first three of its chart, from يُكْتَبُ | muḍāriʿ, majhūl, marfūʿ |
| 7 | Derived nouns | mushtaqqāt المُشْتَقَّات | كَاتِب مَكْتُوب كِتَابَة | the *Derived nouns* kind of question |

## The common verbs

A beginner is asked a short set of 22 sound verbs in Form I, so the same words come back often. Each is shown with its meaning, as every verb is.

كَتَبَ · نَصَرَ · ضَرَبَ · فَتَحَ · سَمِعَ · عَلِمَ · جَلَسَ · خَرَجَ · شَرِبَ · دَرَسَ · نَظَرَ · جَمَعَ · كَسَرَ · عَمِلَ · غَفَرَ · حَكَمَ · ذَهَبَ · دَخَلَ · فَهِمَ · حَفِظَ · رَجَعَ · لَعِبَ

- 🔒 **D-150** The mark is on each verb's own record in the lexicon.
- The set is Form I only. Adding a kind of verb or a form moves the student to all sound verbs (Q-31).

## What is remembered

Two facts, stored on the device beside the settings but not among them, and not in history. *Delete my history* leaves them alone.

| Fact | Holds | When there is none |
|---|---|---|
| What is covered | the tables, the verbs (the common ones, or a set of kinds) and the forms | The student was never asked. Every screen shows what it shows without this feature. It never means "everything" |
| The level picked | beginner, intermediate or advanced | never asked. No screen reads it back to the student |

Verbs are stored as engine types (`ajwaf_waw`), as a plan's are (D-33). Something saved that can't be read counts as never asked, so the student is asked again.

## Wording

| Where | The words |
|---|---|
| Level question | Where are you in ṣarf? · You can change this later. · Continue |
| List | What have you covered? · You’re only asked what is picked here. · Start · Done · Back |
| Its sections | Verbs · Charts · Kinds of verb · Forms · Common verbs · Included · All · Customize |
| Its links | I’ve covered more · Choose a different starting point |
| Start held back | Pick at least one chart. · Pick at least one kind of verb. · Pick at least one form. |

The names of the tables, kinds of verb and levels are the glossary's. The sentences not on the approved page are drafts (Q-44).

## Acceptance

- [ ] A fresh install goes welcome, level question, list, Home. A second launch opens on Home.
- [ ] Someone updating sees the level question once at launch.
- [ ] Continue is off until a card is picked; nothing is picked at first.
- [ ] Each level's list opens filled with its starting point, and Start works without a tap on any row.
- [ ] On the intermediate list The past and The present can't be unticked.
- [ ] *The passive* covers both passive tables, and *The present* covers manṣūb and majzūm too.
- [ ] Start and Done are off, with a line saying what to tick, when no table, no kind of verb or no form is covered. With derived nouns covered, unticking every chart leaves them on.
- [ ] Back on a first launch returns from the list to the level question.
- [ ] Done stays on the screen the list was opened from, and that screen follows the change.
- [ ] After Start, the words *Beginner*, *Intermediate* and *Advanced* appear nowhere but on the level question.
- [ ] VoiceOver cannot reach the tabs while this screen is up.
