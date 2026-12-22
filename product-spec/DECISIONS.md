# Decisions — everything you decided, in one place

> **This is the list you asked for.** Every entry is a call you made explicitly, found in your docs, review artifacts or the design system — with the source named so you can check me.
> The same `D-nn` appears inline in the screen docs wherever it matters. Things nobody has decided are in [`OPEN_QUESTIONS.md`](OPEN_QUESTIONS.md).

## How to read it

| | |
|---|---|
| 🔒 | **You decided this** — recorded as decided/settled, with your answer, in the source shown. |
| ⚡ | …**against my recommendation**. Only three are recorded as such in the whole corpus (all in the Practice wizard review, `a2-practice`); they are the clearest statements of preference there is. |
| 🎨 | **Adopted with the design system.** You made `design/midad/` the source, so these stand, but they were not individually logged as decisions. |
| ♻️ | **Superseded** — kept so it is not resurrected. Bottom of the file. |

**Sources** — `TECH` = `docs/TECHNICAL_PLAN.md` · `KCE` = `docs/KNOWN_CONJUGATION_ERRORS.md` · `CLAUDE.md` = project rules ·
`design 07 #n` = `design/midad/guide/07-decisions.md` (taken **2026-09-20**) · `design NN` = `design/midad/guide/NN-*.md` and component READMEs.

**Removed sources — still recoverable.** These were deleted on 2026-09-21 because they were stale; they are cited by their old short names because they are where you answered the questions. Read any of them with `git show d4c6119:<path>`:

| Cited as | Was | Path at `d4c6119` |
|---|---|---|
| `SPEC` | the old product spec | `docs/PRODUCT_SPEC.md` |
| `ROADMAP` | the old build order and decisions | `docs/ROADMAP.md` |
| **rest-of-the-app** (2026-08-20, rev 2) · **app-review** (rev 5) · **hist-rel** (`history-and-relevance`) · **a1a** (`a1a-queries`) · **a2** (`a2-practice`, 2026-08-22) · **ios-structure** | your review artifacts, where each question was answered | `.lavish/<name>.html` |

---

## Decided for new students — 2026-12-17 to 2026-12-21

A teacher said the app is built for someone who already knows ṣarf. These are the owner's answers. He gave them on the review page `.lavish/beginner-ramp/` on 2026-12-17. He showed the finished flow, `.lavish/new-student-flow/`, to his teacher and gave the go-ahead to build it on 2026-12-21. The screens are in [`08-starting-point.md`](screens/08-starting-point.md) and [`09-not-covered-yet.md`](screens/09-not-covered-yet.md). What was built and not yet confirmed is Q-30 to Q-45 in [`OPEN_QUESTIONS.md`](OPEN_QUESTIONS.md).

| ID | Decision | | Source |
|---|---|:-:|---|
| **D-141** | **No lesson-based levels, and nothing is locked.** The app keeps one list of what the student has covered, asks only that, and lets them add each topic when it has been taught. Shown and not picked: fixed levels that open one another; a menu of starter drills with nothing stored; the app working it out from answers. A teacher's shared sets were shown as something for later. | 🔒 | owner, review page of 2026-12-17 (`.lavish/beginner-ramp/`); go-ahead 2026-12-21 |
| **D-142** | **Three starting points, picked by one question, and never named again.** *Where are you in ṣarf?* offers Beginner, Intermediate and Advanced. The answer only fills in the first list. After it, every screen goes by what is ticked, and it can all be changed later. | 🔒 | owner, review page of 2026-12-17 (round three); go-ahead 2026-12-21 |
| **D-143** | **Each level card says one sentence and shows one word.** Beginner كَتَبَ, *I’m new to ṣarf, or still learning my first verb tables.* Intermediate يُنْصَرُ, *I know the past and present tables, and I’m working through the rest.* Advanced اِسْتَفْعَلَ, *I know the tables. I want to practise weak verbs and the mazīd fīhi forms.* | 🔒 | owner, review page of 2026-12-17 (round three); go-ahead 2026-12-21 |
| **D-144** | **The beginner's first list is two tick cards and the common verbs.** *The past*, ticked, and *The present*, each with its first three words. The verbs are stated as *Common verbs*, not asked. *I’ve covered more* leads on. | 🔒 | owner, review page of 2026-12-17 (round three); go-ahead 2026-12-21 |
| **D-145** | **The intermediate's first list fixes the past and the present.** Both say *Included*; the present says *with iʿrāb*, so manṣūb and majzūm come with it. The command is a row and the passive is one row. Sound and doubled verbs are ticked, and Forms is one row that opens. There is no row for derived nouns. | 🔒 | owner, review page of 2026-12-17 (round three); go-ahead 2026-12-21 |
| **D-146** | **The advanced student's first list has everything ticked.** Its sections fold, and each has an *All* tick. Charts starts folded behind *Customize*. | 🔒 | owner, review page of 2026-12-17 (round three); go-ahead 2026-12-21 |
| **D-147** | **On the list the weak verbs are one row, *Weak* مُعْتَلّ.** It covers assimilated, hollow and defective verbs, the same three as Home's *Weak*. Practice still picks each on its own. | 🔒 | owner, review page of 2026-12-17 (round three); go-ahead 2026-12-21 |
| **D-148** | **The shorter list of four charts is for the first list only.** Home, Practice's closed line and the Add sheet keep all seven tables, with manṣūb and majzūm and each passive on their own. | 🔒 | owner, review page of 2026-12-17 (*Decided, 17 Dec*); go-ahead 2026-12-21 |
| **D-149** | **The welcome's example is كَتَبُوا**, asked as tense, gender, person and number: *past · masculine · 3rd · plural*. The wrong pick beside it is *feminine* كَتَبْنَ. The line under step 2 reads *Pick its tense, gender, person and number.* **Amends D-93.** | 🔒 | owner, review page of 2026-12-17 (round three, fifth pass); go-ahead 2026-12-21 |
| **D-150** | **"Common" is recorded on the verb's own record in the lexicon**, not in a separate list of common verbs. | 🔒 | owner, review page of 2026-12-17 (*Decided, 17 Dec*); go-ahead 2026-12-21 |
| **D-151** | **Practice shows only what is covered, and each card ends in one closed line for the rest** (*Not covered yet · 6 tables*). Offered and declined: a separate list with *Show everything*; every chip on screen with the ones not covered dimmed. | 🔒 | owner, review page of 2026-12-17 (option Z of round two); go-ahead 2026-12-21 |
| **D-152** | **The sheet behind the closed line shows one topic first**, the next one, with *Add*. The rest are behind one row, *5 more tables*. Round two of the page had shown two. | 🔒 | owner, review page of 2026-12-17 (round three, fifth pass); go-ahead 2026-12-21 |

---

## Decided after user testing — 2026-12-06

A round of user testing. People did not know the word "parse" (D-82). The rest of the round is the Home screen, a first-run guide, the *Why?* button (now *Explain*, D-108), *Write the word*, and two things in Tables (D-83 to D-90). The ids and the code's names do not change.
Rows D-153 to D-155 are the owner's picks in the after-Check review, 2026-12-21 (`.lavish/quiz-after-check/`); D-141 to D-152 are the owner's picks in the new student flow reviews, 2026-12-17 and 2026-12-21 (`.lavish/beginner-ramp/`, `.lavish/new-student-flow/`). Row D-127 is the owner's pick in the Practice clarity review, 2026-12-16 (`.lavish/practice-clarity/`). Rows D-128 to D-140 are the owner's requests in chat, the same day. Rows D-116 to D-126 are the owner's answers in the fifth user-testing round, 2026-12-15 (D-120 to D-125 picked from `.lavish/user-testing-5/`, D-124 and D-125 from its rounds 2 and 3; D-126 from a phone screenshot). Rows D-114 and D-115 are the owner's answers on ism ẓarf and ism āla, 2026-12-12. Rows D-106 to D-113 are the owner's answers in the Explain card review, 2026-12-11 (`.lavish/why-card/`). Rows D-100 to D-105 are the fourth round, 2026-12-11. Rows D-93 to D-99 are the owner's answers in the third user-testing review, 2026-12-11 (`.lavish/user-testing-3/`). Rows D-83 to D-90 are the owner's answers in the user-testing review; each names the ledger row it came from (`docs/max/LEDGER.md`, D117 to D125). D-91 is his answer the day after, to the one question that review left about Home. What was built and not yet confirmed is in [`OPEN_QUESTIONS.md`](OPEN_QUESTIONS.md).

| ID | Decision | | Source |
|---|---|:-:|---|
| **D-82** | **"Parse the word" reads *Break down the word*.** The quiz screen's heading *Parse this word* reads *Break down this word*; the Stats switch's one-word label *Parse* reads *Breakdown* (a screen reader still says *Break down the word*). The Arabic name تَحْلِيل صَرْفِي stays. The id `identify` and every name in the code (`ParseAxis`, the parse card) stay. **Amends D-79.** | 🔒 | your answer, 2026-12-06, after user testing |
| **D-83** | **Home is three doors.** A **Quick practice** card (one sentence that says to pick, a *Sound · Weak · Mazīd* switch, **Start**), then three one-line rows, **Build your own quiz**, **Look up a verb** and **See my weak spots**, then the quotation. One sentence about the app sits under the logo. The streak, the week's count, the accuracy and the Weakest question row leave Home for Stats. The card has no word count and no question-type pill. Offered and declined: one drill with the others folded away; today's layout with fewer words. **Supersedes D-47 and D-48.** | 🔒 | owner, user-testing review, 2026-12-06 (ledger D117) |
| **D-84** | **A first launch gets one welcome screen, once, and the first question gets callouts on the real screen.** Offered and declined: the welcome alone; the callouts alone; neither. | 🔒 | owner, user-testing review, 2026-12-06 (ledger D118) |
| **D-85** | **A missed row of the parse card gets a *Why?* button.** It opens what you picked against what the answer is, as two real words with the differing letters coloured, and the row's tip. It sits **behind a setting** that can be turned off (*Why? buttons*, More → Study). Offered and declined: the short sheet showing the first tip; tips written under the rows; opening the sheet tall on a wrong answer. **Amended by D-108** (the button says *Explain*) **and D-109 to D-113** (what the card shows). | 🔒 | owner, user-testing review, 2026-12-06 (ledger D120) |
| **D-86** | **After a wrong answer the short sheet's note is a line that says to drag up to see why** (*Drag up to see why*, with a chevron). The count of rows missed (*Four rows right · Who the doer can be missed.*) moves to the tall sheet. Amends D-64's head. | 🔒 | owner, user-testing review, 2026-12-06 (ledger D121) |
| **D-87** | ***Write the word* says what its facts are.** A label over the card says the facts describe the word to write, the facts are a **labelled list** (Form, Tense, Voice, Iʿrāb, Doer) in place of pills, and the hint shows a vowelled word against a bare one. | 🔒 | owner, user-testing review, 2026-12-06 (ledger D122) |
| **D-88** | **Tables' search opens empty**, as it did. A **second tap on the Tables tab goes back to the empty search.** Offered and declined: bringing back the last term. | 🔒 | owner, user-testing review, 2026-12-06 (ledger D123) |
| **D-89** | **A verb with no majhūl shows the majhūl segment struck through, with a tinted reason under the Voice row** that pulses when the struck-through segment is tapped. Offered and declined: a badge on the verb's bar; a sentence in place of the switch. Amends D-46's disabled segment and its hint. | 🔒 | owner, user-testing review, 2026-12-06 (ledger D124) |
| **D-90** | **Two fixes made in the same round.** The tall answer sheet's last tip clears the Quit and Continue bar. The search shows no ✕ when it is empty and there is no verb to go back to. | 🔒 | owner, user-testing review, 2026-12-06 (ledger D125) |
| **D-91** | **The Stats page is on for everyone.** `detailedStats` starts **on** in every build, so the Stats and History page, More's row for it, the *Show history* setting and Home's *See my weak spots* row (once an answer is saved) are all in v1. The lever stays a developer one: only the debug page can turn it off. Amends D-02. Offered and declined: keeping the page hidden until a later version. | 🔒 | owner, 2026-12-07 (ledger D127) |
| **D-92** | **The doer's row is called *Pronoun*.** The parse card's row name *Who the doer can be* was too long for a label. It reads **Pronoun** wherever the row is named: the quiz card, the *Why?* card, the answer sheet, Results, History, Practice's *This setup asks*, Stats (short name too), and the *Write the word* card's fact (was *Doer*). Stats' heading *Who the doer is* reads **By pronoun**. A developer lever, *Doer row name*, switches the word to **Subject** (*By subject*) while the owner compares the two; it goes when he picks. Sentences that say *doer* are unchanged, and so is the setting *Ask the doer by*. The word is display only, never saved with an answer. | 🔒 | owner, user testing 2026-12-09 |
| **D-93** | **The welcome screen has one button, *Start*, which lands on Home.** It starts no drill, and reads *Start* when reopened from More too. It is pinned to the foot of the screen. The steps read **Read an Arabic verb · Break it down · Learn from every mistake**, with the lines *Pick its tense, iʿrāb and pronoun.* and *Compare side by side to see what’s wrong.* Step 3 shows the *Why?* card's two columns, and under them the tip's rule with no Arabic example. Amends D-84. Offered and declined: the old *You …* headings; the columns with no tip; *Done* when reopened from More. **Amended by D-149** (the example and the line under step 2). | 🔒 | owner, third user-testing review, 2026-12-11 (ledger D133) |
| **D-94** | **Home's Mazīd fīhi drill asks Voice.** It deals maʿrūf and majhūl; Sound verbs and Weak verbs stay maʿrūf only. The web prototype's drill still deals maʿrūf only, an accepted difference. | 🔒 | owner, third user-testing review, 2026-12-11 (ledger D134) |
| **D-95** | **The first-question callouts have a fourth step, on the answer card** (*Swipe the card up*), for both quiz types that have callouts. The callouts say *card* for the sheet. | 🔒 | owner, third user-testing review, 2026-12-11 (ledger D135) |
| **D-96** | **The answer sheet's head after a miss.** *Not quite* and its ✕ are **red**, the verdict only. The short sheet's note **counts the mistakes** (*2 mistakes*); the opened sheet shows **a ✕ pill for each wrong row** under the facts' grid (*✕ Voice  ✕ Pronoun*), not a sentence. A **See why** tab with a bouncing chevron sits on the short sheet's top edge and fades as the sheet opens. The reading (*“she helps / will help”*) is gone from the sheet. Amends D-86 and D-64's head. Offered and declined: a gold button inside the sheet; the handle as the hint; *Swipe up to see why*; red on each missed row's ✕. **The tab is replaced by D-120's pull bar.** | 🔒 | owner, third user-testing review, 2026-12-11 (ledger D136) |
| **D-97** | **The answer sheet's facts.** Under the word: **Root**, as tiles, and **Verb**, with its form. Then the facts as a **labelled grid** in the card's row order (Tense · Iʿrāb · Voice · Pronoun), left to right; a meaning's cell is named **Meaning**. **No sheet says a form takes no bāb.** **A mazīd word shows no Form I verb**: it was built and shown, and the owner took it out, so the sheet also never says a verb has no Form I. Amends ledger D96's one line. Offered and declined: one row for each fact; the old line with the root added; the Form I verb with or without its meaning. | 🔒 | owner, third user-testing review, 2026-12-11 (ledger D137) |
| **D-98** | **The answer sheet's top block is side by side.** Left: the root's tiles, the verb, and a small line with its form; a Form I verb's **bāb is on that line** (*Form I · bāb نَصَرَ يَنْصُرُ*), without the vowel names, and the *It follows …* sentence is gone. Right: **the word at 40pt**, and under it **the pronoun in parts**, gender on one line, number and person on the next (*masculine* / *dual · 3rd person*), with no Arabic pronoun. **No names on Root and Verb.** The grid reads **Tense · Voice · Iʿrāb** and no longer holds the pronoun. When the sides do not fit, one left-aligned column with the parts on one line. The *One written form, several readings* note is gone from every card. Replaces D-97's labelled Root and Verb lines and its grid order; D-97's other points stand. Offered and declined: tighter lines; the root beside the word; no large word; names kept; the word on the left; the pronoun kept in the grid; the bāb on a line of its own. | 🔒 | owner, card-layout review, 2026-12-11 (`.lavish/user-testing-3/card-options.html`; ledger D138) |
| **D-99** | **A word that is several pronouns names every one on the answer sheet**, one line each under the word (*feminine · singular · 3rd* / *masculine · singular · 2nd*), in chart order, the person short on those lines. A word that is one pronoun keeps two lines and *3rd person*. Only the pronouns of the chart the grid names are listed. Offered and declined: the drawn pronoun alone; only the parts the pronouns share. | 🔒 | owner, card-layout review, 2026-12-11 (ledger D139) |
| **D-100** | **Derived nouns can be narrowed by kind.** With *Derived nouns* picked, Practice's third card reads **Which derived nouns** and holds a chip for each kind the engine makes: ism fāʿil, ism mafʿūl, maṣdar. All three are ticked on first open. The quiz asks only about the ticked kinds; the wrong options may be of any kind. With one kind ticked, *Which derivative it is* is not asked and *Pick the derivative* still is. **Amended by D-114 and D-115**: ism ẓarf and ism āla have chips too, and all five are ticked on first open. | 🔒 | owner, fourth user-testing round, 2026-12-11 (ledger D140) |
| **D-101** | **Iʿrāb and Voice never leave the charts card.** When a row cannot apply its chips are off in place, and the reason takes the place of the row's sentence, so nothing on the page moves. Closes Q-06. | 🔒 | owner, fourth user-testing round, 2026-12-11 (ledger D141) |
| **D-102** | **What a setup asks is a pop-up behind a ? button** beside Practice's title. The *Show what a setup asks* setting decides whether the button shows. The pop-up lists what is asked and not asked, with **no word count**. *Built on, not yet confirmed: the setting starts on.* **The button moves to the floating row as an ⓘ by D-125.** | 🔒 | owner, fourth user-testing round, 2026-12-11 (ledger D142) |
| **D-103** | **Tables shows a few verbs, then asks you to search.** Nothing typed: eight common verbs and a line saying how to find the rest. *Built on, not yet confirmed: which eight, and that a search shows its first 50 matches and says how many there are.* | 🔒 | owner, fourth user-testing round, 2026-12-11 (ledger D143) |
| **D-104** | **The Stats reset clears the common mistakes too.** The cards count only answers given since the reset, as the map and the pronoun chart do. Nothing saved is deleted. The button reads *Reset mistakes and weak spots*. | 🔒 | owner, fourth user-testing round, 2026-12-11 (ledger D144) |
| **D-105** | **The doer is asked by pronoun when a card asks three or more things, and as gender, person and number when it asks fewer.** *Ask the doer by* offers this (the default), always the pronoun, or always split. *Built on, not yet confirmed: the pronoun counts as one of the three*, so Form · Tense · Pronoun asks the pronoun and Form · Pronoun splits it. A weak spot's drill on a doer row still asks that row. | 🔒 | owner, fourth user-testing round, 2026-12-11 (ledger D145) |
| **D-106** | **Every reading of a word is right, whichever iʿrāb's chart it was drawn from, and all of them must be picked.** تُحَلَّيْنَ is marfūʿ (أَنْتِ) and mabnī (أَنْتُنَّ). تُسَامِي is marfūʿ, manṣūb and majzūm, and هِيَ, أَنْتَ and أَنْتِ. Only the iʿrābs ticked for the quiz count. Widens D-74, as built, which looked for a word's other pronouns in the drawn iʿrāb's chart alone. The web prototype keeps the old rule, an accepted difference. Offered and declined: not asking these words; fixing only marfūʿ with mabnī. | 🔒 | owner, Explain card review, 2026-12-11 (ledger D146) |
| **D-107** | **The Full table of a هُنَّ or أَنْتُنَّ present is always the marfūʿ table.** One table with no switch, and a tinted line over it says the word is the same in all three iʿrābs. A word whose other right reading is in another iʿrāb's table gets a line too: *أَنْتِ is تُسَامِي too, in manṣūb and majzūm.* Offered and declined: a switch for the iʿrāb on the table. | 🔒 | owner, Explain card review, 2026-12-11 (ledger D147) |
| **D-108** | **The button on a missed row says *Explain*.** It said *Why?*, and the sheet's tab already says *See why*, so two buttons said why. The setting reads *Explain buttons* and the callout *Tap Explain to see the mistake*. *See why* stays. Amends D-85's wording. Offered and declined: *My mistake*, *Compare*, *What’s wrong?*, *Why?*. | 🔒 | owner, Explain card review, 2026-12-11 (ledger D148) |
| **D-109** | **A half-right answer gets one list.** When nothing picked is wrong but a right answer is missing, the card says *Both are right. You found one of the two.* and lists each right answer with the word, the particle or the pronoun in front (لَنْ يُدَلَّى, أَنْتِ تُحَاجَيْنَ), marked as picked or missed. No *You picked* beside *It is*. Offered and declined: two columns with new headings; the list with the iʿrāb that isn't right added. | 🔒 | owner, Explain card review, 2026-12-11 (ledger D149) |
| **D-110** | **A form the verb isn't listed in is built anyway, and marked.** The picked word stands in a dashed box headed *It would be*, with *not a form we list for this verb* under it. The app never says a verb has no such form: it knows only what its list holds. Offered and declined: the two patterns in place of the verb; the line alone. | 🔒 | owner, Explain card review, 2026-12-11 (ledger D150) |
| **D-111** | **Present picked for a past or a command shows the marfūʿ present**, because a past has no iʿrāb to carry over: for نَصَرَتْ the card shows تَنْصُرُ. | 🔒 | owner, Explain card review, 2026-12-11 (ledger D151) |
| **D-112** | **A pick that can make no word says why, in the box** (*there is no command for هُنَّ*, *a past has no iʿrāb*), so the box is never blank. A manṣūb or majzūm word on the card carries its particle, لَنْ or لَمْ. | 🔒 | owner, Explain card review, 2026-12-11 (ledger D152) |
| **D-113** | **The card has a Full table button on the rows about the pronoun**: Pronoun, Gender, Person and Number. The table and the card show together, stacked; on a phone too short for both they show one at a time. Offered and declined: one at a time on every phone; the button on every row's card. **The stacked layout is replaced by D-122.** | 🔒 | owner, Explain card review, 2026-12-11 (ledger D153) |
| **D-114** | **Ism āla is asked only of verbs with a real one.** 173 verbs have a tool noun picked from the dictionary, stored with its own English: مِفْتَاح "key", مِكْنَسَة "broom". A verb with none has no ism āla question, and none is ever made up. Offered and declined: building one by pattern for every verb. | 🔒 | owner, 2026-12-12 (ledger D157) |
| **D-115** | **Ism ẓarf is Form I only, built by its rule**: يَكْتُبُ → مَكْتَب, يَجْلِسُ → مَجْلِس, with the exceptions stored (مَسْجِد). In Forms II to X it is the same word as the ism mafʿūl, so there it is neither asked nor offered as a wrong answer. Offered and declined: giving it in every form. | 🔒 | owner, 2026-12-12 (ledger D158) |
| **D-116** | **Every tip has its own lightbulb, and the answer sheet shows no scroll bar.** Each tip's row name has a lightbulb beside it, not only the first. The sheet's details still scroll when they don't fit, with no scroll indicator. Amends D-90's indicator and the first-tip-only lightbulb. | 🔒 | owner, fifth user-testing round, 2026-12-15 (ledger D160) |
| **D-117** | **Quitting midway shows the summary.** Quit still asks *Quit this quiz?*; once confirmed, Results shows the questions answered so far, with *You stopped after 7 of 20.* under the score. With nothing answered, Quit just leaves. Offered and declined: no alert, straight to the summary. | 🔒 | owner, fifth user-testing round, 2026-12-15 (ledger D161) |
| **D-118** | **Tip examples use فعل wherever it can show the point**: every tip about a sālim word (فَعَّلَ · تَفَعَّلَ, فَعَلَ · فَعَلُوا). A tip about a weak, doubled or hamzated word keeps a real verb of that type (قِيلَ · قَالَ). The pronoun tips of muʿtal verbs are the owner's to rewrite. Offered and declined: فعل everywhere as a wazn (فِيلَ); the real word with its wazn beside it. | 🔒 | owner, fifth user-testing round, 2026-12-15 (ledger D162) |
| **D-119** | **Reporting an error is an in-app form that posts to a web service**, from inside a quiz and from somewhere in the app. Where the buttons sit and which service are not decided yet. Offered and declined: a Mail draft; the share sheet. **Placed and built by D-124.** | 🔒 | owner, fifth user-testing round, 2026-12-15 (ledger D163) |
| **D-120** | **The answer sheet's top edge is a labelled pull bar, on every answer.** A band tinted `select-soft` with the grab handle, an up chevron and **See why** after a miss, **See the word** after a right answer. It is part of the sheet, so it moves with it; tap or drag opens the sheet, and tall it is a down chevron that closes it. Replaces D-96's gold *See why* tab and the bare handle; the chevron no longer bounces. Offered and declined: keeping the tab off the edge; a tab on a miss only. | 🔒 | owner, fifth user-testing round, 2026-12-15 (ledger D164) |
| **D-121** | **Behind the Explain card the quiz is dimmed and blurred**, in Paper and in Night, so the sheet's buttons stop looking live. The dim is a token, `scrim`: black at 18% on Paper, 45% on Night; the blur is `pop-up-blur`, 4pt. The Full table peek uses the same `scrim`, without the blur. Offered and declined: a darker scrim alone; blur alone. | 🔒 | owner, fifth user-testing round, 2026-12-15 (ledger D165) |
| **D-122** | **The table opened from an Explain card has no strip; its cells say the answer.** The card hides under the table, one line over the table says the answer (*It is هُمَا (f) or أَنْتُمَا (m, f). You picked هُمَا (f) ✓ and هُوَ ✕.*), and on a Pronoun card the cells are marked from the grading: a right pick filled, a right answer left out hatched (*also right*), a wrong pick crossed. Gender, Person and Number cards keep the gold outline. *You picked* on the card lists the wrong picks only. Amends D-113's stacked layout. Offered and declined: the strip over the table. | 🔒 | owner, fifth user-testing round, 2026-12-15 (ledger D166) |
| **D-123** | **Results leads with the score: a ring and a bar per row.** The title is *Done*, or *Stopped* with *You stopped after 3 of 5.* over it when the run was quit; a ring holds `2 / 5`, with the setup and the streak line beside it. *By question* is a bar and `3/5` per row. Then one short card per miss: the word, its reading, and one line per wrong row (*Form — you said Form II; it is Form I.*). Tapping a line opens that mistake in the quiz's Explain card: what you said against what it is, the row's tip, and *See the full table*. The vocabulary list and the full tip on each card are gone. Reverses D-49's "no ring, misses lead". Offered and declined: mistakes first as cards to reopen, with By question and the vocabulary behind a row each (recommended); a short story of what went well and what to look at, with one button. | 🔒 | owner, fifth user-testing round, 2026-12-15 (ledger D167) |
| **D-124** | **Report a problem, in four places, one form.** In a quiz, a **faint `exclamationmark.bubble` icon at the end of the quiz bar**, there before Check and after; at the end of the **opened answer sheet**, under the tips, a **small outlined button**, *Report a problem*, on every answer; a **row in More** (About); a **faint line under a Tables chart**, *Something wrong in this chart? Report it*. Each opens the same form as drawn: what is sent with it, a category (*Wrong answer marked · Wrong word · Tip is wrong · Typo · Other*), an optional note, Send. From a question it sends the card and the quiz, and once checked the verdict and what was given beside what is right; before Check a card that describes its word never names it. It posts to a **Google Form whose answers land in a Sheet**; until that form exists Send is off and the form says so. Offered and declined: a flag in the sheet's head; a line on the Explain card; a long press; a ⋯ menu in the quiz bar; a flag (the icon); a row with a chevron or a text line at the sheet's end. | 🔒 | owner, fifth user-testing round, rounds 2 and 3, 2026-12-15 (ledger D168) |
| **D-125** | **Practice's ⓘ starts the floating row: `(ⓘ) (5 15 ∞) (Start)`, one row, no tray.** The ⓘ is a round button as tall as Start and opens *This setup asks*, as the ? beside the title did; the ? is gone. No *Asks …* text: what a setup asks shows only behind the ⓘ. *Show what a setup asks* now hides the ⓘ. Amends D-102's placement. Offered and declined: the tray variants (C, C1–C4, R1 with Start below, R3 the length filling the tray, R4 a length menu); a line above Start; a link under the last card. | 🔒 | owner, fifth user-testing round, rounds 2 and 3, 2026-12-15 (ledger D169) |
| **D-126** | **Over two or more right answers the Explain card's right column reads *Right answers*.** A label like *You picked* beside it, so it can't be read as your pick and the app's both being right. One right answer keeps *It is*. The half-right line (D-109) keeps *Both are right. You found one of the two.* Offered and declined: *It is either*, *Either of these is right*, *Both of these are right*. Settles Q-29. | 🔒 | owner, from a phone screenshot, 2026-12-15 (ledger D170) |
| **D-127** | **Practice has a tour on its first visit, so the three cards read as one quiz, not three tests.** Seven steps: a box in the middle (*Build your own quiz*), each card in turn, the third card again opened by the tour (*Tick more for a wider mix*), the ⓘ alone, then the length and Start. Derived nouns skip the opened step, and with the ⓘ off there is no ⓘ step. Everything but the box and the lit part is dimmed and blurred; the tour takes every tap but its box's; the card it opened closes when the step ends. Ends for good at Done or Skip. Built by sharing the quiz callouts' drawing, with Practice's own step model. Offered and declined: filter headings, numbered steps, one grouped card, a spine into Start, a live *Your quiz* sentence (A–E). The owner wrote the copy. | 🔒 | owner, Practice clarity review, rounds 1 to 4, 2026-12-16 |
| **D-128** | **The Practice tour leaves the tab bar clear, sharp and in reach.** The dim and blur cover the page down to the tab bar. On another tab the tour waits and picks up at the same step back on Practice. Offered and declined: leaving Practice skips the tour; it restarts at step 1 next visit. Amends D-127. | 🔒 | owner, in chat, 2026-12-16 |
| **D-129** | **A Practice setup that gives no question says which row to tick.** The line above Start names the first empty row in card order (*Select a tense*); with every row ticked and still no word, *Nothing — widen the selection*. The ⓘ turns gold. Its pop-up says why in full and where to fix it, then each card's picks (Question · Verbs · Charts), as its Asked/Not asked rows can't be read off no words. Offered and declined: naming every empty row at once; the message alone. Amends D-102's empty case. | 🔒 | owner, in chat, 2026-12-16 |
| **D-130** | **The sentence under each heading in an open Practice card is a step smaller** (`caption`, 12/500, was `body`). | 🔒 | owner, in chat, 2026-12-16 |
| **D-131** | **Behind a quiz callout the screen is blurred as well as dimmed**, except the card with the word at the top, the part the callout points at, and the callout. | 🔒 | owner, in chat, 2026-12-16 |
| **D-132** | **The welcome screen plays itself in.** The wordmark alone, then the tagline, then that pair moves to the top and the three points come one at a time, each sliding away for the next, then all three settle stacked above Start. A tap moves it on; Start is there throughout; Reduce Motion and VoiceOver get the settled screen at once. Point 3 drops the tip and keeps the two side-by-side boxes. Offered and declined: Next taps per point; ending on point 3 alone. | 🔒 | owner, in chat, 2026-12-16 |
| **D-133** | **Home's Quick practice switch is taller and shows each drill's Arabic** under its word (Sound سَالِم · Weak مُعْتَلّ · Mazīd مَزِيد فِيه), and Home's sections sit further apart. Amends D-83. | 🔒 | owner, in chat, 2026-12-16 |
| **D-134** | **The answer sheet's report button reads *Report an error*.** The quiz bar's icon is still spoken *Report a problem*; More's row and the form keep their names. Amends D-124's wording. | 🔒 | owner, in chat, 2026-12-16 |
| **D-135** | **Practice's setup button is a question mark** (`questionmark.circle`), not an ⓘ; same place, same pop-up, gold when the setup gives no question. Amends D-125's icon. | 🔒 | owner, in chat, 2026-12-16 |
| **D-136** | **A Results mistake card writes the verb's own meaning beside the word, once** (*“to be taken far away”*), not every pronoun's reading. A meaning question shows the reading it asked; a derived noun keeps its own reading. Amends D-123's card. | 🔒 | owner, in chat, 2026-12-16 |
| **D-137** | **The table opened from a Gender, Person or Number card marks the picks too**, with the Pronoun card's marks: a cell the word fills whose value on that row was picked is filled (*you picked*); one whose value wasn't picked is hatched (*also right*, or *right* when no right value was picked); a wrong pick crosses the cell the word would be with only that fact changed, where the chart has one. أَنَا and نَحْنُ count as either gender when crossing. Amends D-122's "Gender, Person and Number keep the gold outline". | 🔒 | owner, in chat, 2026-12-16 |
| **D-138** | **On the Explain card a mabnī pick reads *mabnī مَبْنِيّ* with a small outlined *no iʿrāb* tag under it**, and the box's line breaks between set phrases (*a present is mabnī* / *only for هُنَّ and أَنْتُنَّ*). The glossary holds "no iʿrāb" as the term's own note; the parse chip, the sheet, Results and the right-answers list still read *mabnī — no iʿrāb* on one line. | 🔒 | owner, in chat, 2026-12-16 |
| **D-139** | **In the Explain card's list of right answers, a Person answer is named in full**: *2nd person*, *3rd person*; its chip and the tables keep *2nd*, *3rd*. | 🔒 | owner, in chat, 2026-12-16 |
| **D-140** | **On the welcome intro each step rises into its own place and stays** as the next joins it. The three sit 32pt apart, the group a third of the way down the room between the title and Start (spacing them evenly down the screen was tried and looked unnatural). Amends D-132's "each sliding away for the next". | 🔒 | owner, in chat, 2026-12-16 |
| **D-153** | **Check moves nothing on a parse card.** Every row keeps every chip at its width and place; the title, the compact card and the hint's place stay. A verdict sits on a chip's corner; a missed row gets an outline, no background, and a filled gold *Explain ›*; a tap anywhere on the row opens that row's card alone. *Select all that apply* is a tinted tag, and the hint is *Answer every row, then tap Check.* **Supersedes D-72's folded right rows**; amends D-85. Offered and declined: a tinted box round a missed row; a second line in the hint. | 🔒 | owner, after-Check review, 2026-12-21 (`.lavish/quiz-after-check/`) |
| **D-154** | **After a wrong answer the gold button opens the mistakes** (*See 3 mistakes*), with an outlined Continue beside it. Once they have been seen, Continue is gold. After a right answer *Show details* sits beside Continue. Quit is in the foot only while a wrong answer's sheet is open. Amends D95 and D-96. Offered and declined: Continue waiting a second; opening the sheet by itself; scrolling to Continue; four buttons. | 🔒 | owner, after-Check review, 2026-12-21 |
| **D-155** | **The opened sheet has two tabs, *Mistakes* and *Details*.** *Details* is the facts as they were. *Mistakes* has the whole word on top (*Your answer makes* · *The word is*), then a line per missed row with ✕ and ✓ on the two words and a gold ›, a hairline between lines and no box round them. A setting, *Compare the whole word*, turns the top pair off. Replaces D-96's ✕ pills and the tips block on a wrong parse card. Offered and declined: swiping through the mistakes; the tips open in the lines; *vs.* and joined boxes; *Incorrect form* as the heading. | 🔒 | owner, after-Check review, 2026-12-21 |

---

## Decided in review — 2026-10-31

Your answer to Q-19, folded in.

| ID | Decision | | Source |
|---|---|:-:|---|
| **D-81** | **The tab bar stays docked on iOS 26.** The app keeps the classic bar with the Info.plist key `UIDesignRequiresCompatibility`; it does not take the floating glass pill. This is how D-08 is kept, not a change to it. The key is Apple's temporary opt-out, so when a later SDK stops honouring it the docked bar needs another route, and that is a new question then, not this one. | 🔒 | your answer to Q-19 |

---

## Decided in review — the parse card, 2026-09-21

**`identify` becomes one question per word.** The five separate question kinds it used to serve are now **axes of a single
card**, and a sixth axis — the form — joins them. Everything else about the quiz type is unchanged: relevance still decides
which axes are askable, the registry still owns every label and reason, and `grade()` is still the only judge.

| ID | Decision | | Source |
|---|---|:-:|---|
| **D-72** | **`identify` is one composite question: *Parse the word*.** One word on the card; **every applicable axis answered at once**, then one **Check**. `tense`, `voice`, `doer` and `mood` stop being separate questions that each draw their own word. **Retires D-30's bundle** and the "which kind is this question" variability. | 🔒 | your answer, 2026-09-21 |
| **D-73** | **A new `form` axis** — which form the word is from, read off its wazn. Retired by the registry's usual rule when the pool holds only one form. | 🔒 | your answer |
| **D-74** | **Every axis is answered *for the written form*, and every reading the written form admits is correct.** `تَنْصُرُ` is هِيَ **and** أَنْتَ; `خِفْتَ` is maʿrūf **and** majhūl; a dual muḍāriʿ conflates manṣūb and majzūm. **This generalises D-20 and D-70 into the one rule of the screen** — ambiguity is the lesson on every row, not just doer. **Widened by D-106**: other pronouns are looked for in every iʿrāb in the quiz, not only the one the word was drawn from. | 🔒 | your answer · D-20 · D-70 |
| **D-75** | **The iʿrāb row is always shown when live, and carries a `mabnī — no iʿrāb` option.** A row that appeared only on a muḍāriʿ would answer the Tense row for free — the exact leak D-60 and D-70 removed. Naming a māḍī as *mabnī ʿalā l-fatḥ* is a real judgement, so the leak becomes content. | 🔒 | your answer to the iʿrāb question |
| **D-76** | **Bāb is no longer asked.** You read a bāb off the citation `نَصَرَ يَنْصُرُ` — **both** tenses — and one conjugated word does not carry it (three of the six abwāb share a fatḥa on the māḍī ʿayn). It **stays in the answer sheet's explanation**, where D-19 already puts it. **Retires the `bab` question kind**; D-18 (bāb is not a Practice control) is untouched. | 🔒 | your answer |
| **D-77** | **A word is right only if every axis is right.** The session score counts **words** — `7 / 10` — and the QuizBar's ticks stay one-per-word. Partial credit is not hidden: it is the whole of Results' *By question*. | 🔒 | your answer |
| **D-78** | **History stores one row per axis.** `rowFor()` fans one Answer out into one flat row per axis, all pointing at the same embedded Answer. `category` keeps its meaning, so **Home's weakest kind (D-48), Results' *By question* (D-49) and tip targeting (D-28) need no change at all.** The index was always "a projection, rebuildable at any time" (D-54) — this is that promise being spent. | 🔒 | your answer |
| **D-79** | **The quiz type is renamed *Parse the word* · تَحْلِيل صَرْفِي.** The **id `identify` does not change** (D-12 — it is written into every stored answer). *Taḥlīl ṣarfī* is the exercise a student is actually set; *tamyīz* described the old single-axis question. **Amends D-35. Amended by D-82.** | 🔒 | your answer |
| **D-80** | **A Home drill is five words, five questions.** The bundle — "the live kinds applied to one word", up to 15 questions — dissolves, because one word is now one question. `forWord`, `QUESTIONS_PER_WORD` and the `Word i of N` tag all go. **Supersedes D-30.** | 🔒 | follows from D-72 |

---

## Decided in review — 2026-09-21

Your answers to the four 🔴 questions, folded in. Newest first.

| ID | Decision | | Source |
|---|---|:-:|---|
| **D-69** | **Practice is the design's single screen** — one scrolling screen with a pinned setup bar. iOS ships **no `practiceFlow` setting**; neither the frozen *classic* nor the five-page *wizard* is built. **Retires D-42.** The invariant D-34 still holds. | 🔒 | your answer to Q-01 |
| **D-70** | *(generalised by D-74; its cost paid off by D-72)* **The voice question is always a checklist** (`select: 'many'`), like the doer question — for the same reason: *deciding whether a form is ambiguous is the skill*, and the interaction must never vary with the draw. Costs a tap and **Check** on every voice question. | 🔒 | your answer to Q-02 |
| **D-71** | **Deployment target: iOS 18+.** (Not 17, as `TECH` had planned.) | 🔒 | your answer to Q-03 |

**Deferred, not decided:** Q-04 — what plan *Drill it* builds. The weakest-question row it belonged to left Home on 2026-12-06 (D-83), so it no longer bites Home.

---

## Scope and process

| ID | Decision | | Source |
|---|---|:-:|---|
| **D-01** | **v1 is a free drilling app.** No Pro tier, no paywall, no monetization. | 🔒 | ROADMAP *organising decisions* · rest-of-the-app §04 "your Settings decision" (2026-08-20) |
| **D-02** | **Off in v1, behind flags:** AI Explain, ~~detailed stats *screens*~~ (on since **D-91**), chart comparison, monetization, mahmūz, lafīf. | 🔒 | rest-of-the-app §04 · `SETTINGS_SPEC` |
| **D-03** | **One `Settings` object, two audiences.** `dev` levers (we flip; not rendered in Settings) and `user` preferences (the Settings screen renders exactly these); audience is **declared on the entry**; one audience-blind read path. | 🔒 | rest-of-the-app §04 (your note) |
| **D-04** | **v1 ships five verb types:** sālim, muḍāʿaf, mithāl, ajwaf, nāqiṣ. (Supersedes "all seven at launch".) | 🔒 | rest-of-the-app §04 · SPEC §6 |
| **D-05** | **Recognition tips replace AI Explain in v1**, in the same slot; wrong answers only. | 🔒 | rest-of-the-app A3 |
| **D-06** | **Compare is dev-audience only** — built as an engine-audit instrument, **not shipped to users in v1**. | 🔒 | rest-of-the-app Q2 "settled" |
| **D-07** | **Prototype-first.** Domain logic and screen design are settled in `web-prototype/` and ported once at the corpus freeze; StoreKit, CloudKit, keyboard, Dynamic Type and other platform work are built **only natively**. Cost accepted: a later first TestFlight. | 🔒 | ROADMAP · rest-of-the-app §03 |
| **D-08** | **Four tabs:** Home · Practice · Tables · More. Platform `TabView`, labels always visible, never a floating pill. | 🔒 🎨 | app-review §05 · design *TabBar* |
| **D-09** | **The quiz takes over the screen** — no tab bar — and exits back to where it started. Results lives inside it. | 🎨 | design *TabBar*, *QuizBar* |
| **D-10** | **No skip button** — guessing is part of the drill, and the answer is revealed either way. | 🔒 | app-review §04–05 |
| **D-11** | **No Arabic-only mode** — English labels are load-bearing (several options are distinguishable only by them). | 🔒 | SPEC §9 · app-review |

## The four quiz types and what they ask

| ID | Decision | | Source |
|---|---|:-:|---|
| **D-12** | **Four quiz types** — Break down the word (`identify`, renamed by D-79 and D-82), Write the word (`produce`), Derived nouns (`derived`), Match the meaning (`fromMeaning`). **Ids never change**; they are stored in every answer. | 🔒 | SPEC §3.1 · app-review |
| **D-13** | **One quiz type per session** (single-select). Mixing is deferred so Results never averages two incomparable skills. | 🔒 | app-review §05 "Decided" · SPEC §5.2a |
| **D-14** | **Home drills are always type 1 (identify).** Writing and derived nouns are a deliberate Practice choice. | 🔒 | app-review §05 |
| **D-15** | **The app, not the user, decides which identify questions are asked** (tense, voice, doer, iʿrāb, bāb), from the pool. *Since D-72 this reads: which **axes** the parse card carries. Bāb is no longer among them (D-76).* | 🔒 | SPEC §3.1, §5.2b |
| **D-16** | **Relevance:** a question is *dead* when the property it asks about is constant across the pool; each kind declares its answer space, **fewer than two ⇒ never asked**; the pool (not the plan) decides; Practice shows live kinds **and retired ones with their reason**; the count multiplies by *live* kinds. *Unchanged by D-72 except the count: one parse card per cell, so `identify` counts **cells**, not cells × kinds.* | 🔒 | hist-rel "decisions recorded" · SPEC §5.2b |
| **D-17** | **Accepted:** narrowing the configuration makes the quiz **harder, not shorter.** | 🔒 | SPEC §5.2b · hist-rel |
| **D-18** | **Bāb is not configurable** — a root's Form I bāb is a lexical fact, so filtering by it would filter the roots. | 🔒 | app-review · SPEC §5.2a |
| **D-19** | **Not asked as questions:** wazn, root extraction, "meanings of the abwāb". **Typed English→Arabic dropped.** Wazn and bāb meanings stay in feedback. | 🔒 | SPEC §9 · app-review §05 |
| **D-20** | *(generalised by D-74)* **Doer is multi-answer** — one written form serving several pronouns; *every* matching option is correct and all must be picked; the ambiguity is the lesson. | 🔒 🎨 | SPEC §5.2 · design 01 "the best idea in the app" |
| **D-21** | **Match the meaning:** every option differs from every other in **both** word and English reading; distractors are cells of the same root; options **Arabic-only**. | 🔒 | SPEC §3.1 |
| **D-22** | **The governing particle appears on both sides** of a meaning question; launch ships لَنْ (manṣūb) and لَمْ (majzūm); more are registry rows. | 🔒 | SPEC §3.1 (fixed Aug 2026) |
| **D-23** | **Derived nouns:** 3a options Arabic-only; 3b is **two questions on one word** (which derivative, then which form); a session interleaves them. | 🔒 | app-review §05 |
| **D-24** | **Form IX is recognition-only** — no charts in v1. | 🔒 | SPEC §6 · KCE "Recorded decisions" § the engine declines rather than guess |
| **D-25** | **Typed answers use the system Arabic keyboard entirely** — no accessory row, no custom keys. | 🔒 | app-review "Settled: the OS keyboard, entirely" |
| **D-26** | **Grading is fully strict** — NFC, final ḥaraka counts; a miss reports the first diverging cluster. | 🔒 | app-review "Settled: fully strict grading" |
| **D-27** | **A user with no Arabic keyboard must be handled** — detect, walk to Settings. (Design of the sheet is open, Q-10.) | 🔒 | SPEC §5.2 · app-review |
| **D-28** | **Tips fire on the confusion, not the word;** wrong answers only; ~~the first two shown; a declarative registry with a declared `category`; coverage asserted~~. **Changed 2026-12-05:** one tip for every missed row with no cap, looked up in a written-out grid for each row, and no tip where a cell says none. **Changed 2026-12-12:** the grids are five matrices, pronoun, form, voice, tense and iʿrāb. Each cell is what it was against what was picked, so a pronoun or form tip names the signs of both (ledger D154). | 🔒 | ROADMAP A3 |
| **D-29** | **Endless mode:** a stream with a running score and **End quiz**; no total (`null`, never `Infinity`). | 🔒 | SPEC §5.2 |
| **D-30** | ♻️ *Superseded by D-80.* **A Home drill is a bundle** — the live kinds applied to one word; **5 words**; a word that supports only two kinds contributes two. | 🔒 | hist-rel step 4 · `drills.js` |

## Practice

| ID | Decision | | Source |
|---|---|:-:|---|
| **D-31** | **Practice describes a pool of words, not a quiz** — one configuration serves all four types; tense / voice / iʿrāb are **attributes**, not "pick a chart". | 🔒 | app-review §03 "the point you made" |
| **D-32** | **Iʿrāb applies to the muḍāriʿ only** — "exactly as you asked". | 🔒 | app-review §01 |
| **D-33** | **A plan stores engine verb types** (`ajwaf_waw`), never group names; the group→type expansion happens **once, at the UI boundary**. | 🔒 | rest-of-the-app §05 "your note" · `CLAUDE.md` |
| **D-34** | **The Practice UI never constructs a plan** — it only mutates the draft; one call (`draft.plan()`) builds it. Set for two layouts, **still binding for the single screen** (D-69): it is what lets any layout be replaced with no migration. | 🔒 | ROADMAP Q3 "settled" · `CLAUDE.md` |
| **D-35** | **Quiz-type names and Arabic terms:** *Break down the word* تَحْلِيل صَرْفِي (**amended by D-79 and D-82**; was *Name the grammar* تَمْيِيز) · *Write the word* صِيَاغَة · *Derived nouns* المُشْتَقَّات · *Match the meaning* مِنَ المَعْنَى. | 🔒 🎨 | ROADMAP A2 naming table · design 04 §4 |
| **D-36** | **Weak-spot drills narrow the pool, not the question.** Knowingly approximate; recorded as a **named comment**; do not "fix" it as a bug. | 🔒 | a1a D2 "settled" · ROADMAP |
| **D-37** | **No presets in Practice** — the chips express any preset in two taps. | 🔒 | app-review §05 |
| **D-38** | **The setup bar is pinned:** "This setup asks" + count · live kinds ticked · retired kinds **with `QUESTION_RULES`' own reason, verbatim** · length as a small labelled control · full-width Start. **No delta line.** | 🎨 | design 04 §1 |
| **D-39** | **Charts are three labelled chip groups** and "N of 9 charts in scope"; a single chart is **not** selectable; the amr's exception is stated. | 🎨 | design 04 §2 |
| **D-40** | **No recent setups on Practice** — Home is the place for that. | 🎨 | design 04 §3 |
| **D-41** | **Verb type and Form are separate labelled groups**; Form chips = numeral + wazn; the terms a student is taught; **no dead chips** for what v1 cannot play — one sentence instead. | 🎨 | design 04 §5–6 |
| **D-42** | **The wizard's own decisions** — five multi-field pages ⚡ · always opens at step 1 ⚡ · no `revive` strings under `quiz/` ⚡ · classic untouched · the sample question is a sample, then discarded · footer names the kinds that changed · one card on Ready with **Edit** · dead taps accepted as-is. **Retired by D-69** (neither flow is built on iOS; the design also dropped the sample question and the delta line). | ⚡ ♻️ | a2-practice §08 "all closed" · ROADMAP A2 |

## Tables

| ID | Decision | | Source |
|---|---|:-:|---|
| **D-43** | **Search matches root letters and English gloss only** — not conjugated forms. A reverse index is *deferred, not rejected*. | 🔒 | app-review "Settled" · SPEC §5.6 |
| **D-44** | **The chart is a scrollable list — all 14 rows** (amr 6); **no wazn column**. `PRODUCT_SPEC §5.6 stands, unamended.` | 🔒 🎨 | app-review §05 · design 07 #4 |
| **D-45** | **Two shapes for two jobs:** the 14-row list is Tables; the **3-column paradigm grid** is the quiz's peek behind *Full table* (cell outlined; doer outlines every correct slot). One `fullTable()` feeds both. At the largest text sizes the peek falls back to the list. *(Which chart it opens for هُنَّ and أَنْتُنَّ: D-107.)* | 🔒 | design 07 #4 |
| **D-46** | **Tables reads as a sentence:** one word bar (search ↔ chosen verb, exclusive) · every attested form as a chip · segmented tense/voice/iʿrāb · **the table waits for "View the table"**; gaps are shown as gaps, never silently swapped. | 🎨 | design 05 |

## Home and Results

| ID | Decision | | Source |
|---|---|:-:|---|
| **D-47** | ♻️ *Superseded by D-83.* **Home:** one hero drill (last session's plan, else Sound verbs) + a quiet list; the stat strip — three numbers + the weakest kind with **Drill it**; **"No drills yet", not 0%**; no flame, no ring; the quote is typography. | 🎨 | design 06 |
| **D-48** | ♻️ *Superseded by D-83: the row left Home.* **The weakest row needs ≈20 answers in a kind**; the meter is `ink-muted`, never red. | 🎨 | design 06 · *StatStrip* |
| **D-49** | ♻️ *Superseded by D-123.* **Results: the misses are the screen** — word, reading, what you said, why, a way into the table; then a plain fraction with its setup; accuracy by question **label**; vocabulary with the Arabic beside the reading; "Added to your streak" as a line. | 🎨 | design 06 |
| **D-50** | ~~**"Drill these again" from Results — yes.** Replays the missed questions exactly as asked.~~ **Changed 2026-12-09:** the button left Results after user testing; the ways out are *Same setup again* and *Done*. The path it obliged (a fixed source through `QuizRun`, the `drillTheMisses` session mode) is still built and no screen starts it; saved sessions of that mode still show in History. | 🔒 | design 07 #8 · owner, user testing |

## History, stats and privacy

| ID | Decision | | Source |
|---|---|:-:|---|
| **D-51** | **History storage is unconditional.** Every answer of every session, for every user, from the first build. The free/Pro line is in the **view layer**: `detailedStats` gates screens, and **no flag can reach the writer**. Answers persist as they happen. (Reversed the 30-day-summary plan.) | 🔒 | ROADMAP · hist-rel §03 |
| **D-52** | **Local only in v1**; iCloud (CloudKit) sync is a later Pro benefit. | 🔒 | hist-rel "local for free, CloudKit for Pro" |
| **D-53** | **Delete my history** in Settings, with the count shown before confirming. **No export at launch.** | 🔒 | hist-rel · SPEC §5.4 · TECH §B.3 |
| **D-54** | **An `Answer` embeds its whole `Question`;** a flat query index is derived by the storage layer alone. A stored plan is **validated on the way back in**, and what was dropped is reported rather than silently shrinking the quiz. | 🔒 | a1a D1 "settled" · `quiz-plan.js` (A1a · Q24) |
| **D-55** | **Home's numbers are queries over the records, never a second stored summary.** | 🔒 | hist-rel §03 · TECH §B.3 |
| **D-56** | **Stats report recognition and production separately** — production is strictly harder. | 🔒 | app-review §03 · TECH §B.3 |
| **D-57** | **History the prototype wrote while being built is disregarded** — no migration. | 🔒 | a1a D4 "your call" |

## Design system and language

| ID | Decision | | Source |
|---|---|:-:|---|
| **D-58** | **Direction: Midād** — ink on paper, **light by default**, `midad-night` its dark counterpart following the system. Sirāj and Basīṭ are out. | 🔒 | design 07 #1 |
| **D-59** | **Arabic face: Scheherazade New**, bundled (SIL OFL), over Noto Naskh. Newsreader for meanings, system sans for the interface. **Explicit row heights** in SwiftUI. | 🔒 | design 07 #2 |
| **D-60** | *(generalised by D-74; its cost paid off by D-72)* **The checklist rule:** the interaction is a property of the question **kind** — the registry declares `select: 'one' \| 'many'`; `isMultiSelect` stays *derived* for grading. **Doer is always a checklist — and, by D-70, so is voice.** | 🔒 | design 07 #3 · D-70 |
| **D-61** | **Segmented output** (prefix / stem / suffix): **documented, not built.** It must be exported before the engine API freezes (ROADMAP B3), alongside `waznRoot()`. | 🔒 | design 07 #5 |
| **D-62** | **Structured feedback: isolate now, parts with AI Explain.** Wrap every Arabic run in a bidi isolate; `Explanation` as structured parts is designed with A6. Reversible. | 🔒 | design 07 #6 |
| **D-63** | **Two channels, never crossed:** `sign` (red) marks **letters that carry grammar**, only after the answer; **correctness lives on containers** and is never red. | 🎨 | design README rules 2–3 |
| **D-64** | **Feedback docks as a bottom inset, not a modal;** four blocks (verdict + reading, diff, explanation, tips) and **one** action, Continue. | 🎨 | design 03 §1 |
| **D-65** | **Haptics and motion:** success/error haptic on grade; sheet 260ms, option cross-fade 120ms; reduced motion drops both; **no confetti, no streak animation.** | 🎨 | design 03 §8 |
| **D-66** | **No app icon or logo yet** — inventing a mark is not a design-system job; the wordmark is set in the serif. | 🎨 | design 07 *does not do* |
| **D-67** | **No JS component library** — `bundle.css` is the web reference; SwiftUI components are built natively. | 🎨 | design 07 *does not do* |

## Content

| ID | Decision | | Source |
|---|---|:-:|---|
| **D-68** | **Recorded content decisions — both readings classical, never "fix":** muḍāʿaf keeps its idghām in the majzūm and amr (dialect attribution disputed — see KCE); the ajwaf majhūl māḍī takes a pure kasra; 2mp ends in a bare mīm. Also: **the engine declines rather than guesses** (Form VIII assimilation). | 🔒 | KCE "Recorded decisions" |

---

## Accepted trade-offs — each should be a **named comment in the code**

Your rule (`CLAUDE.md`): *record an accepted trade-off as a named comment, not only in a plan.* These are the ones this spec makes:

| Trade-off | From | Lives in |
|---|---|---|
| Narrowing makes the quiz harder, not shorter | D-17 | relevance |
| Drill-it and weak-spot drills are **diluted** by other live kinds | D-36 | plan / drill builder |
| ~~One extra tap on a single-answer doer or voice question~~ — **paid off by D-72**: one Check now covers the whole card | D-60 D-70 | question rules |
| A word counts wrong when one of five axes is wrong — a 4-of-5 card scores nothing | D-77 | run / score |
| Bāb is taught in the sheet but never drilled | D-76 | feedback |
| The parse card and its answer sheet do not fit at once on a small phone | D-72 D-64 | quiz layout |
| An axis that is live for the pool must be askable of **every** word drawn, or its presence leaks | D-74 D-75 | the draw |
| *View the table* costs a tap per comparison | D-46 | Tables |
| On a small phone, options + a two-tip sheet do not fit at once | D-64 | quiz layout |
| No recents on Practice → re-walking the screen on session five | D-40 | Practice |
| A free reinstall loses history; no export | D-52 D-53 | history |
| Finger typos on the system keyboard can read as sarf errors | D-25 | grading feedback |
| Home accuracy merges recognition with production *(if you accept Q-08's default)* | Q-08 | stats query |
| A governed option can sometimes be identified by its particle alone (16%) | `questions.md` | distractor selection |
| A plan is tense × voice × iʿrāb, so a student who covered one tense's passive can be asked the other's *(if you accept Q-33's default)* | Q-33 | `CoveredChoices` |

---

## ♻️ Superseded — kept so they are not resurrected

| Was decided | Replaced by |
|---|---|
| Free tier keeps a **rolling 30-day summary** (daily counts, no per-answer rows) | **D-51** full history for everyone (hist-rel §03) |
| **All seven** verb-type engines ship at launch | **D-04** five (Aug 2026) |
| **Three equal drill cards** on Home, a stats card that opens a stats page | **D-47** hero + list; strip not a link in v1 |
| **"See full table"** leaves the quiz for the Tables tab | **D-45** the peek |
| **Explain ✨** button on wrong answers (free and Pro) | **D-05** tips; the ✨ never existed in code |
| The wizard's **footer delta line** and **sample-question Ready page** | the design's setup bar (D-38) — *see Q-01* |
| Compare as a **user** feature with a paid tier | **D-06** dev-only in v1 |
| Detailed stats behind a **paywall in v1** | **D-01** no Pro tier; the storage stays, the screens wait |
| **The stats screens wait behind `detailedStats`, off in v1** (D-02) | **D-91** the page is on for everyone |
| **Two Practice layouts** behind `practiceFlow`, compared by use | **D-69** the design's single screen |
| The voice question is a checklist only when the two voices spell the same word | **D-70** always a checklist |
| **iOS 17+**, iPhone-first (planned in `SPEC` and `TECH`) | **D-71** iOS 18+ |
| **Five separate identify questions** — tense, voice, doer, iʿrāb, bāb, each drawing its own word | **D-72** one parse card per word, the first four as axes |
| **The bāb question** (`bab`, a `citation` prompt) | **D-76** dropped; the bāb stays in the sheet's explanation |
| **A drill bundle** — one word carrying its first three live kinds, "Word 2 of 5", up to 15 questions (D-30) | **D-80** five words, five questions |
| **"Name the grammar" · تَمْيِيز** as the type's name (D-35) | **D-79** "Parse the word" · تَحْلِيل صَرْفِي; the id `identify` is unchanged |
| **Home: a hero drill, a list of the other two, and a stat strip** (D-47, D-48) | **D-83** three doors: a Quick practice card with a switch, three rows, the quotation; the strip and the weakest row leave Home |
| **No first-run experience: Home's "No drills yet" is the first run** (Q-10) | **D-84** a welcome screen once, and callouts on the first question |
| **A short sheet whose note counts the rows missed** (D-64's head) | **D-86** the note is *Drag up to see why*; the count is on the tall sheet |
| **Write the word's facts as read-only pills** | **D-87** a labelled list |
| **A welcome with two buttons, one of which starts the first drill** (D-84) | **D-93** one button, *Start*, to Home |
| **The short sheet's note is *Drag up to see why*; the tall sheet counts the rows right and names the rows missed** (D-86) | **D-96** the short sheet counts the mistakes, the opened one shows a ✕ pill for each wrong row, and a *See why* tab opens it |
| **The sheet's facts as one right-to-left line, under “from <citation> · Form N”** (ledger D96) | **D-97** Root and Verb lines, then a labelled grid |
| **Root and Verb as labelled lines under the word, a four-cell grid ending in Pronoun, and the bāb as an *It follows …* note** (D-97) | **D-98** root and verb beside the word with no names, the pronoun in parts under the word, the grid Tense · Voice · Iʿrāb, the bāb on the verb's small line |
| **The reading under the verdict on the tall sheet** | **D-96** gone from the sheet; still saved, and shown in Results and History |
| **The Which charts card greyed out for Derived nouns** (ledger D130) | **D-100** the card holds the derived noun kinds |
| **The *This setup asks* block under Practice's cards, with the count** (ledger D102) | **D-102** a pop-up behind a ? button, no count |
| **An empty Tables search lists every verb** | **D-103** eight verbs and a line saying to search |
| **A word's other pronouns are looked for only in the iʿrāb's chart it was drawn from** | **D-106** every iʿrāb in the quiz |
| **Full table opens the chart the word was drawn from, whatever the pronoun** | **D-107** always marfūʿ for هُنَّ and أَنْتُنَّ, with a line saying why |
| **The missed row's button says *Why?*** (D-85) | **D-108** it says *Explain* |
| **A half-right row shows *You picked* beside *It is*, with no words** | **D-109** one list of the right answers |
| **A pick with no single word shows the tip alone** (Q-22) | **D-110 to D-112** a made-up word marked as one, the marfūʿ present, or a line saying why there is none |
| **Results: the misses lead; no ring, no percentage; a vocabulary list; the full tip and *See the table* on each miss card** (D-49) | **D-123** a score ring and a bar per row first, short miss cards, and each mistake opens the Explain card |
| **The welcome's example يَكْتُبُونَ, asked as tense, iʿrāb and pronoun, with manṣūb as the wrong pick** (D-93) | **D-149** كَتَبُوا, asked as tense, gender, person and number, with feminine as the wrong pick |
| **Every student opens on the same Home and the same Practice** | **D-141, D-151** both follow what the student has covered |
