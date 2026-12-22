# Work log

One entry per working session, newest first. High level only: what was done, and where it is. The detail lives in
the commits, the cards and the plans.

Before 2026-11-04 there is no log. `git log --oneline` is the record up to S0.8 (`7736838`).

---

## 2026-12-21 — review page: after Check, getting students to look at the mistake

After your user testing: people tapped Continue without looking, tapped the mistake itself, and missed that a row can
take several answers.

- **Review page** at `.lavish/quiz-after-check/`: why it happens today, on real screenshots, and three questions. The
  phone at the top plays each version.
- **Suggested:** the gold button opens the mistakes one by one; the whole missed row can be tapped, with a filled
  Explain button; "select all that apply" is made readable and the hint says some rows take more than one answer.
- **Also found:** on *Write the word*, a wrong answer never shows the right word unless the sheet is opened.
- **Your pick:** the gold button opens the mistakes, with a Skip.
- **Round two**, on the same page: ways to move between mistakes, and buttons that get the bottom card opened (*Show
  details* and *See mistakes*). Suggested: *See mistakes* opens the bottom card itself, with a tab for each mistake and
  one for the details, in place of the pop-up.
- **Your picks:** a filled Explain button, and saying "select all that apply" clearly.
- **Round three**, on the same page: eight more ideas, three of them from your scroll and four-button ideas, each
  playable, with the taps each one takes. Suggested: *Words in the answers*, where the wrong pick and the right answer
  grow to show the word each makes. All the comparisons show without a tap, and going on takes one.
- **Your notes on round three:** the rows must look the same before and after Check; Explain, or tapping the row, opens
  only that mistake; keep the details; mix *Open on the first mistake* with *One comparison for everything*.
- **Round four**, on the same page: rows that keep every box, and a phone where you mix the parts yourself: what the card
  shows (six ways), what the gold button does (five), where Details is (four), and whether the title and word move.
  Suggested: the gold button opens the card, with the whole-word comparison on top and the mistakes to swipe under it.
- **Your mix:** the gold button opens the mistakes, a Mistakes and Details switch at the top, nothing above the rows
  moves, and the hint is just "Answer every row, then tap Check." The card joins *Whole word on top* with *All at once*.
- **Round five**, on the same page: three ways to draw that joined card, with one to five mistakes to try. Suggested: the
  whole word on top, then one line for each mistake.
- **Your pick:** the whole word on top, then a line for each mistake. The whole word stays even when it repeats a line.
- **Round six**, on the same page: showing that a line can be tapped (three ways), what goes between the two words in place
  of the arrow (vs, ✕ and ✓, joined), and the heading (*Form*, *Incorrect form*, *Form: I, not III*). Suggested: an
  Explain button with the first tip already open, ✕ and ✓, and plain *Form*.
- **Your pick:** lines with an arrow button, ✕ and ✓, plain *Form*, a setting for the whole word on top, and only a
  divider between the lines.

**Built in the iOS app**, on `main`. Spec: D-153 to D-155, which replace D-72's folding rows.

- **Rows:** Check moves nothing. A missed row has an outline and a gold Explain, and can be tapped anywhere.
- **The card:** the gold button is *See 3 mistakes* until they are seen, then Continue. Opened, it has *Mistakes* and
  *Details* tabs. After a right answer, *Show details*.
- **Setting:** *Compare the whole word*, in More → Study, on by default.
- **Engine side:** the word all the picks make together, in SarfQuiz (`wholeAnswerWords`).
- **Same buttons on *Write the word*** and the tapped questions; their layout is as it was.

---

## 2026-12-16 (later) — welcome animation, clearer empty Practice setups, polish

Your requests in chat, built uncommitted in the main folder (D-128 to D-134):

- **Welcome:** plays itself in: the wordmark, the tagline, then each point in turn, settling with all three above
  Start; point 3 lost its tip. A tap moves it on; Reduce Motion and VoiceOver get the settled screen.
- **Practice:** an empty setup names the first row to tick ("Select a tense"), the ⓘ turns gold, and its pop-up says
  why in full and lists each card's picks. Open cards' helper sentences are a step smaller. The tour leaves the tab
  bar clear and usable, and waits on other tabs.
- **Quiz:** behind a callout the screen is blurred too, except the word's card, the target and the callout. The answer
  sheet's report button reads "Report an error".
- **Home:** the Quick practice switch is taller with each drill's Arabic; more room between sections.
- The welcome and Home pieces were built by two subagents in worktrees and applied here.
- **Then (D-135 to D-139):** Practice's setup button is a question mark; the Explain card shows a mabnī pick as
  *mabnī* with a *no iʿrāb* tag and breaks its line between phrases; its right-answers list says *2nd person*; Results'
  mistake cards give the verb's one meaning; and the table opened from a Gender, Person or Number card marks the
  picks (filled, also right, crossed) like the Pronoun card's. Two more subagents built the Explain card and table parts.

---

## 2026-12-16 — Practice: a first-visit tour, so the cards read as one quiz

A tester read each Practice card as a separate test. A review page had six options (`.lavish/practice-clarity/`);
you picked F, a first-visit tour, and wrote its copy over four rounds there.

- **Built and merged to `main`:** seven steps (six for Derived nouns, one fewer with the ⓘ off), everything but
  the box and the lit part dimmed and blurred, the third card opened by the tour on step 5. Recorded as D-127 and in
  the Practice screen spec.
- The quiz callouts' drawing (dim, outline, card, placement) moved to `DesignSystem/Components/Guide*`, shared by
  both guides; the quiz's own steps are unchanged. `QuizGuideEnding` is now `GuideEnding`.
- Checked on the simulator in Paper and Night, step by step.

---

## 2026-12-15 — user testing, round 5: your picks built

`u/ut5` fast-forwarded into main. Everything else is on branch `u/ut5-all` (five branches merged), not in main yet.
Nothing pushed. The whole app suite passed on it before round 3 (1,514 tests); round 3's suites pass on it too.

- **Walkthrough and tagline:** your copy edits, word for word.
- **Answer sheet:** a labelled pull bar as the sheet's top edge on every answer (*See why* / *See the word*); a dim
  and blur behind the Explain card, as design tokens; the table from an Explain card marks your picks in its cells
  instead of squeezing the card above it. Spec D-120 to D-122, ledger D164 to D166.
- **Results:** score first, a ring and a bar per row, short mistake cards that open the quiz's Explain card; *Stopped*
  when quit; no longer scrolls under the clock. Spec D-123, ledger D167.
- **Report a problem:** the form, a Google Form sender (Send is off until the form exists), a row in More, a faint
  line under a Tables chart, a faint speech-bubble icon in the quiz bar, and an outlined button at the end of the
  opened sheet. Spec D-124, ledger D168.
- **Practice:** the ? leaves the title; an ⓘ starts the floating row, before the length and Start. Spec D-125, ledger
  D169.
- **Design rounds 2 and 3:** `.lavish/user-testing-5/round2.html` and `round3.html` (untracked).
- **From your two photos:** the Explain card's right column reads *Right answers* over two or more right pronouns
  (was *Both are right*; spec D-126, ledger D170). Voice had no tip for سُجُّوا because that cell is marked not
  written: 128 voice and 126 iʿrāb cells are, which you're writing in the tip editor.
- **Waiting on you:** the Google Form (its link and four field ids).

## 2026-12-15 — user testing, round 5: fixes, tips on ف ع ل, and a page of designs to pick

On branch `u/ut5` (with `u/ut5-fal` merged in). Not merged into main, not pushed.

- **Fixed:** a lightbulb beside every tip; no scroll bar in the answer sheet; the See why chevron moves with the
  sheet instead of trailing it. Quit, once something is answered, now shows the summary with *You stopped after 7 of
  20.* Spec D-116 and D-117, ledger D160 and D161.
- **Tips on ف ع ل:** 430 tips about a sālim word use ف ع ل in the example and the sentence. Weak, muḍāʿaf and mahmūz
  tips keep a real verb; the muʿtal pronoun tips are left for you. Spec D-118, ledger D162.
- **Report an error:** decided as an in-app form posting to a web service (D-119, D163). Nothing built yet.
- **Designs to pick:** `.lavish/user-testing-5/` (untracked): walkthrough copy to edit, the pull-up tab on every
  answer, the Practice ? at the bottom, the Explain card over the full table, dimming in Night, where Report sits and
  which service, and three Results directions.
- Tests, the parts touched: SarfQuiz cover and run 105, the app's Results, quit, sheet and history suites, SarfTips
  133, the tip editor 14. All pass. Played in the simulator: tips, scrolling, the chevron on video, Quit to Results.
- **Waiting on you:** the two photos in your Photos app (pronoun 1 right 1 wrong; Voice has no tip), which this session
  couldn't open.

## 2026-12-12 — every tip rewritten after the owner's own ṣarf notes

On branch `u/tips-from-notes`, by three Opus agents: the pronoun tips, the form tips, and the rest. Merged into
main the same day, after ism ẓarf and ism āla. Not pushed.

- **How they read:** the sign first, then why (mostly pronunciation), with the form that doesn't work beside the one
  that does, and the notes' verbs as examples. The rules are in `ios/Packages/SarfTips/README.md`.
- **The breakdown:** muḍāʿaf, mithāl, ajwaf and nāqiṣ get a box and a reason of their own where they do something of
  their own. 626 tips became 878, with the ism ẓarf and ism āla tips put the same way.
- **Checked** against all 709,250 words of both lexicons.
- **Found, not fixed:** about a dozen imported nāqiṣ verbs are conjugated wrong (يَمْشِوْنَ, نَشِوَ, تَضْحُيْنَ); Write the word
  gives no tip for دَعَوُوا typed for دَعَوْا.
- Cards: `docs/max/cards/notes-pronoun.md`, `notes-form.md`, `notes-rest.md`.

## 2026-12-12 — ism ẓarf and ism āla join the derived nouns

Built on branch `u/ism-zarf-ala` and merged into main the same day. Not pushed.

- **Ism ẓarf:** every Form I verb has one, by rule (مَكْتَب, مَجْلِس, مَوْعِد, مَكَان, مَجْرَى), with 22 stored exceptions (مَسْجِد).
- **Ism āla:** 173 verbs have one, each a real word with its English (مِفْتَاح "key"). The rest are never asked for one.
- **In the app:** two more chips in Practice, five options for a Form I word in *Which derivative*, and both nouns in
  *Pick the derivative*. Two kinds spelled alike, such as مَبِيع, are both right.
- **Tips:** six new drafts for the new mix-ups, and two old ones reworded because they were no longer true.
- Spec D-114 and D-115, ledger D157 and D158, choices 149 and 150. Card: `docs/max/cards/ism-zarf-ala.md`.
- Tests, all passing: app 1,512, SarfQuiz 940, SarfCore 506, SarfTips 122. Played in the simulator.
- **Left:** read the tool nouns, the exceptions and the new tips. Lafīf verbs still have no words.

## 2026-12-12 — tips: five matrices, one package, and a page to edit them

Built on branch `u/tip-matrices` by Opus agents in four units: the package, the editor, the content and a whole-app
test, and merged into main the same day. Not pushed.

- **The matrices:** pronoun, form, voice, tense and iʿrāb. Each square is what it was against what was picked. Pronoun
  and form are new, with 239 and 204 drafted tips. Voice has two new ones; the rest keep their words.
- **The code:** everything about tips is in `ios/Packages/SarfTips`, and the app makes two calls to it. The words are
  JSON files, which replaces D114 (Swift only).
- **The editor:** `tip-editor` in `.claude/launch.json`, port 4175. It shows each matrix with real words, saves into
  the app's files, and keeps count of what you have checked.
- **Fixed on the way:** the لَنْ and لَمْ tips in Pick the verb from its meaning show only when the particle was the
  mistake.
- Ledger D154 and D155, choices 146 to 148. Cards: `docs/max/cards/tips-*.md`.
- Tests, all passing: app 1,511, SarfQuiz 933, SarfCore 498, SarfTips 119, editor 14. Played in the simulator.
- **Left:** read the drafts; some Voice and Iʿrāb boxes have no tip; Write the word calls one ending typed for another
  wrong letters.

## 2026-12-11 — the tip matrices, reviewed on a page (nothing built)

- A page comparing three layouts for the pronoun tips, then a "Latest" section with the five matrices, their
  dimensions and what each is for. Two would be new: pronoun by pronoun and form by form. Voice, Tense and Iʿrāb stay
  as they are. No layout is decided yet. Page: `.lavish/tip-layouts/index.html`.

## 2026-12-11 — the Explain card: every reading counts, and the card always says something

Built on branch `u/why-card` by Opus agents in six units: `why-words`, `why-readings`, `why-table`, `why-half`,
`why-label` and `why-stack`, and merged into main the same day with round 4. Not pushed. Review page: `.lavish/why-card/`.

- **Grading fix:** a word's other readings are looked for in every iʿrāb in the quiz, not only the chart it was drawn
  from. تُحَلَّيْنَ now takes marfūʿ and mabnī. Only nāqiṣ presents change, and answers already saved keep their marks.
- **The card:** a wrong pick shows the word it makes, a made-up word marked as one, or a line saying why there is none.
  A half-right answer gets one list of the right answers, each with its word.
- **The button** says Explain, not Why?. The More setting and the first-quiz callout follow.
- **Full table:** a هُنَّ or أَنْتُنَّ present always opens the marfūʿ table, with a line saying the word is the same in all
  three. The cards for Pronoun, Gender, Person and Number open the table too, stacked with the card.
- Spec D-106 to D-113, ledger D146 to D153; Q-22 answered but for one case, Q-28 and Q-29 new. Cards:
  `docs/max/cards/why-*.md`.
- Tests on the merged branch, all passing: app 1,511, SarfQuiz 1,095, SarfCore 498. A missed card was played through in
  the simulator.
- **To confirm:** the answer sheet for تُسَامِي still lists only the pronouns of the chart it names (D-99), though the card
  now counts أَنْتِ too; whether خوف gets its English verb parts, so خِفْتَ can show its two meanings.
- **Left:** the new sentences are drafts. Tips go by the word, not by what was picked, so a Form tip may explain another
  form. The web prototype keeps the old rule.

## 2026-12-11 — user testing, round 4: Practice, Tables, the mistakes reset and the pronoun question

Built on branch `u/ut4` in three units by Sonnet agents, and merged into main the same day. Not pushed.

- **Practice:** Derived nouns can be narrowed to ism fāʿil, ism mafʿūl or maṣdar, in the third card. Iʿrāb and Voice
  stay in place, greyed out with a reason, so the page no longer jumps. "This setup asks" is a pop-up behind a ?
  button beside the title, with no word count; its setting shows or hides the button.
- **Tables:** nothing typed shows eight common verbs and a line saying to search. A search shows its first 50 matches.
- **Stats:** the reset clears the common mistakes too. Delete my history also closes a Stats page left open under Home.
- **Pronoun question:** asked in full when a card asks three or more things, split into gender, person and number when
  it asks fewer. The More setting offers Auto, Pronoun and Split.
- Spec D-100 to D-105, ledger D140 to D145. Cards: `docs/max/cards/ut4-practice.md`, `ut4-lists.md`, `ut4-doer.md`.
- Tests on the merged branch: app 1,459 passing. SarfQuiz 1,049 with one failure, a stale expectation about one derived
  noun kind; updated, and its suite passes.
- **To confirm:** the pronoun counts as one of the three things; the ? button starts on; which eight verbs; the 50 cap.
- **Left:** ism ẓarf and ism āla need engine rules and verb data before they can be toggles (later versions list).

## 2026-12-11 — user testing, round 3: the welcome screen and the answer card

Built on branch `u/ut3` (two units, `u/ut3-welcome` and `u/ut3-sheet`) and merged into main the same day. The last
change, a line for each pronoun, was merged without a test run, at his word. Review page: `.lavish/user-testing-3/`.

- **Welcome:** one Start button, pinned to the foot, lands on Home. New headings. Step 3 draws the Why? card's two
  columns.
- **Mazīd fīhi drill** deals both voices, so its cards ask Voice.
- **Walkthrough:** a fourth step, on the answer card, for both quiz types.
- **Answer card:** "Not quite" is red (its own token). The readings line is gone. A "See why" tab with a bouncing
  chevron sits on the card's top edge after a miss. The card shows the root, the verb, the root's Form I verb for
  Forms II to X, and the facts as a labelled grid.
- **After his review, the same day:** step 3 reads "Learn from every mistake" and its tip has no Arabic. The closed
  card counts the mistakes and the open card shows a crossed chip for each wrong row, under the attributes. The
  Form I row is taken out again, with its fact kind, and so is the "takes no bāb" line. A meaning's cell is named
  Meaning. Step 3's line is shortened. Spec D-93 to D-97, ledger D133 to D137.
- **After his layout review, later the same day:** the card's top block is side by side. Root tiles over the verb
  on the left, the form (and a Form I verb's bāb) on a small line under the verb; the word large on the right with
  its pronoun's gender, number and person under it. The grid reads Tense, Voice, Iʿrāb. The "It follows" and
  "several readings" sentences are gone. A word that is several pronouns has a line for each. Spec D-98 and D-99,
  ledger D138 and D139. Options page:
  `.lavish/user-testing-3/card-options.html`.
- Cards: `docs/max/cards/ut3-welcome.md`, `docs/max/cards/ut3-sheet.md`.

## 2026-12-09 — two items put on the later-versions list

- Acting on the language audit, and a setting that turns the English labels on and off, are now in
  `product-spec/reference/later-versions.md` under *Label language*. Nothing is built. The setting reopens D-11.
- The four merged worktrees, their branches and the leftover Xcode build folders are removed.

## 2026-12-08 — the home-screen name, and three trial promo reels

- **Home-screen name is Abwab.** Only the display name changed; the bundle ID and code names stay Awzan.
- **Three silent trial reels** in `promo/` (Remotion, 1080×1920): "One Arabic word. A whole sentence."
  (يَسْتَغْفِرُونَ), "Three letters. One idea: help." (ن ص ر) and "This root appears 854 times in the Quran" (ع ل م).
  Counts are from the Quranic Arabic Corpus. No audio yet; where it stands is at the top of `promo/README.md`.

## 2026-12-09 — the doer row is called Pronoun, with a lever for Subject

- "Who the doer can be" reads **Pronoun** wherever the row is named: quiz card, Why? card, answer sheet, Results,
  History, Practice's This setup asks, Stats. The Write the word card's "Doer" fact and Stats' short name follow.
  Stats' heading "Who the doer is" reads "By pronoun".
- A developer lever in More, "Doer row name", switches the word to **Subject**. It starts on Pronoun.
- How: a `DoerRowName` value in SarfQuiz, passed into the glossary's labels from the setting. Never saved.
- The options page is `.lavish/doer-wording/index.html` (in the main folder, not committed).
- Spec D-92, ledger D132. Card: `docs/max/cards/ut-doer.md`.
- Merged into main on 2026-12-09 together with the two entries below. On the merged tree: app 1,403, SarfQuiz
  1,019, SarfCore 494, web smoke 548, all passing. Not pushed.
- **Left:** pick Pronoun or Subject, then the lever goes (`FUTURE FIX, one word for the doer row`). The saved note
  "One written form, several readings: who the doer can be." keeps the old phrase. Sentences still say doer.

## 2026-12-09 — Results loses "Drill these again"

- After user testing, the Drill these N again button is gone from Results. Same setup again and Done stay.
- App only. The replay behind the button stays in SarfQuiz with no screen calling it; the debug history seeder
  still seeds such sessions, and saved ones still show in History.
- Spec D-50 marked changed; ledger D131. Card: `docs/max/cards/ut-drill.md`.
- Merged into main. 39 tests in the five suites touched pass. The screen itself was not
  looked at in the simulator.
- Decided: the unused replay path stays.

## 2026-12-08 — future fixes: the small ones done, the rest given one name each

- Read all 92 `FUTURE FIX` comments. 27 are cleared; 65 remain, every one named.
- **Done, nothing a student sees changes:** one copy of each test helper in SarfQuiz and the app; counts and
  percentages, the quoting rule and the chart label each in one shared file; `CategoryAccuracy` moved to Results;
  the unread `readAt` dropped; one seeded random for the dump tools (fixtures byte-identical).
- **VoiceOver only:** ∞ is read as "Endless"; a greyed-out comparison preset reads its reason.
- The gallery page "Practice · setup bar" is now "Practice · floating Start row" (id `start-row`).
- Cards: `docs/max/cards/ff-pkg.md`, `docs/max/cards/ff-app.md`. Merged into main.
- Tests: app 1,385, SarfQuiz 1,018, SarfCore 494, web smoke 548, all passing.
- **Undone:** the engines' stem types had been moved into `GrammarTypes.swift`. That broke a design decision
  (each verb type keeps its own types, `TECHNICAL_PLAN` A.2), so it is reverted. The four comments that asked
  for that move are deleted.
- **Left:** the new names to confirm (on the cards); VoiceOver not listened to; the 65 kept fixes, most of which
  change a look or a behaviour and need the owner.

## 2026-12-07 — user testing, second round: wrong ḥarakāt, the charts card, a language audit

- **Write the word:** a typed miss marks every letter whose ḥaraka is wrong, not only the first. With an extra or
  missing letter it marks the wrong ḥarakāt before that point and the letter where the words part. The note counts
  the letters when there is more than one. Card: `docs/max/cards/ut-harakat.md`.
- **Practice:** the Which charts card stays in place, greyed out with a reason, for a derived noun quiz. The chart
  choices are kept. Card: `docs/max/cards/ut-charts.md`.
- **Audit, nothing built:** where the app uses English, transliteration and Arabic, in `docs/max/LANGUAGE_AUDIT.md`.
  94 concepts; 65 read differently from place to place; none shows Arabic everywhere.
- Merged into main from `u/ut-charts`; app 1,381 and SarfCore 494 tests pass. Not pushed.
- Decided: ledger D129 (ḥarakāt) and D130 (charts card, reason always shown).
- **Left:** the audit's twelve questions; the greyed card seen on the live Practice tab; a typed miss seen on the
  live quiz screen (the simulator has no Arabic keyboard); VoiceOver.

## 2026-12-07 — Practice redesign brought up to date with main

- `u/pr-merge` merged with main: the floating Start row and the setup-asks block kept; main's renames, Home, Stats
  and the imported lexicon kept. Fourteen conflicts resolved; the Start row and the block now wait for the first
  count, as the old setup bar did on main. Merged into main (`6f87a15a`), not pushed.
- ChipGroup's sentence is optional now, so main's Compare editor builds; its groups take the new heading style.
- SarfQuiz 1,018 and app 1,365 tests pass. The Practice tab was seen in Paper with the setting off (its default).
- Worktrees cleaned up: every merged or stale one removed; only `u-pr-merge` remains beside main.
- Decided: Tables' Compare editor keeps the new chip group heading (ledger D128).
- **Left:** the setup-asks block seen on a phone with its setting on.

## 2026-12-07 — user testing: Stats on for everyone, merged into main

- **Asked for:** turn Stats on, update the product spec, fix the bug, merge into main.
- **Stats is on in every build:** the `detailedStats` lever starts on (ledger D127, spec D-91, Q-20 closed). Home's
  See my weak spots row shows once an answer is saved; More has Stats and history and Show history.
- **Product spec updated** for it: decisions, open questions, overview, Home, More, later versions, history and stats.
- **Tests:** six app tests pinned Stats as off and were updated; the full app suite then passed (1,389 tests, 188
  suites). The packages and the web smoke were not rerun, since nothing of theirs changed.
- **"The bug":** I could not tell which one was meant. Nothing known is failing. The Appearance oddity an agent
  reported (a fresh install showing Paper picked) was a leftover in the agents' simulator, not the app; cleared and
  rechecked.
- **Merged:** `u/ut-merge` fast-forwarded into main (`d207ecaa`). Not pushed. The ledger and this log are still
  uncommitted, as before.
- **Left:** the smaller looks to confirm (spec Q-21 to Q-27).

## 2026-12-06 — user testing: five findings, designs to pick

- **Asked for:** a breakdown of five findings from user testing (Home, the name "Parse", the answer sheet nobody
  opens, Write the word, Tables), agents to do the work, and designs in Lavish for what is not clear cut.
- **Today's screens captured** in the agents' simulator (`.lavish/user-testing/shots/`, 29 shots), and the Tables
  search bug tried six ways: tab taps keep the term; picking a verb and reopening the search loses it.
- **Design page built** (`.lavish/user-testing/index.html`): options for each finding drawn in Midād, with my pick
  and eight questions.
- **You picked, on the page:** Home as three doors with fewer words; a welcome screen and a guided first question;
  "Break down the word"; Why? buttons on missed rows, behind a setting; Write the word as a labelled list; the
  search left empty, with a second tap on the Tables tab going back to it; majhūl struck through with a tinted
  reason. Decisions D117–D126 are in the ledger; the agents' common brief is `docs/max/UT_BRIEF.md`.
- **Home redrawn on the page** from your notes, in two states.
- **Built, on `u/ut-merge`** (nothing on main): six units, two agents at a time, each with a card in
  `docs/max/cards/ut-*.md`: Tables, the answer sheet's Why? buttons, Home, Write the word, the rename (Sonnet),
  the welcome screen and guided first question. Main's `ea38576a` is merged in.
- **Whole-app test:** SarfCore 478, SarfQuiz 1,005, web smoke 548 pass. The app suite ran 1,389 with one failure (a
  settings test that did not list the new Why? setting), fixed and rerun with its suite; the full suite was not run
  again after that.
- **Two fixes of mine on the way:** the short sheet's line is "Drag up to see why" (the longer one wrapped); the
  first callout says "Answer every row" (the doer row takes several).
- **Built screens on a page** (`.lavish/user-testing/built.html`). The product spec is being brought in line.
- **Answered on 2026-12-07:** Stats on for everyone, and merged (the entry above).

## 2026-12-05 — tips as a lookup, proposed

- **Asked for:** shorter tips, picked by a lookup on the mistake and the word, one for each missed row.
- **Measured today's tips** from the sweep fixture: 41 tips, 32 words on average, 21 kinds of trigger, a cap of two a
  card.
- **Proposal in Lavish** (`.lavish/tip-matrix/tip-matrix.html`): a table for each row of the card, with Voice worked
  in full as a draft.
- **You picked, on the page:** every cell written out (a grid for each mistake, no rule order); no tip where
  nothing is worded; one tip for every missed row, no cap; Swift only, the JS tips removed; the wording rules,
  with no size limit.
- **The page now holds that layout** and the build as eight units. Decisions D111–D116 are in the ledger; the
  agents' common brief is `docs/max/TIPS_BRIEF.md`.
- **Build started at your go:** Opus agents, each in a `u-tipgrid-*` worktree on its own branch, testing only its
  own changes. Unit 1 (the base types and the Voice grids) runs first, alone; then at most two at a time.
- **Unit 1 done** on `u/tipgrid-base`: a tip is its sentence, example and id; Voice has two grids (10 forms by 11
  verb types) and 7 tips; every other row answers none until its unit fills it. Its tests pass (18).
- **Unit 2 done** on `u/tipgrid-irab`: 13 Iʿrāb tips and six grids by pronoun and verb type. Its tests pass (17).
  It found a grading question: a word two pronouns share (تَرْمِينَ) takes only the drawn pronoun's state on the
  Iʿrāb row.
- **Unit 3 done** on `u/tipgrid-doer`: 47 doer tips (a grid of the pronoun it was for each tense, plus
  written-the-same tips) and small grids for Gender, Person and Number. Its tests pass (41).
- **Unit 4 done** on `u/tipgrid-form`: 18 Form tips (a grid for each tense, the form it was by verb type) and 11
  Tense tips (a grid by form for each pair of tenses). Its tests pass (28).
- **Unit 5 done** on `u/tipgrid-kinds`: tips for the five other question types (6 for which derivative, 18 for
  which form it is from, 39 for Write the word, 4 for Pick the verb from its meaning). Its tests pass (40).
- **Units 1 to 5 merged** on `u/tipgrid-merge` with no conflicts; all 226 tip tests pass there.
- **Held at 80% of the five-hour window** until it reset.
- **Web prototype's tips removed** on `u/tipgrid-web`: `js/tips/`, the dump tool and 37 tip assertions; smoke is
  546, generated words unchanged.
- **Unit 6 done** on `u/tipgrid-screens`: the answer sheet shows a tip under each missed row's name with no cap;
  History shows the same; Results shows the first; Stats reads the new lookup. Seen in the agents' simulator, with
  screenshots in `docs/max/cards/tipgrid-screens-shots/`.
- **All of that merged** on `u/tipgrid-merge`, with the product spec's "two tips at most" lines changed to match.
- **Old Swift tip table removed** on `u/tipgrid-remove` and merged: the trigger table, `tips.json` and eight test
  files; three tests that held other facts were kept and pointed at the new lookup. 155 tip tests pass on the
  merged branch; the 189 tip ids are unique.
- **Unit 8, the whole-app test, found no regressions** on `u/tipgrid-merge`: SarfCore 478, SarfQuiz 967, the app
  suite 1,329 and the prototype's smoke 546 all pass; parse cards with one to seven rows missed, Results, History,
  Stats, derived nouns and Match the meaning were seen in the simulator. Not seen there: Write the word (the
  simulator has no Arabic keyboard) and "which form it is from". Its card lists four tips that read as
  misleading, a text-direction question, and the sheet's header breaking at the largest text size.
- **Where it stands:** the whole rebuild is on `u/tipgrid-merge` (57 commits on `e94801c1`); main is untouched.
  Every tip is a draft for you to read, and each unit's questions are on its card. Each row's report is `docs/tips/<row>.md` on its branch; each unit's questions are on its card
  in `docs/max/cards/`. Nothing is on main.
- **2026-12-06, a review page:** `.lavish/tip-review/index.html` lists all 189 tips, read from the Swift tables,
  with the 35 open questions from the cards and the 45 code choices to veto. A tip can be reworded or dropped on
  the page and each question has an option either way. 
- **2026-12-06, the review applied** on `u/tipgrid-merge`: 2 tips reworded, the verb types
  named in Arabic, 7 new tips (196 now), the Iʿrāb row marks تَرْمِينَ marfūʿ and mabnī, the doer, Gender and Number
  rows say "written the same" whenever several are right, and Write the word and Pick the verb borrow the doer
  and Form tips. The sheet draws example pairs right to left with لَنْ kept on its verb. SarfQuiz 970 and the app
  suite 1,342 pass. The largest-text header break is on main too, so it is not fixed here. Card:
  `docs/max/cards/tipgrid-review.md`.
- **2026-12-06, the tips merged into main** at your go: `u/tipgrid-merge` fast-forwarded, 62 commits. SarfQuiz 970
  and the prototype's smoke 546 pass on main. Not pushed.

## 2026-12-05 — the Stats page, rebuilt around mistakes

- **Mocked up in Lavish first** (`.lavish/stats-revamp/stats-revamp.html`), two rounds; decisions D108–D110 in the
  ledger.
- **The page now:** three tiles, the common mistakes as cards (example word and tip on each), a map of each kind of
  question by form, and a pronoun chart for the doer. The trend, week bars, breakdown bars and best streak are gone,
  with the queries and tests that fed only them.
- **Back chevron beside "Stats"**, returning to Home or More; the edge swipe back kept with the bar hidden.
- **Show history** setting in More → Study, on by default; off, the page is Stats alone.
- **Found on the phone-sized simulator, fixed:** the map pushed the whole page past the screen's edges once a student
  had answered in many forms. A width test now holds every section to a phone at the default and largest text.
- Built in `.claude/worktrees/u-stats`, not committed. Its D108–D110 sit after the Practice merge's D101–D107.

## 2026-12-05 — Practice: floating Start, the setup-asks block, clearer cards

- **Reviewed in Lavish first** (`.lavish/practice-feedback/`): today's tab beside mockups, your picks. Decisions
  D101–D107 in the ledger.
- **Floating Start:** the setup bar is gone; the length and a gold Start float above the tab bar, and Start no longer
  carries the count.
- **"This setup asks"** is a block below the cards, shown only with the More setting on: the count, the kinds asked,
  and each kind not asked with the value it always takes, worked out from the pool in SarfQuiz.
- **Clearer cards:** a line under the title, 17pt sub-headings each with a sentence, the hamzated / lafīf line removed.
- **Built by two agents** in worktrees (`u/pr-page`, `u/pr-asks`), merged with no conflicts in
  `.claude/worktrees/u-pr-merge` (uncommitted). The old setup bar's files and tests are deleted.
- SarfQuiz 904 and app 1,247 tests pass. **Not seen:** Night (the agents'
  simulator draws it as light), and the block on the live screen with the setting on; the block, the floating row's
  blocked states and an open card were seen as components only (`.lavish/practice-feedback/after/`).

## 2026-12-05 — the question screen, the answer card and the Full table

- **Reviewed in Lavish first** (`.lavish/quiz-feedback/quiz-feedback.html`): today's screens beside mockups, your
  picks, then follow-ups. Decisions D94–D100 in the ledger.
- **Instructions:** a heading above the card and a hint under it, with your wording, for every question type.
- **Quit at the bottom:** an outlined Quit left of Check, and left of Continue on the answer card.
- **The answer card's facts:** the one-sentence explanation is now structured data in SarfQuiz, laid out as one
  Arabic line with English under each fact, for all six types. Older saved answers show as unreadable in History.
- **Full table row labels:** person labels and gender marks, every variant built, chosen in a new More → Full table
  section; four new gender colour tokens.
- **Built by four Sonnet agents** in worktrees, merged in `.claude/worktrees/u-qf-merge` (uncommitted). SarfQuiz 893
  and app 1,271 tests pass. **Night not seen:** the agents' simulator renders light whatever the appearance.
- **Worktrees:** the 32 sprint worktrees were removed on 2026-11-11 at your word; every branch was kept.

## 2026-12-05 — Compare two charts

- **Compare is on Tables,** as a user feature (the `compareCharts` setting turns it off). A Compare button beside
  View the table puts a "Compared with" bar and a three-column table where the table was: five one-tap presets
  (Voice, Iʿrāb, Tense, Next form, Wazn), an editor for every axis and another verb, the differing letters marked.
- **Built in Swift only;** the prototype has no Compare.
- **An engine audit came with it:** over 17,948 preset pairs, 192 charts spell exactly like their neighbour, all in
  two expected classes (a doubled verb's manṣūb and majzūm; Form I beside Form IV in the majhūl muḍāriʿ).
- Not committed. Full app suite 1,377 and SarfCore 478, run by the builder; I built it for iPhone.

## 2026-12-02 — from your second phone test

- **The Full table opens and closes more slowly:** one shared spring whose length grows with the distance moved
  (about 0.36 s to leave, from 0.11); the answer card's own timing is unchanged.
- **Swipe between the four tabs.** They page sideways under the same system tab bar; a half-seen tab is a still that
  loads when the swipe lands; paging is off while a page is pushed, and under VoiceOver.
- **Practice redesign, mock-ups only** (`.lavish/practice-ideas.html`): today beside seven ideas in two rounds,
  the prototype's wizard among them. Waiting on your pick.
- **Practice rebuilt as three cards**, one open at a time, each with a line about the app and its answer as pills
  (your pick, 5A, with more space in and between the cards). "This setup asks" is a setting on More, off by default;
  lengths are 5 · 15 · ∞ with 15 the default (my call); Iʿrāb and Voice chips carry their Arabic. The nine-chart
  map is gone.
- Not committed. The tab work ran the full app suite (1,153); the Full table change ran its four suites.

## 2026-12-01 — stats, history and weak-spot drills

- **Planned on a review page** (`.lavish/stats-history-plan.html`): what existed, the 24 queries against the Swift code,
  mock-ups, the build steps. You answered eight decisions there and here (ledger D86–D90).
- **Built behind `detailedStats`:** the read queries over saved history; a Stats page (tiles, 30-day trend, weak spots
  with Drill these now and Reset, breakdown bars by quiz type, most common mistakes); a History page (sessions by
  day, a session with every question as it was asked, Same setup again); the two ways in, from Home and More.
- **A debug lever, Seed history,** writes 40 varied sessions through the real quiz, so the pages can be seen with data.
- **Speed:** the Stats page reads its rows once, off the main thread: about 0.7 s on 20,000 rows, the main thread held
  2 ms. A 30-session History page takes 9 ms.
- **An old crash fixed:** quitting a Write the word quiz with the field in focus stopped the app (since 2026-11-10).
- **Nothing in the saved records changed shape.** One date, for Reset weak spots, is kept outside the history store.
- **All gates pass** (SarfCore 468, SarfQuiz 888, app 1,094, JS 583) and a Release build compiles. Nothing is committed.
- **Counts shown are questions now** (the Stats tile, Home's this week, More's delete count); percentages still count
  each row of a card (D92).
- **The answer card's drag, again, from your recording:** the whole card now drags for every question kind, docked
  to the bottom with Continue fixed; the Full table no longer flashes a dark bar as it closes; two outlined cells
  that touch share one line (D93). App tests 1,117.
- **Left:** Home still makes four reads on the main thread; the three split-doer rows have no tips; choices built
  on but not yet confirmed are ledger D91.

## 2026-11-30 — the fixes from your first phone test

- **The two quiz panels follow the finger.** The Full table peek drags down to close; the answer sheet tracks the drag
  both ways, its explanation and tips sliding out of sight above Continue (D79).
- **Practice's bar is two rows** (112pt, from about 250): one line that opens the full panel on a tap, then the length
  and Start side by side (D80).
- **A gold accent** on primary buttons and chosen chips, `#be9d60` in both themes with dark labels; a new `select-line`
  token outlines chosen things (`#74571d` on Paper). `select-soft` is a faint gold, no longer `wrong-soft`'s hex (D81).
- **"Ask the doer by"**, a setting on More: Pronoun, or Gender · Person · Number as three rows (D82–D83).
- **Left as they are, at your word:** the Iʿrāb row mirrors the moods ticked in Practice (D84); the draw stays weighted
  by the lexicon, which has few Form III verbs (D85).
- **Stale now:** `design/midad/screenshots`, its README and `product-spec/reference/design-system.md` still show ink
  buttons; `ARCHITECTURE.md` still says five parse axes.
- **The bar's closed line uses short names** ("Doer"), and follows the doer setting (Gender · Person · Number).
- Nothing is committed. All gates pass (SarfCore 468, SarfQuiz 869, app 859, JS 583), and each change was checked in
  the simulator.

## 2026-11-29 — bāb ii in sālim

- **Looked for more sound bāb ii roots** (a research workflow, each candidate checked against the classical
  dictionaries). None is standard: نعم and قنط are anomalous or blended readings, نتن and عقم are not ii at all.
- **Added none, at your word.** `salim.js` now says why حسب is the only one, and lists the four near-misses.

## 2026-12-06 — the Hans Wehr import, planned

- **Looked at hanswehr.app:** it serves its whole dictionary as one file, so no search job is needed. Measured it
  against our 166 roots.
- **You decided** to import it all for personal use: everything reaches the app at once, marked unverified; I fill
  bāb, transitivity, maṣdar and English parts; a form holds several meanings and the quiz asks the first; the site
  replaces our meanings and form lists.
- **Wrote [LEXICON_IMPORT_PLAN.md](LEXICON_IMPORT_PLAN.md).** You answered its open question: the site replaces
  our meanings and form lists with nothing held back.
- **Step 1 built:** a form's `gloss` is now a `meanings` list, in the JS, the export and the Swift, and the quiz
  asks the first. No word or meaning changed (parity dump: zero differences; smoke 548).
- **Step 2 built:** `web-prototype/tools/lexicon-import/` fetches the site's file and parses it into 2,837 clean
  roots and 7,411 verb forms, with its own 33 checks. It reads the bāb for 2,205 of 2,306 Form I verbs.
- **Merge preview built (step 3a):** the parsed roots and our lexicon become 2,844 merged roots with one
  verification row per fact, in a scratch folder. Nothing in the lexicon changed.
- **You decided:** today's 166 roots stay frozen as the test set; an incomplete form is held back from the app;
  the quiz meaning is the first comma item of the first sense.
- **Fill tooling built:** a batch maker, a checker, and a merge that reads `fills/<type>.json`. A 50-root sālim
  pilot is the next thing for you to review.
- **Fill done (2026-12-07):** model agents filled bāb, transitivity, Form I maṣdar and English parts for every
  verb type. 7,202 of 7,415 forms are complete; the rest stay held back.
- **Landed (2026-12-07):** the imported lexicon lives in `js/lexicon/imported/` with `verification/` beside it;
  the iOS app loads its complete forms from a new `lexicon.json` (2,719 roots, 7,102 forms). The prototype and
  every existing test stay on the hand-written 166. Tables and the Practice count were made to cope with the size.
- **Not done:** the checklist page; hamza seating in the weak engines (91 forms held back for it).
- **Earlier (2026-11-28):** an overview page of the iOS code and an engine reading order, at
  `.lavish/ios-overview.html`. On 2026-11-11 all worktrees were removed; the branches are kept.

## 2026-11-11 — the fixes from your Wave 4 answers

- **Merged:** Voice and Iʿrāb name both readings of a two-tense word (D56); the answer sheet opens short and is dragged
  or tapped open, with the note and readings in the design's column and the axis names bold (D64–D66); the parse
  gallery pieces retired (D60); the Delete row in red (D67); two build warnings gone. All gates pass (SarfCore 463,
  SarfQuiz 787, app 804, JS 566).
- **A short simulator check** found the sheet working in Paper and Night. It also found five transitive forms whose
  passive reads wrong in English ("he was appeared"), which is lexicon content.
- **You answered four more** here (ledger D68–D71): the five forms stay as they are; a two-tense row gets a tip of its
  own; the prefix tip is limited to Forms I and V–X, with a new tip for II–IV; the short sheet stays as built.
- **Merged `tips-2`:** those two tips, in Swift and the JS (38 tips now; JS 573, SarfQuiz 798). Its writer found a
  third false tip (a Form VII–X past opens on a kasra, not a fatḥa). You answered its three questions here (D72–D74),
  and the follow-up is merged too (39 tips; JS 576, SarfQuiz 803).
- **Two more voice tips** were false on hollow, doubled and defective words (26 of 114 in the dump). You answered
  here (D75–D76): they step aside there, and a hollow tip and a doubled tip show instead. Merged too (41 tips; JS 583, SarfQuiz
  810). Two wrong Voice answers stay without a tip, at your word (D77).
- **The app compiles for a real iPhone** (an unsigned device build).
- **`main` moved to `max`**, at your word (D78), so the Desktop folder has the full app to put on your phone.
- **Nothing is running now.** Wave 5 starts with you playing the app.
- **Doc edits:** the design-system spec's `ParseAxes` row, the smoke count (566).

## 2026-11-10 (night) — Wave 4: every screen built, then one thorough pass

- **Lighter testing from now on, at your word (D55):** each unit ran only its own tests; the checking came once, at
  the end.
- **Built and merged:** the Quiz screen with its answer sheets and the cover; More's Delete my history and engine
  page; the Tense row taking either tense; Results; Practice with the Arabic keyboard check; Home; and a tidy-up. Every
  tab now has its screen.
- **The end-of-wave pass** drove every screen on the simulator and reviewed the whole wave: 22 findings. One fix round
  fixed fifteen of them, among them the answer sheet covering the card, a crash on a second tap, and a failed delete
  reading as no history. All gates pass (SarfCore 463, SarfQuiz 779, app 802, JS 558).
- **You answered twelve questions** here (ledger D56–D67). Four need code: Voice and Iʿrāb naming both tenses'
  readings, an answer sheet with two heights and the design's column, bold axis names, the parse gallery pieces retired,
  and the Delete row in red. Those are running as three small fix units. Not yet seen by anyone: a typed answer, the
  smallest phone, large text, VoiceOver.
- **Doc edits:** the spec's two-tense examples, the sheet's two heights, Practice's Form I chip, More's Delete row, the
  smoke count (558).

## 2026-11-10 (evening) — Wave 3 complete; the three fixes in; eight more answers

- **Merged:** the Quiz model, the history service and the Results model, so all fifteen Wave 3 units are on `max`.
  Also the three fix units from your answers: the mabnī sheet and either form right (D30, D32), either participle
  right and the derived twin replaying the JS (D33, D39), and the part-right iʿrāb tips (D34).
- **At the merge**, the two fixes that changed grading were joined into one rule for a single pick: any right option
  is right. All gates pass (SarfCore 463, SarfQuiz 756, app 708, JS 544).
- **You answered eight questions** here (ledger D47–D54): a peek model for *Full table*, vocabulary keyed on the word
  as shown, Results reading the streak itself, the no-bāb stop kept, the Mac's `default.store` not yours, the two tip
  wordings kept, a bad history store stopping the startup, and the skeleton lines fixed in the tidy-up.
- **Doc edits:** the spec's parse-row and vocabulary lines, the smoke count (544), the tip count (34).

## 2026-11-10 (later) — two more Wave 3 units; four more answers

- **Merged:** the drills behind Home and the Practice sections, plus extra check rounds on the builders and the run.
- **The usage limit stopped the work a third time**: two rechecks (the Quiz model, history) and all three fix units'
  writers. Resuming re-ran finished agents, so what was left now runs in a small workflow of its own.
- **You answered four more questions** here (ledger D43–D46): either tense right where two spell a word alike;
  Voice's note with no tense; Practice's Form row stays without IX, and the spec says so; the *applies* rules move
  to SarfQuiz.

## 2026-11-10 — ten Wave 3 units into `max`; their questions answered

- **Ten units merged**: the four question builders, dispatch and the quiz run, the quiz-cover skeleton, the live
  recount and Practice model, the yāʾ-seat hamza fix, grading's stops, and a tidy-up. All gates pass.
- **The usage limit stopped the wave a second time.** The drills, the Quiz model and the history service hadn't
  started; the Practice sections were mid-recheck. One leftover break was undone, and those four resumed.
- **You answered the cards' questions** here (ledger D28–D42). Five need small fixes: the mabnī sheet, either form
  right where two spell a word alike, either participle right in which-derivative, a tip for a part-right iʿrāb row,
  and the derived twin replaying the JS.
- **Doc edits:** the spec's parse explanation example, a stale `DEFAULT_BAB` note in the port plan, the smoke count
  (511), and the four builders' fixtures in the plan's *Generated* row.

## 2026-11-09 (night) — the quiz cover answered; Wave 3 resumed

- **You answered the quiz-cover skeleton's seven questions** here (ledger D21–D27). All stand as built but one: the
  cover's three types move into SarfQuiz, so their stops can be tested.
- **Wave 3 hit the usage limit** partway through the first checks, and resumed. Two leftovers were undone first: a
  test break in the Practice model, and a half-written recheck.

## 2026-11-09 — Wave 2 questions answered

- **You answered every open question** here, instead of reading the pages (ledger D8–D20). Three change what was
  built: a repeat is now keyed on the word shown, `grade()` stops on an answer the screen can't make, and the يءس
  hamza gets fixed in both engines. Those go into Wave 3.
- **Doc edits:** the spec's chip-order line; the Form V count in `KNOWN_CONJUGATION_ERRORS.md` (42, not 28);
  muḍāʿaf's noun copies are now an accepted trade-off.
- **`main` moved to `max`**, at your word. The walkthroughs come later.
- **Wave 3 started:** fifteen units. The four builders, then dispatch and the run, then drills, the Quiz model,
  history and Results; the live recount, the Practice model and its sections; the hamza fix, grading's stops, a
  tidy-up, and the quiz-cover skeleton for you to read.

## 2026-11-07 (evening) — Wave 2 into `max`

- **Thirteen units merged**, each written, checked with deliberate breaks, and fixed until its checker passed it. Two
  needed all three fix rounds: the quiz-run skeleton and nāqiṣ.
- **Engines:** mithāl and nāqiṣ now come from their own engines, so every verb type but lafīf does. Muḍāʿaf names
  sālim's stems (D5).
- **Quiz core:** grading; the random sources, word pool, parse axes and relevance; tips; the prompt-card sections; the
  Practice draft; saved records and stats.
- **Two skeletons to read:** question builders and quiz run. The tracker lists the decisions to read first, and the
  questions the cards leave for you.
- **Walkthrough 1 can start**, now that grading is in.
- **The live-recount skeleton** passed its last fix round after the others, and was merged later the same evening.

## 2026-11-07 (noon) — Wave 2 paused by the usage limit, then resumed

- **Wave 2 ran until the five-hour usage limit stopped it**, partway through the first fix rounds. Every unit was
  written. Most were checked as well; S7.1 + 7.3 and S4.11 weren't.
- **Two skeleton pages are ready to read:** question builders and quiz run. The tracker lists the decisions to read
  first.
- **The names check is on `max`**, at `docs/max/walkthroughs/wave-1-names.md`. It opens Walkthrough 1.
- **One leftover break was put back:** S4.11's checker stopped with the root letters still reversed.
- **Wave 2 resumed** from where each unit stopped.

## 2026-11-07 — Wave 1 into `max`; Wave 2 set up

- **You read** the three skeletons, the R2 files and the ledger, and decided: engines keep naming sālim's tables (D5);
  the skeletons stand as written, every default included (D6); no veto on rows 1–46 (D7). Fix rounds stop at three
  (D4). Checklist rule 32 carries D5 to every engine.
- **`max` now holds all of Wave 1.** Mahmūz's last fix round had been left off at the first merge; it is in now.
- **The merge windows run again**, at about 12:30 and 6:30.
- **Wave 2 is set up and paused**: fifteen units, every brief written. Twelve worktrees are made from `max`; the
  other three are made by the unit each waits for. No agent runs until you say go.

## 2026-11-05 — Wave 1

- **Ten units and two skeletons built in parallel**, each written, checked with deliberate breaks, fixed and
  rechecked. Units that failed a recheck got another fix round.
- **Engines:** hamza seating, then mahmūz, muḍāʿaf and ajwaf. All four now answer from their own engines, with zero
  difference from the corpus. Mithāl and nāqiṣ still come from the corpus.
- **App:** the shared design pieces; the answer, quiz, Practice and Home components; the glossary and English
  meanings; and the More tab.
- **Two more skeletons** for you to read: the pool, axes and rules, and saved records.
- **On the staging branch `merge-1`:** all ten units and both skeletons. The quiz components (d3b) and the Practice and
  Home components (d3c) needed a third fix round; the few breaks still uncaught are named on their cards. All gates pass
  (SarfCore 361, SarfQuiz 176, app 437, JS 502).
- **The merge windows are stopped**, at your word, until you have read. `max` is still at Wave 0.

## 2026-11-04 (evening) — Wave 0

- **You approved the plan** with all three picks. Sprint work now lives on branch `max`, in `.claude/worktrees/max`.
- **S2.1 committed** on its own branch; `max` cut from it. `main` is unchanged.
- **Sprint files and tools**: tracker, ledger, checklist, common brief, card template, map; an "Awzan Agents" simulator
  and the scripts that share it.
- **Four prep units built in parallel**, each written, checked with deliberate breaks, fixed and rechecked: the engines'
  shared test helpers and verb-ending classes, the app's link to `SarfQuiz` and test fixtures, shadow tokens and gallery
  benches, and the **Question and Answer skeleton** — your first read.
- **Fixed a hang** in every agent's app tests (build output under `~/Desktop`).
- **Merged into `max`**: all gates pass (SarfCore 250, SarfQuiz 86, app 110, JS 502).

## 2026-11-04

- **Wrote [MAX_UTILISATION_PLAN.md](MAX_UTILISATION_PLAN.md)**: a two-week sprint in which parallel agents build the rest of
  the iOS app, with skeletons, cards, walkthroughs, a ledger and a map to keep you on top of the code.
- **Measured the remaining work** with four read-only agents: true dependencies of every unit left (S2.2–S8.3, R2–R7),
  the files they would collide on, the missing design components, and the build and test mechanics. Findings are in
  the plan's *What measuring found*.
- **Had the plan reviewed** by three independent agents (plain language, parallel safety, whether you can keep up), and
  rewrote it from what they found: deliberate-break testing, a reading budget, a path for your own changes, and wiring
  commits that let agents test.
