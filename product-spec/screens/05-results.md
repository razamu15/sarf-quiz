# Results

> **Job:** show how the round went at a glance and which row to work on, send you back to the words you got wrong — what you said against what it is, and why — and then get you straight into the next round.
> **Presented as:** the last page **inside the quiz cover** (no tab bar). **Design:** `guide/06-home-results.md`, component *ResultsScreen*; the layout is direction A of `.lavish/user-testing-5/` §7 (D-123).

<table>
<tr>
<td align="center"><img src="../../design/midad/screenshots/14-results.png" width="260"><br><sub><b>14</b> · Paper, the layout before D-123 (no newer screenshot in the design system)</sub></td>
<td valign="top">

**Top to bottom**

1. 🔒 **D-117** **A quit run's line** — *You stopped after 3 of 5.* in a tinted band at the top. An endless quiz never has it.
2. **The head** — a **score ring** with the fraction in it, `2 / 5`, beside the **title** (*Done*, or *Stopped* for a quit run), the **setup that produced it** (`Custom setup · Break down the word`) and the streak line (*Added to your streak — one day.*). 🔒 **D-77** the fraction counts **words**, and a word counts only if every row was right. At the largest text sizes the ring sits above the title.
3. **By question** — one row per question row: label · a bar · `3/5`.
4. **Three to look at again** — one **short card per miss**.
5. **Same setup again** *(primary)* · **Done** *(secondary)*, pinned under the scroll.

</td>
</tr>
</table>

🔒 **D-123** **The score leads.** A ring and a bar per row show how the round went and which row to work on; the misses follow as short cards, and each mistake opens in full when tapped. This reverses D-49 (misses lead, no ring). No percentage and no confetti; the ring's arc is the right-answer green over the empty track.

The page scrolls under a ground strip behind the status bar, so text never runs into the clock.

---

## The miss card

A card per wrong answer, in the order asked. It is short: the word, its reading, and one line per mistake.

| Part | Content |
|---|---|
| **The word** | Arabic, large, at left — for *Write the word*, the **correct** word, the differing cluster marked. |
| **Its reading** | serif italic, at right — 🔒 **D-136** **the verb's own meaning**, once: `“to be taken far away”`, not one reading per pronoun. A meaning question shows the reading it asked; a derived noun its own reading. |
| **One line per mistake** | *Parse card:* **one line per row you missed**, and only those — `Form — you said` **Form II** `; it is` **Form I**`.` *Other choice questions:* one line, `You said` **command (amr)** `— it is` **past (māḍī)**`.` *Typed:* one line, `You wrote` your word **with the diverging cluster marked**. Each line ends in a chevron and **opens that mistake's pop-up**. |

- The diverging-cluster mark is **the same mark the quiz showed** (colour only, whole cluster).
- **"You said …" uses the option labels** ("command (amr)"), never value keys. A multi-answer question lists what you picked and what was expected, joined with "and".
- The card prints **no tip** and has **no table link**: both are in the pop-up.
- 🔒 **D-77** A card counts as **one miss** however many of its rows went wrong — the heading counts cards, and the card lists its own failed rows.

## The mistake pop-up

Tapping a line opens **the quiz's Explain card** (D-85, D-106 to D-113) over Results, for that one mistake:

| Part | Content |
|---|---|
| **Title** | the row's name — `Pronoun`, `Form`; for a non-parse question its kind — `Pick the verb from its meaning`. |
| **What you said against what it is** | *Parse row:* exactly what the quiz's Explain card shows for that row — *You picked* beside *It is*, each with its word (or the half-right list, the made-up word, the line saying why there is none). *Other choice questions:* *You picked* and the right answer as chips, no words. *Typed:* *You wrote* beside *It is*, the two words with the differing cluster marked. |
| **The tip** | the row's tip from the same registry, lightbulb first. A row with no tip shows none; the pop-up still opens. |
| **See the full table** | on **every** mistake whose question has a chart (the quiz shows it only on the pronoun rows, D-113). Opens the chart the quiz's *Full table* opens, with the same line over it (D-107), the word outlined, stacked with the card; *Back to the mistake* returns. A derived-noun question has no chart and no button. |
| **Got it** | closes the pop-up. |

## By question

Accuracy by **axis** for a parse session, using the **labels**, not the rule ids. Row = `label` · a bar · `n/N`, **worst first**.
🔒 **D-78** This is the screen the per-axis history rows exist for: it is **unchanged by D-72** because `category` still means one
axis. It is also where the partial credit D-77 keeps out of the headline score lives — a 4-of-5 card shows here as four ✓ and one ✕.

`Pronoun ▬▭▭▭ 1/5` · `Form ▬▬▬▭ 3/5` · `Tense ▬▬▬▬ 5/5`

Labels are the registry's own (`Form`, `Tense`, `Iʿrāb`, `Voice`, `Pronoun`, `Pick the derivative`, `Which derivative it is`, `Which form it is from`, `Write the word`, `Pick the verb from its meaning`). **No `Bāb` row** — D-76.
A session has **one quiz type** (D-13), so the list is only that type's kinds.

## The streak line

`Added to your streak — five days.` Under the setup line, beside the ring. Read **after** the session is committed, so today counts. Singular for one. Not a badge, no flame.

## The buttons

| Button | Does |
|---|---|
| **Same setup again** | Same **plan**, **fresh draw** — new words, new questions. Endless stays endless. |
| ~~Drill these again~~ | **Not on Results** (D-50, changed 2026-12-09, user testing). A replay of the missed questions exactly as they were asked is still built (a run whose source is a fixed list of stored questions, saved with its own session mode), and no screen starts it. |
| **Done** | Closes the cover → the tab you started from. |

---

## Session accounting

- **Results appears ⇒ the session is committed** *before* any number is read back — so the streak and Home's stats already include it. (Answers were already persisted one by one; committing closes the session record.)
- Results is reachable only with **≥1 answer**; ending an endless run with none goes straight out.
- A session record carries `mode` (preset id · `custom` · `endless` · the replay mode), the **plan verbatim**, start/end times, and the answers. `mode` is what the *setup* label is built from.

> ❓ **Q-07 · Results — five small gaps.** (a) ~~Placement and copy of *Drill these again*~~ — closed 2026-12-09: the button is not on Results (D-50). (b) ~~**Where *See the table* goes.**~~ — closed by D-123: the mistake pop-up's *See the full table*, over Results. (c) The **setup label** for a non-preset session. (d) **Order** of *By question*. (e) A **perfect session**.
> **Spec assumes:** (a) no button; (b) the **same paradigm-grid peek** as the quiz, stacked with the pop-up; (c) **`Custom setup · <type>`** and **`Endless · <type>`**;
> (d) **worst first** — the row that tells you what to fix leads (the mock happens to show best first, and nothing in the guide specifies); (e) the *look again* section is simply **omitted**; score and breakdown lead.
> Also: the heading counts the misses — **list all of them**, not the first two.

## Data

**Reads:** the finished run's answers (each embeds its question) and how the run ended; the session's mode + plan; `basicSummary().streak`; the rule labels; the tip registry and the conjugation service, when a mistake is opened.
**Writes:** commits the session. **Starts:** a new run (same setup, or fixed list).

## Mock-up caveats

- **Screenshot 14 is the layout before D-123** (misses first, no ring, a vocabulary list). The layout built is direction A of `.lavish/user-testing-5/` §7.
- **The sample session in screenshot 14 mixes three quiz types** under a header that says *Break down the word*. D-13 forbids that; it is an artefact of the QuizFlow demo. A real session lists one type's kinds.
- There is **no night screenshot** of Results; use `midad-night` tokens as elsewhere.

## Acceptance

- [ ] The head is a score ring with the word fraction, the title (*Done*, or *Stopped* for a quit run), the setup and the streak line.
- [ ] A quit run shows *You stopped after N of M.* at the top; an endless run never does.
- [ ] *By question* is a bar and `n/N` per row, worst first, with labels, never ids (`Pronoun`, not `doer`).
- [ ] *By question* breaks a parse session down **per axis**, and its denominators add up to cards × live axes.
- [ ] Each miss card has the word, its reading and one line per mistake; a parse card lists **only the rows that went wrong**.
- [ ] Tapping a line opens that mistake in the Explain card: what you said against what it is, its tip, *See the full table* when it has a chart, *Got it*.
- [ ] A typed miss shows the diverging cluster marked, matching the quiz.
- [ ] Nothing scrolls into the status bar.
- [ ] Results offers *Same setup again* and *Done*, and no *Drill these again* (D-50, changed 2026-12-09).
- [ ] *Same setup again* draws fresh questions from the same plan; for endless it re-enters endless.
- [ ] After Results, Home's streak/this-week already include the session.
- [ ] A session with no answers never reaches this screen.
- [ ] Every Arabic run is isolated in `You said … — it is …` sentences.
