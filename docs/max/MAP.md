# Map

Every Swift file, one line each, by layer, in reading order. Each line is the file's own opening comment.
Written by `node ios/tools/map.mjs`; do not edit by hand. ⚠ marks a file over 400 lines.

## SarfCore — morphology

`ios/Packages/SarfCore/Sources/SarfCore/`

**Models/**

- `Bab.swift` · 51 — The six patterns of the basic verb (Form I), and the three short vowels they are made of.
- `ChartShape.swift` · 106 — Which table a word belongs to: tense, voice and mood, and the nine valid combinations of them.
- `ConjugationSpec.swift` · 25 — What to conjugate: a root, one of its forms, and one of the nine charts.
- `GrammarTypes.swift` · 64 — The shapes the grammar tables are written in.
- `Marks.swift` · 14 — The marks a vowelled word is written with.
- `Root.swift` · 116 — A root as the lexicon holds it, and a root paired with one of its forms.
- `RootForm.swift` · 89 — How one form of a root behaves: its meaning, and the few facts the engines can't work out from the letters alone.
- `VerbType.swift` · 54 — Verb types, at two levels:
- `Vocabulary.swift` · 62 — The small fixed sets the rest of the code is built from: pronoun slots, verb forms (I–X) and the three derived nouns.

**Text/**

- `ArabicText.swift` · 38 — Helpers for Arabic words that aren't about conjugation.

**Lexicon/**

- `Classification.swift` · 35 — Works out a root's verb type from its letters.
- `ContentGate.swift` · 37 — Which verb types a student can drill.
- `LexiconService.swift` · 108 — Loads roots.json, checks it, and answers questions about the roots.

**Grammar/**

- `SalimGrammar.swift` · 320 — The sālim tables: the stems, the endings and the derived-noun stems.
- `SharedGrammar.swift` · 253 — Grammar facts that hold for every verb type.

**Conjugation/**

- `ConjugationService+Citation.swift` · 23 — How a verb is named.
- `ConjugationService+Load.swift` · 49 — Building the service the app uses.
- `ConjugationService+Wazn.swift` · 64 — The patterns (awzan): the same words, built on the reference root ف-ع-ل.
- `ConjugationService.swift` · 154 — The one door to conjugation.
- `EngineBacking.swift` · 34 — Where each verb group's words come from.
- `VerbTypeConjugator.swift` · 39 — The engine for one verb group.

**Conjugation/Corpus/**

- `ContentHash.swift` · 18 — The hash the corpus records for the roots.json it was exported from.
- `CorpusConjugator.swift` · 32 — A conjugator that reads the corpus instead of building words.
- `GoldenCorpus.swift` · 162 — golden-corpus.json: every word the JS service gave for the lexicon, decoded and checked.

**Conjugation/Engines/**

- `SalimConjugator.swift` · 56 — The engine for sound (sālim) verbs.
- `Templates.swift` · 121 — The mechanical steps every engine performs on a word.

## SarfQuiz — quiz rules and their wording

`ios/Packages/SarfQuiz/Sources/SarfQuiz/`

**Models/**

- `Answer.swift` · 37 — One question answered: the question whole, what was given, the verdict, and when.
- `AnswerOption.swift` · 41 — One option a question offers: what it stands for, which word it is, whether it is right, and any particle shown with it.
- `AxisJudgement.swift` · 29 — One row of a parse card, judged.
- `AxisRow.swift` · 38 — One row of a parse card: which axis it asks, how it is picked, and its chips in order.
- `Feedback.swift` · 27 — What the answer sheet says about the word once the answer is in.
- `GivenAnswer.swift` · 27 — What the student gave, as an answer keeps it: one case per response mode.
- `IrabState.swift` · 15 — The four answers the iʿrāb row offers: the three moods, or mabnī.
- `JudgementCategory.swift` · 49 — What one right-or-wrong verdict counts toward: a row of a parse card, or a whole question.
- `OptionKey.swift` · 93 — What an answer option stands for: the typed value that is graded and saved.
- `ParseAxis.swift` · 20 — The five rows of a parse card; each one's id is saved with every parse answer.
- `Prompt.swift` · 35 — What the card above the answers shows: one of five kinds.
- `Question.swift` · 51 — One question exactly as it was asked: its kind, its word, what it showed, how it is answered.
- `QuestionCategory.swift` · 35 — The six kinds of question the quiz asks; each one's id is saved with every answer.
- `QuizPlan+Restore.swift` · 93 — Reading a saved plan back, for "run this setup again".
- `QuizPlan.swift` · 131 — What a session draws its words from, and for how long.
- `QuizType.swift` · 17 — The four kinds of quiz.
- `RandomSource.swift` · 14 — Where every random choice in the quiz comes from.
- `Response.swift` · 22 — How a question is answered, and what counts as right: one of three modes.
- `SelectionRule.swift` · 16 — Whether a question takes one pick or several.
- `Submission.swift` · 19 — What the quiz run hands grade(): the student's picks or text, before they are judged.
- `WordSpec.swift` · 76 — Which word a question is about, written as keys so it stays true after the lexicon changes.

**Glossary/**

- `Term.swift` · 19 — A grammar word as the app writes it: in Latin letters and in Arabic.
- `Terms.swift` · 87 — The names of the grammar ideas the screens label things with.

## Awzan — the app

`ios/Awzan/`

**DesignSystem/Tokens/**

- `MidadColor.swift` · 115 — GENERATED by ios/tools/generate-tokens.mjs from design/midad/tokens.json. The twenty semantic colours, as one namespace over Assets.xcassets/Colors. Do not edit by hand — re-run the generator. Design system version 1.
- `MidadMetrics.swift` · 68 — GENERATED by ios/tools/generate-tokens.mjs from design/midad/tokens.json. Spacing, corner radii and the fixed sizes. Do not edit by hand — re-run the generator. Design system version 1.
- `MidadShadow.swift` · 145 — GENERATED by ios/tools/generate-tokens.mjs from design/midad/tokens.json. The shadows, and the modifier that casts one in a view's shape. Do not edit by hand — re-run the generator. Design system version 1.
- `MidadType.swift` · 233 — GENERATED by ios/tools/generate-tokens.mjs from design/midad/tokens.json. The type scale. TypeStyle itself — how a style becomes a font — is hand-written next door. Do not edit by hand — re-run the generator. Design system version 1.
- `TypeStyle.swift` · 179 — Turns an entry of the type scale into a real font with a fixed line height.

**DesignSystem/**

- `BidiText.swift` · 29 — Helpers for mixing Arabic and English in one line without the letters reordering.
- `DesignSystemGallery.swift` · 247 — A developer page showing every text style, colour, shadow and family of components on one scrollable screen, for checking them by eye (in Night mode, or at the largest text size). It is not part of the real app.

**DesignSystem/Components/**

- `Chip.swift` · 115 — The chip: a button for choosing from a set where every option should stay visible, including the ones that aren't available.
- `FlowLayout.swift` · 70 — A layout that places items left to right and wraps onto the next line when the line is full.
- `MidadButton.swift` · 94 — The three button styles. Use one primary button per screen.
- `ParadigmList.swift` · 97 — The conjugation table as a vertical list: one row per pronoun, with the word on the right.
- `RootTiles.swift` · 117 — A root shown as three separate letter tiles, with the first letter on the right.
- `SectionLabel.swift` · 28 — The small muted label above a group of controls ("Form", "Tense", "Voice").
- `SegmentedRow.swift` · 131 — A row of segments where exactly one is selected, for choosing between a few fixed options (tense, voice, mood).
- `WordBar.swift` · 128 — The bar at the top of Tables. It is either a search field, or shows the chosen verb.

**DesignSystem/Gallery/**

- `GalleryBench.swift` · 22 — One family of components on the design-system gallery, under one title.
- `TablesComponentsBench.swift` · 74 — The gallery's bench for the components the Tables screen uses.

**Services/Settings/**

- `ContentGate+Settings.swift` · 15 — Which held-back verb types the settings have released.
- `Setting.swift` · 60 — What a setting is. The settings themselves are listed in SettingsTable.swift.
- `SettingValues.swift` · 34 — The kinds of value a setting holds, other than on/off.
- `Settings.swift` · 54 — The app's settings, saved on the device.
- `SettingsTable.swift` · 48 — Every setting in the app, in one place. Adding one is a case in `SettingID`, a row here, and a line in `Settings.entries`.

**App/**

- `AppModel.swift` · 64 — What the whole app shares: the verbs, the settings, the selected tab, and each tab's own state.
- `AppRoot.swift` · 63 — The first thing on screen: the app, or why it could not start.
- `AppTab.swift` · 30 — The app's four tabs.
- `Appearance+ColorScheme.swift` · 18 — How the appearance setting becomes a colour scheme.
- `AwzanApp.swift` · 26 — Awzan (أوزان, "patterns"): the app target. It holds UI and platform code only; the logic lives in the SarfCore and SarfQuiz packages.
- `RootView.swift` · 62 — The main screen: four tabs.

**Features/Tables/**

- `ChartLineSection.swift` · 58 — The line that names the chart, and the button that opens it.
- `ChartPickersSection.swift` · 58 — The three pickers that choose the chart: tense, voice and iʿrāb.
- `ChartTableSection.swift` · 28 — The table: one row for each pronoun.
- `FormChipsSection.swift` · 38 — A chip for every form the chosen verb has.
- `TablesModel+Chart.swift` · 69 — The chart the shown verb and the pickers name, and what the screen needs to draw them.
- `TablesModel+Search.swift` · 46 — The verbs the search lists.
- `TablesModel+Types.swift` · 123 — The values the Tables model hands to its screen.
- `TablesModel.swift` · 136 — What the Tables tab remembers: the verb, its form, the chart's pickers, and whether the table is showing.
- `TablesPreviewSupport.swift` · 49 — A model on the real verbs, for the Tables previews. Not part of the real app.
- `TablesScreen.swift` · 63 — The Tables tab.
- `TablesSegments.swift` · 25 — The options of the three pickers, as the segmented rows take them.
- `TablesWording.swift` · 91 — The words the Tables sections write, kept apart from the views so they can be tested without drawing anything.
- `VerbResultsSection.swift` · 84 — The list of verbs under the search field.
- `WordBarSection.swift` · 63 — The bar under the title: a search field, or the verb that was chosen.

## Tests — SarfCore

`ios/Packages/SarfCore/Tests/`

**SarfCoreTests/**

- `ArabicTextTests.swift` · 93 — Tests for ArabicText. The expected values for the named words were taken from the JavaScript version's output.
- `AvailabilityTests.swift` · 86 — Tests for what is playable: where each group's words come from, the content gates, and which verb types the app offers.
- `ChartAuditTests.swift` · 106 — The chart audit: every chart of a verb type's patterns, written out as tables a person can read against a madrasa chart. It lives in docs/audit/ and is rendered by the engine, so it can't drift from it: the test fails when the file and the engine disagree.
- `ChartSelectionTests.swift` · 46 — Which stems and which endings each of the nine charts reads.
- `CitationAndWaznTests.swift` · 162 — Tests for citations and the reference-root patterns. Conjugators are stand-ins, so the marker words show which chart and root each call reached.
- `ConjugationService+WithEngine.swift` · 35 — A service with one engine the app doesn't use yet, so a test can run it before its group is switched on.
- `ConjugationServiceTests.swift` · 344 — Tests for the conjugation service: what it sends to a conjugator, what it stops before one, and that its checks agree with the exported corpus.
- `CorpusComparison.swift` · 82 — What a service answers, compared with the golden corpus word by word. Shared by the engine parity tests.
- `CorpusComparisonTests.swift` · 152 — What the corpus comparison reports when an engine differs from the corpus by one answer.
- `CorpusLoaderTests.swift` · 238 — The corpus loader and its stand-in conjugator, on corpora small enough to read. The bundled files are checked in StandInTests.
- `EndingClassTests.swift` · 81 — The past and present ending classes of each slot, and the slots that mark the mood on the last radical. Typed by hand from vocabulary.js, then checked against the sālim endings.
- `ExportedVocabularyTests.swift` · 139 — Checks the vocabulary enums against the two JSON files: every type, form, bab, chart shape, slot and derived-noun key in the files must decode into an enum, and no enum case may go unused by the data.
- `GrammarTypesTests.swift` · 65 — The marks, and the shapes the grammar tables are written in.
- `LexiconTests.swift` · 217 — Tests for the lexicon: classify, the real roots.json, and the loader's refusals.
- `MudariPrefixTests.swift` · 44 — The muḍāriʿ prefix: its letter by pronoun, its ḥaraka by form and voice. Typed from the grammar, not from the table.
- `SalimEngineTests.swift` · 223 — The sālim engine, through the public service. The hand-typed words are the sālim ones from the JS smoke test (test/smoke.mjs, the `cases` list), typed there independently of the template constants, and ported unchanged.
- `SalimGrammarTests.swift` · 203 — The sālim tables, read directly. The stem checks are the ones in the JS smoke test (test/smoke.mjs, "The two seams every future conjugator will lean on"), ported one for one.
- `SalimParityTests.swift` · 59 — The sālim engine against the golden corpus, which is what the JS engine produced for the same lexicon. The exit for the sālim unit: zero difference.
- `ServiceFixtures.swift` · 108 — Shared by the conjugation tests: a stand-in conjugator, a service built from stand-ins, and small roots made in code.
- `StandInTests.swift` · 126 — The service built by `load()`, checked against the bundled corpus: every cell the JS service answered is answered the same way here.
- `TemplatesTests.swift` · 229 — The steps every engine takes on a word. Expected words are typed out here as scalars (the marks in order), so a mark in the wrong place shows.
- `TestResources.swift` · 36 — Shared by the tests that read the bundled JSON files.
- `VocabularyTests.swift` · 204 — Tests for the vocabulary enums. The raw values and their order are pinned as literals, so changing one fails a test (saved data depends on them). ExportedVocabularyTests checks the same enums against the JSON files.
- `WithEngineTests.swift` · 88 — An engine tried through `withEngine` before the app uses it.

## Tests — SarfQuiz

`ios/Packages/SarfQuiz/Tests/`

**SarfQuizTests/**

- `AnswerStorageTests.swift` · 132 — How an answer is saved, one sample per response mode, with its question embedded whole.
- `Fixture.swift` · 21 — Reads the JS dumps in Fixtures/, for the tests that check SarfQuiz against them.
- `FixtureTests.swift` · 24 — The Fixtures folder reaches the test bundle, and asking for a file that is not there fails the test.
- `OptionKeyTests.swift` · 64 — How an option key is saved: one field named after its case, for each of the seven.
- `PlanRestoreTests.swift` · 122 — A saved plan coming back: what is kept, what is left out and reported, and what can't be read at all.
- `QuestionSamples.swift` · 235 — Five sample questions, one per prompt kind and covering every response mode, with the JSON each is saved as.
- `QuestionStorageTests.swift` · 104 — How a question is saved, one sample per prompt kind, typed out key by key.
- `QuestionVocabularyTests.swift` · 89 — The saved ids of the question vocabulary, typed out, and how they map onto each other.
- `QuizPlanTests.swift` · 156 — A plan's charts, and how a plan is saved.
- `QuizTypeTests.swift` · 18 — The four quiz types' ids are saved in every answer, so each is typed out here.
- `RandomSourceTests.swift` · 47 — What every random source must be: a generator the standard shuffles take, and safe to hand to another thread.
- `SavedJSON.swift` · 28 — How the storage tests write and read a saved value: sorted keys and readable dates, so the same value is always the same text.
- `SubmissionTests.swift` · 27 — What the quiz run hands grade(): the picks as sets, so the order of taps is not part of them.
- `TermsTests.swift` · 81 — The names the screens label things with. Each is typed out here from the design, so a changed word shows.
- `WordSpecTests.swift` · 146 — A word's identity, made from real roots, read one fact at a time, and saved and read back.

## Tests — Awzan

`ios/AwzanTests/`

**(top level)**

- `AppModelTests.swift` · 138 — The app's shared model: the verbs it loads, which types are playable, and the tabs. Nothing here draws anything.
- `DesignSystemGalleryTests.swift` · 63 — The design-system gallery's pages: the names AWZAN_GALLERY accepts, and what each page shows. Nothing here draws anything.
- `PackageLinkTests.swift` · 21 — The packages the app's tests import are linked into the tests as well as the app, so each one is a framework of its own that both load.
- `SavedPlanReplayTests.swift` · 43 — A saved plan replayed against what the app plays: the app says which verb types are playable, and SarfQuiz decides what the replay keeps.
- `SettingsTests.swift` · 158 — The settings: what they start as, what is saved, and what the content gate makes of them. Nothing here draws anything.
- `TablesRig.swift` · 43 — A Tables model built on the real lexicon and the bundled corpus, for the Tables tests.
- `TablesSearchTests.swift` · 139 — The Tables search: which verbs it lists, in what order, and what a row says.
- `TablesSelectionTests.swift` · 324 — The Tables choices: the verb, its form, the three pickers, the passive, and the table that waits for its button.
- `TablesWordingTests.swift` · 226 — The words and options the Tables sections write: the line over the button, a row's subtitle, the reason under the voice row, the three pickers' segments.

*139 files.*
