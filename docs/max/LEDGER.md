# Ledger

The choices agents made that the docs had not settled, and every decision you made. I copy choices in from the cards
when I merge. A choice nothing builds on stays on its card; each unit's line at the bottom says how many.

- **Read the rows where "Built on?" is yes before the next wave starts.** After that, a veto means redoing the units
  built on it.
- **Skim the rest.**
- **To veto,** tell me the row numbers in chat. I undo them in the next merge.

## Decided

Your decisions. Every agent brief carries these.

| # | Decision | When |
|---|---|---|
| D1 | Work lands in `max`, in its own folder, merged twice a day. `main` moves forward after each walkthrough, when you say go. | 2026-11-04 |
| D2 | A skeleton makes agents wait, but only for the seven new shapes. | 2026-11-04 |
| D3 | One workflow per wave. Any unit you want to steer can run as its own session instead. | 2026-11-04 |
| D4 | A unit gets at most three fix rounds. A break still uncaught after the third is named under *Not checked* on its card, with the reason, and the unit merges. | 2026-11-05 |
| D5 | An engine names sālim's tables for what it shares with sālim: `SalimGrammar.stems(for:)` and `SalimGrammar.ending(_:_:)`. It never copies them. Muḍāʿaf's copied stems switch to naming sālim's. | 2026-11-07 |
| D6 | The Question and Answer, pool and saved-records skeletons stand as written, every default included. That settles: the Home drills port the JS as it is; the Form row shows every form in the pool, as the JS does; the iʿrāb row counts moods, not mabnī (pool 15); chips in case order (pool 18); a verb's derived nouns sit on `ConjugationService` from SarfQuiz (pool 1c); *Same setup again* saves `replay` (records 4); `endedAt` is kept (records 20). | 2026-11-07 |
| D7 | No veto on ledger rows 1–46. | 2026-11-07 |
| D8 | Which-form questions offer Form I as a wrong form for a root with no Form I, as the JS does (builders decision 7). `IOS_PORT_PLAN.md:447` is overruled. | 2026-11-09 |
| D9 | A parse card's sheet lists every reading the card grades right, the drawn cell's first (builders decision 8). | 2026-11-09 |
| D10 | A repeat is the same kind showing the same word: the word for the two prompts that show one, the cell for the other three (quiz-run decision 6, option c). So a drill never repeats a word. | 2026-11-09 |
| D11 | A parse row is dropped for the session only where the JS gives up: 250 misses in a row (quiz-run decision 7, as built). This replaces D6's first-failed-draw default. | 2026-11-09 |
| D12 | A setup with no question shows *Nothing — widen the selection* and turns Start off, even with a kind ticked (live-recount decision 11, as built). This replaces D6's answer for that one case. | 2026-11-09 |
| D13 | `grade()` stops the app on a submission the screen can't make: a blank parse row, two picks on a one-pick row, a word of only spaces. | 2026-11-09 |
| D14 | Relevance stops the app when asked to drop a row that can't be dropped (S3.3's two stops, as built). | 2026-11-09 |
| D15 | Chips keep their axis's order; only the doer row is shuffled. The spec line (`02-quiz.md:98`) is changed to say so. | 2026-11-09 |
| D16 | D5 covers verb stems only. Muḍāʿaf's noun templates stay written out, as an ACCEPTED TRADE-OFF. | 2026-11-09 |
| D17 | The يءس hamza is fixed in both engines: a fatḥa hamza after a long ī sits on a yāʾ seat (اِيئَسْ, إِيئَاس). | 2026-11-09 |
| D18 | `main` moves to `max` now; the walkthroughs happen later, and nothing waits on them. | 2026-11-09 |
| D19 | Lafīf gets one chip when it ships, as Swift's single `lafif` group has it. | 2026-11-09 |
| D20 | Everything else on the three Wave 2 skeleton pages and the Wave 2 cards stands as built: no veto on rows 47–92. | 2026-11-09 |
| D21 | The quiz cover is the one caller of a run's `end()`: End quiz runs `finish()`, Quit runs `quit()`. The Quiz model doesn't forward it (cover decision 4). The quiz-run page changes to match. | 2026-11-09 |
| D22 | The cover starts every replay through one `QuizRunStarter` on `AppModel`. Practice and Home call `openQuiz`; the Results model starts no run (cover decision 5). The quiz-run page changes to match. | 2026-11-09 |
| D23 | `QuizCover`, `QuizCoverPage` and `QuizRunStarter` live in `SarfQuiz/Cover/`, so each stop gets an exit test. Only `AppModel.quizCover` and `openQuiz` stay in the app (cover decision 8). | 2026-11-09 |
| D24 | `AppModel.quizCover` owns "a quiz is showing", with one `.fullScreenCover(item:)` on `RootView` (cover decision 1, as built). | 2026-11-09 |
| D25 | Each page's screen makes its Quiz or Results model from the page's run once, in `@State` (cover decision 7, as built). | 2026-11-09 |
| D26 | The cover doesn't store the tab it started from (cover decision 6, as built). | 2026-11-09 |
| D27 | A start that gives no question answers `false` and nothing moves; the caller decides what the student sees (cover decision 9, as built). | 2026-11-09 |
| D28 | The answer sheets name the active voice **مَعْرُوف**, the glossary's word, on the meaning and parse cards alike. The spec's example at `02-quiz.md:198` changes to match. | 2026-11-10 |
| D29 | The tense on a sheet reads **فِعْل مُضَارِع**, and each builder keeps joining فِعْل to the glossary's tense name, as built. No glossary term for the phrase. | 2026-11-10 |
| D30 | A mabnī muḍāriʿ's sheet lists every mood the mabnī chip names (يَنْصُرْنَ: "help / will help" · "will not help" · "did not help"), and its parse line says مَبْنِيّ. Closes the two mabnī `FUTURE FIX`es in the parse builder. | 2026-11-10 |
| D31 | The parse card's explanation keeps the JS's wording, with the bāb line and the line on what collapses. The spec's example changes to it. | 2026-11-10 |
| D32 | Where two forms spell a word alike, the Form row grades either right: Form I's and IV's present passive يُكْتَبُ. The row stays one-pick. A change to S3.2's Form rule. | 2026-11-10 |
| D33 | "Which derivative is this?" grades either type right for a noun spelt the same as both participles, e.g. مُشْتَقّ (شقق VIII). It stays one-pick. Your words: "lets just make it so either answer is correct". | 2026-11-10 |
| D34 | A part-right iʿrāb row gets a tip (يَكْتُبَا picked as manṣūb, majzūm and marfūʿ), and the tip sweep takes part-right picks too. That example already had tips; the answers that had none were يَنْصُرُ picked marfūʿ and manṣūb, نَصَرَ picked mabnī and majzūm, and يَنْسَى picked marfūʿ alone. | 2026-11-10 |
| D35 | A stative verb's command reading oddly (اُقْدُمْنَ "old / ancient!") is logged as a known issue and fixed in a content pass. Nothing changes now. | 2026-11-10 |
| D36 | D17 reaches every hamza inside the word after a long ī, whatever its vowel (يَجِيئُونَ، مَجِيئِهِ), as built. | 2026-11-10 |
| D37 | After the līn yāʾ, يءس keeps its alif (يَيْأَسُ، أَيْأَسَ، اِسْتَيْأَسَ), as built. | 2026-11-10 |
| D38 | Half a citation (a past with no present) is decided later, in SarfCore. The write-the-word builder's stop and its `FUTURE FIX` stay. | 2026-11-10 |
| D39 | Every question builder's JS twin replays the JS's random numbers, and Swift must pick the very same options. The derived builder's twin, which compares sets over 200 draws, is converted. | 2026-11-10 |
| D40 | The derived twin keeps its coverage as built: 107 verbs, with every verb type's give-ups compared. | 2026-11-10 |
| D41 | Everything else on the Wave 3 cards stands as built: the quiz cover's decisions 16–19, the Practice model in one file with Start waiting on a continuation, one SarfQuiz test importing SarfCore `@testable`, and the tidy-up's extra *Used by* lines, with its two commits left apart. | 2026-11-10 |
| D42 | No veto on rows 93–108. | 2026-11-10 |
| D43 | Where two tenses spell a word alike, the Tense row grades either right: تَكَاتَبُوا is past هُمْ and command أَنْتُمْ (564 words in the widest pool). The row stays one-pick, as D32's Form row. | 2026-11-10 |
| D44 | On Practice, Voice with no tense ticked is disabled and says what it needs ("needs the māḍī or the muḍāriʿ"), as built. | 2026-11-10 |
| D45 | Practice's Form row offers I–VIII and X, as built; the spec's anatomy line (`03-practice.md:28`) now says "without IX". | 2026-11-10 |
| D46 | `voiceApplies`, `moodApplies` and `chartAxesApply` move to SarfQuiz, public and tested there, as the recount skeleton put them; the screen only reads them. | 2026-11-10 |
| D47 | The quiz's *Full table* peek gets its words and citation from a peek model of its own, `QuizPeekModel(chart:lexicon:conjugation:)`, made when *Full table* is tapped. `QuizModel(run:)` stays as built, and D25 holds as written (S4.13). | 2026-11-10 |
| D48 | Results' vocabulary is keyed on root + the word as shown: each written word once, and none dropped. تَنْصُرُونَ (I) and تَسْتَنْصِرُونَ (X) are two entries; تَنْصُرُ (she) and تَنْصُرُ (you m) one. A change to the Results model, and the spec line changes. | 2026-11-10 |
| D49 | The Results model reads the streak itself: `ResultsModel(finished:stats:now:)` reads `dayStreak(asOf:)` once, nil when the read fails, so the line is left out rather than showing 0. `AppModel` gains a `StatsService` (S6.2). | 2026-11-10 |
| D50 | A Form I with no bāb keeps its stop in a derived quiz, as built. No root has one; decide again if one is ever authored. | 2026-11-10 |
| D51 | The `~/Library/Application Support/default.store` a scratch check migrated was not yours. Nothing to restore. | 2026-11-10 |
| D52 | The two part-right iʿrāb tips keep their words, in Swift and the JS (D34). | 2026-11-10 |
| D53 | A history store that can't be opened at launch stops the startup, as a broken lexicon does, as built. | 2026-11-10 |
| D54 | The tidy-up fixes the skeleton lines the Wave 3 fixes left untrue: `question-builders.md:291–293` (D30), `:391` and `:399` (D33), and `HistoryContainer.practicePlan()`'s doc (a drawn card asks four rows). | 2026-11-10 |

## Choices

| # | Unit | The choice | Instead it could | Built on? | Where | Veto |
|---|---|---|---|---|---|---|
| 1 | S2.1 | A word's place is one enum, `WordPosition`: `.chartCell(shape, slot)` or `.derivedNoun(type)`. Tense, voice, mood, slot and noun type are read off it. | nine optional fields, as the JS has them | yes — S2.2, S7.1 | `WordSpec.position` | |
| 2 | S2.1 | The field is `derivedNounType`, after its type | `derivedKind`, as the spec and `ARCHITECTURE` say | yes — S7.1 | `WordSpec.derivedNounType` | |
| 3 | S2.1 | `form`, not `formId` | `formId`, as the JS has it | yes | `WordSpec.form`, `QuizPlan.forms` | |
| 4 | S2.1 | A plan's axes are `Set`s, saved as lists in the order the types declare their cases | arrays in the order the student ticked | yes — S3.1, S5.1 | `QuizPlan` | |
| 5 | S2.1 | The parse quiz's saved id is `identify`; "Parse the word" is only its label | rename the id to `parse`, which is also a rule's name | yes — every saved answer | `QuizType.identify` | |
| 6 | S2.1 | A slot is not checked against its tense; the engine answers `nil` for a cell that doesn't exist | a failable init on `WordSpec` | no | `WordPosition.chartCell` | |
| 7 | Wave 0 | S2.1 was committed on its own branch, not on `main`, and `max` was cut from it. `main` stays at S0.8 until you say go. | commit S2.1 on `main` first, as the plan said | yes — everything | branch `worktree-s2-1-wordspec-quizplan` | |
| 8 | Wave 0 | Prep ran as four agent units (engines, app, design, the skeleton), each with its own card and checker | one prep card written by me, as the plan said | no | `docs/max/cards/prep-*.md` | |
| 9 | prep-engines | The verb-ending classes are two enums read off the slot: `slot.madiEndingClass` (`.sakin`, `.mutaharrik`) and `slot.mudariEndingClass` (`.murab`, `.mabni`). The command has none; an engine reads the muḍāriʿ one for it. | one four-case `SeegahType`, read as `slot.seegahType(in: tense)` | yes — R2, R5, S3.2 | `SharedGrammar.swift` | |
| 10 | prep-engines | The mood-bearing slots are `PronounSlot.marksMoodOnLastRadical`, named for why they differ | `hasDistinctMoods`, named for what a student sees | yes — R6 | `SharedGrammar.swift` | |
| 11 | prep-engines | The muḍāriʿ class and the mood-bearing slots stay two facts, as in the JS | one three-case "how this slot marks its mood" | yes — R2, R6 | `SharedGrammar.swift` | |
| 12 | prep-engines | All three are internal to `SarfCore`, with a `FUTURE FIX` for the parse card | public now | yes — S3.2 | `SharedGrammar.swift` | |
| 13 | prep-engines | An engine's parity test builds the service with `withEngine`: the new engine for its group, every other group as `engineBacking` says, still working after the switch. The comparison walks a whole `VerbTypeGroup`. | the corpus stand-in for every other group; refuse a group already switched on | yes — every engine's parity test | `ConjugationService+WithEngine.swift`, `CorpusComparison.swift` | |
| 14 | prep-app | A fixture is read by its whole file name as raw `Data`, from a folder copied as it is | a bare name with `.json` assumed; a typed decode | yes — every fixture test | `Fixture.data(named:)` | |
| 15 | prep-design | Shadows are generated into `MidadShadow.swift` and cast with `.midadShadow(.raised, in: shape)`, from the shape, as a CSS box-shadow does | SwiftUI's `.shadow(color:radius:x:y:)`, which can't draw the focus ring | yes — D3-0 and every component with a shadow | `MidadShadow.swift` | |
| 16 | prep-design | A CSS blur of B becomes a SwiftUI radius of B / 2. Reasoned, not measured. | radius B, as `WordBar`'s hand-drawn shadow uses | yes — D3-0, which measures it | `MidadShadow.swift` | |
| 17 | skeleton-qa | Twenty choices, from the typed option key to Results' vocabulary. They are the skeleton page's *Decisions* section: read them there. | — | yes — the whole quiz | `docs/max/skeletons/question-and-answer.md` | |
| 18 | r3a | `seatHamzas` takes and returns `String`. An engine with no word doesn't call it. | `String?` in and out, as the JS has it | yes — R3, R4, R6 | `HamzaSeating.seatHamzas(_:)` | |
| 19 | r3a | The JS name `seatHamzas` is kept, under a `HamzaSeating` enum | `HamzaSeating.seat(_:)` | yes — R3, R4, R6 | `HamzaSeating.swift` | |
| 20 | d3-0 | An answer's look depends on the surface it sits on: its fill, ink and shadow, as the CSS draws them | one look per state, as the spec's table has it | yes — D3a | `AnswerState.fill(on:)` | |
| 21 | d3-0 | The untouched state is `untouched` | `none`, as the spec writes it, which reads as `Optional.none` | yes — D3a | `AnswerState.untouched` | |
| 22 | d3-0 | `AnswerState` turns right-and-picked into a state: `graded(isPicked:isRight:)`, `ungraded(isPicked:)` | the quiz model works out the four cases itself | yes — S4.10 | `AnswerState` | |
| 23 | d3-0 | One `VerdictMark` for every ✓ and ✕, with its colour | a symbol and a colour at each use | yes — D3a, D3b | `VerdictMark.swift` | |
| 24 | d3-0 | `SignText` marks a `Set<Int>` of letter positions. A position past the end marks nothing. The tint is `SignStyle.lettersOnTint`. | a list of ranges; the diff draws its own tint | yes — D3b | `SignText`, `SignStyle` | |
| 25 | d3-0 | A regular segment has the design's 8pt side padding, and the whole segment takes the tap | Tables' segments as they were, where only the text took the tap | yes — Tables | `SegmentedRow` | |
| 26 | d3a | The views are `AnswerOptionButton` and `AxisGroup`, because SarfQuiz already has `AnswerOption` and `AxisRow` | the brief's names, with `SarfQuiz.` written before the models | yes — the quiz screen | those files | |
| 27 | d3a | One `Chip` with two roles, `.choosing` and `.answering` | a separate `AnswerChip` view | yes — the parse card | `ChipRole` | |
| 28 | d3a | The design system has its own `AnswerPicking` (`one`, `many`). The screen maps SarfQuiz's `SelectionRule` onto it. | `showsTickBox: Bool` | yes — the parse card, the options | `AnswerPicking.swift` | |
| 29 | d3a | A chosen chip that is disabled is faint and dashed, not filled, and keeps its select border | keep the select fill, which hides its faint label | yes — Practice's iʿrāb row | `ChipRole.fill` | |
| 30 | d3a | `AxisLevel` (`.top`, `.under`) and `AxisStack` are shared by the parse card and ChartScope. `AxisGroup` takes an optional hint. | `isUnder: Bool`; each screen writes its own stack | yes — the parse card, ChartScope | `AxisLevel.swift`, `AxisStack.swift` | |
| 31 | d3a | `ParseAxes` takes plain rows. Each chip carries `isPicked` and its own tap. The screen passes a row's note. | generic ids with a picked set per row | yes — the parse card | `ParseRow`, `ParseChip` | |
| 32 | d3a | The screen owns the typed field's focus and its `…` placeholder. `TypedAnswerField.canCheck(_:)` is the one blank-word rule, and Check uses it too. | the field focuses itself; the quiz model ignores a blank Return | yes — the quiz screen | `TypedAnswerField` | |
| 33 | s4-1 | The particle table lives in SarfCore. Its English, and all of `MeaningService`, live in SarfQuiz, because SarfCore has no display text. | both in `SarfCore/Meaning`, as `TECHNICAL_PLAN` places them | yes — S4's meaning builder | `GoverningParticle.swift`, `Meaning/` | |
| 34 | s4-1 | "Form II" is `VerbForm.name`, typed out for each form | built from the saved id as `"Form \(rawValue)"` | yes — the builders and pills | `VerbForm.name` | |
| 35 | s8a | `AWZAN_TAB` opens a tab by name: `home`, `practice`, `tables` or `more`. Any other name stops the app. | raw values on `AppTab` | yes — the screenshot script | `AppRoot.launchName(of:)` | |
| 36 | skeleton-records | Twenty choices, from one index row per answer to keeping `endedAt`. They are the skeleton page's section f: read them there. | — | yes — S7.1 + 7.3 | `docs/max/skeletons/saved-records.md` | |
| 37 | skeleton-pool | Twenty choices, from who owns derived nouns to the internal memberwise init. They are the skeleton page's section f: read them there. | — | yes — S3.1–3.3 | `docs/max/skeletons/pool-axes-and-rules.md` | |
| 38 | d3b | A prompt card's content is a design-system enum of its five layouts, and the quiz maps `Prompt` onto it. Its two sizes are `PromptCardSize`. | take `SarfQuiz.Prompt` directly; a `Bool` `isGraded` | yes — S4.11 | `PromptCardContent`, `PromptCardSize` | |
| 39 | d3b | Text arrives as it is shown: a gloss comes with its quotation marks, and the quiz bar's count comes written out (`2 of 5`) | the component adds the marks and formats the count | yes — S4.11, S4.12, the quiz screen | `PromptCardContent`, `AnswerSheet`, `QuizBarProgress` | |
| 40 | d3b | The endless bar carries its *End quiz* label and action. The sheet's two buttons are one optional `AnswerSheetButton` each. Its verdict is a `VerdictMark`. | an optional `onEnd`; a label and an action passed apart; a `Bool` and a colour | yes — the quiz screen | `QuizBarProgress.endless`, `AnswerSheet` | |
| 41 | d3b | A third tip stops the app. Choosing which two is the caller's job. | drop the rest silently | yes — S4.8 | `AnswerSheet.drawnTips` | |
| 42 | d3b | The diff is a typed `AnswerDiff?` slot | a slot for any view | yes — S4.12 | `AnswerSheet.init` | |
| 43 | d3b | `RunningText` is one shared view for English with Arabic in it. `SheetSurface` is one panel for both the sheet and the peek. | each component draws its own | yes — the sheet, the diff, the peek | `RunningText.swift`, `SheetSurface.swift` | |
| 44 | d3b | The caller names the grid's layout, and the cells are checked against it. Cells come in chart order; the column heads come in as text. | read the layout off the cell count; the caller builds the rows | yes — the quiz screen | `ParadigmGridLayout`, `ParadigmGrid.init` | |
| 45 | d3b | The peek's motion and the sheet's haptic belong to the quiz screen | built into the components | yes — the quiz screen | `FullTablePeek`, `AnswerSheet` | |
| 46 | d3c | A list group is the design system's own bordered box, not SwiftUI's `List`, as the plan's Appendix B default says | `List` with `.insetGrouped` | yes — the More screen (S8b) | `ListGroup` | |
| 47 | s3-2 | The live check is one function on `LiveRule`, taking the pool's contents and giving a `Bool`. Relevance reads the same check for the kinds of question | `ParseAxisRule.isLive(in: WordPool)` for the rows only, with S3.3 writing its own for the kinds; or a count, as the JS's `distinctAnswers` is | yes — S3.3 | `LiveRule+Pool.swift` (`CHOICE`) | |
| 48 | s3-2 | A rule that counts a fact its pool doesn't hold stops inside that check, with an exit test for each way round. That is the first of S3.3's three stops | leave the stop to relevance, as the skeleton's section e has it | yes — S3.3 | `LiveRule+Pool.swift` | |
| 49 | s7-1-7-3 | `openSession` returns the session unsaved, and `record` inserts it while it has no answers | insert it at open and delete it at close if empty | yes — the quiz run | `HistoryService` | |
| 50 | s7-1-7-3 | `Accuracy`'s init stops the app when `answered` is 0, or `correct` is not in `0...answered` | the plain memberwise init, unchecked | yes — every stat | `Accuracy.init` | |
| 51 | s7-1-7-3 | The app's tests make `Answer`s with SarfQuiz's internal inits through `@testable import SarfQuiz`. Earlier app tests reached only its public face. | decode hand-written JSON answers | yes — any app test that needs an `Answer` | `AwzanTests/SampleAnswers.swift` | |
| 52 | skeleton-builders | A free function per kind, named after its category; no builder protocol | a protocol with a type per kind; static functions on `Question` | yes — S4.2–4.6 | page §e, decision 1 | |
| 53 | skeleton-builders | Each builder is an entry (finds its word) and a maker (asks about a given word) | makers only, with dispatch drawing; entries only | yes — S4.2–4.6 | decision 2 | |
| 54 | skeleton-builders | A builder that can't says `nil`; every retry budget stays where the JS has it | a typed reason; `throws`; builders that never give up | yes — S4.2–4.7 | decision 3 | |
| 55 | skeleton-builders | No shared option or wording helper: options written out with `AnswerOption`'s init, sentences in each builder's file | `wordOption`/`chip` makers; one wording file; a wording file per builder | yes — S4.2–4.5 | decision 4 | |
| 56 | skeleton-builders | `ChoiceRule`: each choice kind declares its pick and its wrong-option count, counted as wrong options | numbers in each builder; fields on `QuestionRule` | yes — S4.3, S4.4 | `ChoiceRule.swift`, decision 5 | |
| 57 | skeleton-builders | `ChoiceRule` has no `category`: a builder reads its kind's row by name | a `category` on each row, as `QuestionRule` has, read only by its test | yes — S4.3, S4.4 | `ChoiceRule.swift`, decision 5 | |
| 58 | skeleton-builders | The count is one field, `wrongOptionRange`: the fewest wrong options a kind is asked with, and the most it shows | `wrongOptionCount`, as first written; two fields, `fewestWrongOptions` and `mostWrongOptions` | yes — S4.3, S4.4 | `ChoiceRule.wrongOptionRange` | |
| 59 | skeleton-builders | The which-form question asks a public SarfCore function; the made-up form takes an object and has no bāb and no maṣdar | a public init on `Root`; the ف ع ل pattern; only the root's own forms | yes — S4.4 | `ConjugationService+AsIfInForm.swift`, decision 6 | |
| 60 | skeleton-builders | Form I is a wrong form for a root with no Form I, as the JS | refuse it, as `IOS_PORT_PLAN.md:447` | yes — S4.4 | decision 7 | |
| 61 | skeleton-builders | A parse sheet lists every reading the card grades right, the drawn cell's first | the drawn cell's alone; the doer's collapse only | yes — S4.5 | decision 8 | |
| 62 | skeleton-builders | Each entry finds its own word; after a parse nil the run probes the draw itself | the run or dispatch always draws, and hands the parse maker the word | yes — S4.5, S4.7 | decision 9 | |
| 63 | skeleton-builders | Decisions 10–15 on the page: internal builders, names after categories, a derived question's `wordSpec`, the pick card's verb conjugated, an empty row list stops, case order before a pick | as each row says | yes — S4.2–4.5 | page §f | |
| 64 | skeleton-run | `QuizRun` is `@MainActor @Observable` in SarfQuiz; SarfQuiz's package names macOS 14 | in the app; a plain struct observed through the Quiz model; `@available` on the class | yes — S4.6–4.7, S4.10, S6.1 | `QuizRun`, decision 1, the wiring | |
| 65 | skeleton-run | The app reads a run and never sets it. The fields an intent changes are `public internal(set)`, and `source` is internal, so the starts and intents can live in their own files | `private(set)`, with the starts and intents in `QuizRun.swift` | yes — S4.7 | `QuizRun`, page §c | |
| 66 | skeleton-run | `QuizRun`'s init is internal: a run comes from the two starts; tests make one by hand | a public init the app could call | yes — S4.7, S4.10 | `QuizRun.init` | |
| 67 | skeleton-run | Dispatch is `QuestionDispatch.question(from:asking:using:)`, relevance handed in, a `switch` over the category | work out relevance itself, as the JS; a table of builders | yes — S4.6 | page §e, decision 2 | |
| 68 | skeleton-run | Two starts, a pool handed in: drawing (with a kind) and asking (always `drillTheMisses`); a Home drill is a plan drawn by the stream | each starter draws, as the JS; the run walks the pool | yes — S4.7, S4.9, S5.3, S6.1 | page §e, decision 3 | |
| 69 | skeleton-run | The source is one of three cases, and its case says whether the run is endless | stream fields on the run; endless read off the plan | yes — S4.7, S4.10 | `QuestionSource`, decision 4 | |
| 70 | skeleton-run | A set length is drawn at the start; endless draws the next in `check()`; `hasNext` only reads | draw each when reached; draw at `advance()` | yes — S4.7, S4.10 | decision 5 | |
| 71 | skeleton-run | A repeat is the same kind about the same cell | the JS key (ends *Write the word* at 14); the word a card shows | yes — S4.7 | `RecentQuestion`, decision 6 | |
| 72 | skeleton-run | A row is dropped where the JS gives up, the first in card order whose requirement left out lets a word through; a set length draws again without it, from an empty window. **This replaces the pool skeleton's approved default, the first failed draw** | at the first failed draw (the approved default, ledger D6); after 3 | yes — S4.7, S4.10 | `QuestionStream`, decision 7 | |
| 73 | skeleton-run | `SessionRecorder`: three `@MainActor` calls that don't throw | closures; throwing calls; the run holds the history service | yes — S4.7, S7.2 | `SessionRecorder`, decision 8 | |
| 74 | skeleton-run | The stream keeps the random source as `any RandomSource`; a given run has none | a generic `QuizRun<Random>`; `inout` on each intent | yes — S4.7 | `QuestionStream.random`, decision 9 | |
| 75 | skeleton-run | The walk is off the main thread before a run; the run draws on the main actor | draw ahead on a background task; an actor | yes — S4.7, S5.3 | decision 10 | |
| 76 | skeleton-run | Decisions 11–20 on the page: picks as one `Submission` on the run, a clock handed once, the pool kept and the plan read off it, the score in words, `end()` once, every miss in order, 30 and 250 as data, `nil` from an empty start, no `startedAt`, a public `NoHistoryRecorder` | as each row says | yes — S4.7, S4.10, S6.1 | page §f | |
| 77 | skeleton-recount | A recount takes the plan, `draft.plan(playableTypes:)`, the call Start makes | the draft and the playable types; a key with no length | yes — S5.2–5.3 | page decision 1 | |
| 78 | skeleton-recount | A count keeps its pool, and Start plays it with no second walk | the plan, relevance and count only, and Start walks again, as the JS; only the pool | yes — S5.2–5.3, S5.6 | `CountedSetup.pool`, decision 2 | |
| 79 | skeleton-recount | Which chips can't apply is the draft's, read in the frame of the tap: `voiceApplies`, `moodApplies`, `chartAxesApply` | in the count; disabling chips the pool has no words for | yes — S5.4–5.5 | page decision 3, section e | |
| 80 | skeleton-recount | The counter lives in SarfQuiz, in its own file, tied to no actor; `recount` is `@concurrent`; the model is `@MainActor` and holds the task | in the app; an actor; `Task.detached` in the model | yes — S5.2–5.3 | `SetupCounter`, decision 4 | |
| 81 | skeleton-recount | A newer change cancels the older recount; the count looks at cancellation once, before its walk; a started walk runs to its end | a walk that stops part way; a 100 ms wait before each walk | yes — S5.2–5.3 | `SetupCounter`'s `ACCEPTED TRADE-OFF`, decision 5 | |
| 82 | skeleton-recount | A count is stale when its plan is not the draft's, checked on the main actor when it lands | `Task.isCancelled` after the await; a change number | yes — S5.2–5.3 | `CountedSetup.plan`, decision 6 | |
| 83 | skeleton-recount | The bar shows the last count that landed, with no spinner or dimming; the first count is made at once, so there is always one | dim it; a spinner; an optional count and a "no count yet" bar | yes — S5.2–5.3, S5.4–5.5 | page decision 7 | |
| 84 | skeleton-recount | Start looks as the count shown says; a tap waits for the draft's count and plays its pool if it isn't empty | disable Start while a recount runs; play a stale count | yes — S5.6 | page decision 8, `currentCount()` | |
| 85 | skeleton-recount | The model takes its recount as a function; tests hand it a `HeldRecount` actor that holds every recount of a plan until the test lets it through, notes whether it was cancelled, then counts with `count(_:)` and never stops for a cancel. So only the plan check drops a late count, and the test still sees the cancel | real recounts only; a protocol; sleeps; a held recount that calls `recount(_:)`; one that never reads `Task.isCancelled` | yes — S5.2–5.3 | page decision 9, section e | |
| 86 | skeleton-recount | The model's tests await a recount through `HeldRecount.ended(_:within:)`, which gives up after five seconds, so a lost continuation fails the test instead of hanging it. The guard has its own test: a recount never let through has not ended after 100 ms | await `runningRecount?.value` directly; `@Test(.timeLimit)`, which can't end the hang; a guard with no test of its own | yes — S5.2–5.3 | page section e | |
| 87 | skeleton-recount | Every change recounts, the length too, so the counted pool's plan has the length Start runs | skip the walk on a length tap | yes — S5.2–5.3 | page decision 10 | |
| 88 | skeleton-recount | `isEmpty` is read off the count, not the live kinds, and the bar's "Nothing" line follows it, not the pool skeleton's `liveCategories.isEmpty` | empty when nothing is live, as the pool skeleton's question 21; the JS's tick over a zero count | yes — S5.4–5.5, S5.6 | `CountedSetup.isEmpty`, decision 11 | |
| 89 | skeleton-recount | A setting that changes what is playable is caught on the screen's appearing, by `recountIfOutOfDate()` | `AppModel` recounts Practice; recount on every appearing | yes — S5.2–5.3, S5.6 | page decision 12 | |
| 90 | skeleton-recount | The names `CountedSetup`, `SetupCounter`, `count`, `recount`, `counted`, `runningRecount` | `RecountResult`; one `count` with an `async` twin | yes | page decision 13 | |
| 91 | skeleton-recount | `CountedSetup`'s memberwise init is internal | public | yes — the app's tests use the real counter | `CountedSetup.init`, decision 14 | |
| 92 | skeleton-recount | `runningRecount` is the last recount started, kept after it ends; nil only before the first change | cleared when it ends, while it is still the latest | yes — S5.2–5.3 | page section e | |
| 93 | s4-4 | **Replaced by row 129 (D39).** The twin writes, per verb, kind and noun type, the wrong options in every one of 200 draws and in any of them, and the count; Swift is checked against both and the count, and over 600 seeds offers every one | the JS's list-building written again in the dump, to write the whole list | yes — the parity test | `dump-derived-questions.mjs`, `DerivedQuestionParityTests` | |
| 94 | s4-4 | The dump chooses each noun type by answering the maker's first random pick, and stops if the question comes back about another | let the maker pick, and group what comes back | yes — the parity test | `dump-derived-questions.mjs` (`pickingFirst`, renamed when the twin came to replay the JS) | |
| 95 | s4-4 | The twin also writes the widest derived pool's give-ups: each verb some maker makes no question about, for one noun type or at all, found by one draw per kind and noun type; every other verb of that pool must be asked by each Swift maker | nothing past the two plans, so no give-up is compared (as first built); the whole widest pool, *Needs the owner* 1(b) | yes — the parity test | `dump-derived-questions.mjs` (`CHOICE` in the header), `DerivedQuestionParityTests` | |
| 96 | skeleton-cover | Results is a page of the same cover: `QuizCoverPage.results(run)` | a push inside the cover; a second cover; the page without its run | yes — S4.13, S6.3 | `QuizCoverPage`, decision 3 | |
| 97 | skeleton-cover | `drillAgain(_:)` takes the misses Results lists | the cover works them out | yes — S6.3 | decision 10 | |
| 98 | skeleton-cover | The starter keeps one random source for every run | a function that makes one per run | yes — S4.13 | `QuizRunStarter.random`, decision 11 | |
| 99 | skeleton-cover | The starter's two starts wrap `QuizRun`'s two | callers pass the three tools themselves | yes — S4.13 | decision 12 | |
| 100 | skeleton-cover | `page`'s setter is private; the intents sit in `QuizCover.swift` with bodies S4.13 writes | intents in their own file, `page` settable in SarfQuiz | yes — S4.13 | decision 13 | |
| 101 | skeleton-cover | `openQuiz` stops if a cover is already up | put the new one up over it | yes — S4.13 | decision 14 | |
| 102 | skeleton-cover | The names `QuizCover`, `QuizCoverPage` (`.quiz`, `.results`), `QuizRunStarter`, `quizCover`, `openQuiz`, `finish`, `quit`, `close`, `sameSetupAgain`, `drillAgain` | `QuizSession`, `QuizRouter`; `.answering`; `endQuiz`, `done` | yes | decision 15 | |
| 103 | skeleton-cover | The cover comes down through a private closure the app model hands in, `closeCover` | the cover holds `AppModel` (can't, from SarfQuiz); SwiftUI's `dismiss` (leaves the run going); an `isClosed` flag the app model watches | yes — S4.13 | `QuizCover.closeCover`, decision 16 | |
| 104 | skeleton-cover | Public is only what the app makes, reads or calls: the starter's fields, `cover.starter` and `start(asking:from:)` are internal | everything public | yes — S4.13 | section c, decision 17 | |
| 105 | skeleton-cover | A test opens a cover on Results with an internal `init(page:starter:closeCover:)`; the public init opens on the quiz | `page` as `public internal(set)` | yes — the stop tests, S4.13's flow tests | `QuizCover.init(page:…)`, decision 18 | |
| 106 | skeleton-cover | Each stop's message is named now, and its exit test written now, the message check a known issue until the body exists | check the stop only; leave the tests to S4.13; `.disabled` until then | yes — S4.13 | `QuizCoverStopTests`, page section e, decision 19 | |
| 107 | s5-2-5-3 | Start waits on a continuation that a landing count resumes, not in a loop (*Needs the owner* 2) | the loop | yes — S5.6 | `PracticeModel.startsWaiting` (`CHOICE`, `ACCEPTED TRADE-OFF`) | |
| 108 | s5-2-5-3 | A stale `currentCount()` always recounts the draft, since a setting may have changed it with no recount under way; a recount already walking it still lands first | wait on the running recount only, and leave a settings change to `recountIfOutOfDate()` | yes — S5.6 | `PracticeModel.currentCount()` (`CHOICE`) | |
| 109 | s4-10 | The model keeps only the run and stores nothing. Every value, the typed text too, is read off the run each time | keep the picks or the typed text in the model and hand the run a submission at Check | yes — S4.13 | `QuizModel` (`CHOICE`) | |
| 110 | s4-10 | The model hands over display-ready values, using the design system's value types (`AnswerState`, `ChipLabel`, `AxisLevel`, `AnswerPicking`, `PromptCardSize`, `VerdictMark`) and finished strings | hand over facts only (`isPicked`, `isCorrect`, keys) and leave the mapping to the screen or the sections | yes — S4.13 | `QuizModel+Types.swift` (`CHOICE`) | |
| 111 | s4-10 | `tapOption(_:)` checks a one-pick question at once, so one tap answers | the screen calls `check()` after the pick | yes — S4.13 | `QuizModel.tapOption` (`CHOICE`) | |
| 112 | s4-10 | Check is one three-case value: `.hidden`, `.disabled`, `.enabled` | two `Bool`s, `showsCheck` and `canCheck` | yes — S4.13 | `CheckButton` (`CHOICE`) | |
| 113 | s4-10 | The ask and its hint are hidden once checked on every kind of question, as screenshot 07 shows for a meaning question | hide them on the parse card only | yes — S4.13 | `QuizModel.ask` (`CHOICE`) | |
| 114 | s4-10 | A dropped row is handed over as its `label` and `reason` apart, so the screen can set the label in the heavier weight; the label is `JudgementCategory(axis).label` | one finished string; or reuse the design system's `RetiredQuestionKind` | yes — S4.13 | `DroppedRow` (`CHOICE`) | |
| 115 | s4-10 | `FullTableChart` carries only the word spec, the shape and the cells to outline, not the words or the citation (*Needs the owner* 1 on its card) | the model reaches the lexicon and the service | yes — S4.13 | `FUTURE FIX, the peek's words` | |
| 116 | s4-10 | `QuizCopy` holds the button and alert words the model doesn't read (Check, End quiz, Quit, Cancel, Full table, …) beside the sentences it does | leave the button words to S4.13 | yes — S4.13 | `QuizCopy` (`CHOICE`) | |
| 117 | s4-10 | The model gives `firstMissedAxis`, so the screen scrolls without working it out | the screen finds the first row with `isCorrect == false` | yes — S4.13 | `QuizModel.firstMissedAxis` (`CHOICE`) | |
| 118 | s4-10 | The model is `@Observable` though it stores nothing observed; the views are told of changes through the run they read via it | a plain struct, as `MoreModel` is | yes — S4.13 | `QuizModel` (`CHOICE`) | |
| 119 | s4-10 | The peek's chart label is `FullTableChart.label`, from `QuizCopy.chartLabel(form:shape:)`, a second copy of Tables' `ChartLine.title` rule | read Tables' wording; or wait for the peek's own model | yes — S4.13 | `QuizCopy.chartLabel` (`FUTURE FIX, one chart label`) | |
| 120 | s4-10 | The Quit alert's words are `QuizCopy.quitAlertTitle` and `QuizCopy.cancel`; its button is `QuizCopy.quit`, the same word as ✕'s VoiceOver label | a second constant for the alert's "Quit" | yes — S4.13 | `QuizCopy.quit` (`CHOICE`) | |
| 121 | s4-10 | A right answer is `isCorrect` in every value the model hands over, as SarfQuiz names it; the design system's `AnswerState.graded(isPicked:isRight:)` keeps its own name | `isRight` throughout | yes — S4.13 | `QuizModel+Types.swift` (`CHOICE`) | |
| 122 | s7-2 | `AppModel` holds both the history store and `history`, the one `HistoryService` | the store only, each run starter making its own service | yes — the run starter (Wave 4) | `AppModel.history` (`CHOICE`) | |
| 123 | s6-1 | The Results model is a `@MainActor struct` worked out once in its init | an `@Observable` class now; it becomes one when Results keeps state of its own (the *See the table* peek) | yes — S6.2–6.3 | `ResultsModel` (`CHOICE`) | |
| 124 | s6-1 | By question's rows are the app's `CategoryAccuracy`, the type Home's weakest row uses | a type of Results' own with the same three facts | yes — S6.2 | `ResultsModel.byQuestion` (`CHOICE`) | |
| 125 | s6-1 | By question is worst first (Q-07(d)'s default), by Home's weakest-row comparison, written out again (`FUTURE FIX, one weaker rule`) | the order first judged, as the JS has it; best first, as the mock shows | yes — S6.2 | `byQuestion(of:)` (`CHOICE`), `isWeaker` | |
| 126 | s6-1 | A miss says what was given as options, not labels (`WhatWasSaid`), so its card labels them as the quiz does | labels written by the model | yes — S6.2 | `WhatWasSaid` (`CHOICE`) | |
| 127 | s6-1 | A miss's tip is the first of `Tip.shown(for:)`, the one the sheet showed first | every tip the sheet showed (up to two) | yes — S6.2 | `Miss.init` (`CHOICE`) | |
| 128 | s6-1 | The ways out are one list of three cases, in the order the buttons stack; Same setup again carries nothing | three separate facts, an empty list meaning no button | yes — S6.3, S4.13 | `Exit`, `exits(missing:)` (`CHOICE`) | |
| 129 | derived-fixes | The derived twin writes four draws per verb, kind and noun type, each draw's numbers and options, and Swift replays the JS's numbers (D39; replaces row 93) | one line per draw with the whole question (about 1 MB); more draws | yes — the parity test | `dump-derived-questions.mjs` (`CHOICE`, `DRAWS`) | |

**On their cards, built on by nothing:** prep-engines 1 · prep-app 6 · prep-design 13 · r3a 4 · r3 6 · r2 10 · r5 12 ·
s4-1 17 · s8a 17 · d3-0 16 · d3a 16 · d3b 25 · d3c 28 · r4 13 · r6 15 · r2-d5 6 · s2-2-2-3 8 · s3-1 3 · s3-2 3 · s3-3 6 · s4-8 8 · s4-11 12 · s5-1 10 · s7-1-7-3 7 · skeleton-builders 3 · skeleton-run 3 · s4-2 6 · s4-3 12 · s4-4 9 · s4-5 10 · s4-6-4-7 14 · skeleton-cover 1 · s5-2-5-3 11 · r3b 6 · s2-d13 6 · tidy-2 9 · s4-9 13 ·
s5-4-5-5 26 · s4-10 12 · s7-2 8 · s6-1 9 · parse-fixes 10 · derived-fixes 13 · tip-fix 9.
