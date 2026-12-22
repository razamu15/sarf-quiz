# Open questions — gaps and contradictions, each with the default this spec assumes

> Nothing here blocks anyone: **every open question carries "Spec assumes"**, and an agent should build that unless you overrule it.
> **Nothing blocks the implementation plan.** The four that did were answered or deferred on **2026-09-21** (below); what remains is small, with a default that is probably right.
> Answer by ID — *"Q-05: yes"*, *"Q-12: B"* — and I will fold it into the spec and move it to [`DECISIONS.md`](DECISIONS.md).

## Resolved — 2026-12-11

| Was | Your answer | Now |
|---|---|---|
| **Q-22** (a) to (d) · What the *Explain* card shows when the pick has no single word | a word, or say why | **D-111** — present picked for a past or a command shows the marfūʿ present; **D-112** — a pick that can make no word says why in the box. *(e), more than one wrong chip, was not answered; see Q-22 below* |

## Resolved — 2026-12-07

| Was | Your answer | Now |
|---|---|---|
| **Q-20** · Is the Stats page on for everyone? | turn it on | **D-91** — `detailedStats` starts on; Home's *See my weak spots* shows once an answer is saved, and More has the page's row and *Show history* |

## Resolved or moved — 2026-12-06 (user testing)

| Was | What happened | Now |
|---|---|---|
| **Q-05** · The Home hero when the last session was not a preset | The hero card left Home | **D-83** — Quick practice's switch starts on the latest **drill** played, else Sound verbs; a custom, endless or replayed session does not move it |
| **Q-10** row · First-run / onboarding: none | You asked for a guide | **D-84** — a welcome screen once, and callouts on the first question |
| **Q-08**, **Q-16** · Home accuracy and the streak's day boundary | The numbers left Home | **D-83** — both queries stay for Stats; the questions now bite Stats |

## Resolved — 2026-10-31

| Was | Your answer | Now |
|---|---|---|
| **Q-19** · The iOS 26 tab bar floats | keep it docked | **D-81** — `UIDesignRequiresCompatibility` stays; D-08's wording is unchanged |

## Resolved — 2026-09-21

| Was | Your answer | Now |
|---|---|---|
| **Q-01** · Which Practice does iOS build? | the design's single screen | **D-69** — no `practiceFlow`; classic and wizard not built; D-42 retired |
| **Q-02** · The voice question is also multi-answer | voice is select-many too | **D-70** — voice is always a checklist, like doer |
| **Q-03** · iOS version | iOS 18+ | **D-71** — *iPad and resume were not answered; see Q-03 below* |

## Deferred by you

| | Question | What is built meanwhile |
|---|---|---|
| **Q-04** | What plan does *Drill it* build? | Nothing. The weakest-question row it belonged to **left Home on 2026-12-06** (D-83), so no screen has a *Drill it*. Stats' *Drill these now* (history-and-stats, D-36) is where a weak-spot drill lives. |

## Still open

| | Question | Bites |
|---|---|---|
| Q-03 | iPad and resume — *assumed* | platform |
| ~~Q-06~~ | ~~Iʿrāb group: disable in place, or vanish?~~ Closed: disabled in place (D-101) | Practice |
| Q-07 | Results: five small gaps | Results |
| Q-08 | Accuracy mixes recognition with production *(left Home, D-83; bites Stats)* | Stats |
| Q-09 | More has no design | More |
| Q-10 | States the design does not draw | several |
| Q-11 | The typed-miss diff note | Quiz, Results |
| Q-12 | Tables search: scope and order | Tables |
| Q-13 | Practice: empty axes, forms offered, Derived nouns | Practice |
| Q-14 | One term for voice: `maʿrūf` or `maʿlūm` | everywhere |
| Q-15 | Arabic text size vs Dynamic Type; Newsreader | type |
| Q-16 | Streak day boundary *(left Home, D-83; bites Stats)* | Stats |
| Q-17 | Carried over — not product | plan |
| Q-18 | Success metrics vs "no analytics" | privacy label |
| Q-21 | The *Explain buttons* setting's default | Quiz, More |
| Q-22 | What the *Explain* card shows for more than one wrong chip | Quiz |
| Q-23 | Does a second tap on Tables also reset the pickers and close a comparison? | Tables |
| Q-24 | *Write the word* with the keyboard up | Quiz |
| Q-25 | The first-question callouts: five small calls | Quiz, Welcome |
| Q-26 | Where *See my weak spots* opens | Home |
| Q-27 | Looks built from a guess, to confirm | several |
| Q-28 | An unlisted Form I is not built | Quiz |
| Q-29 | Two right answers and one wrong pick: what heads the right column? | Quiz |
| Q-30 | A student who was never asked what they have covered | all |
| Q-31 | The common verbs are Form I only | Starting point |
| Q-32 | Where lafīf and hamzated verbs go on the list | Starting point |
| Q-33 | One tense's passive brings the other's | Home, Practice |
| Q-34 | What Practice opens with ticked | Practice |
| Q-35 | Home's quick practice for a part-way student: four small calls | Home |
| Q-36 | Back from the list to the level question | Starting point |
| Q-37 | The order topics are offered in | Not covered yet |
| Q-38 | Derived nouns have no row on the list | Starting point |
| Q-39 | The list opened again from the app: five small calls | Starting point |
| Q-40 | Looks that differ from the approved page | several |
| Q-41 | Practice for a part-way student: four small calls | Practice |
| Q-42 | The common verbs: words and meanings to check | content |
| Q-43 | *Drill these now* ignores what is covered | Stats |
| Q-44 | Wording to confirm | several |
| Q-45 | Remove the welcome's old example? | code |

---

## Q-03 · iPad and resume — assumed

**Answered:** iOS 18+ (D-71). **Not answered, so still assumed:**

| Decision | **Spec assumes** | If you say otherwise |
|---|---|---|
| **iPad** | **iPhone only, portrait.** | iPad is a different navigation structure (`NavigationSplitView`), not a stretched phone column — decide before views are written, or retrofit. |
| **Interrupted quiz resumes?** | **No** — a killed app ends the run; answers already given are kept. | `QuizRun` and its question source become `Codable`. History is safe either way. |

## Q-04 · What plan does *Drill it* build? — deferred

> **2026-12-06:** the weakest-question row left Home (D-83), so Home no longer has a row to put a button on. The text below is kept for when a weak-spot drill is built, wherever it lives (Stats' *Drill these now*, D-36).

**Found.** The design's *Weakest question · Iʿrāb · 58% of 40 · **Drill it*** "starts the drill" and says no more. A plan narrows **which words**, never **which questions** (D-36), so a drill can only make an axis *live*.

**Your answer: later.** So Home ships the row **display-only** (axis · accuracy · sample size · meter). Turning it on later is one button and one table — nothing else in Home changes.

> ⚠️ **D-72 changed this question's shape, and mostly in your favour.** The old blocker was that the drill **bundle** only knew
> three per-word kinds, so there was no bundle for iʿrāb, bāb or the other types. **There is no bundle any more** (D-80): a drill
> is a plain run, and a plan that makes an axis live is all one needs. **`Bāb` is also gone from the table** (D-76) — it can no
> longer be a weakest kind, because it is no longer asked.
> What has *not* changed is **D-36's dilution**: a parse card asks every live axis, so a drill on Iʿrāb still asks the other four
> rows too. Under D-72 that is arguably no longer a compromise — the card was always going to ask them.

**The proposal, kept for when you decide** — a plain run of the user's default length through the same stream Practice uses, built from **one declarative table**, axis id → plan overrides on Home's drill base (`māḍī + muḍāriʿ · maʿrūf · marfūʿ · Form I · every playable type`), session mode `weakest`:

| Weakest axis / kind | Type | Plan overrides — what makes it live |
|---|---|---|
| Form | identify | `forms: [I, II, X]` — the base is Form I only, which retires it |
| Tense | identify | *(base)* — both tenses |
| Voice | identify | `voices: [maʿrūf, majhūl]` |
| Pronoun | identify | *(base)* |
| Iʿrāb | identify | `tenses: [muḍāriʿ]`, `moods: [marfūʿ, manṣūb, majzūm]` — dropping māḍī retires Tense, so the card is shorter and the drill is *less* diluted |
| ~~Bāb~~ | — | **removed — D-76** |
| Pick the derivative · Which derivative it is · Which form it is from | derived | forms `I–X` (the form question needs >1 form), every playable type |
| Write the word | produce | *(base)* — triggers the Arabic keyboard check |
| Pick the verb from its meaning | fromMeaning | *(base)* |

*Alternative:* **prefill Practice** with that plan and switch tab — more transparent, but two taps, and no longer "starts the drill".

---

## The small ones

**Q-05 · Home hero.** ♻️ *Resolved by D-83 (2026-12-06): the hero card is gone.* Quick practice's switch starts on the latest **drill** played, else Sound verbs; custom setups return via Results → *Same setup again*.

**Q-06 · Iʿrāb group in Practice.** *Closed 2026-12-11 by D-101: disabled in place.* *Found:* `guide/04` §2 says it **vanishes** without the muḍāriʿ; the *ChartScope* README, preview and `bundle.css` say it **disables in place** (label becomes *needs the muḍāriʿ*) — regenerated in the same run.
**Assumes: disabled in place** — three of four artifacts, including the reference implementation; no layout shift under a tap target. Correct `guide/04` §2 either way.

**Q-07 · Results.** *Found:* five gaps. **(a)** ~~*Drill these again* is decided (D-50) but is not in the mock~~ — closed 2026-12-09: the button is not on Results. **(b)** ~~*See the table* on a miss — where?~~ — closed by D-123: the mistake pop-up's *See the full table*. **(c)** The setup label for a non-preset session. **(d)** Order of *By question* (mock happens to show best first). **(e)** A perfect session.
**Assumes:** **(a)** no button; **(b)** the paradigm-grid **peek** over Results, not the Tables tab; **(c)** `Custom setup · <type>` / `Endless · <type>`; **(d)** **worst first**; **(e)** the *look again* section is omitted.

**Q-08 · Accuracy mixes recognition and production.** *Found:* D-56 says report them separately; the design's strip showed one number. *The strip left Home (D-83); the overall figure now sits in Stats' overview, so the question bites there.*
**Assumes:** overall all-time accuracy, recorded as a **named comment**; the map on the Stats page keeps recognition and production apart by giving each kind its own row. *Alternatives:* recognition-only; or two numbers.

**Q-09 · More has no design.** **Assumes** the inset-grouped list in `screens/06-more.md`: Appearance (System · Paper · Night) · Default quiz length · Arabic text size · Delete my history · Privacy policy · Licences · Version; no dev rows in release builds; no off-flag rows. *Needs a design pass.*

**Q-10 · States the design does not draw.** **Assumes:**

| State | Default |
|---|---|
| First-run / onboarding | **built (D-84):** a welcome screen once, and callouts on the first question; Home has no "No drills yet" state any more |
| Arabic keyboard missing | sheet: path + **Open Settings** + **Not now**, checked when *Write the word* starts |
| Quit confirmation | system alert *"Quit this quiz?"*, only when ≥1 answered |
| No search match | one line: `Nothing matches "…"` |
| A drill or setup that cannot build | Start disabled, one line saying why — never an alert |
| Delete-history confirmation | system alert with the count |

**Q-11 · The typed-miss diff note.** *Found:* the mock and guide show *"It diverges at letter 4…"* and *"you wrote a fatḥa, it takes a ḍamma"*; **neither exists in the prototype**, which only underlines.
**Assumes:** always *"It diverges at letter N."*; name the marks only when the two clusters differ by exactly one ḥaraka, from a small declarative table; any richer prose comes from a matching tip.

**Q-12 · Tables search.** *Found:* the prototype searches the **whole** lexicon, including 30 flagged-off mahmūz/lafīf roots that then open onto *"no chart"*; caps at 8 results; orders by authoring order.
**Assumes:** **playable types only** (136 roots); a scrolling list in **Arabic alphabetical order by root**; no cap.

**Q-13 · Practice — empty axes, forms, Derived nouns.** *Found:* the pool treats an empty **Form** or **Verb type** row as *"all"* but an empty **Tense** or **Voice** row as *"none"* — an unstated default masking absence; the mock's Form row shows only I–IV and X; *Derived nouns* have no chart.
**Assumes:** **an empty axis admits nothing** (count 0, *"Nothing — widen the selection"*, Start disabled) for every axis; the Form row offers **I–VIII and X**; choosing *Derived nouns* **hides the chart scope**.

**Q-14 · One term for voice.** *Found:* screenshot 08 prints `maʿrūf مَعْلُوم` — a transliteration that does not match the word beside it (`design/README` says so itself: *pick `maʿlūm` or print `مَعْرُوف`*).
**Assumes:** **`maʿrūf`** (what every chip already says) and print `مَعْرُوف` wherever an Arabic half is shown. The voice-question options read *"active — doer is known"* with `مَعْلُوم` today — change to `مَعْرُوف`.

**Q-15 · Type.** *Found:* the prototype's `arabicTextSize` (default `large`) is a read-only row; iOS wants Arabic to follow **Dynamic Type**; the design's sizes are fixed px. **Newsreader** is named for English meanings but is not an iOS system font and nothing says it is bundled.
**Assumes:** Arabic scales with Dynamic Type; keep **one** in-app *Arabic text size* setting that feeds the Arabic size (default Large); **bundle Newsreader** (SIL OFL) beside Scheherazade New, with both licences reachable from About. *If you would rather use a system serif, say so — it changes the reading's look on every screen.*

**Q-16 · Streak day boundary.** The prototype keys days by UTC date. **Assumes:** the user's **local calendar day.** (A correction, not a preference — listed so you can see it.)

**Q-17 · Carried over — not product, but the plan needs them.**
- **Q1 — what gates the corpus freeze?** Freeze over five engines and regenerate later (recommended) · hold the port for all seven · treat mahmūz/lafīf as a separate effort. Blocks the **engine port** (B3), not the UI. Full statement: `docs/TECHNICAL_PLAN.md`, *Open decisions* #1.
- **Ship gate for known-wrong cells** (`reference/content.md`): decline them or fix them before release.
- **`trans` audit** across the lexicon (`ظَهَرَ` is wrong today) and the `produce-final-haraka-is-the-irab` tip bug.
- **Verify the 14 quotes** against primary sources before release.
- **App name** ("Sarf Quiz" is a working title) and **app icon** — none yet.
- **Commit the design toolchain** as `design/tools/` — an open offer you have not answered; without it `design/midad/` cannot be regenerated and hand-edits are lost.
- **`design/midad/` cites documents that no longer exist** (`PRODUCT_SPEC §5.6`, `ROADMAP B3`, `ROADMAP A2 · Q5`, …). It is generated, so I left it alone; regenerate it, or say and I will patch the references by hand.

**Q-18 · Success metrics vs "no analytics".** *Found:* the old spec measured success by **activation** (% of installs completing a quiz on day 1), **retention** (D7 return; quizzes per user per week) and **quality** (average score trend per cohort); later, free→trial and trial→paid. v1 has **no analytics SDK, no accounts, and an App Privacy label of "Data not collected"** — so none of the in-app ones can be measured.
**Assumes:** nothing is collected in-app in v1; the only numbers you see are **App Store Connect's own** (installs, retention, sessions). *Alternative:* an opt-in, aggregate, first-party counter — which changes the privacy label, so decide before it is filed.

---

## Raised by user testing — 2026-12-06

Each was **built** with the default shown, and each is a product call, not a bug. D-83 to D-90 are the decisions behind them.

**Q-21 · The *Explain buttons* setting's default.** The button said *Why?* until D-108. *Found:* D-85 says the buttons sit behind a setting you can turn off, and does not say which way it starts.
**Assumes:** **on**. *Alternative:* off, so the card is as it was and a student who wants the explanation turns it on in More.

**Q-22 · What the *Explain* card shows when a row has more than one wrong chip.** *Found:* (a) to (d) of this question, the single picks with no word, are answered (above). Left is (e): two or more wrong chips on one row would make two or more words, and the column has room for one.
**Assumes:** the chips and the tip, with **no words**. A row with neither a tip nor a word has no button.

**Q-23 · Does a second tap on the Tables tab also reset the pickers and close a comparison?** *Found:* D-88 says a second tap goes back to the empty search. The same tap could also leave the pickers and an open comparison as they were, as tapping the verb's bar does.
**Assumes:** **yes, it resets everything a first open has**: pickers back at māḍī maʿrūf marfūʿ, no table, no comparison, and a typed term cleared. *Alternative:* reset only the search. Then the next verb would open in muḍāriʿ majhūl if that was the last choice, and a comparison would reopen on it.

**Q-24 · *Write the word* with the keyboard up.** *Found:* the card and the field do not fit together, even on a large phone. Measured on the iPhone 17 Pro, the room between the bar and Quit/Check is 365pt and a present word's card is 411pt high. On the smallest phone the room works out to about 275pt, enough for the field and the hint and about two rows.
**Assumes:** **(a)** the card scrolls so the hint and the field show, plus the card's last rows; the root and first rows scroll off, and the student scrolls up to read them. *Alternatives:* **(b)** use the compact card while the keyboard is up (32pt rows, no label, smaller tiles; saves about 80pt); **(c)** put the facts in one line over the field while typing (*Form I · present · maʿrūf · marfūʿ · he*). Build (b) if testers miss rows.

**Q-25 · The first-question callouts: five small calls.**
(a) *Step 3 after a right answer.* The brief had a step 3 for a miss only. A right-answer step was written (*The sheet sums it up*) so a student who is right first time still finishes the guide. **Assumes:** keep it. *If dropped,* a right first answer ends the guide at Continue.
(b) *What steps 3 and 4 point at.* The *Explain* button and the sheet's *See why* tab sit inside design-system components with no anchors, so a step points at the whole first missed row, or the whole sheet. **Assumes:** that. *Anchors inside the components* would let it point at the button and the line.
(c) *The keyboard waits* on *Write the word* while steps 1 and 2 show, so the card has room; it rises when they clear. **Assumes:** waits. *Alternative:* it rises at once.
(d) *Same setup again* shows callouts if the quiz type was never seen. **Assumes:** yes; History's question screen has none because it is not the Quiz screen.
(e) *The dim on Night* is faint against the near-black page; the gold outline still marks the target. **Assumes:** one dim (black at 50%), as no scrim token exists. *Alternative:* a stronger Night dim through a new token.

**Q-26 · Where *See my weak spots* opens.** **Assumes:** the Stats page is **pushed over Home**, and Back returns to Home. *Alternative:* switch to More and push Stats there, where More's own row opens it.

**Q-27 · Looks built from a guess, to confirm.** Each was drawn with the default shown because the type or colour the mock-up asks for is not in the design system.
(a) *Home's sentence* is in the reading style (serif italic); the mock-up has 20/27 upright. **Assumes:** italic. *Alternative:* add an upright style.
(b) *The picked word's differing letters on the Explain card* are in the red `sign` ink; Midād's `wrong` is a neutral grey. **Assumes:** red, to match the mock-up.
(c) *The bare example word on the Write-the-word hint* is faint and **not struck through**; the mock-up strikes it. **Assumes:** no strike, as the cross already says it is wrong and a line sits above Arabic letters.
(d) *The hint's cross colour* is Midād's grey `wrong`, as the answer chips use; (b) uses red. **Assumes:** grey.
(e) *The empty field's placeholder* (*Type it with its ḥarakāt*) is drawn in the field's Arabic face at 28pt, so its Latin letters look large. **Assumes:** as is; a smaller sans placeholder is a change to the shared typed-answer field.
(f) *The welcome's title* is in the app's screen-title style, not 28/34, and its step-2 pill reads *they (m, 3+)*, the glossary's label. **Assumes:** both.

---

## Raised by the Explain card review — 2026-12-11

Each is **built** with the default shown.

**Q-28 · An unlisted Form I is not built.** *Found:* D-110 builds a form the verb isn't listed in. Form I needs its bāb for the vowels, and a verb with no Form I in the list has none, so its word would be a guess.
**Assumes:** the box says *not a form we list for this verb*, with no word.

**Q-29 · Two right answers and one wrong pick: what heads the right column?** *Settled by D-126: Right answers.* *Found:* *It is* stands over two chips when a row has two right answers (manṣūb picked for تُحَلَّيْنَ, which is marfūʿ and mabnī).
**Assumes:** it reads *Both are right* (*All three are right* for three), over the chips and the word, which stands bare when the answers would put different things in front of it. *Alternative:* the half-right card's list (D-109) in that column, which is narrow for it.

---

## Raised by the new student flow — 2026-12-21

Each is **built** with the default shown. The decisions behind them are D-141 to D-152.

**Q-30 · A student who was never asked.** *Found:* someone updating has nothing saved about what they have covered.
**Assumes:** they are asked once, at launch, with the level question. Until they answer, every screen is as it was before this feature. "Never asked" is kept apart from "covers everything". *Alternative:* treat them as advanced and don't ask.

**Q-31 · The common verbs are Form I only.** *Found:* the set is 22 sound verbs in Form I. A student on it who adds a kind of verb or a form has to be asked something wider.
**Assumes:** adding either one leaves the set for **all sound verbs**. A beginner who adds *Doubled* gets all sound verbs and the doubled ones. *Alternative:* keep the common verbs and add only the new kind, which needs a plan that can hold both.

**Q-32 · Where lafīf and hamzated verbs go on the list.** *Found:* neither can be played in v1, so neither shows.
**Assumes:** once released, lafīf is part of **Weak**, and hamzated gets **its own row**. *Alternative:* a row for each.

**Q-33 · One tense's passive brings the other's.** *Found:* a plan is tense × voice × iʿrāb (D-39). It can't say "the present, and the past passive only".
**Assumes:** a student who covered one tense's passive can be asked the other's. It is a **named trade-off in the code**. On the first list it can't happen, since *The passive* is one row; it takes adding one passive from the sheet. *Alternative:* narrow the words table by table.

**Q-34 · What Practice opens with ticked.**
**Assumes:** **everything covered**, unless everything is covered. Then it opens on today's defaults (Sound, Forms I, II, X, māḍī and muḍāriʿ, marfūʿ, maʿrūf). So an advanced student who unticks one form on the list finds every other choice ticked in Practice. A table added later is ticked whole, even where its tense or voice had been unticked. *Alternative:* open on today's defaults less what is not covered. An intermediate would then find manṣūb, majzūm and Doubled there but not ticked.

**Q-35 · Home's quick practice for a part-way student.**
(a) *What Start gives.* **Assumes:** one mix of everything covered. *Alternative:* a switch between the newest topic and everything so far.
(b) *Only derived nouns covered.* Quick practice is always *Break down the word*, which has no words then. **Assumes:** Start is off and says *Quick practice asks verb tables. Add one to start.* *Alternative:* it becomes a derived-noun quiz.
(c) *The past and derived nouns covered.* The card says *The table you’ve covered.* over *2 of 7 tables covered*, because the mix asks only the past. **Assumes:** as is. *Alternative:* reword one of the two lines.
(d) *All seven tables covered, but not every verb or form.* **Assumes:** the link reads *Add verbs*, though the sheet it opens has the forms too.

**Q-36 · Back from the list to the level question.** *Found:* the approved page had no way back after *Continue*, so a wrong level could be put right only from More.
**Assumes:** a **Back** button on the list, on a first launch too.

**Q-37 · The order topics are offered in.** *Found:* nobody has checked the order against a syllabus.
**Assumes:** tables: the past, the present, manṣūb and majzūm, the command, the past passive, the present passive, derived nouns. Verbs: sound, doubled, assimilated, hollow, defective, then Forms II to VIII and X. Every kind of verb comes before the first form, so a student taught Form II first opens the row to find it. The order only decides which card shows first.

**Q-38 · Derived nouns have no row on the list.** *Found:* the approved list has four chart rows. So an advanced student can't untick derived nouns. With every chart unticked Start stays on, because derived nouns are still covered.
**Assumes:** no row. They are added from the sheet. *Alternative:* a fifth row, *Derived nouns*.

**Q-39 · The list opened again from the app.** The approved page drew only the first time.
(a) *Done.* **Assumes:** it stays on the screen the list was opened from. *Alternative:* go to Home, as Start does.
(b) *A row covered in part.* **Assumes:** unticked, with a small line saying which part (*marfūʿ only*); a tap covers the rest.
(c) *A student on the common verbs.* **Assumes:** *Common verbs* shows as *Included* above Sound. Ticking a kind and unticking it goes back to them while Form I is the only form.
(d) *I’ve covered more.* **Assumes:** the level saved is intermediate, since that is the list it opens.
(e) *Customize.* **Assumes:** it opens the rows in place, and a chevron folds them again. *Alternative:* a page of its own.

**Q-40 · Looks that differ from the approved page.** Midād decides sizes, colours and controls, so these are built its way.
(a) **Add** is outlined; the page has it gold. **Assumes:** outlined, as gold is kept for a screen's one main button.
(b) *Ticks* are the app's square box; the page has them round. **Assumes:** square.
(c) *The one table on a beginner's Which charts card* is a one-line pill with its first three words, as on the page. A taller card with its term and boxed words was built first and dropped, because its closed line sat under the floating row. **Assumes:** the pill.
(d) *The sheet* has a **Done** button, a sans title and a down chevron that folds the rest again; the page has only a grab bar, a serif title and a row with *›*. **Assumes:** as built, to match Practice's pop-up and cards.
(e) *Links under the lists* are underlined; the page has gold text. **Assumes:** underlined.

**Q-41 · Practice for a part-way student.**
(a) *A card with nothing to choose* does not open. **Assumes:** that, as the page draws it.
(b) *Only derived nouns covered.* **Assumes:** *Derived nouns* is the only kind of question offered, since the others have no words.
(c) *With Derived nouns picked*, the third card keeps its closed line for tables. **Assumes:** yes, so a table can always be added from Practice.
(d) *The line under Break down the word* still names form, tense, iʿrāb, voice and doer, some of which a beginner has not met. **Assumes:** unchanged.

**Q-42 · The common verbs: words and meanings to check.**
(a) *لَعِبَ was added by hand:* لَعِبَ يَلْعَبُ, maṣdar لَعِب, intransitive, *to play*. **Assumes:** right, and marked unverified until you check it.
(b) *Some first meanings are odd for a beginner:* نَظَرَ *to perceive with the eyes*, حَكَمَ *to pass judgment*, دَرَسَ *to learn*, حَفِظَ *to preserve*. **Assumes:** unchanged. *Alternative:* plainer ones (*to look*, *to judge*, *to study*).
(c) *قَتَلَ (to kill) is the first word on the sheet's All sound verbs card.* The words are the first three of the lexicon outside the common set. **Assumes:** kept. *Alternative:* choose the three by hand.
(d) *The pill shows كَتَبَ نَصَرَ خَرَجَ*, the first three in the lexicon; the page has فَتَحَ third. **Assumes:** as built.
(e) *The example words* for manṣūb and majzūm are يَكْتُبَ يَكْتُبْ يَكْتُبُوا, and for derived nouns كَاتِب مَكْتُوب كِتَابَة. **Assumes:** those.
(f) *Form I's pattern on the list* is فَعَلَ, by كَتَبَ's vowels; Practice's chip says مُجَرَّد. **Assumes:** فَعَلَ, as the page has it.

**Q-43 · *Drill these now* ignores what is covered.** *Found:* the Stats page's weak-spot drill takes every tense, voice and iʿrāb, so it can ask a table the student has not covered. It is a named future fix in the code.
**Assumes:** left as it is for now.

**Q-44 · Wording to confirm.** Sentences not on the approved page are drafts. Each screen file quotes its own.

| Where | Drafts |
|---|---|
| The list | the three *Pick at least one …* lines · *Done* · *Back* · *Choose a different starting point* · *marfūʿ only* and its like · *None picked* |
| Home | the lines naming the verbs and forms · the three lines when Start is off · *Add verbs* |
| Practice | the closed line's words · the shorter helper lines · the two tour lines for a card with nothing to choose |
| The sheet | *All sound verbs* · *Nothing left to add. …* · the counts in the row |
| More | *What you’ve covered* · *The charts, verbs and forms you’re asked* |
| Results and History | *What you’ve covered*, the name of Home's mix |

*The levels' Arabic names* (مُبْتَدِئ · مُتَوَسِّط · مُتَقَدِّم) are in the glossary and shown nowhere. **Assumes:** the cards keep an example word in their place, as the page has it.

**Q-45 · Remove the welcome's old example?** *Found:* the يَكْتُبُونَ example is still in the code for one iʿrāb tip that no screen shows and one test uses.
**Assumes:** kept, with a named future fix. *Alternative:* remove the example, the tip function and the test together.
