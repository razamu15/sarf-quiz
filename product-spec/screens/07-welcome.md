# Welcome

> **Job:** on the first launch, show in three steps what a drill asks, so the first question is not a surprise. Shown once; reopened from More.
> **Presented as:** a full screen over the tabs, with the tabs hidden from VoiceOver while it is up. **Design:** ❌ none in the design system. Built from the owner's answer in the user-testing review (D-84).
> **Its other half:** the callouts on a first question, in [`02-quiz.md`](02-quiz.md) § *Callouts on a first question*.

**No design-system screenshot exists for this screen.** The built screen is in `docs/max/cards/ut-welcome-shots/` (`welcome-light.png`, `welcome-dark.png`, and `welcome-ax5-*.png` at the largest text size). Where a picture and this text disagree, this text is right.

---

## Anatomy, top to bottom

| # | Element | What it is |
|---|---|---|
| 1 | **Wordmark** | The app's wordmark, as Home draws it. |
| 2 | **Title** | `The easiest way to learn ṣarf` (the sentence Home shows under its wordmark), in the app's screen-title style. |
| 3 | **Three steps** | A numbered list, below. |
| 4 | **Start my first drill** | Primary. |
| 5 | **Look around first** | Quiet. |

The screen is a scroll view at least as tall as the screen, so the two buttons sit at the bottom, and at the largest accessibility sizes everything scrolls.

## The three steps

Each step has a numbered circle (28pt, scaling with the headline; a screen reader says *Step 1*, *Step 2*, *Step 3*) and one example, the word **يَكْتُبُونَ** (root كتب, Form I, present, marfūʿ, they, masculine, three or more).

| Step | Heading | Shows |
|---|---|---|
| 1 | **You see a word** | يَكْتُبُونَ |
| 2 | **You say what it is** | three read-only pills: `present` · `marfūʿ` · `they (m, 3+)` |
| 3 | **You see why** | in a box with the lightbulb: *The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it.* and the pair يَكْتُبُونَ · لَنْ يَكْتُبُوا |

The word, the pills' labels and the tip are **read from the glossary and from the quiz's own tip**, not typed again here; a test checks that the parse card's own lookup gives the same tip. The pill label `they (m, 3+)` is the glossary's own label for the doer.

## The buttons

| Button | Does |
|---|---|
| **Start my first drill** | Opens the **Sound verbs** drill exactly as Home's Quick practice *Start* does. When that drill cannot start, the button is off and Home's own reason for that drill shows under it. |
| **Look around first** | Closes the welcome onto Home. |

Both save how the welcome was left, and both land on **Home at its root**, including when the welcome was opened from More (*How it works* does not return to More).

## When it shows 🔒 D-84

- **On the first launch**, once. It shows when it was never left.
- Someone updating from an older build has nothing saved for it, so they see it once too.
- **From More → About → *How it works*** at any time.
- A debug launch that opens a given tab or quiz holds the welcome (and the callouts) back for that launch and saves nothing; a developer switch, `AWZAN_GUIDES=show`, shows them again.

## What is remembered

Two facts, stored beside the settings but **not among them** (no screen offers them as a choice), and not in history:

| Fact | Values | Nil means |
|---|---|---|
| How the welcome was left | `startedFirstDrill` · `lookedAroundFirst` | never left, so it shows |
| How each quiz type's callouts ended | `finished` · `skipped` | not yet seen, so they show |

A stored value that is none of these reads as never seen. Only the debug row *Show the guides again* in More forgets them.

## Wording

| Where | The words |
|---|---|
| Title | The easiest way to learn ṣarf |
| Buttons | Start my first drill · Look around first |
| Steps | You see a word · You say what it is · You see why |
| More row | **How it works** — *What a drill asks, in three steps* |

## Acceptance

- [ ] A fresh install shows the welcome before Home; a second launch does not.
- [ ] *Start my first drill* opens a Sound-verbs quiz with the first callout up; *Look around first* lands on Home.
- [ ] Both buttons land on Home at its root, from the first launch and from More.
- [ ] With no `guides.welcome` saved (an older build), the welcome shows once.
- [ ] *How it works* in More reopens the welcome; the debug row *Show the guides again* makes it show at the next launch.
- [ ] At the largest accessibility size the buttons are reachable by scrolling and no word breaks mid-word.
- [ ] VoiceOver cannot reach the tabs while the welcome is up.
