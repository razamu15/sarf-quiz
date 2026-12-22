# Welcome

> **Job:** on the first launch, show in three steps what a drill asks, so the first question is not a surprise. Shown once; reopened from More.
> **Presented as:** a full screen over the tabs, with the tabs hidden from VoiceOver while it is up. **Design:** ❌ none in the design system. Built from the owner's answer in the user-testing review (D-84), and changed after the third round (D-93). Its example changed on 2026-12-21 (D-149).
> **What follows it:** on a first launch, the level question and the list in [`08-starting-point.md`](08-starting-point.md).
> **Its other half:** the callouts on a first question, in [`02-quiz.md`](02-quiz.md) § *Callouts on a first question*.

**No design-system screenshot exists for this screen.** The pictures in `docs/max/cards/nsf-welcome-shots/` show it as built. Those in `ut3-welcome-shots/` show the old example, with the tip box since removed; those in `ut-welcome-shots/` are the screen before D-93. Where a picture and this text disagree, this text is right.

---

## Anatomy, top to bottom

| # | Element | What it is |
|---|---|---|
| 1 | **Wordmark** | The app's wordmark, as Home draws it. |
| 2 | **Title** | `The best way to learn ṣarf` (the sentence Home shows under its wordmark), in the app's screen-title style. |
| 3 | **Three steps** | A numbered list, below. |
| 4 | **Start** | Primary. The one button. 🔒 D-93 |

**Start is pinned to the foot of the screen**, in reach at once. The wordmark, the title and the steps scroll above it when they do not fit, as they do not on the smaller phones and at the larger text sizes.

## The intro

The screen does not show everything at once. Each time it shows, it plays an intro, one beat at a time. 🔒 **D-140** The three steps keep their final places throughout, **32pt apart, the group a third of the way down the room between the title and Start**; each **rises up into its place and stays** as the next one joins it:

| Beat | What shows | Holds for |
|---|---|---|
| Logo | The wordmark alone, fading in, in the middle of the screen | 1.2 s |
| Tagline | The title fades in under it | 1.4 s |
| Step 1 | The wordmark and title move to the top; step 1 rises in under them | 2.5 s |
| Step 2 | Step 1 stays; step 2 rises into its place under it | 2.5 s |
| Step 3 | Steps 1 and 2 stay; step 3 rises into its place | stays |

- **Start is there from the first beat**, pinned as always, so someone who has seen the intro can leave at once.
- **A tap anywhere but Start** moves the intro to its next beat at once.
- **With Reduce Motion or VoiceOver on**, the screen shows all three steps at once, with no movement.
- When the steps don't fit, as at the largest text sizes, the page scrolls.
- The intro plays again each time the screen shows, from More too.

## The three steps

Each step has a numbered circle (28pt, scaling with the headline; a screen reader says *Step 1*, *Step 2*, *Step 3*) and one example, the word **كَتَبُوا**, "they wrote" (root كتب, Form I, past, masculine, 3rd person, plural). 🔒 **D-149** It is the simplest case in ṣarf, so a student who knows only the first table can follow it.

| Step | Heading | Line under it | Shows |
|---|---|---|---|
| 1 | **Read an Arabic verb** | none | كَتَبُوا |
| 2 | **Break it down** | *Pick its tense, gender, person and number.* | four read-only pills: `past` · `masculine` · `3rd` · `plural` |
| 3 | **Learn from every mistake** | *Compare side by side to see what’s wrong.* | the *Explain* card's two columns, **You picked** `feminine` مُؤَنَّث كَتَبْنَ beside **It is** `masculine` مُذَكَّر كَتَبُوا, the letters that differ coloured |

Step 3 is the same two columns the quiz's *Explain* card draws (D-85), from one shared component. Here the two words stand bare; on the quiz's card a manṣūb or majzūm word has لَنْ or لَمْ in front (D-112). **No tip box** sits under them any more: the owner found the screen a wall of text, and the columns already make the point.

The word, the pills' labels and the picked word are **read from the glossary and the engine**, not typed again here: the picked word is the one the engine makes for the picked gender, as the quiz makes it. The pills are the quiz's own chip labels. A beginner's first quiz asks the doer the same way, as gender, person and number (D-105).

## The button

**Start** closes the welcome and saves that it was left. A student who was never asked what they have covered goes on to the [level question](08-starting-point.md). Everyone else lands on **Home at its root**. It reads *Start* when the screen is reopened from More too (*How it works* does not return to More). The welcome starts no drill. 🔒 D-93

## When it shows 🔒 D-84

- **On the first launch**, once. It shows when it was never left.
- Someone updating from a build with no welcome has nothing saved for it, so they see it once too. Someone who left it before sees only the level question.
- **From More → About → *How it works*** at any time.
- A debug launch that opens a given tab or quiz holds the welcome (and the callouts) back for that launch and saves nothing; a developer switch, `AWZAN_GUIDES=show`, shows them again.

## What is remembered

Two facts, stored beside the settings but **not among them** (no screen offers them as a choice), and not in history:

| Fact | Values | Nil means |
|---|---|---|
| How the welcome was left | `started` (`startedFirstDrill` and `lookedAroundFirst`, saved before D-93, still read as left) | never left, so it shows |
| How each quiz type's callouts ended | `finished` · `skipped` | not yet seen, so they show |

A stored value that is none of these reads as never seen. Only the debug row *Show the guides again* in More forgets them.

What the student has covered is a separate fact, in [`08-starting-point.md`](08-starting-point.md#what-is-remembered).

## Wording

| Where | The words |
|---|---|
| Title | The best way to learn ṣarf |
| Button | Start |
| Steps | Read an Arabic verb · Break it down · Learn from every mistake |
| Lines under steps 2 and 3 | Pick its tense, gender, person and number. · Compare side by side to see what’s wrong. |
| More row | **How it works** — *What a drill asks, in three steps* |

## Acceptance

- [ ] A fresh install shows the welcome, then the level question, before Home; a second launch shows neither once a list was saved.
- [ ] *Start* leads to the level question on a first launch, lands on Home at its root from More, and starts no drill.
- [ ] Step 2 shows four pills, *past · masculine · 3rd · plural*.
- [ ] Step 3 shows the two columns with كَتَبْنَ and كَتَبُوا, and no tip box.
- [ ] The intro plays wordmark → title → step 1 → step 2 → step 3 → all three, about 10 s in all; a tap anywhere but Start moves it on; Start works from the first beat.
- [ ] With Reduce Motion or VoiceOver on, all three steps show at once.
- [ ] With no `guides.welcome` saved (an older build), the welcome shows once.
- [ ] *How it works* in More reopens the welcome; the debug row *Show the guides again* makes it show at the next launch.
- [ ] *Start* is on screen without scrolling at every text size; the steps scroll above it and no word breaks mid-word. *Known gap: at the largest accessibility size the gender labels in step 3 break mid-word, as the same columns do on the quiz's Explain card.*
- [ ] VoiceOver cannot reach the tabs while the welcome is up.
