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

- `AjwafGrammar.swift` · 285 — The ajwaf tables: the stems, the endings and the derived-noun stems.
- `GoverningParticle.swift` · 43 — The particles that govern a muḍāriʿ, and the mood each one forces on it.
- `MahmuzGrammar.swift` · 98 — The mahmūz tables: sālim's stems, endings and nouns, and two tables of its own.
- `MudaafGrammar.swift` · 374 — The muḍāʿaf tables: the stems, the endings and the derived-noun stems.
- `SalimGrammar.swift` · 320 — The sālim tables: the stems, the endings and the derived-noun stems.
- `SharedGrammar.swift` · 253 — Grammar facts that hold for every verb type.

**Conjugation/**

- `ConjugationService+Citation.swift` · 23 — How a verb is named.
- `ConjugationService+Load.swift` · 52 — Building the service the app uses.
- `ConjugationService+Wazn.swift` · 64 — The patterns (awzan): the same words, built on the reference root ف-ع-ل.
- `ConjugationService.swift` · 154 — The one door to conjugation.
- `EngineBacking.swift` · 34 — Where each verb group's words come from.
- `VerbTypeConjugator.swift` · 39 — The engine for one verb group.

**Conjugation/Corpus/**

- `ContentHash.swift` · 18 — The hash the corpus records for the roots.json it was exported from.
- `CorpusConjugator.swift` · 32 — A conjugator that reads the corpus instead of building words.
- `GoldenCorpus.swift` · 162 — golden-corpus.json: every word the JS service gave for the lexicon, decoded and checked.

**Conjugation/Engines/**

- `AjwafConjugator.swift` · 114 — The engine for hollow (ajwaf) verbs.
- `HamzaSeating.swift` · 210 — The pass that seats each hamza of a finished word on its carrier.
- `MahmuzConjugator.swift` · 77 — The engine for mahmūz verbs, whose one irregular radical is a hamza.
- `MudaafConjugator.swift` · 82 — The engine for doubled (muḍāʿaf) verbs.
- `SalimConjugator.swift` · 56 — The engine for sound (sālim) verbs.
- `Templates.swift` · 121 — The mechanical steps every engine performs on a word.

## SarfQuiz — quiz rules and their wording

`ios/Packages/SarfQuiz/Sources/SarfQuiz/`

**Models/**

- `Answer.swift` · 37 — One question answered: the question whole, what was given, the verdict, and when.
- `AnswerOption.swift` · 41 — One option a question offers: what it stands for, which word it is, whether it is right, and any particle shown with it.
- `AxisJudgement.swift` · 29 — One row of a parse card, judged.
- `AxisRow.swift` · 38 — One row of a parse card: which axis it asks, how it is picked, and its chips in order.
- `DrillPreset.swift` · 17 — Home's three drills, by the id a session saves when one starts it.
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
- `SessionKind.swift` · 62 — What started a session; it is saved with the session as one string.
- `Submission.swift` · 19 — What the quiz run hands grade(): the student's picks or text, before they are judged.
- `WordSpec.swift` · 76 — Which word a question is about, written as keys so it stays true after the lexicon changes.

**Glossary/**

- `QuizTerms.swift` · 158 — The words the quiz gives its own ids: quiz types, parse rows, iʿrāb chips, verdict categories, asks and hints.
- `Term.swift` · 19 — A grammar word as the app writes it: in Latin letters and in Arabic.
- `Terms.swift` · 225 — The names of the grammar ideas the screens label things with.

**Meaning/**

- `EnglishVerb.swift` · 62 — The English pieces a reading is built from, read off one form's gloss and its English verb parts.
- `GoverningParticle+English.swift` · 41 — What each governing particle does to a verb's English: لَنْ negates the future, لَمْ the past.
- `MeaningService.swift` · 166 — The English reading of a word, and the particle that makes a manṣūb or majzūm muḍāriʿ sayable in English.
- `PronounSlot+EnglishAgreement.swift` · 49 — How an English verb agrees with each pronoun: was or were; am, is or are; writes or write.

**Pool/**

- `ChartCellSummary.swift` · 28 — How many real chart cells a pool holds, and which values they take.
- `DerivedNoun.swift` · 15 — One derived noun a verb makes: which noun it is, and the word.
- `DerivedNounSummary.swift` · 23 — How many derived nouns a pool holds, and which values they take.
- `DrawRequirement.swift` · 21 — What a drawn word must have so that a parse row can be asked of it.
- `DrawnWord.swift` · 28 — One chart cell drawn from a pool: where it is, and the word the engine wrote there.
- `PoolContents.swift` · 15 — What a pool's walk found: chart cells, or derived nouns.
- `WordPool.swift` · 61 — Every word a plan admits, found in one walk: which verbs, how many words, and the values they take.

**Rules/**

- `ChartCellFact.swift` · 11 — Which of a pool's chart-cell facts a rule counts.
- `DerivedNounFact.swift` · 11 — Which of a pool's derived-noun facts a rule counts.
- `LiveRule.swift` · 23 — When a parse row or a kind of question is worth asking, and what it says when it isn't.
- `ParseAxisRule.swift` · 66 — The five rows of a parse card as rules: how each is picked, when it is live, and what it needs of the drawn word.
- `QuestionCount.swift` · 16 — How many questions a pool can give, in the unit the setup bar names.
- `QuestionRule.swift` · 52 — The kinds of question outside the parse card as rules: when each is worth asking.
- `Relevance.swift` · 46 — What a pool is worth asking: the live parse rows or kinds of question, and the retired ones with why.
- `RetiredRule.swift` · 13 — One parse row or kind of question a session will not ask, and why.
- `RetirementReason.swift` · 18 — Why a parse row or kind of question is not asked: the pool, or the session.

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
- `DesignSystemGallery.swift` · 258 — A developer page showing every text style, colour, shadow and family of components on one scrollable screen, for checking them by eye (in Night mode, or at the largest text size). It is not part of the real app.

**DesignSystem/Components/**

- `AnswerCrossFade.swift` · 40 — The 120ms cross-fade between an answer's states, dropped under reduced motion.
- `AnswerDiff.swift` · 131 — A typed answer that missed, stacked over the right word, with the first letter they differ at marked.
- `AnswerOptionButton.swift` · 224 — One answer to a choice question, full width and at least 60pt tall: English leading, Arabic trailing.
- `AnswerPicking.swift` · 50 — Whether a set of answers takes one pick or several, and so whether each answer shows a tick box.
- `AnswerSheet.swift` · 269 — The feedback that rises from the bottom once a question is graded: the verdict, the word explained, and Continue.
- `AnswerState+VerdictText.swift` · 19 — How an answer's verdict word is printed: after the label before it, or on its own.
- `AnswerState.swift` · 192 — The six states an answer option or an answer chip can be in, and the look of each.
- `AxisGroup.swift` · 124 — One axis of a chart or a parse: its label, its chips in a wrapping row, and an optional hint.
- `AxisLevel.swift` · 21 — Whether a group of chips stands on its own, or belongs to the group above it.
- `AxisStack.swift` · 32 — The column of axis groups that both the chart scope and the parse card are.
- `ChartScope.swift` · 94 — Practice's three chart axes (Tense, Iʿrāb under it, Voice) and the count of charts they add up to.
- `ChartScopeAxis.swift` · 38 — One axis of Practice's chart scope as drawn: its label, its note and hint, whether it applies, and its chips.
- `ChartScopeChip.swift` · 24 — One chip of a chart-scope axis: what it says, whether it is chosen, and what a tap does.
- `Chip.swift` · 187 — The chip: a bilingual button in a wrapping row, for choosing from a set where every option stays visible, or for answering one row of a parse card.
- `ChipRole.swift` · 177 — What a chip is doing, choosing from a set or answering a question, and the look each gives it.
- `DrillCard.swift` · 127 — The card for one drill: what it is, how long, what it asks, and the button that starts it.
- `FlowLayout.swift` · 70 — A layout that places items left to right and wraps onto the next line when the line is full.
- `FullTablePeek.swift` · 121 — The whole chart, peeked at over the quiz from the answer sheet, and closed back to the question.
- `Hint.swift` · 61 — The muted line under a control that says why it is the way it is.
- `ListGroup.swift` · 69 — A bordered group of list rows on the raised surface, with a hairline between each row.
- `ListRow.swift` · 95 — One tappable row of a list group: a title with an optional Arabic name, a line under it, and a chevron.
- `Meter.swift` · 86 — A thin bar that fills from 0 to 1: an accuracy beside its number.
- `MidadButton.swift` · 179 — The button styles. Use one primary button per screen.
- `ParadigmGrid.swift` · 304 — A whole conjugation chart at a glance: three columns read right to left, a cell per pronoun.
- `ParadigmList.swift` · 97 — The conjugation table as a vertical list: one row per pronoun, with the word on the right.
- `ParseAxes.swift` · 66 — The parse card's answer area: one labelled row of answer chips per axis, before Check.
- `ParseChip.swift` · 31 — One chip of a parse row before Check: what it says, whether it is picked, and what a tap does.
- `ParseRow.swift` · 32 — One row of the parse card as drawn: its label, its note, where it sits, how it is picked, and its chips.
- `Pill.swift` · 89 — A read-only capsule naming one fact: a step of a recipe, a question kind, a count.
- `PromptCard.swift` · 233 — The raised card at the top of a question: the subject being asked about, in one of five layouts.
- `QuizBar.swift` · 169 — The bar above a quiz: the way out, where you are, and how many.
- `Quote.swift` · 89 — A short quotation set as type alone: the Arabic, its translation, and where it comes from.
- `RetiredQuestionKind.swift` · 20 — A question kind a Practice setup no longer asks, and the reason, both in the rule's own words.
- `RootTiles.swift` · 116 — A root shown as three separate letter tiles, with the first letter on the right.
- `RunningText.swift` · 139 — An English sentence with Arabic words inside it, each Arabic run isolated and set in the Arabic face.
- `ScreenTitle.swift` · 65 — A tab's title in the serif, with an optional Arabic name beside it.
- `SectionLabel.swift` · 79 — The small muted label above a group of controls ("Form", "Tense", "Voice").
- `SegmentedRow.swift` · 211 — A row of segments where exactly one is selected, for choosing between a few fixed options (tense, voice, mood).
- `SetupBar.swift` · 179 — Practice's pinned bar: what this setup asks and how much of it there is, how many to play, and Start.
- `SetupBarAsks.swift` · 28 — What a Practice setup will ask: the question kinds that are live, or a line saying none is.
- `SheetSurface.swift` · 63 — The raised panel that rises from the bottom of the quiz: the answer sheet's and the table peek's.
- `SignText.swift` · 128 — Arabic with the letters that carry the grammar coloured `sign`, after the answer.
- `StatFigure.swift` · 20 — One number of the stat strip and what it counts: `5` · `day streak`.
- `StatStrip.swift` · 140 — Home's stats card: streak, this week and accuracy, and the weakest question under them.
- `StatStripContent.swift` · 13 — What the stat strip shows: a student's numbers, or a line saying there are none yet.
- `TickBox.swift` · 145 — The square before an answer on a set that takes several picks: empty, or ticked once picked.
- `TypedAnswerBox.swift` · 41 — The typed answer's box: the Arabic centred, right to left, in one of the field's four looks.
- `TypedAnswerField.swift` · 111 — The field a student types a fully vowelled Arabic word into, and its verdict once checked.
- `TypedAnswerLook.swift` · 77 — The four looks of the typed-answer field: idle, focused, and right or wrong once checked.
- `VerdictMark.swift` · 72 — The ✓ and ✕ that say right or wrong, each in its own colour.
- `WeakestQuestion.swift` · 30 — The stat strip's second row: the question a student gets wrong most, and how often they get it right.
- `WordBar.swift` · 130 — The bar at the top of Tables. It is either a search field, or shows the chosen verb.

**DesignSystem/Gallery/**

- `AnswerBench.swift` · 184 — The gallery's pages for the answer components: options, chips and axis groups, the parse card, the typed answer.
- `AnswerStateSwatch.swift` · 76 — A sample of one answer state on one surface, for checking AnswerState's looks by eye.
- `GalleryBench.swift` · 22 — One family of components on the design-system gallery, under one title.
- `PracticeHomeBench.swift` · 277 — The gallery's pages for the Practice and Home components: chart scope, setup bar, stats, drills, list rows, quote, titles.
- `QuizComponentsBench.swift` · 268 — The gallery's pages for the quiz's components: the bar, the prompt card, the answer sheet, the diff, the grid and the peek.
- `SharedPiecesBench.swift` · 86 — The gallery's bench for the pieces every screen shares: answer states, pills, meters, the sign, hints, labels, the small buttons and the small segmented row.
- `TablesComponentsBench.swift` · 74 — The gallery's bench for the components the Tables screen uses.
- `TypedAnswerSample.swift` · 29 — One typed-answer field for the gallery and the tests, holding its own word and focus.

**Services/Settings/**

- `ContentGate+Settings.swift` · 15 — Which held-back verb types the settings have released.
- `Setting.swift` · 111 — What a setting is. The settings themselves are listed in SettingsTable.swift.
- `SettingOption.swift` · 19 — One value of a setting, as a screen that doesn't know the setting's type lists it.
- `SettingValues.swift` · 51 — The kinds of value a setting holds, other than on/off.
- `Settings.swift` · 54 — The app's settings, saved on the device.
- `SettingsTable.swift` · 49 — Every setting in the app, in one place. Adding one is a case in `SettingID`, a row here, and a line in `Settings.entries`. A `user` one then shows on the More tab, with its value type's choices, and no edit to the screen.

**App/**

- `AppModel.swift` · 64 — What the whole app shares: the verbs, the settings, the selected tab, and each tab's own state.
- `AppRoot.swift` · 109 — The first thing on screen: the app, or why it could not start.
- `AppTab.swift` · 30 — The app's four tabs.
- `Appearance+ColorScheme.swift` · 18 — How the appearance setting becomes a colour scheme.
- `AwzanApp.swift` · 26 — Awzan (أوزان, "patterns"): the app target. It holds UI and platform code only; the logic lives in the SarfCore and SarfQuiz packages.
- `RootView.swift` · 63 — The main screen: four tabs.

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

**Features/More/**

- `AppModel+More.swift` · 16 — The More tab's model, as the app makes it from its own settings.
- `MoreAboutSection.swift` · 84 — About the app: the fonts' licences and the version.
- `MoreGroup.swift` · 29 — The box a More section's rows sit in, drawn the way Home lists its drills.
- `MoreLicencesPage.swift` · 69 — The licence texts of the bundled fonts, opened from More's Licences row.
- `MoreModel+Types.swift` · 72 — The values the More model hands to its screen.
- `MoreModel.swift` · 62 — What the More tab shows: the student's settings, the fonts' licences and the app's version.
- `MoreScreen.swift` · 45 — The More tab.
- `MoreStudySection.swift` · 61 — The student's settings: one row each, with its choices.
- `MoreWording.swift` · 59 — The words the More sections write, kept apart from the views so they can be tested without drawing anything.

**Models/**

- `HistoryRecords.swift` · 18 — The saved records the app reads and writes: the current schema version's, by their plain names.
- `HistorySchemaV1.swift` · 27 — The saved history's schema, version 1: the three records it keeps, declared inside it.
- `SavedAnswer.swift` · 45 — One answered question as history keeps it: the whole Answer, when it was given, and its verdicts.
- `SavedSession.swift` · 55 — One quiz session as history keeps it: what started it, its plan, when it ran, and its answers.
- `SavedVerdict.swift` · 83 — One verdict as a row of the stats index: the word's facts, the quiz type, the category, and right or wrong.

## Tests — SarfCore

`ios/Packages/SarfCore/Tests/`

**SarfCoreTests/**

- `AjwafChartAuditTests.swift` · 167 — The ajwaf chart audit: first where the ajwaf engine's words differ from the sālim engine's on the same letters, then every chart on real hollow roots. Rendered by the engine into docs/audit/ajwaf-charts.md, and checked against it.
- `AjwafEngineTests.swift` · 307 — The ajwaf engine, through the service. The first words are the ajwaf ones from the JS smoke test (test/smoke.mjs: the قول rows of `cases`, the ajwaf rows of `weakDerivedCases`, and the قول and نوم checks on charts and routing), typed there independently of the template constants, and ported unchanged. The rest pin the recorded decisions in docs/KNOWN_CONJUGATION_ERRORS.md.
- `AjwafGrammarTests.swift` · 287 — The ajwaf tables, read directly: the shapes every contracting stem must have, the forms and endings that are sālim's, and the noun templates. The scalar checks are typed from the rows of ajwaf-grammar.js.
- `AjwafParityTests.swift` · 52 — The ajwaf engine against the golden corpus, which is what the JS engine produced for the same lexicon. The exit for the ajwaf unit: zero difference.
- `AjwafRecordedDecision.swift` · 46 — The ajwaf cells docs/KNOWN_CONJUGATION_ERRORS.md records as decisions: words that differ from libqutrub on purpose.
- `ArabicTextTests.swift` · 93 — Tests for ArabicText. The expected values for the named words were taken from the JavaScript version's output.
- `AvailabilityTests.swift` · 86 — Tests for what is playable: where each group's words come from, the content gates, and which verb types the app offers.
- `ChartAuditTests.swift` · 106 — The chart audit: every chart of a verb type's patterns, written out as tables a person can read against a madrasa chart. It lives in docs/audit/ and is rendered by the engine, so it can't drift from it: the test fails when the file and the engine disagree.
- `ChartSelectionTests.swift` · 46 — Which stems and which endings each of the nine charts reads.
- `CitationAndWaznTests.swift` · 162 — Tests for citations and the reference-root patterns. Conjugators are stand-ins, so the marker words show which chart and root each call reached.
- `ConjugationService+WithEngine.swift` · 35 — A service with one engine the app doesn't use yet, so a test can run it before its group is switched on.
- `ConjugationServiceTests.swift` · 344 — Tests for the conjugation service: what it sends to a conjugator, what it stops before one, and that its checks agree with the exported corpus.
- `CorpusComparison.swift` · 82 — What a service answers, compared with the golden corpus word by word. Shared by the engine parity tests.
- `CorpusComparisonTests.swift` · 152 — What the corpus comparison reports when an engine differs from the corpus by one answer.
- `CorpusLoaderTests.swift` · 240 — The corpus loader and its stand-in conjugator, on corpora small enough to read. The bundled files are checked in StandInTests.
- `EndingClassTests.swift` · 81 — The past and present ending classes of each slot, and the slots that mark the mood on the last radical. Typed by hand from vocabulary.js, then checked against the sālim endings.
- `ExportedVocabularyTests.swift` · 139 — Checks the vocabulary enums against the two JSON files: every type, form, bab, chart shape, slot and derived-noun key in the files must decode into an enum, and no enum case may go unused by the data.
- `GoverningParticleTests.swift` · 32 — The governing particles: each one's Arabic and the mood it forces, typed out from meaning-service.js.
- `GrammarTypesTests.swift` · 65 — The marks, and the shapes the grammar tables are written in.
- `HamzaSeatingTests.swift` · 219 — Tests for HamzaSeating. Each input is a word as an engine builds it, with its hamza bare; each expected word is what the JS seatHamzas gives for that input. Words are compared scalar by scalar.
- `LexiconTests.swift` · 217 — Tests for the lexicon: classify, the real roots.json, and the loader's refusals.
- `MahmuzChartAuditTests.swift` · 229 — The mahmūz chart audit: where mahmūz differs from sālim, then every chart of every mahmūz root-form. It lives in docs/audit/ and is rendered by the engine, so it can't drift from it. Rewrite it with
- `MahmuzEngineTests.swift` · 267 — The mahmūz engine, through the service. The hand-typed words are the mahmūz ones from the JS smoke test (test/smoke.mjs, "Mahmūz parity suite"), typed there from the paper tables, and ported unchanged, plus one command of a root the lexicon doesn't have. Every stem is sālim's, so every word here is really a test of where the hamza sat.
- `MahmuzGrammarTests.swift` · 82 — The mahmūz tables, read directly: every stem, ending and noun is sālim's, and the two tables of its own name real mahmūz roots.
- `MahmuzParityTests.swift` · 48 — The mahmūz engine against the golden corpus, which is what the JS engine produced for the same lexicon. Every word, noun and citation must match.
- `MudaafChartAuditTests.swift` · 160 — The muḍāʿaf chart audit: first where the engine differs from sālim, then every chart of one root per bāb and per form. It lives in docs/audit/ and is rendered by the engine, so it can't drift from it.
- `MudaafEngineTests.swift` · 354 — The muḍāʿaf engine, through the service. The hand-typed words are the muḍāʿaf ones from the JS smoke test (test/smoke.mjs, the "Muḍāʿaf parity suite" and the stem checks before it), typed there from the paper tables independently of the templates, and ported unchanged.
- `MudaafGrammarTests.swift` · 281 — The muḍāʿaf tables, read directly: the stems against the sālim ones they come from, the endings against the sālim rows they read, and the noun stems. The stem checks from the JS smoke test go through the conjugator and are in MudaafEngineTests.
- `MudaafParityTests.swift` · 47 — The muḍāʿaf engine against the golden corpus, which is what the JS engine produced for the same lexicon. The exit for the muḍāʿaf unit: zero difference.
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
- `ChartCellSummaryTests.swift` · 22 — A pool's chart cells, summed up: how many, and every value each fact takes.
- `DerivedNounSummaryTests.swift` · 18 — A pool's derived nouns, summed up: how many, which kinds, and which forms they come from.
- `DerivedNounTests.swift` · 17 — A derived noun: which noun it is, and the word.
- `DrawnWordTests.swift` · 44 — A drawn word: its chart cell, the word the engine wrote, and the same cell as keys.
- `EnglishAgreementTests.swift` · 34 — How English agrees a verb with each of the fourteen pronouns, typed out.
- `EnglishVerbTests.swift` · 89 — How a form's gloss and English parts become the pieces a reading is built from.
- `Fixture.swift` · 21 — Reads the JS dumps in Fixtures/, for the tests that check SarfQuiz against them.
- `FixtureTests.swift` · 24 — The Fixtures folder reaches the test bundle, and asking for a file that is not there fails the test.
- `MeaningParityTests.swift` · 140 — Every English reading the JS gives (Fixtures/meanings.json) is the one MeaningService gives, for every word there is.
- `MeaningServiceTests.swift` · 182 — The English readings and the governing particles, with smoke.mjs's meaning cases ported as they are.
- `OptionKeyTests.swift` · 64 — How an option key is saved: one field named after its case, for each of the seven.
- `ParseAxisRuleTests.swift` · 47 — The five parse rows as rules, typed out: their order, how each is picked, when each is live, and what each needs of the draw.
- `PlanRestoreTests.swift` · 122 — A saved plan coming back: what is kept, what is left out and reported, and what can't be read at all.
- `QuestionCountTests.swift` · 14 — How many questions a pool can give, and the unit the setup bar names.
- `QuestionRuleTests.swift` · 63 — The kinds of question outside the parse card as rules, typed out: one per kind, and when each is live.
- `QuestionSamples.swift` · 235 — Five sample questions, one per prompt kind and covering every response mode, with the JSON each is saved as.
- `QuestionStorageTests.swift` · 104 — How a question is saved, one sample per prompt kind, typed out key by key.
- `QuestionVocabularyTests.swift` · 89 — The saved ids of the question vocabulary, typed out, and how they map onto each other.
- `QuizPlanTests.swift` · 156 — A plan's charts, and how a plan is saved.
- `QuizTermsTests.swift` · 105 — The words the quiz gives its own ids, typed out from the spec (03-practice.md, questions.md, 02-quiz.md).
- `QuizTypeTests.swift` · 18 — The four quiz types' ids are saved in every answer, so each is typed out here.
- `RandomSourceTests.swift` · 47 — What every random source must be: a generator the standard shuffles take, and safe to hand to another thread.
- `RelevanceTests.swift` · 79 — What a pool is worth asking, as the setup bar reads it: the same shape for a parse card and for the other kinds.
- `SavedJSON.swift` · 28 — How the storage tests write and read a saved value: sorted keys and readable dates, so the same value is always the same text.
- `SendableTests.swift` · 39 — Every pool and rule value is safe to hand to another thread: the pool and relevance are made off the main one.
- `SessionKindTests.swift` · 67 — The saved names of what starts a session, and of Home's three drills, typed out.
- `SubmissionTests.swift` · 27 — What the quiz run hands grade(): the picks as sets, so the order of taps is not part of them.
- `TermsTests.swift` · 205 — The names the screens label things with. Each is typed out here from the design, the spec or glossary.js, so a changed word shows.
- `WordPoolTests.swift` · 84 — A pool as the walk will hand it out: its plan, its verbs, what it holds, its service and how many words.
- `WordSpecTests.swift` · 146 — A word's identity, made from real roots, read one fact at a time, and saved and read back.

## Tests — Awzan

`ios/AwzanTests/`

**(top level)**

- `AnswerBenchTests.swift` · 15 — The answer components' gallery pages: the names scripts pass to show each one alone.
- `AnswerCrossFadeTests.swift` · 24 — The answer's cross-fade: 120ms for an answer, nothing under reduced motion or for a chip that is choosing.
- `AnswerDiffTests.swift` · 100 — The typed-answer diff: which cluster is marked on each line, the tint behind it, and each line's label in its mark's colour.
- `AnswerOptionButtonTests.swift` · 191 — What an answer option decides and prints: a button only until graded, its particle red only once graded, its fill, lift, mark, box, strike and word, its lone Arabic on the right, its 60pt.
- `AnswerPickingTests.swift` · 38 — Whether an answer shows a tick box, and what VoiceOver calls it, on a one-pick or a many-pick set.
- `AnswerSheetTests.swift` · 137 — The answer sheet: the readings line, the tips and their one lightbulb, the verdict's mark and colour, Full table, the diff slot.
- `AnswerStateTests.swift` · 136 — The six answer states: which one an answer is in, and the look of each on an option and on a chip. The expected looks are bundle.css's option and chip states.
- `AnswerStateVerdictTextTests.swift` · 18 — How an answer's verdict word is printed: `· missed` after a label, `missed` alone.
- `AppModelMoreTests.swift` · 34 — How the app makes the More tab's model: from its own settings, so what More saves is what the rest of the app reads. Nothing here draws anything.
- `AppModelTests.swift` · 138 — The app's shared model: the verbs it loads, which types are playable, and the tabs. Nothing here draws anything.
- `AppRootLaunchTabTests.swift` · 53 — The names AWZAN_TAB accepts, and the tab each opens. Nothing here draws anything.
- `AxisGroupTests.swift` · 66 — What an axis group draws: an `under` group sits 22pt in, behind a 2pt rule in `line` 8pt from the edge; a graded row's mark; a hint under the chips.
- `ChartScopeTests.swift` · 165 — What the chart scope draws: chips disabled in place with their choice shown, Tense, Iʿrāb behind its rule, then Voice, every chip, the note, the hint, the count and its words.
- `ChipRoleTests.swift` · 124 — The chip's two roles: choosing keeps the look Tables' chips have always had; answering takes the six answer states on the chip surface, with a tick box on a many row.
- `ChipTests.swift` · 100 — What a chip draws: 40pt high in every role, a tick box on a many row before grading, its verdict after the label once graded and in the mark's colour, a wrong pick's strike, and a chip the set lacks dimmed.
- `DesignSystemGalleryTests.swift` · 63 — The design-system gallery's pages: the names AWZAN_GALLERY accepts, and what each page shows. Nothing here draws anything.
- `DrillCardTests.swift` · 116 — What a drill card draws: every text it is given, top to bottom in order, the title's Arabic beside it, a filled Start that a reason disables, the reason under it, and both pills.
- `FullTablePeekTests.swift` · 27 — The table peek: its heading, the citation then which chart, and the dimmed quiz that goes back when tapped.
- `HistoryContainer.swift` · 67 — An empty saved history in memory, and the words its tests file verdicts under.
- `HistorySchemaTests.swift` · 112 — The saved history's stored names: its version, its entities, every column and every link, typed out.
- `HistoryStoreTests.swift` · 111 — The three saved records in a store: a parse card's five rows share one answer, a raw-value column can be queried, and deleting cascades.
- `ListGroupTests.swift` · 50 — What a list group draws: a bordered raised box, with one hairline across between each two rows and none after the last.
- `ListRowTests.swift` · 54 — What a list row draws: at least 64pt high, its subtitle under the title, its Arabic after the title, and a faint chevron at its right edge.
- `MeterWeightTests.swift` · 24 — The meter's two weights: how tall each is, and what fills it.
- `MidadButtonStyleTests.swift` · 85 — The button kinds' sizes and colours: which are full width, how tall each is, which is a link, and each one's label, fill and border, enabled and disabled.
- `MoreModelTests.swift` · 174 — The More model: which settings rows it lists, what choosing does, the fonts' licences and the version. Nothing here draws anything; each control's taps are checked here instead.
- `MoreStudySectionTests.swift` · 53 — The Study section's segmented controls: what each shows selected, and what a tap on a segment saves. Nothing here draws anything.
- `MoreWordingTests.swift` · 78 — The words and options the More sections write: the labels, a row's segments, the Licences subtitle and the version.
- `PackageLinkTests.swift` · 21 — The packages the app's tests import are linked into the tests as well as the app, so each one is a framework of its own that both load.
- `ParadigmGridLayoutTests.swift` · 55 — The paradigm grid's two layouts: rows, spans, where the person changes, and where each cell goes.
- `ParadigmGridTests.swift` · 169 — What the paradigm grid draws: a cell's fill, its columns, heads, rules and span, a hit outlined in select, never the sign.
- `ParseAxesTests.swift` · 53 — What the parse card draws: each row's chips take the row's picking, so a many row has its tick boxes from the first draw; a row's note follows its label; an under row sits in behind its rule.
- `ParseChipTests.swift` · 12 — A parse chip's state before Check, worked out from whether it is picked.
- `PillTests.swift` · 18 — The pill's height: 30pt with its Arabic or without, so a row of pills is even.
- `PixelShare.swift` · 64 — How much of a drawn view, or of one part of it, is one colour, for looks whose colour a blended text edge can also make.
- `PracticeHomeBenchTests.swift` · 15 — The Practice and Home components' gallery pages: the names scripts pass to show each one alone.
- `PromptCardTests.swift` · 92 — The prompt card's two sizes, the derived verb's and the root tiles' sizes, and the rule that no letter on it is the sign's red.
- `QuizBarTests.swift` · 103 — What the quiz bar draws: the ticks in their fills, left to right, the count, no right or wrong; the endless score; its height.
- `QuizBarTickTests.swift` · 40 — The quiz bar's ticks: done, now and upcoming by place, never right or wrong.
- `QuizComponentsBenchTests.swift` · 27 — The quiz components' gallery pages: the names scripts pass to show each one alone.
- `QuoteTests.swift` · 131 — What a quote draws: the Arabic, then its translation between curly quotation marks, then the source's kind and the source, centred, with no box.
- `RenderedView.swift` · 85 — A view drawn offscreen, for the few tests that check what a view draws.
- `RenderedViewArea.swift` · 35 — How much of a drawn view is one colour, for finding a filled box or a line of faint text.
- `RenderedViewBounds.swift` · 43 — Where one colour sits in a drawn view, for finding which side a part is on and how far it reaches.
- `RenderedViewDifference.swift` · 40 — Where two drawings of one view differ, for finding where a part is drawn and that it is drawn at all.
- `RenderedViewRuns.swift` · 36 — The longest unbroken stretch of one colour across a drawn view, for finding a struck line.
- `RenderedViewSpan.swift` · 36 — Where across a drawn view one colour is found, for finding where a rule or a word sits.
- `RenderedViewSwatch.swift` · 18 — The pixel a colour is drawn as, for checking what one point of a drawn view shows.
- `RootTileSizeTests.swift` · 12 — Which root tiles cast a shadow: the small ones in a list row lie flat.
- `RunningTextTests.swift` · 106 — Where RunningText finds the Arabic in an English sentence, and that each run it finds is isolated, in the Arabic ink and size.
- `SavedPlanReplayTests.swift` · 43 — A saved plan replayed against what the app plays: the app says which verb types are playable, and SarfQuiz decides what the replay keeps.
- `SavedSessionTests.swift` · 44 — A saved session: its kind kept as its raw value, its plan kept as the plan's own JSON.
- `SavedVerdictTests.swift` · 76 — A verdict's index row: each fact of the word, the quiz type and the category, saved as its raw value.
- `ScreenTitleTests.swift` · 28 — What a screen title draws: the English in ink, and its Arabic after it in muted ink.
- `SectionLabelTests.swift` · 24 — What a section label draws at its far end: the verdict mark, in its colour.
- `SegmentedRowSizeTests.swift` · 25 — The segmented row's two sizes: the regular row fills the width; the small one sits beside a label at its own width.
- `SegmentedRowTests.swift` · 30 — What a segmented row draws: the selected segment lifts off its track.
- `SettingOptionsTests.swift` · 99 — Each setting's choices and their labels, and reading and writing a setting by option without knowing its type. Nothing here draws anything.
- `SettingsTests.swift` · 158 — The settings: what they start as, what is saved, and what the content gate makes of them. Nothing here draws anything.
- `SetupBarAsksTests.swift` · 12 — What a setup asks decides whether it can start: only a setup with a live kind can.
- `SetupBarTests.swift` · 185 — What the setup bar draws: a tick per live kind or the nothing line, a semibold label and a lighter reason per retired kind, the count's place, the small length row, Start, and their order.
- `ShadowLayers.swift` · 43 — A shadow's layers as plain values, so a test can say which shadow a look casts.
- `SharedPiecesBenchTests.swift` · 13 — The shared pieces' gallery bench: the name scripts pass to show it alone.
- `SignTextTests.swift` · 60 — Which letters SignText colours: whole grapheme clusters, by their place in the text.
- `StatStripTests.swift` · 143 — What the stat strip holds and draws: each number over its words in its column, the hairline and the weakest row in order when there is one, its meter, and the empty strip.
- `TablesRig.swift` · 43 — A Tables model built on the real lexicon and the bundled corpus, for the Tables tests.
- `TablesSearchTests.swift` · 139 — The Tables search: which verbs it lists, in what order, and what a row says.
- `TablesSelectionTests.swift` · 324 — The Tables choices: the verb, its form, the three pickers, the passive, and the table that waits for its button.
- `TablesWordingTests.swift` · 226 — The words and options the Tables sections write: the line over the button, a row's subtitle, the reason under the voice row, the three pickers' segments.
- `TickBoxTests.swift` · 52 — The tick box: which answer is ticked, its size and colours on an option and on a chip, and its tick. The expected looks are bundle.css's `.sq-option__box` and `.sq-chip__box`.
- `TypedAnswerFieldTests.swift` · 57 — The typed-answer field: what can be checked, and what it draws: once checked the word in the verdict's colours, never greyed; the focus ring only while focused; a box at least 64pt high.
- `TypedAnswerLookTests.swift` · 46 — The typed-answer field's four looks: which one it is in, and the colours and shadow of each. The expected looks are bundle.css's `.sq-input` states.
- `VerdictMarkTests.swift` · 19 — The ✓ and ✕: which symbol each draws, in which colour, and what VoiceOver says.

*330 files.*
