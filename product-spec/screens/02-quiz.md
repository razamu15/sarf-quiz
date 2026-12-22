# Quiz — the answer loop

> **Job:** put one word in front of you, take your answer, and tell you what you missed **without the word leaving the screen**.
> **Presented as:** a full-screen cover over the tabs — no tab bar. **Design:** `guide/03-quiz.md`, components
> *QuizBar · PromptCard · AnswerOption · AnswerSheet · ParadigmGrid · RootTiles · SignText*.
> **What each question kind asks, and how it is graded:** [`reference/questions.md`](../reference/questions.md).

**The three answer shapes, at rest and graded**

<table>
<tr>
<td align="center"><img src="../../design/midad/screenshots/02-quiz-parse.png" width="200"><br><sub><b>02</b> · <b>parse card</b>, at rest</sub></td>
<td align="center"><img src="../../design/midad/screenshots/03-quiz-parse-answered.png" width="200"><br><sub><b>03</b> · <b>parse card</b>, one row missed</sub></td>
<td align="center"><img src="../../design/midad/screenshots/04-quiz-peek-grid.png" width="200"><br><sub><b>04</b> · <i>Full table</i> peek</sub></td>
</tr>
<tr>
<td align="center"><img src="../../design/midad/screenshots/16-quiz-parse-night.png" width="200"><br><sub><b>16</b> · parse card, Night</sub></td>
<td align="center"><sub><b>ParseAxes</b><br>the seven row states —<br><a href="../../design/midad/previews/ParseAxes.html">open the preview</a></sub></td>
<td align="center"><img src="../../design/midad/screenshots/07-quiz-meaning-graded.png" width="200"><br><sub><b>07</b> · <i>Match the meaning</i>, correct</sub></td>
</tr>
<tr>
<td align="center"><img src="../../design/midad/screenshots/08-quiz-typed-diff.png" width="200"><br><sub><b>08</b> · typed answer, one ḥaraka off</sub></td>
<td></td>
<td></td>
</tr>
</table>

**Changed on 2026-12-21, after user testing** (D-153 to D-155): Check no longer moves a parse card's rows, the gold button opens the mistakes, and the opened sheet has a *Mistakes* and a *Details* tab. The screenshots here were drawn before it.

**Changed again on 2026-12-11, after the third round of user testing** (D-95, D-96, D-97): the answer sheet's head, its facts and the fourth callout. The built sheet is in `docs/max/cards/ut3-sheet-shots/`.

**Changed later on 2026-12-11, in the Explain card review** (D-106 to D-113): which readings a row counts as right, the missed row's button and its card, and the chart *Full table* opens.

**Changed on 2026-12-06, after user testing** (D-85, D-86, D-87). These screenshots were drawn before it. A missed row of the parse card now has an *Explain* button beside its ✕ (03, 16). The short sheet's note after a wrong answer is the line *Drag up to see why* (03, 08, 16). *Write the word*'s card shows a label and a labelled list of facts in place of pills, and its hint shows an example pair (08 is the graded state of that question).

---

## Entering and leaving

| From | Starts |
|---|---|
| Home Quick practice *Start* | a Home drill — **5 words, 5 parse cards** (D-80) |
| The welcome screen's *Start my first drill* | the same Sound-verbs drill Home's *Start* starts (D-84) |
| Practice *Start* | a session from the plan; fixed 5 / 10 / 20 or endless |
| Results *Same setup again* | the same plan, a fresh draw |
| ~~Results *Drill these again*~~ | the missed questions **verbatim**. The button left Results on 2026-12-09 (D-50); no screen starts this run |

Ends in **Results** (inside the same cover). ✕ or *Done* returns to the **tab you started from** (D-09). The quiz has no tab of its own.

---

## Anatomy (screenshot 02)

Top to bottom: **QuizBar** · **heading** · **PromptCard** · **hint** · **options** · **Quit** with the primary action beside it *(the primary only when needed)* (D94, D95).

### QuizBar — where you are, and the way out

- **✕** at left (SF `xmark`). **Progress** in the middle. **Count** at right.
- 🔒 **D-124** **Report a problem** — last in the bar, after the count (or after *End quiz*), a faint icon button (SF `exclamationmark.bubble`, `ink-faint`, a 44pt tap area), there before Check and after. VoiceOver says *Report a problem*. It opens the report form (the one from More) on the question on screen. **Before Check** the form sends the card and the quiz and says *Not answered yet*: a card that describes its word (*Match the meaning*, *Derived nouns*' pick, *Write the word*) is sent as the card has it, never with the word, which is the answer. **After Check** it also sends the verdict and what you gave beside what is right, as Results' miss cards say it (*Pronoun — you said she; it is you (m).*), one line per row on a parse card.
- Fixed-length sessions: **ticks grouped by word.** A Home drill is five words with two or three questions each, so it reads
  **"Word 2 of 5"**; a Practice run of ten is ten ticks, "3 of 10". Tick states: done · now · upcoming.
  🎨 **Ticks never encode right and wrong** — a bar that turns red mid-quiz teaches nothing; the score belongs to Results.
- **Endless has no bar** (D-29): there is nothing to be a fraction of. It shows the **running score** (✓ right, ✕ wrong) and an **End quiz** button.
  No total exists — `null`, never `Infinity`.
- 🔒 **D-80** There is **no bundle tag any more.** One word is one question, so the ticks are simply one per word and the count reads `2 of 5`. The card still carries no category chip: the ask says what is being asked. 🎨

### PromptCard — the subject of the question

**Five** shapes, one per `prompt.kind`; the view switch must be **exhaustive** so a sixth fails loudly instead of rendering a bare word.
**Every letter on the card is `ink`** — marking the sign before the answer would give it away.

| kind | Shows | Used by |
|---|---|---|
| `word` | the conjugated word at `arabic-hero` (60px), its gloss in serif italic | **Break down the word** — all five axes |
| `spec` | **root tiles**, gloss, a label **`Write the word that is all of these`**, and a **labelled list** of the target's facts in reading order: **Form · Tense · Voice · Iʿrāb · Doer** (D-87) | *Write the word* |
| `meaning` | the **English reading alone** at `meaning-display`, root tiles beneath. **No Arabic — any would be the answer** | *Match the meaning* |
| `derivedRequest` | the verb, gloss, pills (`Form X`, `اسْم مَفْعُول`) | pick the derivative |
| `derivedWord` | the derived noun at `arabic-hero`, gloss | which derivative / which form |

🔒 **D-76** The **`citation` kind is gone** with the bāb question — it existed only to show both tenses, which only the bāb needed.
It was six kinds; removing one is the rare change that makes an exhaustive switch shorter. *If a later feature wants a citation
prompt back, it comes back as a kind, not as a `word` with a space in it.*

The `meaning` prompt **has no text field by construction** — the type cannot hold the answer.
After grading the card **compacts** (word 60px → 42px) so the answer and the sheet fit together. A parse card is compact from the start, so Check does not move it (D-153).

**The `spec` card's facts** 🔒 D-87. Each fact is one row: its name at the left in muted label text, its value at the right, a hairline above each row.

| Row | Value | Not shown when |
|---|---|---|
| Form | the numeral alone (`I`), so the row does not read *Form  Form I* | — |
| Tense | English and Arabic (`present  مُضَارِع`) | — |
| Voice | English and Arabic (`maʿrūf  مَعْرُوف`) | the command, which has no voice |
| Iʿrāb | English and Arabic (`marfūʿ  مَرْفُوع`) | the word is not a present |
| Pronoun | the pronoun, English and Arabic (`he  هُوَ`) | — |

The row names are the parse card's own (`ParseAxis.label`), the doer's included: **Pronoun** (D-92). The facts are the ones the pills had, in the same order and with the same glossary values, written out one entry each.
The label is drawn only at full size. At large text sizes a row that does not fit stacks its value under its name. After grading the card is compact: the label goes and the rows are 32pt high instead of 40, so the pinned card leaves the answer and the sheet room.
*Pick the derivative*'s request card keeps its pills (`Form X`, `اسْم مَفْعُول`): a tapped question with only a form and a noun.

### The ask

🔒 **D94** One question in one sentence, as a **heading above the card**, so it is read before the word. *How* to answer is
the **hint, under the card**, and every question type has one. The parse card asks **“Break down this word”** with the hint
**“Answer every row, then tap Check.”**; pick-the-derivative names the noun its heading asks (*Tap the correct
ism fāʿil.*). Only the parse card takes several picks, so only its hint mentions Check. Exact sentences:
`QuizTerms.swift` (`Question.ask`, `Question.hint`). History shows the heading but not the hint.

After grading, the ask is **hidden**, except on a parse card, where nothing moves (D-153) — the row labels have taken over saying what was asked, and the sheet needs the room.

### The axes — five labelled rows of chips 🔒 D-72

The parse card's answer area is **not** a stack of `AnswerOption`s: five of them at 60pt would be a thousand points of screen.
It is **five labelled rows of `Chip`s** — `Form · Tense · (Iʿrāb) · Voice · Pronoun` — in **the same visual grammar
as Practice's `ChartScope`**, iʿrāb indented under Tense behind a rule. A student configures a pool in that shape and is then
asked in that shape.

- **Chips, not segmented controls**, even for a fixed set like Tense. 🎨 Rule 5 says a fixed set meant to be compared is a
  segmented control — but **a segmented control has no empty state**, and an answer control must be able to say "nothing chosen
  yet". *Named exception to rule 5; the reason is the empty state, not the set.*
- Each chip keeps its halves in **fixed slots**, English or numeral first, Arabic after, each isolated — the rule that stops
  `I` + `الثلاثي المجرد` rendering as `الثلاثي المجرد I`.
- Chips within a row keep **their axis's order** (Form I II III…, Tense māḍī · muḍāriʿ · amr); only the doer row is
  **shuffled** (owner, 2026-11-09). Selection and grading are by **value key**, never by position (architecture
  invariant — `ARCHITECTURE.md` §9).
- **Rows with `select: 'many'` show a tick box from the first render** and carry *select all that apply* after the label, in a tag tinted `select-soft` (D-153). That is
  a property of the axis, never of the draw, so it leaks nothing (D-60, D-70, D-74).
- The **other three quiz types keep `AnswerOption`** exactly as before — one question, one stack, 60pt minimum. `Match the
  meaning` and `Derived nouns` options stay Arabic-only (D-21, D-23).

---

## Answering — the interaction is declared, never inferred from the draw

🔒 **D-60** `select: 'one' | 'many'` is declared on the **axis** (for a parse card) or on the **kind** (for the other three types).
Grading reads the same declared `select`, never the count of right options: one pick is right when it is any right
option (مُشْتَقّ is both participles, so either answers *Which derivative is this?*), and many must match the right set.

| Question | Interaction | Button |
|---|---|---|
| **Break down the word** | every row is filled in, in any order; a `one` row replaces, a `many` row toggles | **Check** — primary, in the dock, **disabled until every live row has ≥1 chip** |
| the other types, `one` | **One tap answers.** Grading is immediate. | none |
| the other types, `many` | Tick boxes visible up front. Tap toggles. **Check** submits. | **Check** — disabled until ≥1 ticked |
| typed | Arabic field; return or **Check** submits | **Check** — disabled until the field is non-empty |

- 🔒 **D-74 · Every row is answered for the written form, and every reading it admits is correct.** `تَنْصُرُ` is هِيَ **and**
  أَنْتَ; `خِفْتَ` is maʿrūf **and** majhūl; a dual muḍāriʿ conflates manṣūb and majzūm; `تَكَاتَبُوا` is past هُمْ **and**
  command أَنْتُمْ, so its Tense and doer rows want both (owner, 2026-11-10); أُكْتِبَ is past passive هُوَ and present
  active manṣūb أَنَا, so its Voice row wants maʿrūf and majhūl and its Iʿrāb row mabnī and manṣūb (owner, 2026-11-11). D-20's doer rule is now **the rule of the
  screen**, not a special case.
- 🔒 **D-106 · The readings come from every iʿrāb in the quiz, not only the chart the word was drawn from.** `تُحَلَّيْنَ` is
  أَنْتِ marfūʿ **and** أَنْتُنَّ mabnī; `تُسَامِي` is هِيَ and أَنْتَ marfūʿ **and** أَنْتِ manṣūb and majzūm, so it wants three iʿrābs
  and three pronouns. An iʿrāb not ticked for the quiz does not count. Every row reads the same list of readings, so two rows
  cannot disagree.
- **A row is all-or-nothing** — an exact set match. Picking one of a pair is not picking the pair; a correct chip plus a wrong
  one is wrong. A one-pick row with two right chips takes either: يُكْتَبُ is Form I and Form IV (owner, 2026-11-10).
- 🔒 **D-77 · The card is right only if every row is.** The session counts **words**, `7 / 10`. Four-of-five scores nothing —
  and still records four correct axes (D-78), so nothing is lost but the point.
- 🔒 **D-75 · The iʿrāb row is always shown when live**, with a **`mabnī — no iʿrāb`** chip for a māḍī or amr. A row that
  appeared only on a muḍāriʿ would answer the Tense row for free.
- **Check is disabled until every row is answered**, not until one is. The hint says so: *Answer every row.* There is no
  partial submit — a blank row would have to be scored, and "unanswered" is not "wrong".
- No skip button (D-10). **There is no undo after Check**, but there is no longer an accidental submit either: a single tap
  never grades a parse card, which is what made the old doer question leak.

> 🔒 **D-70 is subsumed.** Voice is still always a checklist, for the reason it always was. But its recorded cost — *"an extra
> tap and Check on every voice question"* — **is gone**: there is one Check for the whole card. The decision stands; the
> trade-off it bought has been paid off by D-72.

---

## After the answer

### Option and chip states (six, and they are the same six)

Colour is **never the only signal** — every state has a mark and a word too. **A chip takes the same six states an
`AnswerOption` does**, so there is one correctness vocabulary on the screen and not two.

| State | When | Look |
|---|---|---|
| *(none)* | untouched | raised fill, `line-strong` border |
| `picked` | `many` row, ticked, before Check | `select-soft` fill |
| `correct` | right, and you picked it | `correct-soft` fill, solid teal border, ✓ |
| `missed` | right, and you did **not** pick it | **dashed** teal border, ✓, labelled `missed` |
| `wrong` | your pick, and wrong | ✕, **English struck through**, `wrong-soft` fill, neutral ink border |
| `rest` | everything else | quiet, dimmed |

`wrong` is deliberately **not red** (D-63): red is spoken for.

**The row carries a verdict too.** Each axis label takes a ✓ or ✕ at its right, so which rows you missed is scannable without
reading chips — and a ✕ is what outlines the row.

### The graded card — nothing moves 🔒 D-153

Check changes no box, width or position: the title, the word's card, the hint's place and every row stay where they were.
The word's card is the compact size from the start, and stays pinned while the rows scroll.

- **Every row keeps every chip.** A tick box keeps showing what was ticked.
- **A chip's verdict sits on its top left corner**, half out of it: a round ✓ or ✕, or **✓ missed**.
- **A missed row gets an outline** in `wrong`, with no change of background, and a filled gold **Explain ›** at its far end. A row
  with some of its answers found says **1 of 2 found** beside its ✕. A right row has only its ✓.
- **A tap anywhere on a missed row does what Explain does**, and opens that row's card alone.
- **The hint** becomes *Tap a mistake to see why.* After a right answer its place is left empty.
- The rows scroll only when the first missed row is under the sheet, and only as far as it takes to show it.
- At the accessibility text sizes the title and card scroll with the rows, which would have no room under them.

This replaces D-72's rule that right rows fold to one line. *Accepted:* with four or five rows, the last ones start under the
sheet until scrolled to. *Write the word* and the tapped questions keep their layout: the title goes and the card compacts on Check.

### *Explain* — what you picked against what it is 🔒 D-85 · D-108

A **missed row** of a checked parse card has a filled gold button, **Explain ›**, at the far end of the row's head (D-153); a tap anywhere on the row does the same. It opens a **card, centred over a scrim and a blur** 🔒 D-121: everything behind it is dimmed by the `scrim` token (black at 18% on Paper, 45% on Night) and blurred by `pop-up-blur` (4pt), so the sheet's buttons no longer look live. The button said *Why?* until 2026-12-11; the sheet's pull bar still says *See why*. At the largest text sizes, where a row's name and the button do not fit side by side, the button goes under the name.

**When a wrong chip was picked**, the card has two columns:

| Part | Content |
|---|---|
| Title | the row's name (*Pronoun*, *Iʿrāb* …) |
| Left column, **You picked** | the **wrong** chips picked on that row, and the **word** that pick would have made, or a line saying why it makes none. A right chip picked beside them is not listed: it would read as wrong (fixed 2026-12-15; the table from the card shows it). A **mabnī** label reads *mabnī مَبْنِيّ* with a small outlined **no iʿrāb** tag under it 🔒 D-138; the parse chip, the sheet and Results keep *mabnī — no iʿrāb* on one line |
| Right column, **It is** | the row's right chips and the **word** on the card. Over two or more right chips it reads **Right answers** 🔒 D-126 |
| Words | the letters that differ between the two words are coloured: the picked word's in the red `sign` ink, the card's word's in the `correct` ink. A manṣūb or majzūm word has its particle in front, لَنْ or لَمْ 🔒 D-112 |
| Tip | the row's tip, as the sheet shows it |
| **See the full table** | on Pronoun, Gender, Person and Number only, below |
| **Got it** | closes the card; so does a tap on the scrim |

Example: يَكْتُبُ against يُكْتَبُ marks the first and third letters on both sides. *Which letters differ*: every letter, with its ḥarakāt, that lies outside the longest common run of letters. A letter added at the front (أَكْتُبُ against يَكْتُبُ) marks that letter alone. Both words stay joined.

- **The picked word** is the card's own cell moved by the one wrong pick, then asked of the engine.
  - **Present picked for a past or a command** shows the **marfūʿ** present: تَنْصُرُ for نَصَرَتْ. 🔒 D-111
  - **A form the verb isn't listed in** is built anyway, in a **dashed box** headed **It would be**, with *not a form we list for this verb* under it: يُدَالَى for يُدَلَّى with Form III picked. The app never says a verb has no such form, as it knows only its own list. 🔒 D-110 An unlisted Form I is not built, and the box holds the line alone (Q-28).
  - **A pick that can make no word** says why in the box, with no word: *there is no command for هُنَّ*, *a past has no iʿrāb*, *a present is mabnī only for هُنَّ and أَنْتُنَّ*, *that could be هُوَ or هِيَ*. Every line is in `docs/max/cards/why-words.md`. 🔒 D-112 A line too long for one line in the box breaks between set phrases, so an Arabic word stays with the English before it: *a present is mabnī* / *only for هُنَّ and أَنْتُنَّ*, *there is no command* / *for هُنَّ* 🔒 D-138.
  - **More than one wrong chip** on the row still shows the chips and the tip with no words (Q-22).
- **When only right chips were picked, and not all of them**, there are no columns. One line says the picks were right, *Both are right. You found one of the two.*, and **one list** gives each right answer, marked as picked or missed, with the word as it reads there: the particle in front for an iʿrāb (*marfūʿ* يُدَلَّى, *manṣūb* لَنْ يُدَلَّى), the pronoun in front where that is what tells them apart (*marfūʿ* أَنْتِ تُحَاجَيْنَ, *mabnī — no iʿrāb* أَنْتُنَّ تُحَاجَيْنَ). A Person answer is named in full, *3rd person*, *2nd person*, where its chip says *3rd* 🔒 D-139. Nothing is called a wrong pick. The tip follows. 🔒 D-109
- **The table from the card** 🔒 D-113 · D-122 On **Pronoun, Gender, Person and Number** the card has a second button, **See the full table**. The table rises from the bottom and the card is hidden under it (its scrim stays); there is no strip. One line over the table's heading says the answer: *It is هُمَا (f) or أَنْتُمَا (m, f). You picked هُمَا (f) ✓ and هُوَ ✕.* A pronoun said of both genders carries its gender. **Back to the mistake**, a drag down or a tap above the table brings the card back. The table has the same chart and note as the sheet's own *Full table*.
  - **On a Pronoun card the cells are marked, from the grading's own right set** (`correctKeys`), in three states: a **right pick** filled `correct-soft` with a `correct` outline, captioned *✓ you picked*; a **right answer not picked**, hatched in `correct-soft` with a `correct` outline, captioned *✓ also right* (*✓ right* when no right pick was made); a **wrong pick** filled `wrong-soft` with a `wrong` outline, captioned *✕ you picked*. A wrong pick is marked wherever it is in the chart; a right one only on a cell that spells the card's word, as the outline is. No gold outline on this table.
  - **On a Gender, Person or Number card the cells are marked the same three ways**, by each cell's value on that row, under the same answer line (*It is masculine or feminine. You picked feminine ✓.*). Each cell the word fills is filled *✓ you picked* when its value was picked, hatched *✓ also right* when not (*✓ right* when no right value was picked). A **wrong pick** is crossed *✕ you picked* on the cell made by taking each cell the word fills and changing only that row's value to the pick, where the chart has such a cell; where it has none (a 3rd-person pick on a command, a 1st-person dual) nothing is marked for it. أَنَا and نَحْنُ are said by either gender, so a 1st-person pick on يَنْصُرُ crosses أَنَا, and a 3rd-person pick on أَنْصُرُ crosses هُوَ and هِيَ; on a Gender card, أَنَا counts as picked only when both genders are. Examples: تُقْصَيَا, feminine picked → هُمَا (f) and أَنْتُمَا (f) filled, أَنْتُمَا (m) hatched. يَنْصُرُ, feminine picked → هُوَ hatched *right*, هِيَ crossed. No gold outline on this table either.
- **When there is a button.** A missed row gets one when its card has something to say: a tip, a word, a reason or the list. A row with none of them has no button.
- **The setting.** **Explain buttons** (More → Study) is on by default and turns the buttons off; off, the card is as it was before D-85 (Q-21).
- **Not on *Write the word*.** A written word is graded whole, so it has no rows.
- VoiceOver treats the card as modal, with an escape action. With Reduce Motion the card appears without the fade.

### The sign — red, only after the answer

`sign` marks **the letters that carry the grammar**, and only once the answer is in — *the sign is the answer.* In v1 that is exactly two things:

1. **The differing clusters** in a typed answer (both lines of the diff).
2. **The governing particle** in a *Match the meaning* option (`لَنْ`, `لَمْ`) — shown red in **every** option once graded (screenshot 07).

Later, once the engine returns prefix/stem/suffix, the affixes of the word itself (D-61 — documented, **not built**). Mark **whole grapheme clusters**, never a bare mark
(a ḍamma alone detaches from its letter), and only by **colour** — never bold or resize part of a word; it breaks the joining.

### The answer sheet — feedback rises, it is not appended

🎨 **D-64** The sheet **docks to the bottom**; the word and options stay on screen and scrollable above it. Build it as a
**bottom safe-area inset** (`.safeAreaInset(edge: .bottom)`), **not** a modal sheet — a modal dims and blocks the thing the learner is meant to look at.
Rises in **260ms**. The graded options scroll into view automatically. **Two heights** (owner, 2026-11-11): it opens
short, with the head and **Continue**, so the card and the rows it grades stay in view; drag or tap it up to read the
explanation and tips, up to most of the screen.

**The pull bar** 🔒 D-120 (replaces D-96's *See why* tab). The sheet's own top edge is a band tinted `select-soft`, about 26pt over the head, with the grab handle and, under it, an up chevron and a label in `select-line`: **See why** after a miss, **See the word** after a right answer. It is part of the sheet, so it moves with it and nothing trails it. A tap or a drag on it opens the sheet. The words fade as the sheet opens and are gone halfway, where a down chevron takes their place; tall, the bar is the chevron alone, and a tap or a drag down closes it (VoiceOver: *Hide the explanation*). A short sheet with nothing more to show has no bar. VoiceOver reads the bar as one button with its words.

**Four blocks and one action** (screenshots 03, 06, 07, 08):

| # | Block | Content |
|---|---|---|
| 1 | **Head** | **Verdict** — icon + word: ✓ **Correct** / ✕ **Not quite** (icon + word + colour: three channels, because one fails for someone). 🔒 **D-96** After a miss the ✕ and *Not quite* are **red**, in a colour token of their own (`missed-verdict`, the sign's values today; 6.35:1 on Paper, 6.16:1 on Night). Wrong chips, a row's ✕ and Results keep the neutral ink. On a wrong parse card a note under the verdict **counts the wrong rows**: *1 mistake*, *2 mistakes*. It does not name them; the opened sheet does (block 3). Other kinds of question have no note. The sheet shows **no reading** (the *“she helps / will help”* line is gone from it; it is still saved with the question). **Full table** — small button at the right (SF `square.grid.2x2`). |
| 2 | **Diff** | *Typed answers only, on a miss.* See below. |
| 3 | **The word's facts** | 🔒 **D-98** (replaces D-97's layout). **Side by side**: on the left the root's three letters as tiles, the verb's citation under them, and under that a small muted line with its form (*Form II*); for a Form I verb that line also names its bāb by the verb that carries it (*Form I · bāb نَصَرَ يَنْصُرُ*), with no vowel names. On the right **the word, large** (40pt), and under it **its pronoun in parts**, small and muted, in two lines: the gender (*masculine*), then the number and the person (*dual · 3rd person*). No Arabic pronoun and no “they two (m)” phrase; أَنَا and نَحْنُ have no gender line. 🔒 **D-99** **A word written the same for several pronouns names every one**, a line each, in chart order (*feminine · singular · 3rd* / *masculine · singular · 2nd* for تَنْصُرُ; three lines for تَنْصُرَانِ); on those lines the person is short (*3rd*, as the Person chip says it) so the lines fit beside the verb. The pronouns are those of the chart the grid names: a reading in another tense (تَكَاتَبُوا, past هُمْ and command أَنْتُمْ) or another iʿrāb (تُسَامِي drawn marfūʿ, whose أَنْتِ is manṣūb and majzūm) is not listed. Write the word names one pronoun, the one its meaning says. Root and Verb carry **no visible names**; VoiceOver still says them. **When the two sides do not fit** (a long word at a large text size, a narrow phone) everything stands in **one left-aligned column**: the word, its pronoun's parts on one line (*masculine · plural · 3rd person*), the tiles, the verb, its form. A mazīd word shows **no Form I verb**. Then the facts as a **labelled grid**, left to right **Tense · Voice · Iʿrāb**, each cell its row's name, the Arabic, then the English; equal columns, two to a line at the accessibility text sizes. The pronoun is not in the grid. A verb's meaning sits in the grid under the name **Meaning**; a derived noun's kind has no name over it, and a derived noun has no pronoun line. Under the grid, on a wrong parse card, **the wrong rows as pills**, each a ✕ and the row's name (*✕ Voice  ✕ Pronoun*), in card order. Then short **notes**: the particle, on Write the word. **No sentence names the bāb** (*It follows …* is gone), none says a form has no bāb, and none lists several readings (owner, 2026-12-11). Every Arabic run is isolated (D-62). An answer saved before the root was shown has no tiles; one saved before the pronoun's parts were kept has no parts line and names its pronoun in the grid, after Iʿrāb. Same shape for all six question types. |
| 4 | **Tips** | **Wrong answers only.** On a parse card **one tip for every missed row**, in card order, each under its row's name, with no cap. A missed row whose table has no tip shows nothing. 🔒 **D-116** The lightbulb mark (SF `lightbulb`) is beside **every tip's row name**. Empty list → renders nothing, never filler. |
| 5 | **Report a problem** | 🔒 **D-124** The last thing in the opened sheet, under the tips, on every answer, right or wrong: a small outlined button the sheet's width, the `exclamationmark.bubble` icon and *Report an error* (the *Full table* button's family, 36pt; the owner renamed it on 2026-12-16). It opens the same form as the bar's icon, with the answer. It is part of the details, so a short sheet that shows every block shows it too. |
| — | **Continue** | The one forward action: primary, under the thumb, with an outlined **Quit** to its left (D95) — the same row as Quit and Check while answering. Reads **See results** on the last question. |

**The buttons at the foot** 🔒 D-154. Testers tapped Continue without looking at their mistakes, so the gold button is the way to them until they have been seen. Going straight on is still one tap.

| When | Left, outlined | Right, gold |
|---|---|---|
| Wrong, mistakes not looked at | **Continue** | **See 3 mistakes** (*See mistake* for one) |
| Open after a wrong answer | **Quit** | **Continue** |
| Wrong, closed again | **See mistakes** | **Continue** |
| Right, closed / open | **Show details** / **Hide details** | **Continue** |

*Looked at* means the sheet was opened, or every missed row's Explain card was. A right answer has no Quit here; ✕ at the top quits. At the accessibility text sizes the two stack, gold first. *Write the word* and the tapped questions have the same buttons, with *See mistake*.

**Mistakes and Details** 🔒 D-155. On a wrong parse card the opened sheet has a switch at the top, **Mistakes (3) · Details**. *Details* is block 3 and block 5, unchanged. *Mistakes* replaces the ✕ pills and the tips block:

- **The whole word on top:** *Your answer makes* beside *The word is*, the differing letters coloured. It is the word all the picks make together, and it stays when it repeats a line. There is none when a row has two wrong picks, or the picks make no word. A form the verb isn't listed in is dashed, with the Explain card's line under it. **Compare the whole word** (More → Study) turns it off.
- **Then one line per missed row**, with a hairline between lines and no box round them: the row's name, the two words, each with its name under it and a ✕ or ✓ on its corner, and a gold round **›**. A half-found row shows its right answers, found and missed. A tap anywhere on the line opens that row's Explain card over the sheet. A pick that makes no word shows the answers' own names.
- **With one mistake** the tab is that row's Explain card itself: the two columns and the tip.
- An opened parse sheet may rise over the word's card, up to the bar, since the tab shows the word again.

**Why one action.** *Full table* is a small button in the head, not a second button beside Continue: two buttons on one line make you choose before you have read
anything, and only one of them moves the session on. The sheet no longer shows the reading (D-96).

**Accepted consequence.** On a small phone, a question plus a sheet with tips does not fit at once, and a sheet with several tips scrolls its details. Opened tall, the details scroll until the **last tip sits fully above Quit and Continue**, with no scroll indicator (D-90, amended by D-116). The card compacts and the
answer area scrolls under the sheet — and for a parse card the scroll rule above is what keeps the missed row visible.

⚠️ **The reading of an ambiguous word must list every valid reading.** The sheet no longer shows the reading (D-96), but it is still saved with every question, and Results and History show it. A parse card has one saved reading for the whole word, so it
cannot be scoped to "whichever axis was asked". A card that grades both هِيَ and أَنْتَ correct and then reads the word
as one of them contradicts its own grading. `“she helps / will help” · “you (m) help / will help”`. This was a deferred fix in
`reference/questions.md`; **D-72 makes it required.**

The verdict is a **word, an icon, a colour and a haptic** — four channels for one fact. 🎨 D-65

### Tips

🔒 **D-28** A tip fires on the **confusion**, not the word — "the تـ prefix serves both هِيَ and أَنْتَ" — which is only knowable because a stored answer keeps `given` and `expected` semantically.
🔒 **D-05** They take the slot AI Explain fills later. Wrong answers only; none on a correct answer; pure functions of `(question, answer)`; no network. Registry, seed content and coverage: `reference/questions.md`.

---

## *Full table* — the peek

🔒 **D-45** 🎨 *Full table* opens the **paradigm grid over the quiz** with the cell you just met outlined, and closes back to the question. **It must not end the run.**
(The prototype navigated to the Tables tab, dropped the run, and — because it only saved at session end — **lost the session's answers**.)

<table>
<tr>
<td><img src="../../design/midad/screenshots/04-quiz-peek-grid.png" width="200"></td>
<td valign="top">

- A real sheet over everything (the quiz behind it is dimmed by the `scrim` token, not blurred). Header: citation · **chart label** — `كَتَبَ يَكْتُبُ · Form I · muḍāriʿ · majhūl · manṣūb`. Primary **Back to the question**.
- **Layout:** columns **one · two · three+** (مُفْرَد · مُثَنًّى · جَمْع), **read right to left**; rows he · she · you (m) · you (f) · I/we. `نَحْنُ` spans two columns.
  A heavier rule starts each person group. The **amr** grid is two rows (2nd person only). Each cell: the pronoun small above the word (`arabic-cell` 24px).
- **The hit** is outlined in `select` — **not** `sign`, which belongs to letters. From `identity.slot`; **every correct slot of the doer row is outlined** — that is the lesson (تَنْصُرُ is هِيَ *and* أَنْتَ), and on a parse card it is always shown because the doer row is always there.
- 🔒 **D-107** **Which chart.** The one the word was drawn from, except that a **هُنَّ or أَنْتُنَّ present always opens the marfūʿ chart**, since its word is the same in all three. One chart, with no switch.
- 🔒 **D-107** **A tinted line over the grid** when the chart leaves something out. For هُنَّ and أَنْتُنَّ: *أَنْتُنَّ is mabnī: تُحَلَّيْنَ is the same word in marfūʿ, manṣūb and majzūm.* For a word whose other right reading is in another iʿrāb's chart: *أَنْتِ is تُسَامِي too, in manṣūb and majzūm.* Otherwise there is no line.
- Where the grid does not fit under its line, its rows close up, and then the panel scrolls with **Back to the question** always in view. While it scrolls, only the grab bar drags it down.
- **Only for questions that name a chart** (a tense and a slot). A **parse card always names one**, so the peek is always there — it is the type that benefits most from it. Derived-noun questions have no chart → the button is not shown. *(The bāb question, the other chartless one, is gone — D-76.)*
- 🔒 **D98** **Row labels**, chosen on More → **Full table**: the person (غَائِب / مُخَاطَب / مُتَكَلِّم over 3rd / 2nd / 1st) spanning its rows, on the right (default), the left or off; and each row's gender as **m / f** (default), a tint, a stripe, or nothing. The I / we row has no gender. The asked-about cell keeps its gold over a tint (D99). The same labels, chart and line in Results' and History's full tables.
- **Largest accessibility text sizes:** three columns of vowelled Arabic cannot fit → the peek falls back to the **14-row list** Tables uses.

</td>
</tr>
</table>

The grid is the quiz's peek **only**; Tables browses the same `fullTable()` as a list (D-45). Colouring the affixes down a column — the thing that turns a chart into a lesson — waits for prefix/stem/suffix (D-61).

---

## Typed answers — *Write the word*

<table>
<tr>
<td><img src="../../design/midad/screenshots/08-quiz-typed-diff.png" width="200"></td>
<td valign="top">

**The cue is a recipe:** root tiles → gloss → the label and the labelled list of facts (D-87, above). Ask: **Write this verb** · hint: **`Put a ḥaraka on every letter:`** then an example pair, the vowelled word with a tick and the bare word with a cross: `دَرَسَ ✓   درس ✗`. The hint wraps as one sentence, and a screen reader says *… دَرَسَ, correct. درس, wrong.* (The mock shows only the graded state.)
The example is never the question's own root: a question on درس gets `ذَهَبَ ✓   ذهب ✗` instead. The bare word is in faint ink and is not struck through. History's question screen draws the card but not the hint, so it shows no example.

**The field:** right-to-left, autocorrect and spellcheck off, **the system Arabic keyboard entirely** (D-25) — letters *and* ḥarakāt, entered the way iOS provides them (long-press). **No accessory row, no custom keys.**
The empty field reads **`Type it with its ḥarakāt`**.
Keyboard avoidance: when the keyboard rises, the screen scrolls the field's whole box above **Check**, and the field keeps 4pt under it for its focus ring. The card and the field do not both fit with the keyboard up, so the card's top scrolls off (Q-24).

**Grading** (D-26): typed text → **NFC** → trim → **strict equality** with the engine's own string. **The final ḥaraka counts** — the ending is the lesson; a bare `يَنْصُر` teaches the opposite of the app's point.

**On a miss — the diff:** your word **stacked over the right one**, right-aligned, the **differing clusters marked in both** (colour only), then a one-line note: **It diverges at letter 4.** when one letter is marked, **3 letters differ.** when more are. `divergeAt` is a cluster index — `null`, never `-1`, for choice answers.
**Which clusters are marked** (user testing, 2026-12-07): when the two words have the same letters in the same places, **every letter whose marks differ** is marked — a wrong, missing or extra ḥaraka, shadda, sukūn or tanwīn. A letter is marked whole, shadda and vowel together: عَلِّمَ for عَلَّمَ marks the لّ alone; يُنْصِرُ for يَنْصُرَ marks يُ, صِ and رُ. When a letter is missing, extra or another letter, the letters before it still pair up one to one, so **every one of those whose marks differ is marked, and the letter where the words part**; nothing after it, which can't be paired. يَنْصِرُوا for يَنْصُرَ marks صِ, رُ and و (*3 letters differ.*); نَصَرَ for نَصَرَتْ marks only تْ, on the right word (*It diverges at letter 4.*); اَكَلَ for أَكَلَ marks only the first letter. Results' miss cards and History's rows mark the same letters, and History's question screen shows the same note, old sessions too: the note is worked out from the two saved words.

</td>
</tr>
</table>

> ❓ **Q-11 · The diff note.** The mock says *"It diverges at letter 4. On a muḍāriʿ the last ḥaraka is the iʿrāb: marfūʿ takes the ḍamma."* and the guide says the marks are named ("you wrote a fatḥa, it takes a ḍamma").
> **Neither exists in the prototype** — it only underlines. **Spec assumes:** always "It diverges at letter N."; name the marks only when the two clusters differ in exactly one ḥaraka,
> from a small declarative table; anything more comes from a matching tip.

### The Arabic keyboard gate — a real feature, not polish

iOS offers only keyboards the user has installed, and **the Arabic keyboard is not installed by default**. Without it *Write the word* is **unanswerable**, not merely hard. 🔒 **D-27**

- **Check when a *Write the word* session starts** (Practice *Start*, or *Same setup again*): `UITextInputMode.activeInputModes` has an entry whose `primaryLanguage` starts with `ar`.
- **If none:** do not start. Present a sheet — *"Add the Arabic keyboard"* — with the path **Settings → General → Keyboard → Keyboards → Add New Keyboard → Arabic**, an **Open Settings** button, and **Not now** (back to Practice).
  An app cannot force a keyboard language and cannot deep-link to that Settings page; do not plan around either.
- Not in the design (Q-10) — the wording above is the default.

---

## Endless mode

🔒 **D-29** Questions **stream**; the bar is replaced by the running score and **End quiz**. **End quiz** → Results with the count actually served (or straight out if nothing was answered).
An endless session records only the questions it *served*, never the ones it could have. The stream avoids repeating anything from the **last 30 questions** (a sliding window, so a small pool never starves) and ends on its own only if the pool is genuinely dry.

## Callouts on a first question 🔒 D-84

The first time a student meets a quiz type, small **callouts** point at parts of the real screen and say what to do. They are the second half of D-84; the first half is the [welcome screen](07-welcome.md), which also holds how a seen guide is remembered.

**Which types.** *Break down the word* and *Write the word* have four steps each (the fourth, on the answer card, added by D-95). *Pick the derivative* and *Match the meaning* have **none**, because one tap answers them. Each type is written out in the table, so a type with none says why and a new type cannot be forgotten.

**What a callout looks like.** The screen dims, with an outlined hole over the target at its real frame. A card sits on the side of the target with more room and holds a bold line, one sentence, a count (`1 of 3`), **Skip**, and **Next** (**Done** on the last step). The dim lets every touch through, so the student can pick chips with a callout up; only the card takes taps. A step whose target is not drawn shows nothing. 🔒 **D-131** Behind the dim, every part is **blurred** by the pop-ups' blur except the **card with the word at the top**, the part the callout points at, and the callout's own card.

| Type | Step | Points at | Bold line | Sentence |
|---|---|---|---|---|
| Break down the word | 1, while asked | the first parse row | **Answer every row** | Each row is one fact about the word. Some take more than one answer. |
| | 2, while asked | Check | **Then tap Check** | You can change your answers until you are ready. |
| | 3, checked right | the answer sheet | **Tap Show details for more** | It shows the word’s root letters and other facts. |
| | 3, missed, *Explain* buttons off | the answer sheet | **The card shows your mistakes** | Each incorrect answer has a tip inside. |
| | 3, missed, *Explain* buttons on | the first missed row | **Tap Explain to see the mistake** | It lets you compare words side by side. |
| | 4, checked right | the answer sheet | **Tap Show details for more** | It shows the word’s root letters and other facts. |
| | 4, missed | the answer sheet | **The gold button opens the card** | It shows what you missed, and the word’s root and other facts. |
| Write the word | 1, while asked | the prompt card | **These facts describe one word** | Your answer must match all of them. |
| | 2, while asked | the typed field | **Type it with every ḥaraka** | Then tap Check. |
| | 3, checked right | the answer sheet | **Tap Show details for more** | It shows the word’s root letters and other facts. |
| | 3, missed | the answer sheet | **See where it went wrong** | The card marks the letters that differ. |
| | 4, checked | the answer sheet | as *Break down the word*'s step 4 | |

**How the steps advance.**
- A step shows only at its own stage. After Check, the first checked step from the student's place shows, skipping asked steps they never passed. Before Check, a checked step waits.
- **Continue** on a checked question passes its checked step **and the checked step right after it**, so neither step 3 nor step 4 comes back on a later answer.
- The callouts call the sheet **the card**, the word a student would use for it.
- The fact is saved at the last step's **Done** or at **Skip**. Quitting halfway saves nothing, so the guide returns the next time.
- On *Write the word* the keyboard waits while steps 1 and 2 show, so the card has room. It rises when the asked steps clear (Q-24).
- *Same setup again* shows callouts if that type was never seen. History's question screen is not the Quiz screen and has none.
- At the largest accessibility size the first parse row starts below the fold: the card shows and the student scrolls the row up, and the spotlight follows. The card's buttons can then need a scroll inside the card.
- Step 3 points at the whole first missed row or the whole sheet, not at the *Explain* button or the sheet's line, because those are drawn inside design-system components (Q-25).

## Quitting, ending, interruptions

- **✕:** if ≥1 question has been answered → a confirmation ("Quit this quiz?", destructive *Quit* / *Cancel*); with none answered it just leaves.
  **Quitting ends the session and keeps the answers** — an abandoned quiz still happened. 🔒 **D-117** Once something is answered, a confirmed Quit shows **Results** for the questions answered, with *You stopped after 7 of 20.* under the score; with nothing answered it just leaves. (An alert is state in SwiftUI, not a blocking call.)
- 🔒 **D-51** **Every answer is persisted the moment it is given**, not when the session ends. The prototype violates this — do not port it (`recordAnswer` only appended to memory; the one `save()` sat in `endSession()`).
- **Killed or backgrounded mid-quiz:** answers already given stay in history (per-answer writes). The in-flight run is **not** resumed (assumed — Q-03).
- Sessions with **no** answers are discarded, not stored empty.

## Haptics and motion

🎨 **D-65** Grade with a **success** or **error** haptic. Sheet rises in **260ms**; option states cross-fade in **120ms**; **reduced motion drops both** (drop the transition, do not substitute another). No confetti, no streak animation.

## Accessibility (quiz-specific — the rest is in `reference/platform.md`)

Options ≥60pt; controls ≥44pt; verdict never colour-only; **VoiceOver reads an Arabic word with a spelled-letter option**; Dynamic Type at the largest sizes must not clip stacked marks (explicit row heights — Scheherazade's metrics are generous, D-59);
the checklist exposes each option as a toggle with its state; the sheet is announced when it rises. The *Explain* card is modal with an escape action. A callout's card takes VoiceOver focus on its bold line and is a contained element, and the welcome screen hides the tabs behind it from VoiceOver.

---

## Mock-up caveats

- **Screenshots 03, 06, 07, 08 show the bidi bug D-62 fixes** — e.g. in 03 `فِعْل مُضَارِع – يُكْتَبُوا from كَتَبَ يَكْتُبُ.` renders its runs out of order. The isolate rule removes it; **do not reproduce the ordering**.
- The grab handle on the sheet is real: it opens the sheet to its tall height (owner, 2026-11-11). It now sits in the pull bar (D-120).
- Screenshot 08 shows the chip `maʿrūf مَعْلُوم` — a transliteration that does not match the word beside it (Q-14).
- The four screens are four different questions of one 4-question mock session ("1 of 4" … "4 of 4"); a real Home drill groups ticks by word.

## Acceptance

- [ ] Feedback never scrolls the prompt card off screen; the sheet is an inset, not a modal.
- [ ] **A parse card shows every live axis on every word it draws** — the iʿrāb row appears on a māḍī (answered `mabnī`), and no drawn word is missing the voice row.
- [ ] **Check is disabled until every live row has ≥1 chip**; no single tap ever grades a parse card.
- [ ] Doer, voice **and iʿrāb** are checklists with visible tick boxes on every draw — including draws with a single right answer.
- [ ] `تُحَلَّيْنَ` wants marfūʿ and mabnī, and `تُسَامِي` three iʿrābs and three pronouns, whichever iʿrāb's chart each was drawn from; an iʿrāb not in the quiz is never wanted.
- [ ] Partial selection in a row grades that row wrong; the missed chip is dashed and marked `✓ missed`.
- [ ] **A card with one wrong row scores 0 for the session and records 4 correct axes** in history.
- [ ] **Graded: no row, chip or heading of a parse card moves or changes size**, unless the first missed row is under the sheet, when the rows scroll just enough to show it. Check at 390×844.
- [ ] A tap anywhere on a missed row opens that row's Explain card and no other.
- [ ] After a wrong answer the gold button opens the mistakes; once they are seen it is Continue, and the next question starts over.
- [ ] Each line of the Mistakes tab opens its own Explain card; *Compare the whole word* off takes away the pair on top and nothing else.
- [ ] **No `bab` question is ever built**; the bāb appears only on the sheet, on the small line under a Form I verb.
- [ ] The saved reading **lists every valid reading** when the word is ambiguous; the sheet itself shows no reading.
- [ ] No `sign` colour on any prompt card, ever; only diverging cluster / governing particle after grading.
- [ ] A wrong card reaches the tip of each missed row that has one, from its line or its Explain card; a fully right card shows none.
- [ ] A missed row of a parse card has **Explain** when its card has a tip, a word, a reason or the list, and none otherwise; with the setting off there is no button.
- [ ] With one wrong chip, the card shows the picked word against the card's word with only the differing letters coloured, or a line saying why there is no word; the box is never blank. A made-up word is dashed and headed *It would be*.
- [ ] With right chips missing and nothing wrong picked, the card lists every right answer with its word and has no *You picked* column.
- [ ] The cards for Pronoun, Gender, Person and Number open the Full table; no other row's card does.
- [ ] Opened from a Pronoun card, the table hides the card, says the answer in one line, fills a right pick, hatches a right answer left out and crosses a wrong pick; **Back to the mistake** brings the card back.
- [ ] Behind an Explain card the quiz is dimmed and blurred in Paper and in Night.
- [ ] After a wrong answer the verdict is red and the short sheet's top edge is the pull bar reading **See why**; after a right answer it reads **See the word**; a tap or a drag opens the sheet, and the words are gone by half open.
- [ ] A wrong parse card's short sheet counts the wrong rows (*2 mistakes*); opened, it has a *Mistakes* and a *Details* tab.
- [ ] No sheet says a form *takes no bāb*.
- [ ] The opened sheet shows the root as tiles, the verb with its form, and the facts as a labelled grid in the card's row order; a *Write the word* sheet labels the meaning **Meaning**.
- [ ] Opened tall with every row missed, the last tip and *Report a problem* under it clear Quit and Continue.
- [ ] The bar's faint report icon is there before and after Check, in Paper and Night; before Check the form says *Not answered yet* and never names a described card's word; after Check it says *Marked right* or *Marked wrong* and one line per row.
- [ ] *Write the word* shows the label, one row per applicable fact, and the hint with the example pair; the example's letters are never the question's root.
- [ ] Callouts show once per quiz type for *Break down the word* and *Write the word*, never for the other two; Skip and Done save the fact, quitting halfway does not.
- [ ] *Full table* opens the peek, outlines **every correct doer slot**, returns to the same question, and **does not end the run**; absent for derived-noun questions.
- [ ] A هُنَّ or أَنْتُنَّ present opens the marfūʿ chart with the line saying the word is the same in all three.
- [ ] Quit → answers already given are in history, and Results shows them with *You stopped after N of M.*; ending endless with 0 answers stores nothing.
- [ ] Killing the app after answer 3 leaves 3 answers stored.
- [ ] Typed: input is NFC-normalised before comparison; one wrong ḥaraka is "Not quite" with that cluster marked in both lines; two or more wrong ḥarakāt mark every one of them and the note says how many.
- [ ] *Write the word* without an Arabic keyboard installed never reaches an unanswerable question.
- [ ] Reduced motion removes the sheet and option transitions; every verdict has icon + word + colour + haptic.
- [ ] Arabic mixed into English text is isolated (FSI…PDI); no run reorders.
