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
- `GrammaticalGender.swift` · 14 — The two grammatical genders: masculine and feminine.
- `GrammaticalNumber.swift` · 15 — The three grammatical numbers: one, two, three or more.
- `GrammaticalPerson.swift` · 14 — The three grammatical persons: the one speaking, the one spoken to, the one spoken of.
- `Marks.swift` · 14 — The marks a vowelled word is written with.
- `PronounGender.swift` · 29 — The gender a pronoun slot is said in: masculine, feminine, or common to both.
- `PronounNumber.swift` · 28 — The number a pronoun slot is said in: one, two, or three or more.
- `PronounSlot+PersonNumberGender.swift` · 84 — Each pronoun slot's person, number and gender, written out slot by slot in chart order.
- `Root.swift` · 123 — A root as the lexicon holds it, and a root paired with one of its forms.
- `RootForm.swift` · 146 — How one form of a root behaves: its meaning, and the few facts the engines can't work out from the letters alone.
- `VerbType.swift` · 54 — Verb types, at two levels:
- `Vocabulary.swift` · 80 — The small fixed sets the rest of the code is built from: pronoun slots, verb forms (I–X) and the three derived nouns.

**Text/**

- `ArabicText.swift` · 40 — Helpers for Arabic words that aren't about conjugation.
- `ClusterDifference.swift` · 43 — Where two words differ, as a run of letters in each, for highlighting.
- `SpellingDifference.swift` · 62 — How a written word differs from the right one, letter by letter, for marking a typed miss.

**Lexicon/**

- `BundledLexicon.swift` · 26 — The lexicon files bundled with SarfCore, and which one a load reads.
- `Classification.swift` · 35 — Works out a root's verb type from its letters.
- `ContentGate.swift` · 37 — Which verb types a student can drill.
- `LexiconService.swift` · 114 — Loads a bundled lexicon file, checks it, and answers questions about the roots.

**Grammar/**

- `AjwafGrammar.swift` · 300 — The ajwaf tables: the stems, the endings and the derived-noun stems.
- `GoverningParticle.swift` · 43 — The particles that govern a muḍāriʿ, and the mood each one forces on it.
- `MahmuzGrammar.swift` · 101 — The mahmūz tables: sālim's stems, endings and nouns, and two tables of its own.
- `MithalGrammar.swift` · 262 — The mithāl tables: the stems, the endings and the derived-noun stems.
- `MudaafGrammar.swift` · 403 ⚠ — The muḍāʿaf tables: the stems, the endings and the derived-noun stems.
- `NaqisGrammar+Endings.swift` · 106 — The nāqiṣ endings: sālim's, except the rows whose ending lands on the weak lām.
- `NaqisGrammar+Nouns.swift` · 122 — The nāqiṣ derived-noun templates (al-mushtaqqāt), one form to a row, Form I to Form X.
- `NaqisGrammar.swift` · 317 — The nāqiṣ stem tables, and the two small tables the conjugator reads beside them.
- `SalimGrammar.swift` · 335 — The sālim tables: the stems, the endings and the derived-noun stems.
- `SharedGrammar.swift` · 251 — Grammar facts that hold for every verb type.

**Conjugation/**

- `ConjugationService+AsIfInForm.swift` · 69 — A verb or a derived noun as a form's pattern makes it from a root, whether or not the root is used in that form.
- `ConjugationService+Citation.swift` · 23 — How a verb is named.
- `ConjugationService+Load.swift` · 71 — Building the service the app uses.
- `ConjugationService+Wazn.swift` · 64 — The patterns (awzan): the same words, built on the reference root ف-ع-ل.
- `ConjugationService.swift` · 175 — The one door to conjugation.
- `EngineBacking.swift` · 38 — Where each verb group's words come from.
- `VerbTypeConjugator.swift` · 43 — The engine for one verb group.

**Conjugation/Corpus/**

- `ContentHash.swift` · 18 — The hash the corpus records for the roots.json it was exported from.
- `CorpusConjugator.swift` · 36 — A conjugator that reads the corpus instead of building words.
- `GoldenCorpus.swift` · 163 — golden-corpus.json: every word the JS service gave for the lexicon, decoded and checked.

**Conjugation/Engines/**

- `AjwafConjugator.swift` · 121 — The engine for hollow (ajwaf) verbs.
- `HamzaSeating.swift` · 214 — The pass that seats each hamza of a finished word on its carrier.
- `MahmuzConjugator.swift` · 84 — The engine for mahmūz verbs, whose one irregular radical is a hamza.
- `MithalConjugator.swift` · 153 — The engine for mithāl verbs, whose fāʾ is و or ي.
- `MudaafConjugator.swift` · 89 — The engine for doubled (muḍāʿaf) verbs.
- `NaqisConjugator.swift` · 270 — The engine for defective (nāqiṣ) verbs, whose lām is و or ي.
- `SalimConjugator.swift` · 63 — The engine for sound (sālim) verbs.
- `Templates.swift` · 121 — The mechanical steps every engine performs on a word.

## SarfQuiz — quiz rules and their wording

`ios/Packages/SarfQuiz/Sources/SarfQuiz/`

**Models/**

- `Answer+MissedRow.swift` · 21 — One row of an answered parse card, with its judgement, when it was missed.
- `Answer+PartlyFoundRow.swift` · 102 — A missed parse row's right chips, when nothing wrong was picked: each with a cell that spells the card's word, and what tells the cells apart.
- `Answer+WrongPickWords.swift` · 52 — What a missed parse row's one wrong pick makes of the card's word: the card's cell with that row changed, from the conjugation service.
- `Answer.swift` · 38 — One question answered: the question whole, what was given, the verdict, and when.
- `AnswerOption.swift` · 41 — One option a question offers: what it stands for, which word it is, whether it is right, and any particle shown with it.
- `AxisJudgement.swift` · 29 — One row of a parse card, judged.
- `AxisRow.swift` · 38 — One row of a parse card: which axis it asks, how it is picked, and its chips in order.
- `DoerQuestionChoice.swift` · 48 — What the student picked for how a parse card asks the doer: a fixed way, or the setup decides.
- `DoerQuestionStyle.swift` · 22 — How a parse card asks who the doer is: one row of pronouns, or three rows of its gender, person and number.
- `DoerRowName.swift` · 17 — The word a screen uses for the doer's row: Pronoun or Subject.
- `DrillPreset.swift` · 18 — Home's three drills, by the id a session saves when one starts it.
- `Feedback.swift` · 45 — What the answer sheet says about the word once the answer is in.
- `FeedbackFact.swift` · 21 — One fact about the word on the answer sheet: what kind it is, its Arabic and its English.
- `FeedbackFactKind.swift` · 39 — What a fact on the answer sheet is a fact of: the word's root, its form, its tense, and so on.
- `GivenAnswer.swift` · 27 — What the student gave, as an answer keeps it: one case per response mode.
- `IrabState.swift` · 15 — The four answers the iʿrāb row offers: the three moods, or mabnī.
- `JudgementCategory.swift` · 71 — What one right-or-wrong verdict counts toward: a row of a parse card, or a whole question.
- `NoPickedWordReason.swift` · 67 — Why a wrong pick on a parse row makes no word to show beside the card's.
- `OptionKey.swift` · 106 — What an answer option stands for: the typed value that is graded and saved.
- `ParseAxis.swift` · 26 — The rows of a parse card; each one's id is saved with every parse answer.
- `PartlyFoundRow.swift` · 20 — A missed parse row whose every pick was right: its right chips, picked and left out, and the card's word.
- `PickedWord+Picking.swift` · 191 — What one picked chip makes of a word in a chart cell: that cell with one thing changed, from the conjugation service.
- `PickedWord.swift` · 24 — What one wrong pick on a parse row makes of the card's word: a word, a made-up word in a form the verb isn't listed in, or no word and why.
- `PickedWordPair.swift` · 74 — The word a missed parse row's pick would have made, beside the card's word, with the letters that differ in each.
- `PlanDraft+Applies.swift` · 37 — Which of Practice's chart rows can apply to the draft as it is now: voice, iʿrāb, and the chart scope as a whole.
- `PlanDraft.swift` · 138 — The Practice screen's choices before Start: what each control changes, and the one call that makes them a plan.
- `Prompt.swift` · 35 — What the card above the answers shows: one of five kinds.
- `Question+ChartsNamed.swift` · 53 — The charts a parse card's own rows name: what a saved card tells of the quiz it came from.
- `Question.swift` · 52 — One question exactly as it was asked: its kind, its word, what it showed, how it is answered.
- `QuestionCategory.swift` · 36 — The six kinds of question the quiz asks; each one's id is saved with every answer.
- `QuizPlan+Restore.swift` · 101 — Reading a saved plan back, for "run this setup again".
- `QuizPlan.swift` · 138 — What a session draws its words from, and for how long.
- `QuizType+Charts.swift` · 24 — Whether a quiz type's words sit in conjugation charts, so a plan's tenses, voices and iʿrāb choose them.
- `QuizType.swift` · 17 — The four kinds of quiz.
- `RandomSource.swift` · 14 — Where every random choice in the quiz comes from.
- `Response.swift` · 22 — How a question is answered, and what counts as right: one of three modes.
- `RightChipPlace.swift` · 24 — Where one right chip of a missed parse row is right: a chart cell that spells the card's word, with what tells it apart.
- `RightChipReading.swift` · 13 — One right chip of a missed parse row: whether it was picked, and where the card's word is what it says.
- `SeededRandomSource.swift` · 28 — A random source that gives the same numbers for the same seed, every run.
- `SelectionRule.swift` · 16 — Whether a question takes one pick or several.
- `SessionKind.swift` · 68 — What started a session; it is saved with the session as one string.
- `SingleCorrect.swift` · 20 — The response most choice questions take: one right option among wrong ones, shuffled together.
- `Submission.swift` · 22 — What the quiz run hands grade(): the student's picks or text, before they are judged.
- `SystemRandomNumberGenerator+RandomSource.swift` · 10 — The app's random source: the system's own generator.
- `WordSpec.swift` · 76 — Which word a question is about, written as keys so it stays true after the lexicon changes.
- `WrongPickWords.swift` · 20 — The card's word and what one wrong pick on a missed parse row makes of it.

**Glossary/**

- `IntroductionExample.swift` · 53 — The one word the app's welcome screen walks through: يَكْتُبُونَ, and where it sits.
- `QuizTerms.swift` · 291 — The words the quiz gives its own ids: quiz types, Home's drills, parse rows, iʿrāb chips, verdict categories, asks and hints.
- `Term.swift` · 20 — A grammar word as the app writes it: in Latin letters and in Arabic.
- `Terms.swift` · 291 — The names of the grammar ideas the screens label things with.
- `VowellingExample.swift` · 20 — A word written with every ḥaraka beside the same letters bare, as the hint of a typed question shows them.

**Builders/**

- `Array+ShuffledFromTheEnd.swift` · 22 — A shuffle from the last position down, whose order is pinned by the numbers it is handed.
- `ChoiceRule.swift` · 42 — How each kind of choice question offers its options: one pick or several, and how many wrong ones.
- `DerivedFormQuestion.swift` · 56 — Which form it is from: a derived noun shown, and which form of its root it is made in.
- `DerivedKindQuestion.swift` · 62 — Which derivative it is: a derived noun shown, and which of the noun types it is.
- `DerivedPickQuestion.swift` · 81 — Pick the derivative: a verb and the derived noun wanted, and the noun picked from up to four words.
- `DerivedQuestionFromSomeVerb.swift` · 26 — The draw the three derived-noun questions share: verbs picked from the pool until one can carry the question.
- `DerivedQuestionParts.swift` · 50 — What the three derived-noun questions say alike about their noun: its word spec, its verb's gloss and name, its English.
- `DoerFacts.swift` · 34 — What the answer sheet says about the word's pronoun: the pronoun drawn, then the parts of every pronoun the word is.
- `DoerSlotsMarkedRight.swift` · 63 — The pronoun slots a parse card's rows mark right together: the doer row's, or those whose gender, person and number all are.
- `FeedbackFact+Terms.swift` · 91 — The glossary's words as answer-sheet facts: one maker for each kind.
- `FromMeaningQuestion.swift` · 97 — The match-the-meaning question: an English reading, and four words of one root to pick the one that says it.
- `ParseQuestion.swift` · 102 — The parse card: one drawn word, every live parse row asked of it at once, and the sheet's sentence about it.
- `ParseReadings.swift` · 125 — The readings a parse card's sheet lists: the English of every cell its right chips name that is spelt as the word.
- `ProduceQuestion.swift` · 56 — The write-the-word question: a chart cell described on the card, and the engine's own spelling the one answer.
- `RootAndFormFacts.swift` · 15 — What every question's answer sheet says about the word's verb: its root and its form.

**Cover/**

- `QuizCover.swift` · 134 — One showing of the quiz cover over the tabs, from Start to Done: the page it shows, and every way it moves on.
- `QuizCoverPage.swift` · 29 — Which page the quiz cover shows: a run's questions, or the Results of a run that has ended.
- `QuizRunStarter.swift` · 66 — What every quiz run the app starts is handed: a new recorder for each, the random source and the clock.

**Drills/**

- `DrillPreset+Plan.swift` · 80 — Each Home drill's plan: five parse cards from its verb types, forms and voices, narrowed to the types playable now.
- `DrillVerbTypes.swift` · 19 — Which verb types a Home drill draws from: the types of some groups, or every playable type.
- `JudgementCategoryInForm+Drill.swift` · 56 — A weak spot's drill: its plan's words found, then checked to be of its form and to ask its category.
- `JudgementCategoryInForm+DrillPlan.swift` · 74 — A weak spot's plan: ten questions of its category's quiz type from its form, every tense, voice and mood.
- `JudgementCategoryInForm.swift` · 23 — One cell of the student's answers, a judgement category in one verb form, as its drill reads it.
- `WeakSpotCannotDrillReason.swift` · 18 — Why a weak spot gives no drill: no other form to set beside it, no word in its form, or its words don't ask it.
- `WeakSpotDrill.swift` · 14 — A weak spot's drill with its words found, or why it can't be drilled.
- `WeakSpotDrillForms.swift` · 16 — Which forms a weak-spot drill draws from: the spot's alone, or the spot's beside the forms played.
- `WeakSpotDrillPlan.swift` · 13 — A weak spot's plan, or why it has none before any word is looked at.

**Grading/**

- `Answer+Verdicts.swift` · 26 — Each right-or-wrong verdict in one answer, and the category it counts toward.
- `Confusion.swift` · 76 — One wrong verdict of an answer: what was given, against what was wanted.
- `Grading.swift` · 133 — The one judge of an answer: what the student did, matched to the question's right answers, as a dated Answer.

**Meaning/**

- `EnglishVerb.swift` · 63 — The English pieces a reading is built from, read off one form's quiz meaning and its English verb parts.
- `GoverningParticle+English.swift` · 41 — What each governing particle does to a verb's English: لَنْ negates the future, لَمْ the past.
- `MeaningService.swift` · 178 — The English reading of a word, and the particle that makes a manṣūb or majzūm muḍāriʿ sayable in English.
- `PronounSlot+EnglishAgreement.swift` · 49 — How an English verb agrees with each pronoun: was or were; am, is or are; writes or write.

**Pool/**

- `ChartCell.swift` · 38 — One chart cell of a verb, as a place: which chart, and which pronoun.
- `ChartCellSummary.swift` · 48 — How many real chart cells a pool holds, and which values they take.
- `ConjugationService+CellsSpelling.swift` · 24 — Every cell of a verb's charts that spells one word: the word's readings.
- `ConjugationService+DerivedNouns.swift` · 33 — The derived nouns one verb makes, as a list in type order.
- `DerivedNoun.swift` · 15 — One derived noun a verb makes: which noun it is, and the word.
- `DerivedNounSummary.swift` · 23 — How many derived nouns a pool holds, and which values they take.
- `DrawRequirement+Check.swift` · 34 — Whether a drawn word has what a parse row needs of it.
- `DrawRequirement.swift` · 21 — What a drawn word must have so that a parse row can be asked of it.
- `DrawnWord.swift` · 28 — One chart cell drawn from a pool: where it is, and the word the engine wrote there.
- `PoolContents.swift` · 15 — What a pool's walk found: chart cells, or derived nouns.
- `WordPool+CellsSpelling.swift` · 24 — The readings a drawn word has in its pool: every cell of the pool's charts that spells it.
- `WordPool+Draw.swift` · 32 — Drawing one real chart cell from a pool at random, meeting what the live parse rows need.
- `WordPool+Walk.swift` · 76 — Making a pool from a plan: one walk over its verbs, counting every real word and the values they take.
- `WordPool.swift` · 63 — Every word a plan admits, found in one walk: which verbs, how many words, and the values they take.

**Recount/**

- `CountedSetup+NotAsked.swift` · 62 — The rows or kinds a counted setup does not ask, each with the one answer its pool always gives.
- `CountedSetup.swift` · 65 — One count of a Practice setup: the words its plan admits, what they are worth asking, and how many questions that makes.
- `SetupCounter+Count.swift` · 40 — Counting a Practice setup: one walk of its pool, then what the pool asks and how many questions it gives.
- `SetupCounter.swift` · 31 — What counts a Practice setup: it walks the plan's pool and decides what the pool asks, tied to no actor.

**Rules/**

- `ChartCellFact.swift` · 12 — Which of a pool's chart-cell facts a rule counts.
- `DerivedNounFact.swift` · 11 — Which of a pool's derived-noun facts a rule counts.
- `IrabState+Mood.swift` · 17 — A muʿrab word's iʿrāb, read off its chart's mood.
- `LiveRule+Pool.swift` · 35 — Whether a pool gives a parse row or a kind of question two or more answers, so it is worth asking.
- `LiveRule.swift` · 23 — When a parse row or a kind of question is worth asking, and what it says when it isn't.
- `NotAskedKind.swift` · 41 — A row or kind a setup does not ask, with the one answer every word would give it, or none.
- `ParseAxisRule+Row.swift` · 159 — One parse row asked of one drawn word: its chips, in the order shown, and which of them are right.
- `ParseAxisRule.swift` · 116 — The rows of a parse card as rules: how each is picked, when it is live, and what it needs of the drawn word.
- `PoolFact+Values.swift` · 62 — Every value a pool fact takes, and which of the pool's words those values are read from.
- `PoolFactValue.swift` · 25 — One value a pool fact takes, typed by the fact: a form, a tense, a mood, a voice, a doer, or a derived noun's kind or form.
- `QuestionCount+Pool.swift` · 32 — Counting a pool's questions: its words for a parse session, its words × live kinds otherwise.
- `QuestionCount.swift` · 16 — How many questions a pool can give, in the unit the setup bar names.
- `QuestionRule.swift` · 51 — The kinds of question outside the parse card as rules: when each is worth asking.
- `Relevance+Decide.swift` · 98 — Deciding what a pool is worth asking: each rule of the session's registry, live or retired, and why.
- `Relevance.swift` · 46 — What a pool is worth asking: the live parse rows or kinds of question, and the retired ones with why.
- `RetiredRule.swift` · 13 — One parse row or kind of question a session will not ask, and why.
- `RetirementReason.swift` · 18 — Why a parse row or kind of question is not asked: the pool, or the session.

**Run/**

- `CardWord.swift` · 20 — The word a card is about, for telling a repeat: the spelling it shows, or the cell it describes.
- `NoHistoryRecorder.swift` · 15 — A recorder that keeps nothing a run tells it: for tests and previews.
- `QuestionDispatch.swift` · 40 — Which builder makes the next question: the parse card with every live row, or one live kind at random.
- `QuestionSource.swift` · 27 — How a run gets its questions: all drawn at the start, drawn one at a time, or given.
- `QuestionStream+Next.swift` · 76 — Drawing a session's next question: one not asked lately, with a parse row dropped when no word fits them all.
- `QuestionStream.swift` · 41 — Where a run draws its questions from, one at a time: what the session stopped asking, what it asked lately, and its random source.
- `QuizRun+Answering.swift` · 136 — What the student does to a run: pick or type, check, go on, and end the session.
- `QuizRun+Start.swift` · 109 — The two ways a session begins: drawing its questions from a pool, or asking the questions it is given.
- `QuizRun.swift` · 169 — One quiz session from its first question to its last answer: what it asks, what was answered, and what started it.
- `QuizRunEnding.swift` · 12 — How a quiz run ended: every question answered, or the student quit with some left.
- `QuizScore.swift` · 24 — How many words a run got right, out of how many it answered.
- `RecentQuestion.swift` · 31 — One question the stream asked lately, as what makes another question the same one: its kind and its word.
- `SessionRecorder.swift` · 29 — What a run tells as it goes: that a session began, each answer the moment it is given, and that the session ended.
- `Submission+Blank.swift` · 18 — What a question's answer holds before the student picks or types anything.

## SarfTips — the tip each mistake gets

`ios/Packages/SarfTips/Sources/SarfTips/`

**(top level)**

- `IntroductionExample+IrabTip.swift` · 18 — The tip the app's welcome screen shows with its example word.
- `MissedRowTip.swift` · 18 — One missed row of an answer with the tip it gets, for the screens to show under the row's name.
- `Tip+Lookup.swift` · 50 — The tips an answer gets: one for each missed row that has one, in card order.
- `Tip.swift` · 20 — One tip: the rule behind a wrong answer, in a sentence or two, with its Arabic example.
- `TipBook+Check.swift` · 128 — The check a tip book passes before any tip is read from it.
- `TipBook.swift` · 105 — The tip book: every tip, the five matrices and the other tables, decoded once and checked.
- `TipBookError.swift` · 32 — What can be wrong with the tip book's files.
- `TipCell.swift` · 62 — What one cell of the tip book holds: a tip, no tip and why, or a split by something about the word.
- `TipCellAxis.swift` · 57 — What a cell of the tip book can be split by, and the box a word goes in.
- `TipMatrix.swift` · 74 — One of the book's five matrices: what a word was, against what was picked.
- `TipMistake.swift` · 171 — Which mistake a missed row is, as a row's tip lookup reads it: picks against right keys, on the word asked.
- `TipTable.swift` · 30 — The book's other tables, by the id each has in other-tables.json.

**Rows/**

- `TipBook+DerivedNouns.swift` · 68 — The lookups of the three derived-noun questions.
- `TipBook+FormRow.swift` · 25 — The Form row's lookup.
- `TipBook+FromMeaning.swift` · 45 — Pick the verb from its meaning's lookup: what the word picked differs in from the word wanted.
- `TipBook+GenderRow.swift` · 19 — The Gender row's lookup.
- `TipBook+IrabRow.swift` · 39 — The Iʿrāb row's lookup.
- `TipBook+NumberRow.swift` · 24 — The Number row's lookup.
- `TipBook+PersonRow.swift` · 24 — The Person row's lookup.
- `TipBook+PronounRow.swift` · 35 — The Pronoun row's lookup.
- `TipBook+TenseRow.swift` · 28 — The Tense row's lookup.
- `TipBook+VoiceRow.swift` · 26 — The Voice row's lookup.
- `TipBook+WriteTheWord.swift` · 40 — Write the word's lookup: where the typed word goes wrong picks the table.

## Awzan — the app

`ios/Awzan/`

**DesignSystem/Tokens/**

- `MidadColor.swift` · 150 — GENERATED by ios/tools/generate-tokens.mjs from design/midad/tokens.json. The semantic colours, as one namespace over Assets.xcassets/Colors. Do not edit by hand — re-run the generator. Design system version 1.
- `MidadMetrics.swift` · 71 — GENERATED by ios/tools/generate-tokens.mjs from design/midad/tokens.json. Spacing, corner radii and the fixed sizes. Do not edit by hand — re-run the generator. Design system version 1.
- `MidadShadow.swift` · 145 — GENERATED by ios/tools/generate-tokens.mjs from design/midad/tokens.json. The shadows, and the modifier that casts one in a view's shape. Do not edit by hand — re-run the generator. Design system version 1.
- `MidadType.swift` · 233 — GENERATED by ios/tools/generate-tokens.mjs from design/midad/tokens.json. The type scale. TypeStyle itself — how a style becomes a font — is hand-written next door. Do not edit by hand — re-run the generator. Design system version 1.
- `TypeStyle.swift` · 179 — Turns an entry of the type scale into a real font with a fixed line height.

**DesignSystem/**

- `BidiText.swift` · 29 — Helpers for mixing Arabic and English in one line without the letters reordering.
- `DesignSystemGallery.swift` · 263 — A developer page showing every text style, colour, shadow and family of components on one scrollable screen, for checking them by eye (in Night mode, or at the largest text size). It is not part of the real app.

**DesignSystem/Components/**

- `AccuracyCell.swift` · 100 — One square of an accuracy grid: no answers, too few to weigh, or a share right with its tint.
- `AccuracyMap.swift` · 163 — The Stats map: each kind of question down the side, each form across, every square tinted by how often it was right.
- `AnswerCrossFade.swift` · 40 — The 120ms cross-fade between an answer's states, dropped under reduced motion.
- `AnswerDiff.swift` · 123 — A typed answer that missed, stacked over the right word, with the letters they differ at marked.
- `AnswerOptionButton.swift` · 224 — One answer to a choice question, full width and at least 60pt tall: English leading, Arabic trailing.
- `AnswerPicking.swift` · 51 — Whether a set of answers takes one pick or several, and so whether each answer shows a tick box.
- `AnswerSheet+EveryBlock.swift` · 25 — Whether the answer sheet shows every block at rest, worked out from its height and room alone.
- `AnswerSheet+Texts.swift` · 16 — The answer sheet's readings as they are drawn on one line.
- `AnswerSheet.swift` · 344 — The feedback that rises from the bottom once a question is graded: the verdict, the word explained, and Continue.
- `AnswerSheetButton.swift` · 18 — A button the answer sheet draws: what it says, and what a tap does.
- `AnswerSheetDetails.swift` · 95 — The answer sheet's middle: a typed miss's diff, the word beside where it comes from, its facts, the wrong rows as pills, its notes, each tip under its row's name, and an optional button last.
- `AnswerSheetDetailsScroll.swift` · 63 — The UIKit scroll view under the answer sheet's details, which a drag on the sheet reads and stops.
- `AnswerSheetDetailsScrollProbe.swift` · 24 — A view with nothing to show, set in the answer sheet's details, that tells the sheet which UIKit scroll view holds them.
- `AnswerSheetDragTracker.swift` · 109 — What one drag on the answer sheet moves, sample by sample: the sheet between its two heights, or the details' scroll.
- `AnswerSheetFact.swift` · 24 — One fact in the answer sheet's grid: its row's name, an Arabic word, and its English under it.
- `AnswerSheetFactGrid.swift` · 90 — The answer sheet's facts as a grid between two rules: each fact's row name, its Arabic, and its English.
- `AnswerSheetFacts.swift` · 35 — What the answer sheet says about the word: the word itself, its pronoun in parts, where it comes from, its facts in a grid, and notes.
- `AnswerSheetHead.swift` · 83 — The answer sheet's head: the verdict and the note, with Full table beside them, or under the note at the accessibility text sizes.
- `AnswerSheetHeight.swift` · 20 — The answer sheet's two heights: short, with the head and Continue, or tall, with every block.
- `AnswerSheetPan.swift` · 106 — A finger dragging the answer sheet, as a UIKit pan that works beside the details' own scroll.
- `AnswerSheetPronounParts.swift` · 24 — One pronoun of the answer sheet's word, said in parts: its gender, its number and its person.
- `AnswerSheetRoom.swift` · 27 — How much of the screen the answer sheet may take: short, and still show every block; and at most.
- `AnswerSheetSamples.swift` · 29 — The answer sheet's previews: the gallery's samples at both heights, in Paper, Night and the largest text.
- `AnswerSheetTip.swift` · 22 — One tip as the answer sheet takes it: the name of the row it answers, when it answers one, and its line.
- `AnswerSheetWindow.swift` · 74 — The answer sheet's window onto its blocks: as tall as the short head, as tall as every block, or anywhere between as it opens.
- `AnswerSheetWordBlock.swift` · 111 — The top of the answer sheet's details: the word's root and verb on the left, the word large on the right with its pronoun's parts under it.
- `AnswerSheetWordSource.swift` · 31 — Where the answer sheet's word comes from: its root, its verb, and a short note on the verb.
- `AnswerSheetWrongRows.swift` · 22 — The parse rows answered wrong, on the open answer sheet: one crossed pill for each.
- `AnswerState+VerdictText.swift` · 19 — How an answer's verdict word is printed: after the label before it, or on its own.
- `AnswerState.swift` · 199 — The six states an answer option or an answer chip can be in, and the look of each.
- `AxisGroup.swift` · 179 — One row of a parse card: its label, its chips in a wrapping row, and its verdict mark once graded.
- `AxisGroupWhyButton.swift` · 40 — The small Explain button in a missed parse row's head, beside its ✕.
- `AxisLevel.swift` · 21 — Whether a group of chips stands on its own, or belongs to the group above it.
- `AxisStack.swift` · 29 — The column of axis groups a parse card is.
- `ChartScope.swift` · 68 — Practice's three chart axes: Tense, Iʿrāb and Voice.
- `ChartScopeAxis.swift` · 58 — One axis of Practice's chart scope as drawn: its label, its sentence, its hint, whether it applies, and its chips.
- `ChartScopeChip.swift` · 24 — One chip of a chart-scope axis: what it says, whether it is chosen, and what a tap does.
- `Chip.swift` · 191 — The chip: a bilingual button in a wrapping row, for choosing from a set where every option stays visible, or for answering one row of a parse card.
- `ChipGroup.swift` · 86 — A headed row of choosing chips, a sentence saying what to do, and an optional line under them: one group of an open Practice card.
- `ChipGroupStack.swift` · 27 — The column of chip groups an open Practice card holds.
- `ChipRole.swift` · 178 — What a chip is doing, choosing from a set or answering a question, and the look each gives it.
- `ComparedWord.swift` · 52 — One word of a comparison: its letters as clusters, and which of them differ from the other side's word.
- `ComparisonBar.swift` · 119 — The card over the comparison table: what the right side is, the presets that vary it, and how many rows differ.
- `ComparisonCellKind.swift` · 48 — What each cell of the comparison table is, so its layout can size each kind its own way.
- `ComparisonColumns.swift` · 114 — The layout of the comparison table: one set of columns shared by every row.
- `ComparisonDifferingOnlyTick.swift` · 26 — The "differing rows only" tick on the comparison bar: a box and words that flip a binding.
- `ComparisonPreset.swift` · 29 — One way to vary the right-hand chart, as a chip on the comparison bar.
- `ComparisonPreviews.swift` · 73 — The comparison components' previews: the table and the bar, in Paper, Night and the largest text.
- `ComparisonPronounCell.swift` · 39 — The pronoun column of a comparison row: the Arabic pronoun over its English hint.
- `ComparisonRow.swift` · 46 — One row of the comparison table: a pronoun and the word each chart has for it.
- `ComparisonRowDecor.swift` · 46 — The full-width layer behind a comparison row: its tint, its bottom hairline and its one accessibility element.
- `ComparisonRowTint.swift` · 20 — The background of a comparison row that differs, as an environment value the gallery can vary.
- `ComparisonSamples.swift` · 101 — Sample charts for the comparison components' previews, gallery page and tests: كتب, in a few pairings.
- `ComparisonTable.swift` · 111 — Two conjugation charts side by side, with the letters that differ marked.
- `ComparisonWordText.swift` · 42 — One Arabic word on one line, with the differing clusters in the sign colour on its tint.
- `DisabledSegmentLook.swift` · 14 — How a disabled segment of a segmented row is drawn.
- `DisclosureCard.swift` · 187 — A card that opens in place: closed, its title, a line and the answer as pills; open, its title over its controls.
- `DisclosureWords.swift` · 28 — The words a screen reader hears for a part that opens and closes in place.
- `DrillCard.swift` · 105 — The card that starts a drill: its title, one line, a switch between the drills, and Start.
- `FloatingIconButton.swift` · 35 — A round raised button with one icon, as tall as Start, for the floating Start row.
- `FloatingLengthCapsule.swift` · 54 — The quiz lengths as round segments in one raised capsule, for the floating Start row.
- `FloatingStartRow.swift` · 150 — The length capsule and the gold Start capsule that float over Practice, above the tab bar, with a fade behind them.
- `FlowLayout.swift` · 86 — A layout that places items left to right and wraps onto the next line when the line is full.
- `FullTablePeek.swift` · 340 — The whole chart, peeked at over the quiz from the answer sheet, and closed back to the question.
- `FullTablePeekGround.swift` · 15 — What the table peek rises over: a whole screen it dims, or an Explain card that has dimmed it already.
- `FullTablePeekNote.swift` · 56 — The tinted line between the table peek's heading and its grid.
- `FullTablePeekSpacing.swift` · 27 — How close together the table peek sets its heading, its note and its grid.
- `GroundBehindTheStatusBar.swift` · 21 — A strip of ground behind the status bar, so a tab's content scrolled up passes under it, not under the clock.
- `Hint.swift` · 56 — The muted line under a control that says why it is the way it is.
- `IconAction.swift` · 24 — An action a component draws with an icon: the SF Symbol, its words, and what a tap does.
- `ListGroup.swift` · 69 — A bordered group of list rows on the raised surface, with a hairline between each row.
- `ListRow.swift` · 146 — One tappable row of a list group: a title, a line under it and a chevron; or an icon, a title and a chevron.
- `Meter.swift` · 85 — A thin bar that fills from 0 to 1: an accuracy beside its number.
- `MidadButton.swift` · 196 — The button styles. Use one primary button per screen.
- `MistakeCard.swift` · 188 — One common mistake as a card: what was said against what it was, how often, a word it was made on, and the tip behind it.
- `ParadigmGrid.swift` · 257 — A whole conjugation chart at a glance: three columns read right to left, a cell per pronoun, with the person and gender of each row labelled.
- `ParadigmGridCell.swift` · 25 — One cell of the paradigm grid: the pronoun, small, above its word, and how the cell is marked.
- `ParadigmGridCellMark.swift` · 54 — How a cell of the paradigm grid is marked: not at all, as a cell the word met, or as a pick the grading judged.
- `ParadigmGridColumnHead.swift` · 20 — The name over one column of the paradigm grid: Arabic, with its English under it.
- `ParadigmGridGender.swift` · 35 — The gender a row of the paradigm grid is in, and the colours that show it.
- `ParadigmGridGenderLabel.swift` · 20 — The words for one gender's mark on the paradigm grid: the short mark and what VoiceOver says.
- `ParadigmGridHatch.swift` · 32 — The diagonal stripes over a grid cell that is a right answer left out.
- `ParadigmGridHitOutline.swift` · 56 — The outline round one marked cell of the paradigm grid: on the cell's edges, so two marked cells side by side share one line.
- `ParadigmGridLabelColumnViews.swift` · 156 — The paradigm grid's label columns: the person labels over their rows, and the m / f marks beside them.
- `ParadigmGridLabelColumns.swift` · 73 — Which label columns the paradigm grid draws beside its words, on which side, and how wide.
- `ParadigmGridLabelling.swift` · 54 — How the paradigm grid labels its rows: the person down one side, and each row's gender.
- `ParadigmGridLayout.swift` · 93 — The paradigm grid's two chart shapes, each as its rows, with the person and gender of every row.
- `ParadigmGridPerson.swift` · 20 — The grammatical person a row of the paradigm grid is in: third, second or first.
- `ParadigmGridPersonLabel.swift` · 38 — The words for one person's label on the paradigm grid: Arabic and English.
- `ParadigmGridPersonLabelRows.swift` · 17 — Where each row's cell in the person label column falls, so one label can be centred over a person's rows.
- `ParadigmGridPersonSpan.swift` · 13 — The rows one person holds in a paradigm grid layout, which one person label stands beside.
- `ParadigmGridPreviews.swift` · 86 — The paradigm grid's previews and samples: each labelling, the command, a gap, in Paper, Night and the largest text.
- `ParadigmGridRow.swift` · 37 — One row of a paradigm grid layout: its spans, and the person and gender its forms are in.
- `ParadigmGridRowHeads.swift` · 49 — The words beside the paradigm grid's rows: a label per person and a mark per gender.
- `ParadigmGridRowRoom.swift` · 37 — How much room the paradigm grid's rows keep around their pronoun and word.
- `ParadigmList.swift` · 97 — The conjugation table as a vertical list: one row per pronoun, with the word on the right.
- `Pill.swift` · 116 — A read-only capsule naming one fact: a step of a recipe, a question kind, a count.
- `PillLabel.swift` · 21 — What a pill says: its English, and its Arabic when the fact has one.
- `PopUpBackdrop.swift` · 18 — The screen behind a pop-up, blurred while the pop-up is up, so its buttons no longer look live.
- `PromptCard.swift` · 261 — The raised card at the top of a question: the subject being asked about, in one of five layouts.
- `PromptFact.swift` · 25 — One named fact of the word a prompt card asks for: its name, then its value in English and Arabic.
- `PromptFactList.swift` · 90 — The facts of the word a prompt card asks for, one row each: the fact's name on the left, its value on the right.
- `PronounChart.swift` · 136 — The Stats pronoun chart: each pronoun where it sits in a conjugation table, tinted by how often its doer was read right.
- `QuitActionRow.swift` · 71 — The row at the foot of a running quiz: a Quit button at the left, and the main button taking the rest.
- `QuizBar.swift` · 193 — The bar above a quiz: the way out, where you are, and how many.
- `Quote.swift` · 90 — A short quotation set as type alone: the Arabic, its translation, and where it comes from.
- `ReasonNote.swift` · 88 — A tinted note with an info icon, for a reason under a control that must not be missed.
- `RootTiles.swift` · 117 — A root shown as three separate letter tiles, with the first letter on the right.
- `RunningText.swift` · 158 — An English sentence with Arabic words inside it, each Arabic run isolated and set in the Arabic face.
- `ScreenTitle.swift` · 97 — A tab's title in the serif, with an optional Arabic name beside it and an optional line under it.
- `SectionLabel.swift` · 82 — The small muted label above a group of controls ("Form", "Tense", "Voice").
- `SegmentedRow.swift` · 258 — A row of segments where exactly one is selected, for choosing between a few fixed options (tense, voice, mood).
- `SessionRow.swift` · 130 — One past session in the History list: its name, when and how it was asked, and its score.
- `SetupAsksBlock.swift` · 118 — What a Practice setup asks: a row of the kinds asked and a row of the kinds not asked, each with what it always is.
- `SetupAsksBlockChips.swift` · 66 — The two chip rows of "This setup asks": filled chips with a tick for the kinds asked, outlined muted ones for the kinds not asked.
- `SheetDrag.swift` · 117 — A finger dragging a bottom panel: the gesture, where on the panel it can start, and where a release settles the panel.
- `SheetGrabBar.swift` · 17 — The bar at the top of a sheet: drawn and still, or a labelled band that is the sheet's top edge and opens or closes it.
- `SheetPullBar.swift` · 91 — The answer sheet's top edge: a tinted band with the grab handle, an up chevron and what pulling it shows.
- `SheetSurface.swift` · 122 — The raised panel that rises from the bottom of the quiz: the answer sheet's and the table peek's.
- `SignText.swift` · 128 — Arabic with the letters that carry the grammar coloured `sign`, after the answer.
- `StatTile.swift` · 45 — One tile of the stat grid: a large figure, a caption under it and, optionally, a second caption.
- `StatTileGrid.swift` · 89 — Stats' overview numbers: tiles in three columns, each a large figure over its words.
- `StatsCardSurface.swift` · 19 — The raised, bordered card the stats pieces sit on.
- `TickBox.swift` · 146 — The square before an answer on a set that takes several picks: empty, or ticked once picked.
- `TipLine.swift` · 24 — One tip's line as the screens print it: the rule, and its Arabic example word by word.
- `TipLineText.swift` · 157 — A tip's line as drawn: the rule with its Arabic isolated, then the example right to left, every line one height.
- `TypedAnswerBox.swift` · 41 — The typed answer's box: the Arabic centred, right to left, in one of the field's four looks.
- `TypedAnswerField.swift` · 111 — The field a student types a fully vowelled Arabic word into, and its verdict once checked.
- `TypedAnswerLook.swift` · 77 — The four looks of the typed-answer field: idle, focused, and right or wrong once checked.
- `VerdictMark.swift` · 102 — The ✓ and ✕ that say right or wrong, each in its own colour.
- `WhyCard.swift` · 167 — The card a missed parse row's Explain button opens over the quiz: what was picked against what it is, or the right answers found and missed, and the row's tip.
- `WhyCardContents.swift` · 21 — What an Explain card holds between its title and its tip: two columns, or one list of the right answers.
- `WhyCardPickedWord.swift` · 18 — What an Explain card's left column shows under the pick: its word, a made-up word marked as one, or a line saying why there is none.
- `WhyCardRightAnswer.swift` · 44 — One right answer in an Explain card's list: its name, whether it was picked, and the word where it belongs.
- `WhyCardWord.swift` · 23 — One word in a column of an Explain card, with the particle before it and the letters to colour.
- `WhyCardWords.swift` · 19 — What the two columns of an Explain card hold under their labels: the pick's word or why it has none, and the card's word.
- `WhyRightAnswers.swift` · 145 — The right answers of a row that takes several, one under the other: each with its name, whether it was picked, and the word where it belongs.
- `WhySideBySide.swift` · 229 — What was picked beside what it is: two columns, each with its chips' labels and its word, the letters that differ coloured, or a line saying why the pick makes no word.
- `WordBar.swift` · 132 — The bar at the top of Tables. It is either a search field, or shows the chosen verb.

**DesignSystem/Gallery/**

- `AnswerBench.swift` · 133 — The gallery's pages for the answer components: options, chips and axis groups, the typed answer.
- `AnswerDiffBench.swift` · 58 — The gallery's pages for the typed-answer diff: one ḥaraka wrong, three wrong, and letters that don't line up, in Paper and in Night.
- `AnswerSheetBench.swift` · 107 — The gallery's pages for the answer sheet: short after a miss and after a right answer, with the pull bar, tall for each kind of word, a long word, right, a typed miss, in Night and at the largest text.
- `AnswerSheetBenchSamples.swift` · 159 — The answer sheets the gallery shows: a Form II word, a Form I word, a long Form X word, a right answer and a typed miss.
- `AnswerStateSwatch.swift` · 76 — A sample of one answer state on one surface, for checking AnswerState's looks by eye.
- `CompareComponentsBench.swift` · 174 — The gallery's pages for the comparison components: the bar, and the table in each pairing of كتب.
- `FullTablePeekBench.swift` · 137 — The gallery's pages for the table peek: each kind of note, in Paper, at Night and at the largest text, and the table opened from an Explain card with the picks marked.
- `GalleryBench.swift` · 22 — One family of components on the design-system gallery, under one title.
- `PracticeHomeBench.swift` · 304 — The gallery's pages for the Practice and Home components: chart scope, disclosure cards, the floating Start row, the drill card, list rows, quote, titles.
- `QuizComponentsBench.swift` · 241 — The gallery's pages for the quiz's components: the bar, the prompt card, the grid and the peek.
- `SharedPiecesBench.swift` · 87 — The gallery's bench for the pieces every screen shares: answer states, pills, meters, the sign, hints, labels, the small buttons and the small segmented row.
- `StatsComponentsBench.swift` · 112 — The gallery's pages for the Stats and History components: tiles, mistake cards, the map, the pronoun chart and session rows.
- `StatsSamples.swift` · 85 — The sample numbers the Stats components' gallery pages and previews draw.
- `TablesComponentsBench.swift` · 75 — The gallery's bench for the components the Tables screen uses.
- `TypedAnswerSample.swift` · 29 — One typed-answer field for the gallery and the tests, holding its own word and focus.
- `WhyCardBench+RightAnswers.swift` · 64 — The gallery's Explain cards for rows with nothing picked wrong: each lists the right answers, found and missed.
- `WhyCardBench.swift` · 232 — The gallery's pages for the Explain button and card: missed rows with their buttons, the card with every thing its columns can hold, the list of right answers, and each at the largest text.

**Services/Settings/**

- `ContentGate+Settings.swift` · 15 — Which held-back verb types the settings have released.
- `FullTableSettingValues.swift` · 60 — The kinds of value the Full table settings hold.
- `Setting.swift` · 137 — What a setting is. The settings themselves are listed in SettingsTable.swift.
- `SettingOption.swift` · 19 — One value of a setting, as a screen that doesn't know the setting's type lists it.
- `SettingValues.swift` · 99 — The kinds of value a setting holds, other than on/off.
- `Settings+FullTable.swift` · 33 — The Full table settings, made into the labelling the paradigm grid takes.
- `Settings.swift` · 63 — The app's settings, saved on the device.
- `SettingsTable.swift` · 118 — Every setting in the app, in one place. Adding one is a case in `SettingID`, a row here that names its section, and a line in `Settings.entries`. A `user` one then shows in its section on the More tab, with its value type's choices, and no edit to the screen.

**App/**

- `AppModel.swift` · 201 — What the whole app shares: the verbs, the settings, saved history, the selected tab, what each tab has pushed, and each tab's own state.
- `AppRoot.swift` · 185 — The first thing on screen: the app, or why it could not start.
- `AppTab.swift` · 34 — The app's four tabs.
- `Appearance+ColorScheme.swift` · 18 — How the appearance setting becomes a colour scheme.
- `AwzanApp.swift` · 27 — Awzan (أوزان, "patterns"): the app target. It holds UI and platform code only; the logic lives in the SarfCore and SarfQuiz packages.
- `RootView.swift` · 65 — The main screen: four tabs.
- `SwipeBackWithoutBar.swift` · 28 — The edge swipe back, kept on a pushed page that hides the system bar.
- `TabBarLargeContent.swift` · 22 — What a long press on a tab shows at the accessibility text sizes.
- `TabLayoutSettings.swift` · 17 — The settings that change how a tab's screen is laid out or worded, so a still taken under others is out of date.
- `TabPager.swift` · 51 — The sideways tab pager and its tab bar, as a SwiftUI view.
- `TabPagerController.swift` · 356 — The four tabs' screens side by side in a sideways pager, over the system tab bar.
- `TabPagerPages.swift` · 102 — What the tab pager's scroll view holds for each tab: its live screen, or a still of it as it was left.
- `TabPaging.swift` · 94 — Where each tab's page sits in the sideways pager, which tabs a scroll shows, which tab a point on the bar is, and when it may page.
- `TabStacks.swift` · 114 — The page each tab has pushed over its root screen, so the app knows when a tab is at its root.
- `WelcomeVisit.swift` · 27 — Why the welcome screen is up: the first launch, or More's How it works.

**Features/Tables/**

- `ChartLineSection.swift` · 73 — The line that names the chart, and the button that opens it.
- `ChartPickersSection.swift` · 64 — The three pickers that choose the chart: tense, voice and iʿrāb.
- `ChartTableSection.swift` · 55 — The table: one row for each pronoun.
- `FormChipsSection.swift` · 38 — A chip for every form the chosen verb has.
- `TablesModel+Chart.swift` · 80 — The chart the shown verb and the pickers name, and what the screen needs to draw them.
- `TablesModel+Search.swift` · 68 — The verbs the search matches, and the short list it shows of them.
- `TablesModel+Types.swift` · 125 — The values the Tables model hands to its screen.
- `TablesModel.swift` · 177 — What the Tables tab remembers: the verb, its form, the chart's pickers, whether the table is showing, and the comparison, if one is open.
- `TablesPreviewSupport.swift` · 58 — A model on the real verbs, for the Tables previews. Not part of the real app.
- `TablesScreen.swift` · 81 — The Tables tab.
- `TablesSearchIndex.swift` · 48 — Every root as the Tables search reads it, worked out once.
- `TablesSearchListing.swift` · 25 — What the Tables search shows: which verb rows, and what to say about the verbs not shown.
- `TablesSegments.swift` · 27 — The options of the three pickers, as the segmented rows take them.
- `TablesStarterVerbs.swift` · 12 — The few verbs the Tables search lists before anything is typed.
- `TablesWording.swift` · 100 — The words the Tables sections write, kept apart from the views so they can be tested without drawing anything.
- `VerbResultsSection.swift` · 110 — The list of verbs under the search field.
- `WordBarSection.swift` · 63 — The bar under the title: a search field, or the verb that was chosen.

**Features/Practice/**

- `PracticeCard.swift` · 41 — Practice's three cards, and which one a tap leaves open.
- `PracticeCardAnswers.swift` · 99 — Each Practice card's current answer, as the pills its closed card shows.
- `PracticeChartScopeSection.swift` · 117 — The charts card's controls: Tense, Iʿrāb and Voice, always drawn.
- `PracticeChip.swift` · 24 — One chip of a Practice row as its section hands it over: what it says, whether the draft has it, and what a tap does.
- `PracticeDerivedNounTypeSection.swift` · 61 — "Derived noun": a chip for each kind of derived noun, with its Arabic.
- `PracticeFirstCount.swift` · 18 — Where Practice's first count of its draft is made.
- `PracticeFormSection.swift` · 69 — "Form": a chip for each form Practice offers, the numeral and the wazn, as the Tables screen names them.
- `PracticeModel+Preview.swift` · 35 — A Practice model on the real verbs, for the Practice previews. Not part of the real app.
- `PracticeModel.swift` · 268 — The Practice tab's draft, the last count of it that landed, each control's change to the draft, and Start, which plays the draft's count.
- `PracticeQuizTypeRow.swift` · 139 — One kind of quiz as a row of Practice's question card: a round mark, its name with its Arabic, and, when chosen, one line on what it asks.
- `PracticeQuizTypeSection.swift` · 83 — The question card's controls: one sentence, then the four kinds of quiz as rows, the draft's one chosen.
- `PracticeScreen.swift` · 152 — The Practice tab: a title, a line under it, three cards, one open at a time, and the ⓘ, the length and Start floating above the tab bar.
- `PracticeSetupAsksSheet.swift` · 128 — The pop-up behind Practice's ⓘ button: the kinds the setup asks and each kind it does not ask.
- `PracticeSetupAsksWording.swift` · 77 — The words of the setup pop-up and its ⓘ button: heading, button label, row labels, and what a kind not asked always is.
- `PracticeStartOutcome.swift` · 23 — What a tap on Practice's Start came to.
- `PracticeStartRowSection.swift` · 104 — The floating row: the ⓘ that lists what the setup asks, how many to play, and Start, off with a line saying why when the setup gives no question.
- `PracticeVerbTypeSection.swift` · 78 — "Verb type": a chip for each group a student can play.
- `PracticeWording.swift` · 160 — The words the Practice screen writes that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.
- `QuizLengthChoice+PlanLength.swift` · 22 — The quiz length a Settings choice stands for, as a plan holds it.

**Features/Quiz/**

- `AppModel+Quiz.swift` · 91 — How a tab puts the quiz cover up: a run is started first, so the cover never opens empty.
- `FullTableNote.swift` · 18 — What the Full table peek says above its grid when the chart alone doesn't tell the whole story of the word.
- `ParseAxis+Pronoun.swift` · 26 — Which rows of the parse card ask about the word's pronoun, the ones the full table answers.
- `QuizAnswerSheetSection.swift` · 55 — The answer sheet once a question is checked: the model's verdict, typed diff, facts and tips, with Full table, Report a problem, Quit, Continue and the handle between its two heights.
- `QuizArabicKeyboardSheet.swift` · 95 — The sheet that asks for the Arabic keyboard before Write the word: why, the path to add it, Open Settings, and Not now.
- `QuizAskHintSection.swift` · 75 — How to answer the question, in a quiet centred line under the prompt card, with a vowelled and a bare word after it on a typed question.
- `QuizAskSection.swift` · 23 — The question in one sentence, as a heading above the prompt card.
- `QuizBarSection.swift` · 49 — The bar over the quiz: the way out, where the session stands, the report icon, and a line for each parse row it stopped asking.
- `QuizChoiceAnswers.swift` · 53 — The options of a choice question, full width, one under another, each drawn in the look the Quiz model gives it.
- `QuizCopy+FullTableFromACard.swift` · 89 — The words of the full table opened from an Explain card: the line over it that says the answer, and its cells' captions.
- `QuizCopy+FullTableNote.swift` · 34 — The sentences of the Full table peek's note.
- `QuizCopy+WhyCard.swift` · 152 — The Explain card's words: its button, its heads, the line that says why a pick makes no word, and those of a row whose picks were all right.
- `QuizCoverScreen.swift` · 66 — The quiz cover's one view: the Quiz screen or Results, as the cover's page says.
- `QuizDerivedRequestPrompt.swift` · 72 — The prompt card of a pick-the-derivative question: the verb, its gloss, and the noun wanted as pills.
- `QuizDerivedWordPrompt.swift` · 37 — The prompt card of a which-derivative or which-form question: the derived noun, and its gloss.
- `QuizMeaningPrompt.swift` · 52 — The prompt card of a match-the-meaning question: the English reading, and the root's tiles.
- `QuizModel+AnswerArea.swift` · 159 — The answers under the ask: each option's and chip's label and look, worked out from the picks and the answer.
- `QuizModel+Bar.swift` · 31 — The bar above the question: where the session stands, and the parse rows it has stopped asking.
- `QuizModel+Report.swift` · 92 — The question on screen as a report carries it: its quiz, what its card showed, and its graded answer once checked.
- `QuizModel+Sheet.swift` · 215 — The answer sheet once a question is checked: the verdict, the rows that were wrong, a typed miss, each missed row's tip, the chart, and what Continue does.
- `QuizModel+SheetFacts.swift` · 101 — How a question's feedback is laid out on the answer sheet: the root and the verb beside the word, the pronoun's parts under it, the rest in the grid.
- `QuizModel+Types.swift` · 301 — The values the Quiz model hands to its screen: the bar, the ask, the answers, Check and the answer sheet.
- `QuizModel+Why.swift` · 78 — The Explain card of each missed row of a checked parse card: the picks against the right chips and the two words, or every right chip with its word, and the row's tip.
- `QuizModel+WhyTable.swift` · 72 — The full table an Explain card opens: the sheet's chart, the row's picks it marks, and the one line over it that says the answer.
- `QuizModel.swift` · 186 — What the Quiz screen shows, read off one quiz run, and the five things a student does to it.
- `QuizOpening.swift` · 19 — What came of a tab's Start putting the quiz cover up.
- `QuizParseAnswers.swift` · 113 — The parse card's rows: every chip to tap before Check; after it, a right row down to its pick and a missed row open.
- `QuizPeekModel+Note.swift` · 39 — Which note the Full table peek shows above its grid, read off the words of the verb's charts.
- `QuizPeekModel.swift` · 110 — What the Full table peek shows over the quiz: the verb's name, the chart in words, a note, and every cell of the chart, the ones met outlined or a Pronoun row's picks marked.
- `QuizPopUp.swift` · 52 — What is open over the question: a missed row's Explain card, that card with the full table over it, or the table alone.
- `QuizPopUpLayer.swift` · 43 — The Explain card and the Full table over the quiz, whichever is open.
- `QuizPromptPreview.swift` · 52 — The frame the Quiz prompt previews draw in, and the words they are about. Not part of the real app.
- `QuizPromptSection.swift` · 89 — The card at the top of a question, drawn by the view for its prompt's kind.
- `QuizScreen.swift` · 388 — The Quiz screen: one question at a time, from the bar to the answer sheet, inside the quiz cover.
- `QuizScreenPreviews.swift` · 32 — The Quiz screen's previews: a five-question quiz of three of its types.
- `QuizSpecPrompt.swift` · 114 — The prompt card of a write-the-word question: the root, its gloss, and the word wanted as a list of facts.
- `QuizTablePeekSection.swift` · 25 — The Full table peek over the quiz, from what its model holds.
- `QuizType+ArabicKeyboard.swift` · 29 — Whether a quiz of a type must wait for the Arabic keyboard: Write the word, on a phone with no Arabic keyboard.
- `QuizTypedAnswer.swift` · 35 — The field a Write the word answer is typed into: what is typed so far, and its verdict once checked.
- `QuizWhySection.swift` · 48 — One missed parse row's Explain card over the quiz, as the model words it, and the full table over the card.
- `QuizWordPrompt.swift` · 37 — The prompt card of a parse question: the conjugated word, and its gloss.
- `QuizWording.swift` · 293 — The words the Quiz screen, its sections and its model write that the glossary doesn't have.
- `WhyCardRightAnswer+RightChipReading.swift` · 36 — One right answer of an Explain card's list, from what SarfQuiz says of a right chip.
- `WhyCardWords+WrongPickWords.swift` · 32 — An Explain card's two columns of words, from what SarfQuiz says a wrong pick makes of the card's word.

**Features/Results/**

- `CategoryAccuracy.swift` · 25 — One judgement category's accuracy, over a run's own answers.
- `ResultsButtonsSection.swift` · 43 — Results' ways out, docked at the bottom: Same setup again, Done.
- `ResultsByQuestionSection.swift` · 49 — Results' By question: each question kind the session judged, by its label, with a meter and right over answered.
- `ResultsCopy.swift` · 64 — The words Results' screen and sections print that the glossary doesn't have: its title, its section labels, its links and its counts in words.
- `ResultsHeadSection.swift` · 71 — Results' head: the line saying where a quit quiz stopped, then the score ring beside the title, the setup and the streak.
- `ResultsMissCard.swift` · 115 — One miss card: the word and its reading, then what was said beside what was right, each line opening its pop-up.
- `ResultsMissPopUp.swift` · 49 — The pop-up a miss card's line opens over Results: the quiz's Explain card for that mistake, and the full table over it.
- `ResultsMissesSection.swift` · 30 — Results' misses: the heading that counts them, and a card for each, in the order asked.
- `ResultsModel+Misses.swift` · 123 — How Results reads one wrong answer: the word it was about, what was said beside what was right, and the Explain card each line of its card opens.
- `ResultsModel+Types.swift` · 107 — The values the Results model hands its screen: a miss, its names for what was said in it, the pop-up it opens and a way out.
- `ResultsModel.swift` · 129 — What Results shows of a finished quiz run: the score, By question, the misses, the streak and the ways out.
- `ResultsScoreRing.swift` · 58 — Results' score ring: the share of words right as a filled arc, with the fraction in its middle.
- `ResultsScreen.swift` · 204 — Results, the quiz cover's last page: the score ring with the title and setup, By question, the misses, and the ways out.
- `ResultsWording.swift` · 135 — The words Results writes from its model that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

**Features/Home/**

- `AppModel+Home.swift` · 39 — Home's model, as the app makes it from its history, its verbs and its quiz cover; and where Home's rows lead.
- `HomeDestination.swift` · 15 — Where one of Home's rows under Quick practice leads.
- `HomeDestinationsSection.swift` · 36 — Home's rows under Quick practice: an icon and a title each, leading to Practice, Tables or Stats.
- `HomeHistoryReads.swift` · 28 — The two reads Home makes of saved history, each a function so a test can make one fail.
- `HomeModel+Types.swift` · 59 — The values Home's model reads and hands its sections: the last drill played, whether any answer is saved, and why a drill can't start.
- `HomeModel.swift` · 224 — What Home shows: the drill the Quick practice switch is on, which rows lead on, and the quotation.
- `HomeQuickPracticeSection.swift` · 32 — Home's Quick practice: a switch between the three drills, and Start.
- `HomeQuote.swift` · 62 — One of the quotations Home shows under its drills, and the bundled file they are read from.
- `HomeQuoteSection.swift` · 16 — Home's quotation, set as type under the drills.
- `HomeScreen.swift` · 91 — The Home tab.
- `HomeWording.swift` · 59 — The words Home writes that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

**Features/More/**

- `AppModel+More.swift` · 26 — The More tab's model, as the app makes it from its own settings.
- `EngineReadState.swift` · 39 — Whether each verb type's engine has been read by the owner, as recorded. Only in a debug build.
- `MoreAboutSection.swift` · 72 — About the app: how it works, reporting a problem, the fonts' licences and the version.
- `MoreDebugModel+Types.swift` · 24 — The values the debug page's model hands to it. Only in a debug build.
- `MoreDebugModel.swift` · 55 — What the debug page shows: the developer levers, and where each verb type's words come from. Only in a debug build.
- `MoreDebugPage.swift` · 92 — The debug page: the developer levers, and each verb type's engine. Only in a debug build.
- `MoreDebugSection.swift` · 39 — The More tab's way to the debug page. Only in a debug build.
- `MoreDebugSeedAnswerer.swift` · 162 — How a seeded student answers: mostly right, weak on the voice row and the higher forms, sometimes wrong by one ḥaraka. Only in a debug build.
- `MoreDebugSeedHistory.swift` · 189 — Writes a few weeks of quiz sessions into saved history by playing real runs, dated in the past. Only in a debug build.
- `MoreDebugSeedHistoryRow.swift` · 103 — The debug section's Seed history row: one tap writes a batch of past sessions. Only in a debug build.
- `MoreDebugSeedSchedule.swift` · 104 — Which days the seeded sittings fall on, and when each day's first one begins. Only in a debug build.
- `MoreDebugSeedScript.swift` · 189 — What the seeded history is made of: each session's setup and how it ends, written out as data. Only in a debug build.
- `MoreDebugWording.swift` · 69 — The words the debug page writes. Only in a debug build.
- `MoreFullTableSection.swift` · 34 — The Full table settings: one row each, with its choices.
- `MoreHistoryModel+Types.swift` · 41 — The values More's history model hands to the Your data section.
- `MoreHistoryModel.swift` · 86 — More's Your data: how many questions this device stores, and deleting them all.
- `MoreLicencesPage.swift` · 71 — The licence texts of the bundled fonts, opened from More's Licences row.
- `MoreModel+Types.swift` · 83 — The values the More model hands to its screen.
- `MoreModel.swift` · 74 — What the More tab shows: the student's settings, the fonts' licences and the app's version.
- `MoreScreen.swift` · 61 — The More tab.
- `MoreSettingRow.swift` · 44 — One setting as a row: its name, and a segmented control of its values under it.
- `MoreStudySection.swift` · 37 — The Study settings: one row each, with its choices.
- `MoreWording.swift` · 145 — The words the More sections write, kept apart from the views so they can be tested without drawing anything.
- `MoreYourDataSection.swift` · 82 — What the app keeps about the student: the one row that deletes it all.

**Features/History/**

- `AppModel+HistoryBrowser.swift` · 55 — The History list's model and a session's, as the app makes them from its saved history, its verbs and its quiz cover.
- `HistoryCopy.swift` · 129 — The words the History screens print that the glossary doesn't have, in one table.
- `HistoryDaySection.swift` · 29 — One local day of the History list: its heading, and a row per session, newest first.
- `HistoryEmptyCard.swift` · 27 — The History list with nothing saved: one worded card, never a zero.
- `HistoryFullTables.swift` · 66 — Whether a saved word's chart can be drawn by this version, and its Full table peek when it can.
- `HistoryListModel+Types.swift` · 70 — The values the History list hands its segment: what the list shows, a day of sessions, one row, and whether older sessions follow.
- `HistoryListModel.swift` · 137 — What the History segment's list shows: saved sessions newest first, a page at a time, under their local days.
- `HistoryQuestionContent.swift` · 65 — What a saved question's screen scrolls: the ask, the card, the graded answers, the verdict and the sheet's details.
- `HistoryQuestionListSection.swift` · 37 — A session's questions in the order asked, each opening as it was offered; one this version can't read keeps its place.
- `HistoryQuestionModel.swift` · 117 — One saved answer, shown as the quiz showed it once checked: the card, the ask, every option or chip graded in its saved order, and the answer sheet's words.
- `HistoryQuestionRow.swift` · 95 — One question of a session, as its row shows it: the word, right or wrong, and what a miss said or a right answer reads as.
- `HistoryQuestionScreen.swift` · 49 — One saved question, pushed from its session: its content as it was offered and graded, and the Full table peek over it.
- `HistorySegment.swift` · 88 — The History segment: saved sessions under their days, newest first, each opening its session.
- `HistorySessionHeaderSection.swift` · 53 — A session's header card: its score in questions, what started it and when, its setup, and Same setup again.
- `HistorySessionModel+Types.swift` · 156 — The values a session's model hands its screen: the header, Same setup again, each question's row, and the question a row opens.
- `HistorySessionModel+Wording.swift` · 44 — How a session's header words Same setup again: whether it takes a tap, and the line under it.
- `HistorySessionModel.swift` · 237 — What a session's screen shows: its header, every question in the order asked a page at a time, and Same setup again.
- `HistorySessionScreen.swift` · 101 — One saved session, pushed from the History list: its header with Same setup again, then every question as it was asked.
- `HistoryVerdictSection.swift` · 57 — A saved question's verdict, as the answer sheet gave it: ✓ or ✕, how many rows were wrong, and Full table.
- `HistoryWording.swift` · 247 — How History words a session: its title, score and time, its day, how long it ran, its setup and what the setup lost.

**Features/Quiz/Guide/**

- `AppModel+QuizGuide.swift` · 13 — How a Quiz screen gets its callouts: from what the student has seen, in this launch.
- `QuizGuide.swift` · 131 — One quiz type's callouts as they go on one Quiz screen: which step the student is on, and how they ended.
- `QuizGuideAnchors.swift` · 31 — Where each callout target sits on the Quiz screen, as SwiftUI lays it out.
- `QuizGuideCallout.swift` · 16 — One callout: what it points at, its bold line and its sentence.
- `QuizGuideCard.swift` · 73 — The small card of one callout: its bold line, its sentence, which step it is, Skip and Next.
- `QuizGuideLayer.swift` · 72 — The callout over the Quiz screen: the screen dimmed with the target left bright, and the card beside it.
- `QuizGuideNoneReason.swift` · 10 — Why a quiz type has no callouts.
- `QuizGuidePlan.swift` · 14 — A quiz type's callouts: its steps in order, or none, and why.
- `QuizGuideShownStep.swift` · 18 — The callout on screen now, with its place among the type's steps.
- `QuizGuideSpotlight.swift` · 34 — The dimmed screen behind a callout, with a hole and an outline round what it points at.
- `QuizGuideStage.swift` · 18 — Where the question on the Quiz screen stands, as the callouts read it: asked, or checked and how it went.
- `QuizGuideStep.swift` · 54 — One step of a quiz type's callouts: shown while the question is asked, or once it is checked.
- `QuizGuideTarget.swift` · 22 — What on the Quiz screen a callout can point at, each a named anchor the screen sets.
- `QuizGuideWording.swift` · 91 — The callouts each quiz type's first question shows, as a table, and the words on the callout's buttons.
- `QuizModel+GuideStage.swift` · 16 — Where the question on screen stands, as the callouts read it.

**Features/Report/**

- `ProblemReport.swift` · 58 — A problem the student reports: what it is about, what kind it is, and their note.
- `ReportDestination.swift` · 59 — Where a report is posted: a Google Form, by its response URL and its fields' entry ids.
- `ReportForm.swift` · 128 — The Report a problem form: what is sent, a category, a note, Send.
- `ReportModel.swift` · 56 — What the report form holds while it is open, and its sending.
- `ReportWording.swift` · 120 — The report form's words, and the text a report is sent as.
- `ReportedQuestion.swift` · 54 — A quiz question as a report carries it: the quiz, what the card showed, and the answer once checked.

**Features/Shared/**

- `AppWording.swift` · 16 — The app's name and the one sentence that says what it is, shown by Home and the welcome screen.
- `ChartWording.swift` · 25 — A conjugation chart named in words, as Tables and the Full table peek name it.
- `NumberWording.swift` · 32 — How the screens write a count and a percentage, the one way whatever the phone's region.
- `Question+WrittenWord.swift` · 75 — The word a question was about, as Results and History write it beside it: on the card, or the answer when the card describes it.
- `SaidSentence.swift` · 44 — One sentence saying what a miss gave beside what was right: muted English, each answer it names set apart in ink, an Arabic answer in the Arabic face.
- `SessionKind+SetupName.swift` · 29 — What started a session, in words: the one name Results' setup label and the History screens both print.
- `String+QuotedAsMeaning.swift` · 13 — A meaning in curly quotation marks, as every screen quotes one.
- `WhatWasSaid+Answer.swift` · 113 — Reading what a wrong answer gave out of the answer itself, and saying it: one sentence for a choice, one per row missed on a parse card.
- `WhatWasSaid.swift` · 60 — What a wrong answer gave beside what was right, and the phrases its sentences are made of: shared by Results' miss cards and History's question rows.
- `WhyCardWords+PickedWordPair.swift` · 17 — An Explain card's two words, from the SarfQuiz word pair alone.

**Features/Stats/**

- `AppModel+Stats.swift` · 29 — The stats segment's model, as the app makes it from its history store, its verbs and its quiz cover.
- `StatsMistakesSection.swift` · 42 — The stats segment's most common mistakes, as cards: what was said against what it was, how often, a word it was made on and the tip.
- `StatsModel+Figures.swift` · 112 — Every number the stats segment shows, worked out once from one read of history, off the main actor.
- `StatsModel+Types.swift` · 71 — The values the stats segment's model hands its sections: where a read of history stands, Drill these now's state, and each section's words ready to draw.
- `StatsModel.swift` · 305 — What the stats segment shows: one read of saved history, worked out off the main thread, how many mistake cards show, resetting weak spots, and Drill these now.
- `StatsNoHistorySection.swift` · 26 — The stats segment with no history: one worded card, and no tile of zeros.
- `StatsOverviewSection.swift` · 16 — The stats segment's overview: quizzes, questions and accuracy, as tiles.
- `StatsPronounSection.swift` · 35 — The stats segment's pronoun chart: how often the doer was read right, by the pronoun it really was.
- `StatsSegment.swift` · 120 — The Stats segment of Stats | History: the totals, the most common mistakes, the map of weak spots and the pronoun chart.
- `StatsWeakSpotsSection.swift` · 71 — The stats segment's weak spots: the map of every kind of question by form, Drill these now for the weakest, and the reset button.
- `StatsWording+Mistakes.swift` · 153 — The stats segment's most common mistakes, worded from the figures as cards: what was said against what it was, how often, a word and a tip.
- `StatsWording+Overview.swift` · 26 — The stats segment's overview tiles, worded from the figures.
- `StatsWording+WeakSpots.swift` · 153 — The stats segment's map and pronoun chart, worded from the figures, and why Drill these now is off.
- `StatsWording.swift` · 253 — The words the stats segment writes that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

**Features/StatsAndHistory/**

- `Settings+StatsAndHistory.swift` · 35 — Whether the Stats | History page is offered, and how a screen is let push it.
- `StatsAndHistoryCopy.swift` · 26 — The words the Stats | History page and More's row for it print.
- `StatsAndHistoryModel.swift` · 48 — What the Stats | History page holds: the two segments' models, and which one is showing.
- `StatsAndHistoryScreen.swift` · 119 — The Stats | History page: one segment control over the figures and the saved sessions.
- `StatsAndHistorySegment.swift` · 28 — The two parts of the Stats | History page.

**Features/Tables/Compare/**

- `ChartAlignment.swift` · 52 — Two charts lined up by pronoun, with which rows differ.
- `ChartAxes.swift` · 55 — The five choices that pick a chart, as a comparison names each side.
- `ChartComparison.swift` · 48 — An open comparison worked out: both sides named, and the rows, or why there are none.
- `ChartDelta.swift` · 89 — What the right-hand chart of a comparison changes from the left: only the axes that differ.
- `ComparedVerbChoice.swift` · 13 — A verb the comparison's Verb row offers, with the word its chip shows.
- `ComparisonAxisChoice.swift` · 21 — One chip of the comparison's editor: what it names, and what a tap writes.
- `ComparisonEditorRows.swift` · 23 — What the comparison's editor offers for each axis of the right chart.
- `ComparisonPresetKind.swift` · 71 — The five one-tap comparisons, and the delta each writes from the left chart.
- `ComparisonPresetOption.swift` · 17 — One preset as the comparison's bar shows it: whether it can be tapped, and whether it is on.
- `ComparisonVerb.swift` · 17 — The verb the right-hand chart of a comparison is built on, when it is not the left's.
- `PresetDelta.swift` · 9 — What a comparison preset writes into the delta, or why it writes nothing.
- `PresetGap.swift` · 15 — Why a comparison preset is greyed out.
- `RightChart.swift` · 16 — The right-hand chart of a comparison: its words, or why it has none.
- `RightChartGap.swift` · 27 — Why the right-hand chart of a comparison doesn't exist.
- `TablesCompareBarSection.swift` · 45 — The bar over a comparison: what the right side is, the presets, the summary and the ✕.
- `TablesCompareEditorSection.swift` · 105 — Under the comparison's bar: a row for each part of the right chart, closed until asked for.
- `TablesCompareLabels.swift` · 83 — What the comparison's table rows, presets and editor chips draw, worked out from the model's values without drawing anything.
- `TablesCompareTableSection.swift` · 37 — The two charts side by side, once a comparison is open.
- `TablesCompareWording.swift` · 154 — The words the comparison writes, kept apart from the views so they can be tested without drawing anything.
- `TablesComparison.swift` · 65 — What an open comparison remembers: the delta, the differing-rows filter, the editor and the right verb's search.
- `TablesModel+Compare.swift` · 138 — The open comparison worked out from the Tables pickers and the delta: both sides, the right chart or why it is missing, and the presets.
- `TablesModel+CompareEditor.swift` · 89 — What the comparison's editor offers for each axis, and the search for the right verb.

**Features/Welcome/**

- `AppModel+Welcome.swift` · 34 — How the app puts the welcome screen up and takes it down, and the welcome's model.
- `WelcomeExample.swift` · 52 — What the welcome screen's three steps show: a word, its facts as the parse card names them, and a wrong pick beside it as the Explain card shows it.
- `WelcomeModel.swift` · 34 — What the welcome screen shows and does: its example, and its Start.
- `WelcomeScreen.swift` · 71 — The welcome screen: what the app is and how a question goes, shown once before Home and again from More.
- `WelcomeStepsSection.swift` · 107 — The welcome screen's three numbered steps, each with its piece of the example.
- `WelcomeWording.swift` · 29 — The words the welcome screen writes, kept apart from the view so they can be tested without drawing anything.

**Models/**

- `HistoryRecords.swift` · 18 — The saved records the app reads and writes: the current schema version's, by their plain names.
- `HistorySchemaV1.swift` · 27 — The saved history's schema, version 1: the three records it keeps, declared inside it.
- `SavedAnswer.swift` · 45 — One answered question as history keeps it: the whole Answer, when it was given, and its verdicts.
- `SavedSession.swift` · 56 — One quiz session as history keeps it: what started it, its plan, when it ran, and its answers.
- `SavedVerdict.swift` · 85 — One verdict as a row of the stats index: the word's facts, the quiz type, the category, and right or wrong.

**Services/Guides/**

- `GuidesInThisLaunch.swift` · 13 — Whether this launch shows the guides to someone who has not seen them.
- `GuidesSeen.swift` · 91 — What the student has seen of the app's guides: the welcome screen, and each quiz type's callouts.
- `GuidesSeenStore.swift` · 27 — Where the guides' seen facts are kept between launches: the app's UserDefaults, or a test's own.
- `QuizGuideEnding.swift` · 15 — How a quiz type's callouts ended: every step passed, or skipped.
- `WelcomeExit.swift` · 18 — How the student left the welcome screen: by its Start, or by a button an earlier build had.

**Services/History/**

- `Accuracy.swift` · 42 — Right out of answered, over some verdicts: saved ones, or a run's own.
- `HistoryRecorder.swift` · 107 — The app's recorder for one quiz run: it saves the session, each answer as it is given, and when it ended.
- `HistoryService.swift` · 91 — The one writer of saved history: it opens a session, saves each answer as it is given, closes it, and deletes it all.
- `SavedAnswer+Read.swift` · 20 — Reading a saved answer's bytes back into the Answer they were written from.
- `SavedAnswerReading.swift` · 28 — A saved answer read back: the Answer itself, or the fact that this version can't read it.
- `StatsService.swift` · 105 — Every figure Home, Results, More and the stats segment read from saved history, counted from the saved rows each time it is asked.
- `WeakSpotsReset.swift` · 52 — The moment the student last reset the mistakes and weak spots: they count only answers given at or after it.
- `WeakSpotsResetStore.swift` · 27 — Where the date weak spots count from is kept between launches: the app's UserDefaults, or a test's own.

**Services/History/Browser/**

- `HistoryBrowser.swift` · 155 — The history screens' reads: saved sessions a page at a time, newest first, and one session's outline and answers.
- `SavedSessionKind.swift` · 15 — What started a saved session, read back: a kind this version knows, or the saved name it doesn't.
- `SessionDetail.swift` · 22 — One saved session in full: its summary, every answer in the order given, and its plan read back for Same setup again.
- `SessionOutline.swift` · 20 — One saved session without its answers: its summary, and its plan read back for Same setup again.
- `SessionSummary.swift` · 40 — One saved session as the history list shows it: what started it, when, its quiz type and its score in questions.

**Services/History/Stats/**

- `CategoryInFormAccuracy.swift` · 42 — Accuracy of every kind of question in every form it was answered in: the cells the weak spots and the Stats map are read from.
- `ConfusionPair.swift` · 33 — One mistake as the confusion pairs count it: what was picked or typed, against what was wanted, in no particular order.
- `ConfusionPairCount.swift` · 16 — One mistake and how often it was made: "Doer: picked أَنْتَ, was هِيَ, 14 times", and the last word it was made on.
- `ConfusionPairs.swift` · 14 — The most common mistakes, beside how many saved questions this version couldn't read to look for them.
- `DoerAccuracyBySlot.swift` · 56 — Accuracy of the doer rows by the pronoun the word really had: the cells of the Stats pronoun chart.
- `GroupedAccuracy.swift` · 15 — Accuracy per group, beside how many answers were left out because they saved a value this version doesn't know.
- `MistakeExample.swift` · 54 — The last time a mistake was made: the word it was made on, and the tip that answers it.
- `StatsService+Confusions.swift` · 107 — The confusion pairs: the mistakes made most often, read from the saved answers themselves.
- `StatsService+Days.swift` · 64 — The day streak: answers counted by the local day of the reader's calendar.
- `StatsService+WeakSpots.swift` · 65 — The weak spots: the judgement category by form cells with the lowest accuracy, over a floor of answers the caller sets, since the date the caller gives.
- `StatsSnapshot.swift` · 70 — One read of saved history for the stats segment: every verdict row as plain values, how many questions there are, the sessions' starts and the latest questions with a mistake, read once off the main actor.
- `VerdictRow.swift` · 47 — One saved verdict row copied out of the store as plain values: the columns the stats group and count by.
- `WeakSpotAccuracy.swift` · 12 — One weak spot's accuracy: a judgement category on one form, and right out of answered there.

## Tests — SarfCore

`ios/Packages/SarfCore/Tests/`

**SarfCoreTests/**

- `AjwafChartAuditTests.swift` · 169 — The ajwaf chart audit: first where the ajwaf engine's words differ from the sālim engine's on the same letters, then every chart on real hollow roots. Rendered by the engine into docs/audit/ajwaf-charts.md, and checked against it.
- `AjwafEngineTests.swift` · 307 — The ajwaf engine, through the service. The first words are the ajwaf ones from the JS smoke test (test/smoke.mjs: the قول rows of `cases`, the ajwaf rows of `weakDerivedCases`, and the قول and نوم checks on charts and routing), typed there independently of the template constants, and ported unchanged. The rest pin the recorded decisions in docs/KNOWN_CONJUGATION_ERRORS.md.
- `AjwafGrammarTests.swift` · 287 — The ajwaf tables, read directly: the shapes every contracting stem must have, the forms and endings that are sālim's, and the noun templates. The scalar checks are typed from the rows of ajwaf-grammar.js.
- `AjwafParityTests.swift` · 52 — The ajwaf engine against the golden corpus, which is what the JS engine produced for the same lexicon. The exit for the ajwaf unit: zero difference.
- `AjwafRecordedDecision.swift` · 46 — The ajwaf cells docs/KNOWN_CONJUGATION_ERRORS.md records as decisions: words that differ from libqutrub on purpose.
- `ArabicTextTests.swift` · 93 — Tests for ArabicText. The expected values for the named words were taken from the JavaScript version's output.
- `AvailabilityTests.swift` · 86 — Tests for what is playable: where each group's words come from, the content gates, and which verb types the app offers.
- `ChartAuditTests.swift` · 106 — The chart audit: every chart of a verb type's patterns, written out as tables a person can read against a madrasa chart. It lives in docs/audit/ and is rendered by the engine, so it can't drift from it: the test fails when the file and the engine disagree.
- `ChartSelectionTests.swift` · 46 — Which stems and which endings each of the nine charts reads.
- `CitationAndWaznTests.swift` · 172 — Tests for citations and the reference-root patterns. Conjugators are stand-ins, so the marker words show which chart and root each call reached.
- `ClusterDifferenceTests.swift` · 73 — Tests for ClusterDifference: the differing letters of two words, for the Tables comparison.
- `ConjugationService+WithEngine.swift` · 36 — A service with one engine the app doesn't use yet, so a test can run it before its group is switched on.
- `ConjugationServiceTests.swift` · 346 — Tests for the conjugation service: what it sends to a conjugator, what it stops before one, and that its checks agree with the exported corpus.
- `CorpusComparison.swift` · 82 — What a service answers, compared with the golden corpus word by word. Shared by the engine parity tests.
- `CorpusComparisonTests.swift` · 156 — What the corpus comparison reports when an engine differs from the corpus by one answer.
- `CorpusLoaderTests.swift` · 248 — The corpus loader and its stand-in conjugator, on corpora small enough to read. The bundled files are checked in StandInTests.
- `DerivedNounAsIfInFormTests.swift` · 212 — A root's derived noun as if it were used in a form, checked against what the JS's made-up root gives.
- `EndingClassTests.swift` · 81 — The past and present ending classes of each slot, and the slots that mark the mood on the last radical. Typed by hand from vocabulary.js, then checked against the sālim endings.
- `ExportedVocabularyTests.swift` · 139 — Checks the vocabulary enums against the two JSON files: every type, form, bab, chart shape, slot and derived-noun key in the files must decode into an enum, and no enum case may go unused by the data.
- `GoverningParticleTests.swift` · 32 — The governing particles: each one's Arabic and the mood it forces, typed out from meaning-service.js.
- `GrammarTypesTests.swift` · 65 — The marks, and the shapes the grammar tables are written in.
- `HamzaSeatingTests.swift` · 251 — Tests for HamzaSeating. Each input is a word as an engine builds it, with its hamza bare; each expected word is what the JS seatHamzas gives for that input. Words are compared scalar by scalar.
- `ImportedLexiconTests.swift` · 70 — The imported lexicon the app ships (lexicon.json): it loads, its service loads without a corpus, and every verb the engines write words for has a name.
- `IsmZarfAndIsmAlaTests.swift` · 99 — Ism ẓarf and ism āla: each verb type's rule for the first, the stored words for both.
- `LexiconTests.swift` · 219 — Tests for the lexicon: classify, the real roots.json, and the loader's refusals.
- `MahmuzChartAuditTests.swift` · 229 — The mahmūz chart audit: where mahmūz differs from sālim, then every chart of every mahmūz root-form. It lives in docs/audit/ and is rendered by the engine, so it can't drift from it. Rewrite it with
- `MahmuzEngineTests.swift` · 267 — The mahmūz engine, through the service. The hand-typed words are the mahmūz ones from the JS smoke test (test/smoke.mjs, "Mahmūz parity suite"), typed there from the paper tables, and ported unchanged, plus one command of a root the lexicon doesn't have. Every stem is sālim's, so every word here is really a test of where the hamza sat.
- `MahmuzGrammarTests.swift` · 82 — The mahmūz tables, read directly: every stem, ending and noun is sālim's, and the two tables of its own name real mahmūz roots.
- `MahmuzParityTests.swift` · 48 — The mahmūz engine against the golden corpus, which is what the JS engine produced for the same lexicon. Every word, noun and citation must match.
- `MithalChartAuditTests.swift` · 305 — The mithāl chart audit: where the mithāl engine's words differ from the sālim engine's on the same letters, then every chart of the same root-forms. It lives in docs/audit/ and is rendered by the engine, so it can't drift from it. Rewrite it with
- `MithalEngineTests.swift` · 387 — The mithāl engine, through the service. The first tests are the mithāl ones from the JS smoke test (test/smoke.mjs: the three mithāl classify checks, the وجل, وصل and وجه present words, the mithāl rows of `weakDerivedCases`, the يءس block, and the mithāl part of the checks over every weak noun and every generated word), typed there by hand and ported unchanged. The rest pin the rules the stems were written for and the recorded decision in docs/KNOWN_CONJUGATION_ERRORS.md, with the words the JS engine gives, which the corpus holds.
- `MithalGrammarTests.swift` · 329 — The mithāl tables, read directly: the charts and nouns that are sālim's, the wāwī Form I present, the rows that write the fāʾ's letter themselves, and the one lexicon fact a row reads. The scalar checks are typed from the rows of mithal-grammar.js.
- `MithalParityTests.swift` · 53 — The mithāl engine against the golden corpus, which is what the JS engine produced for the same lexicon. Every word, noun and citation must match.
- `MudaafChartAuditTests.swift` · 160 — The muḍāʿaf chart audit: first where the engine differs from sālim, then every chart of one root per bāb and per form. It lives in docs/audit/ and is rendered by the engine, so it can't drift from it.
- `MudaafEngineTests.swift` · 354 — The muḍāʿaf engine, through the service. The hand-typed words are the muḍāʿaf ones from the JS smoke test (test/smoke.mjs, the "Muḍāʿaf parity suite" and the stem checks before it), typed there from the paper tables independently of the templates, and ported unchanged.
- `MudaafGrammarTests.swift` · 242 — The muḍāʿaf tables, read directly: how each stem is split and the templates muḍāʿaf writes itself, the endings against the sālim rows they read, and the noun stems. The stem checks from the JS smoke test go through the conjugator and are in MudaafEngineTests.
- `MudaafParityTests.swift` · 47 — The muḍāʿaf engine against the golden corpus, which is what the JS engine produced for the same lexicon. The exit for the muḍāʿaf unit: zero difference.
- `MudariPrefixTests.swift` · 44 — The muḍāriʿ prefix: its letter by pronoun, its ḥaraka by form and voice. Typed from the grammar, not from the table.
- `NaqisChartAuditTests.swift` · 198 — The nāqiṣ chart audit: first where the engine differs from sālim, then every chart of one root per bāb and per form. It lives in docs/audit/ and is rendered by the engine, so it can't drift from it.
- `NaqisEngineTests.swift` · 399 — The nāqiṣ engine, through the service. The hand-typed words are the nāqiṣ ones from the JS smoke test (test/smoke.mjs: the رمي rows of `cases`, the nāqiṣ rows of `weakDerivedCases`, the "Nāqiṣ mazīd" block, and the دعو routing check), typed there independently of the templates, and ported unchanged. The sweeps over every nāqiṣ word are the smoke test's, cut to this type.
- `NaqisGrammarTests.swift` · 386 — The nāqiṣ tables, read directly: the stems against the shape each says it has, the endings against the sālim rows they keep, and the noun templates against the three endings the lām can take. The words from the JS smoke test go through the conjugator and are in NaqisEngineTests.
- `NaqisParityTests.swift` · 53 — The nāqiṣ engine against the golden corpus, which is what the JS engine produced for the same lexicon. Every word, noun and citation must match.
- `NaqisSeatingOrderTests.swift` · 22 — The nāqiṣ engine's last step, on a made-up root: the weak letter is spelled, then the hamzas are seated.
- `NaqisWeakLetterSpellingTests.swift` · 30 — The nāqiṣ engine's weak lām after the other letter's vowel: ḍamma + ي spelled و, kasra + و spelled ي.
- `PronounSlotPersonNumberGenderTests.swift` · 58 — Each slot's person, number and gender, typed out for all fourteen, and the stored names of the three chip sets. Typed by hand from a sarf chart: the first person's gender is common, and نَحْنُ is two or more.
- `SalimEngineTests.swift` · 223 — The sālim engine, through the public service. The hand-typed words are the sālim ones from the JS smoke test (test/smoke.mjs, the `cases` list), typed there independently of the template constants, and ported unchanged.
- `SalimGrammarTests.swift` · 203 — The sālim tables, read directly. The stem checks are the ones in the JS smoke test (test/smoke.mjs, "The two seams every future conjugator will lean on"), ported one for one.
- `SalimParityTests.swift` · 59 — The sālim engine against the golden corpus, which is what the JS engine produced for the same lexicon. The exit for the sālim unit: zero difference.
- `ServiceFixtures.swift` · 131 — Shared by the conjugation tests: a stand-in conjugator, a service built from stand-ins, and small roots made in code.
- `SpellingDifferenceTests.swift` · 95 — Tests for SpellingDifference: every wrong ḥaraka when the letters line up; when they don't, the wrong ḥarakāt before they part and where they part.
- `StandInTests.swift` · 160 — The service built by `load()`, checked against the bundled corpus: every cell the JS service answered is answered the same way here. Then the stand-in itself, tried as each group's engine, against the same cells.
- `TemplatesTests.swift` · 229 — The steps every engine takes on a word. Expected words are typed out here as scalars (the marks in order), so a mark in the wrong place shows.
- `TestResources.swift` · 36 — Shared by the tests that read the bundled JSON files.
- `VerbAsIfInFormTests.swift` · 63 — A root's verb as if it were used in a form: its own word where it is used, the pattern's where it isn't, and none for a Form I with no bāb.
- `VocabularyTests.swift` · 204 — Tests for the vocabulary enums. The raw values and their order are pinned as literals, so changing one fails a test (saved data depends on them). ExportedVocabularyTests checks the same enums against the JSON files.
- `WithEngineTests.swift` · 88 — An engine tried through `withEngine` before the app uses it.

## Tests — SarfQuiz

`ios/Packages/SarfQuiz/Tests/`

**SarfQuizTests/**

- `AnswerPartlyFoundRowTests.swift` · 299 — The right chips of a missed row with nothing picked wrong, on real cards through the real conjugation service: each with a cell that spells the card's word, and what is read beside it.
- `AnswerStorageTests.swift` · 132 — How an answer is saved, one sample per response mode, with its question embedded whole.
- `AnswerVerdictsTests.swift` · 122 — An answer's verdicts: one per parse row, filed under its axis, or one for the whole question, filed under its category.
- `AnswerWrongPickWordsTests.swift` · 333 — What a missed row's wrong pick makes of the card's word, on real cards through the real conjugation service: a word, a made-up word in an unlisted form, or no word and why.
- `BundledCorpus.swift` · 35 — The roots hash SarfCore's bundled golden-corpus.json carries, for a parity test to tell a stale dump from a wrong answer.
- `ChartCellSummaryTests.swift` · 22 — A pool's chart cells, summed up: how many, and every value each fact takes.
- `ChoiceRuleTests.swift` · 50 — The four choice kinds' rules: one pick each, and how many wrong options, as the JS builders count them.
- `ConfusionTests.swift` · 93 — An answer's wrong verdicts as the tips read them: one per wrong parse row in card order, or the whole question's.
- `ConjugationServiceCellsSpellingTests.swift` · 52 — The cells of a verb's charts that spell one word, through a plain import, as the app would ask for them.
- `ConjugationServiceDerivedNounsTests.swift` · 63 — The derived nouns a verb makes: in type order, each one the service's, none it doesn't have.
- `CountedSetupTests.swift` · 293 — A count as the counter will hand it out: its pool, what it asks, how many, the plan it counted, and whether it gives nothing.
- `CoverPublicAccessTests.swift` · 44 — What the app makes, reads and calls of the quiz cover, through a plain import: one made internal, or renamed, stops this building.
- `DerivedFormQuestionTests.swift` · 224 — Which form it is from: a derived noun on the card, and forms that would write a different noun to choose from.
- `DerivedKindQuestionTests.swift` · 177 — Which derivative it is: a derived noun on the card, and the three noun types to choose from.
- `DerivedNounSummaryTests.swift` · 18 — A pool's derived nouns, summed up: how many, which kinds, and which forms they come from.
- `DerivedNounTests.swift` · 17 — A derived noun: which noun it is, and the word.
- `DerivedNounTypesTests.swift` · 168 — Choosing which kinds of derived noun a quiz asks about: what the pool counts, what the three builders ask, and what stays any kind.
- `DerivedPickQuestionTests.swift` · 215 — Pick the derivative: the verb and the noun wanted on the card, the noun among up to three near misses.
- `DerivedQuestionFromSomeVerbTests.swift` · 91 — The derived-noun questions' shared draw: verbs from the pool, up to 60, until one carries the question.
- `DerivedQuestionParityTests.swift` · 340 — The three derived-noun questions about every verb of two standard plans, and where they give up, are the JS's (Fixtures/derived-questions.json), handed the JS's random numbers.
- `DerivedQuestionPartsTests.swift` · 88 — What the derived-noun questions say alike about their noun: its word spec, its verb's gloss and name, its English.
- `DerivedQuestionSamples.swift` · 124 — The pools, verbs and questions the derived-noun builders' tests ask about.
- `DerivedQuestionSmokeTests.swift` · 122 — The derived-noun questions' assertions from web-prototype/test/smoke.mjs, ported as they are.
- `DoerQuestionStylePublicAccessTests.swift` · 35 — What the app names of the doer style, through a plain import: a call made internal, or a label renamed, stops this building.
- `DrawRequirementTests.swift` · 103 — What a parse row needs of the drawn word: the other voice exists, and another slot is spelt differently.
- `DrawnWordTests.swift` · 44 — A drawn word: its chart cell, the word the engine wrote, and the same cell as keys.
- `DrillPresetNoWordTwiceTests.swift` · 51 — A Home drill never shows a word twice, even from a pool of one verb whose cells share spellings.
- `DrillPresetPlanParityTests.swift` · 155 — Each Home drill's plan against the JS's (Fixtures/drill-plans.json), for four lists of playable types, and the words its pool holds.
- `DrillPresetPlanSmokeTests.swift` · 130 — The drills' assertions from web-prototype/test/smoke.mjs, ported as they are: each drill drawn as Home draws it.
- `DrillPresetPlanTests.swift` · 158 — Each Home drill's plan, and each drill started as Home starts it: its pool walked, drawn by the run's drawing start.
- `DumpedPlan.swift` · 30 — One plan in a JS dump under the Fixtures folder, under the JS's own names, and the QuizPlan it stands for.
- `EnglishAgreementTests.swift` · 34 — How English agrees a verb with each of the fourteen pronouns, typed out.
- `EnglishVerbTests.swift` · 89 — How a form's gloss and English parts become the pieces a reading is built from.
- `FeedbackExpectation.swift` · 17 — One check for every part of a question's feedback besides its readings.
- `FeedbackFactSamples.swift` · 55 — The facts the feedback tests expect, written out in letters, not read from the glossary.
- `FeedbackFactTests.swift` · 85 — What a fact is made of: its kinds' saved names, its absent halves, and each maker's words from the glossary.
- `FeedbackSentence.swift` · 50 — The old one-paragraph wording of a question's feedback, rebuilt from its facts, so the dumped cards can still be compared.
- `Fixture.swift` · 21 — Reads the JS dumps in Fixtures/, for the tests that check SarfQuiz against them.
- `FixtureTests.swift` · 24 — The Fixtures folder reaches the test bundle, and asking for a file that is not there fails the test.
- `FromMeaningQuestionParityTests.swift` · 226 — The match-the-meaning question is the JS's (Fixtures/from-meaning-questions.json), handed the JS's random numbers.
- `FromMeaningQuestionPropertyTests.swift` · 165 — What holds for every match-the-meaning question, over many seeded draws from many plans.
- `FromMeaningQuestionSmokeTests.swift` · 167 — The match-the-meaning assertions from web-prototype/test/smoke.mjs, ported as they are.
- `FromMeaningQuestionTests.swift` · 284 — The match-the-meaning maker on words chosen here: its prompt, its options, its sentence, and when it makes none.
- `GradingSmokeTests.swift` · 157 — smoke.mjs's grading assertions, ported with their own words: strict typed grading, and a parse card judged row by row.
- `GradingStopTests.swift` · 128 — grade() stops the app on a submission the screen can't send: one exit test per stop.
- `GradingTests.swift` · 256 — grade() on picks: one pick takes any right option, many picks exactly the right set, for a choice and a parse row alike; picks are saved in the order shown.
- `GradingTypedTests.swift` · 143 — grade() on a typed word: surrounding space and Unicode form don't count, every letter and ḥaraka does, and divergeAt says where.
- `ImportedLexiconSweepTests.swift` · 122 — Every verb of the imported lexicon (lexicon.json) through every question builder, so a verb that would stop a quiz stops this test instead.
- `IntroductionExampleTests.swift` · 72 — The welcome screen's word: the conjugation service makes يَكْتُبُونَ from it, and a real parse card of that word gets the example's word pair for the example's pick on the Iʿrāb row.
- `IsmZarfAndIsmAlaQuizTests.swift` · 80 — Ism ẓarf and ism āla in a quiz: which verbs are drawn, what is offered beside them, and their English.
- `JudgementCategoryTests.swift` · 23 — Which kind of question each judgement category's verdict comes from.
- `LiveRulePoolTests.swift` · 116 — A live rule over a pool: always live, or live while its own fact takes two values; asked of the wrong pool, it stops.
- `MeaningParityTests.swift` · 140 — Every English reading the JS gives (Fixtures/meanings.json) is the one MeaningService gives, for every word there is.
- `MeaningServiceTests.swift` · 182 — The English readings and the governing particles, with smoke.mjs's meaning cases ported as they are.
- `NotAskedKindTests.swift` · 125 — What a count says each kind it does not ask always is: one value with the words it holds for, or no answer when no word has the fact; and the retired rules left exactly as relevance gives them.
- `OptionKeyTests.swift` · 64 — How an option key is saved: one field named after its case, for each of the seven.
- `ParseAxisLiveParityTests.swift` · 113 — The parse rows live and retired in each standard plan, with each one's reason, are the JS's (Fixtures/plan-pools.json).
- `ParseAxisRuleOtherMoodRowTests.swift` · 158 — The parse rows and readings of a defective present spelt alike in two moods' charts: the same whichever it was drawn from.
- `ParseAxisRuleRowPropertyTests.swift` · 209 — What holds for every parse row of every drawn word: a right chip, chips of its own kind, and the right readings.
- `ParseAxisRuleRowTests.swift` · 399 — Each parse row asked of one word, typed out: its chips in order and which are right.
- `ParseAxisRuleTests.swift` · 48 — The five parse rows as rules, typed out: their order, how each is picked, when each is live, and what each needs of the draw.
- `ParseAxisRuleTwoTenseRowTests.swift` · 149 — The Voice and Iʿrāb rows of a word spelt alike in two tenses: they name every reading's value, as the doer row does.
- `ParseAxisSmokeTests.swift` · 100 — The parse rows' assertions from web-prototype/test/smoke.mjs, ported as they are: the voice and iʿrāb rows.
- `ParseQuestionParityTests.swift` · 220 — The parse card Swift makes for each word the JS drew (Fixtures/parse-questions.json) is the JS's card.
- `ParseQuestionPropertyTests.swift` · 322 — What holds for every parse card the entry draws: every live row, a right chip on each, the doer's spelling, every reading.
- `ParseQuestionSmokeTests.swift` · 203 — The parse card's assertions from web-prototype/test/smoke.mjs, ported as they are: what every built card carries.
- `ParseQuestionTests.swift` · 314 — The parse card for chosen words, typed out: its prompt, rows and feedback; and what its entry draws.
- `ParseReadingsTests.swift` · 321 — The readings a parse card's sheet lists, for chosen words: every reading the card grades right, the drawn cell's first.
- `ParseRows.swift` · 42 — What the grading tests read off a parse card: its rows, its answer's row judgements, and the picks that get every row right.
- `ParseRowsForEqualSpellingsTests.swift` · 47 — A parse card's right answers depend on the letters shown, not on which mood's chart the word was drawn from.
- `PickedWordPairTests.swift` · 46 — Which letters of two words differ: every letter, with its ḥarakāt, outside the longest run the two share in order.
- `PlanDraftAppliesTests.swift` · 71 — Which chart rows can apply to a Practice draft: voice while a tense other than the amr is ticked, iʿrāb with the muḍāriʿ, the chart scope for every type but Derived nouns.
- `PlanDraftParityTests.swift` · 133 — The Swift draft against the JS one (Fixtures/draft-plans.json): the plan on first open, and after each chip of the Practice screen is tapped once.
- `PlanDraftTests.swift` · 204 — The Practice draft: where it starts, what each control changes, and the plan it makes.
- `PlanRestoreTests.swift` · 147 — A saved plan coming back: what is kept, what is left out and reported, and what can't be read at all.
- `PoolParityTests.swift` · 117 — The pool the walk makes for each standard plan is the JS's (Fixtures/plan-pools.json): as many verbs, as many words, and every value they take.
- `ProduceQuestionParityTests.swift` · 133 — The write-the-word question the maker asks about each word the JS drew is the JS's (Fixtures/produce-questions.json).
- `ProduceQuestionSmokeTests.swift` · 109 — The write-the-word assertions from web-prototype/test/smoke.mjs, ported as they are, asked of the questions the stream deals.
- `ProduceQuestionStopTests.swift` · 43 — Write the word stops the app on a word no draw can give: one from a form its root isn't used in, or of a verb with no citation.
- `ProduceQuestionTests.swift` · 201 — The write-the-word builder: three questions typed out, the entry's draw, and what every question it makes holds.
- `PronounCardCalls+Internal.swift` · 38 — The internal calls the tests make without naming a doer style: each asks the doer by pronoun.
- `PronounCardCalls.swift` · 61 — The public calls the tests make without naming a doer style: each asks the doer by pronoun.
- `QuestionCountPoolTests.swift` · 84 — A pool's question count: words for a parse session, words × live kinds otherwise, and zero when nothing is live.
- `QuestionCountTests.swift` · 14 — How many questions a pool can give, and the unit the setup bar names.
- `QuestionDispatchTests.swift` · 130 — Dispatch asks the parse builder with every live row, or one live kind's own builder, and decides nothing itself.
- `QuestionHintExampleTests.swift` · 63 — The two words a typed question's hint shows: which pair a question gets, and that it is never the answer.
- `QuestionRuleTests.swift` · 63 — The kinds of question outside the parse card as rules, typed out: one per kind, and when each is live.
- `QuestionSamples.swift` · 269 — Five sample questions, one per prompt kind and covering every response mode, with the JSON each is saved as.
- `QuestionSourceTests.swift` · 29 — The three ways a run gets its questions, each keeping what it was made with.
- `QuestionStorageTests.swift` · 104 — How a question is saved, one sample per prompt kind, typed out key by key.
- `QuestionStreamNextTests.swift` · 148 — A stream's next question: none of the last 30 again, dry after 250 failures, and a parse row dropped only where no word fits.
- `QuestionStreamSmokeTests.swift` · 36 — The stream checks from web-prototype/test/smoke.mjs, ported as they are: a set length is drawn whole, an endless stream keeps going, and every card is complete.
- `QuestionStreamTests.swift` · 29 — What a stream remembers between questions, by name, and its two numbers, from quiz-run.js.
- `QuestionVocabularyTests.swift` · 90 — The saved ids of the question vocabulary, typed out, and how they map onto each other.
- `QuizCoverFlowTests.swift` · 195 — The quiz cover from Start to Done: each intent ends the run, moves the page or closes the cover, and each run's recorder hears it.
- `QuizCoverPageTests.swift` · 31 — Each page of the quiz cover keeps the run it shows, and says which screen it is.
- `QuizCoverSamples.swift` · 88 — What the quiz cover's tests share: two runs made by hand, a starter whose runs keep nothing, and a cover on each page.
- `QuizCoverStopTests.swift` · 77 — The quiz cover stops the app on an intent it can't do: one for the other page, a finish with a question left, a drill of no misses.
- `QuizCoverTests.swift` · 78 — A new quiz cover shows the questions of the run it was given, keeps its starter, and is one showing, told apart by itself.
- `QuizPlanTests.swift` · 162 — A plan's charts, and how a plan is saved.
- `QuizRunAnsweringTests.swift` · 212 — Picking, typing, checking, going on and ending: each intent changes what it should, and history hears each answer at once.
- `QuizRunObservationTests.swift` · 36 — A view that read the run is told when an intent changes what it read: every field an intent changes is observed.
- `QuizRunSamples.swift` · 112 — What the quiz run's tests share: two plans, a pool, a run made by hand, a clock, two answers, and the right picks.
- `QuizRunStartTests.swift` · 220 — The two starts: a set length drawn at once, endless one at a time, given questions as they were, and the session opened.
- `QuizRunStarterStartTests.swift` · 76 — The run starter's two starts: each hands its run a new recorder, the random source and the clock, and a pool that gives nothing starts nothing.
- `QuizRunStarterTests.swift` · 41 — A run starter keeps the three things every run is handed (how to make its recorder, the random source, the clock), and has two starts.
- `QuizRunStopTests.swift` · 312 — A mistake in the code that drives a run stops the app, each with its own message; none of the stops is an assertion.
- `QuizRunTests.swift` · 192 — A run made by hand keeps every field it was made with, and what the screens read is read off them.
- `QuizScoreTests.swift` · 20 — A run's score: words right out of words answered, and the ones wrong read off them.
- `QuizTermsTests.swift` · 184 — The words the quiz gives its own ids, typed out from the spec (03-practice.md, questions.md, 02-quiz.md).
- `QuizTypeChartsTests.swift` · 26 — Which quiz types ask about words that sit in conjugation charts: every type but Derived nouns.
- `QuizTypeTests.swift` · 18 — The four quiz types' ids are saved in every answer, so each is typed out here.
- `RandomSourceTests.swift` · 29 — What every random source must be: a generator the standard shuffles take, and safe to hand to another thread.
- `RecentQuestionTests.swift` · 87 — What makes two questions the same for the stream: the same kind showing the same word.
- `RecorderKeepingALog.swift` · 43 — A recorder for tests that keeps a line for each thing a run tells it, and what it was told.
- `RelevanceDecideTests.swift` · 252 — Relevance decided from a pool: which parse rows or kinds are live, which retire and why, and what stops it.
- `RelevanceParityTests.swift` · 148 — Relevance and the count are the JS's (Fixtures/plan-pools.json): every rule of both registries, and each standard plan's verdicts.
- `RelevanceSmokeTests.swift` · 136 — Relevance's and the count's assertions from web-prototype/test/smoke.mjs, ported as they are.
- `RelevanceTests.swift` · 79 — What a pool is worth asking, as the setup bar reads it: the same shape for a parse card and for the other kinds.
- `ReplayedRandomNumbers.swift` · 38 — A random source for tests that hands out recorded numbers, in order, each read as the prototype read it.
- `RequireSendable.swift` · 10 — A check that compiles only for a Sendable type, so a type that stops being one stops the tests building.
- `RootAndFormFactsTests.swift` · 29 — What every question says about its word's verb: the root, then the form.
- `RulesStopsTests.swift` · 37 — A stop in Sources/SarfQuiz/Rules is a preconditionFailure or a fatalError, never an assertion, which a release build drops.
- `RunConcurrencyTests.swift` · 41 — Where the run's types may live: the run is observed on the main actor, so is every recorder, and the rest can go to another thread.
- `RunPools.swift` · 110 — The pools the run's drawing tests draw from: plans walked over the bundled lexicon, and three pools made by hand.
- `RunPublicAccessTests.swift` · 47 — What the app reads and makes of a run, through a plain import: a read or an init made internal stops this building.
- `SavedJSON.swift` · 32 — How the storage tests write and read a saved value: sorted keys and readable dates, so the same value is always the same text.
- `SeededRandomSourceTests.swift` · 41 — The seeded source: SplitMix64's own numbers, the same for the same seed, different for another.
- `SendableTests.swift` · 39 — Every pool and rule value is safe to hand to another thread: the pool and relevance are made off the main one.
- `SessionKindTests.swift` · 70 — The saved names of what starts a session, and of Home's three drills, typed out.
- `SessionRecorderTests.swift` · 26 — What a run can tell a recorder, by name, and the recorder that keeps none of it.
- `SetupCounterCountTests.swift` · 132 — A counter's counts: each standard plan's is the JS's, a recount gives what a count gives, and a recount replaced before it starts gives nothing.
- `SetupCounterDoerStyleTests.swift` · 101 — A count reads the card as the doer question choice resolves for its pool, and keeps the choice it was made for.
- `SetupCounterSmokeTests.swift` · 72 — The Practice count's assertions from web-prototype/test/smoke.mjs, ported as they are, through the counter.
- `SetupCounterTests.swift` · 38 — A counter keeps the lexicon and the service it walks with, and can be handed to another task.
- `ShuffledFromTheEndTests.swift` · 37 — The shuffle the derived-noun builders use: from the last position down, its order fixed by its numbers.
- `SingleCorrectTests.swift` · 108 — singleCorrect: one right option among wrong ones, each offered once in a shuffled order, answered with one tap.
- `SplitDoerCardTests.swift` · 112 — A whole card with the doer split: the slots its rows mark right, its readings, and the sheet's sentence.
- `SplitDoerGradingTests.swift` · 100 — Grading a card that asks the doer's gender, person and number: each row on its own, against every reading.
- `SplitDoerRelevanceTests.swift` · 143 — Which rows a pool asks when the doer is asked by gender, person and number: each live while the pool's slots vary in it.
- `SplitDoerRowTests.swift` · 134 — The Gender, Person and Number rows asked of one word: the pool's values in case order, each reading's right.
- `SplitDoerRunTests.swift` · 111 — A session that asks the doer by gender, person and number: every card of it, endless or not, and its replays.
- `SplitDoerSamples.swift` · 89 — The words and pools the tests of a card asking the doer's gender, person and number draw on.
- `SplitDoerStorageTests.swift` · 80 — How the three rows' ids and chips are saved, and that an answer saved with a doer row still reads back.
- `StandardError.swift` · 19 — What a process an exit test stopped wrote to standard error, as text.
- `SteppingRandomSource.swift` · 17 — A random source for tests that steps through a fixed sequence, so every run gets the same numbers.
- `SubmissionBlankTests.swift` · 15 — A question comes on screen with nothing picked or typed, in its own response mode.
- `SubmissionTests.swift` · 27 — What the quiz run hands grade(): the picks as sets, so the order of taps is not part of them.
- `SystemRandomNumberGeneratorTests.swift` · 24 — The app's random source: the system's generator is one, and the standard shuffles take it.
- `TermsTests.swift` · 205 — The names the screens label things with. Each is typed out here from the design, the spec or glossary.js, so a changed word shows.
- `WeakSpotDrillPlanTests.swift` · 97 — A weak spot's plan: ten questions of its category's quiz type from its form, wide open, and Form beside the forms played.
- `WeakSpotDrillTests.swift` · 227 — Every weak spot over the bundled lexicon: a drill whose words are of its form and ask its category, or the reason why not.
- `WebPrototypeNouns.swift` · 38 — The derived nouns the web prototype has, for the tests that compare with what it wrote out.
- `WordPoolDrawTests.swift` · 154 — The draw: a real cell of the pool, meeting every requirement it was asked for, the same for the same seed.
- `WordPoolTests.swift` · 84 — A pool as the walk will hand it out: its plan, its verbs, what it holds, its service and how many words.
- `WordPoolWalkTests.swift` · 152 — The walk: which verbs a plan admits, how many real words they make, and which values those words take.
- `WordSpecTests.swift` · 146 — A word's identity, made from real roots, read one fact at a time, and saved and read back.

## Tests — SarfTips

`ios/Packages/SarfTips/Tests/`

**SarfTipsTests/**

- `BookWithNamedGaps.swift` · 57 — The shipped book with a name in each box that says not written, so a test can tell which of them a mistake reached.
- `DerivedFormTipsTests.swift` · 53 — The Which form it is from row's tips on real questions: a wrong form on each kind of noun, read through the public lookup.
- `DerivedKindTipsTests.swift` · 75 — The Which derivative it is row's tips on real questions: each kind of mix-up, read through the public lookup.
- `DerivedPickTipsTests.swift` · 32 — The Pick the derivative row's tips on real questions: another form's noun and another noun of the verb, read through the public lookup.
- `DoerTipCards.swift` · 75 — Parse cards asking the doer one way or the other, built as the maker builds them, for the doer-side tip tests.
- `DoerTipsTests.swift` · 150 — The doer row's tips on real words, read through the public lookup.
- `FormTipsTests.swift` · 218 — The Form row's tips on real words: one test for each kind of mistake, read through the public lookup.
- `FromMeaningTipsTests.swift` · 90 — The Pick the verb from its meaning row's tips on real questions: each way the word picked can differ, read through the public lookup.
- `GenderTipsTests.swift` · 62 — The Gender row's tips on real words, read through the public lookup.
- `IrabTipsTests.swift` · 217 — The Iʿrāb row's tips on real words: one test for each kind of mistake, read through the public lookup.
- `NumberTipsTests.swift` · 43 — The Number row's tips on real words, read through the public lookup.
- `ParseRows.swift` · 26 — What the tip tests read off a parse card: its rows, and the picks that get every row right.
- `PersonTipsTests.swift` · 35 — The Person row's tips on real words, read through the public lookup.
- `ProduceTipsTests.swift` · 90 — The Write the word row's tips on real questions: a word typed wrong at the end, in its vowels and in its letters, read through the public lookup.
- `PronounTipsTests.swift` · 93 — The pronoun matrix's tips where the kind of verb changes what happens to the word, on real words.
- `RealMistakes.swift` · 300 — Every mistake a real word's question can be answered with, for the checks that walk the tip book.
- `ShippedBookFile.swift` · 11 — The shipped book's files as they are in the package, for tests that read a changed copy of the book.
- `TenseTipsTests.swift` · 144 — The Tense row's tips on real words: one test for each kind of mistake, read through the public lookup.
- `Tip+Named.swift` · 13 — A tip of the shipped book by its id, for tests that expect one.
- `TipBookCheckTests.swift` · 147 — The check every book passes before a tip is read from it: the shipped book passes, and each mistake is named.
- `TipCards.swift` · 59 — Parse cards for the tip lookup's tests, built as the maker builds them, and answers to them.
- `TipExampleWordTests.swift` · 70 — The words in the tips' examples are words the app would write itself.
- `TipLookupTests.swift` · 66 — The lookup from an answer to its tips: one for each missed row that has one, in card order.
- `TipMistakeTests.swift` · 123 — The mistake reading: what was picked against what was right, and the word tests a tip table asks.
- `TipQuestions.swift` · 79 — The real questions the one-row cards' tip tests answer wrongly, and the tip a wrong answer gets.
- `TipWalkTests.swift` · 39 — Every mistake on every word of the shipped lexicons looked up in the book: no hole, no word where the book says none lands, and no gap that isn't one.
- `VoiceTipsTests.swift` · 140 — The Voice row's tips on the settled words: each missed either way round, read through the public lookup.

## Tests — Awzan

`ios/AwzanTests/`

**(top level)**

- `AnswerBenchTests.swift` · 15 — The answer components' gallery pages: the names scripts pass to show each one alone.
- `AnswerCrossFadeTests.swift` · 24 — The answer's cross-fade: 120ms for an answer, nothing under reduced motion or for a chip that is choosing.
- `AnswerDiffTests.swift` · 114 — The typed-answer diff: which clusters are marked on each line, the tint behind them, and each line's label in its mark's colour.
- `AnswerOptionButtonTests.swift` · 193 — What an answer option decides and prints: a button only until graded, its particle red only once graded, its fill, lift, mark, box, strike and word, its lone Arabic on the right, its 60pt.
- `AnswerPickingTests.swift` · 38 — Whether an answer shows a tick box, and what VoiceOver calls it, on a one-pick or a many-pick set.
- `AnswerSheetBenchTests.swift` · 23 — The answer sheet's gallery pages: the names scripts pass to show each one alone.
- `AnswerSheetDragTrackerTests.swift` · 154 — What a drag on the answer sheet moves, played sample by sample: the sheet, the details, and the hand-over between them.
- `AnswerSheetFactsLayoutTests.swift` · 147 — The answer sheet's account of the word as drawn: the word beside its root and verb, the grid's columns and how it wraps, and the notes.
- `AnswerSheetHeadTests.swift` · 104 — The answer sheet's head: Full table beside the verdict, and under it at the accessibility text sizes, whole; and a tall sheet short of room keeping Continue in it there.
- `AnswerSheetTests.swift` · 317 — The answer sheet: the readings line History still reads, the note's semibold names, the tips with their row names and one lightbulb, the verdict's mark and colour, Full table, the diff slot, its two heights and its pull bar.
- `AnswerSheetWindowTests.swift` · 83 — The answer sheet's window: how tall it stands at each openness, and that its height never follows the height it is offered.
- `AnswerStateTests.swift` · 136 — The six answer states: which one an answer is in, and the look of each on an option and on a chip. The expected looks are bundle.css's option and chip states.
- `AnswerStateVerdictTextTests.swift` · 18 — How an answer's verdict word is printed: `· missed` after a label, `missed` alone.
- `AppModelDeleteHistoryStatsTests.swift` · 54 — Delete my history leaves nothing on Stats: no mistake card, no figures, and no stale Stats page on Home.
- `AppModelHistoryStoreTests.swift` · 99 — The app model's store of saved history: one store, kept on the device in `Application Support/default.store` and saved to, of history's first schema, the store its history service saves into, and a store that can't be opened stopping the startup.
- `AppModelHomeTests.swift` · 99 — Home as the app makes it: a fresh app starts on Sound verbs with two rows, a drill started from Home goes up on the cover as that drill and then puts the switch on it, and each row lands where it says.
- `AppModelMoreTests.swift` · 57 — How the app makes the More tab's models: from its own settings and its own history, so what More saves or deletes is what the rest of the app reads. Nothing here draws anything.
- `AppModelOpenQuizTests.swift` · 79 — A tab opens a quiz through the app model: a pool that gives nothing puts nothing up, and a run that does goes up on the cover, saving each answer to history.
- `AppModelPracticeStartTests.swift` · 49 — Practice's Start through the app model's openQuiz, as the screen calls it: the cover goes up on a run saved as custom, or endless for the ∞ length.
- `AppModelPracticeTests.swift` · 104 — How the app makes the Practice tab's model: the first-open draft at the settings' length, the app's playable types, and the counter's recount.
- `AppModelQuizTests.swift` · 55 — The app model holds the quiz cover on screen, at launch there is none, other files set it, a change to it is seen, and a tab opens one with a pool and a kind.
- `AppModelTests.swift` · 152 — The app's shared model: the verbs it loads, which types are playable, and the tabs. Nothing here draws anything.
- `AppModelWeakSpotDrillTests.swift` · 162 — A weak spot's drill as the app opens it: saved as a weak spot drill, the doer asked as its spot needs, and the stats model's drill reaching the cover.
- `AppRootLaunchGuidesTests.swift` · 47 — AWZAN_TAB or AWZAN_QUIZ holds the guides back for a screenshot, unless AWZAN_GUIDES=show; a normal launch shows them.
- `AppRootLaunchQuizTests.swift` · 41 — AWZAN_QUIZ opens a quiz of the quiz type it names over the first-open verbs; without it, no quiz is up.
- `AppRootLaunchTabTests.swift` · 53 — The names AWZAN_TAB accepts, and the tab each opens. Nothing here draws anything.
- `AxisGroupTests.swift` · 100 — What an axis group draws: an `under` group sits 22pt in, behind a 2pt rule in `line` 8pt from the edge; a graded row's mark.
- `BreakdownTimingTests.swift` · 90 — How long the stats queries take on a long history: 20,000 verdict rows in a store on disk. Runs only when asked for.
- `ChartScopeTests.swift` · 169 — What the chart scope draws: Tense, Iʿrāb, then Voice, always, as chip groups on one left edge, each with its sentence; a row that cannot apply has its chips disabled in place with their choice shown and its reason in the sentence's place.
- `ChartWordingTests.swift` · 56 — A chart named in words: the Full table peek's label, and Tables' line reading the same.
- `ChipGroupTests.swift` · 71 — What a chip group draws: its label in ink, its sentence in muted ink under it, then its chips 12pt under that, then its line 12pt under them, or no line; and a stack of groups 20pt apart.
- `ChipRoleTests.swift` · 124 — The chip's two roles: choosing keeps the look Tables' chips have always had; answering takes the six answer states on the chip surface, with a tick box on a many row.
- `ChipTests.swift` · 100 — What a chip draws: 40pt high in every role, a tick box on a many row before grading, its verdict after the label once graded and in the mark's colour, a wrong pick's strike, and a chip the set lacks dimmed.
- `CompareComponentsBenchTests.swift` · 30 — The comparison gallery's pages: the ids a screenshot asks for, and that each Night page repeats a Paper one.
- `ComparedWordTests.swift` · 47 — A compared word: its text and how its clusters are cut into marked and plain runs.
- `ComparisonBarTests.swift` · 69 — The comparison bar: which preset chips are on or greyed out, the picked look of the tick, and what a tap on the tick does.
- `ComparisonRowTests.swift` · 54 — A comparison row: when it is drawn as a difference, and what VoiceOver reads for it.
- `ComparisonTableTests.swift` · 145 — What the comparison table draws: the tint of a differing row, which clusters carry the sign colour, one line for every word, and the absent words.
- `ConfusionPairsTests.swift` · 174 — The confusion pairs: wrong verdicts read from the saved answers, counted as what was picked against what was wanted.
- `DayStreakTests.swift` · 159 — The day streak: local days in a row with an answer, counted back from today, by the reader's calendar.
- `DesignSystemGalleryTests.swift` · 63 — The design-system gallery's pages: the names AWZAN_GALLERY accepts, and what each page shows. Nothing here draws anything.
- `DisclosureCardTests.swift` · 122 — What the disclosure card draws: closed, its title, its line and its answer as pills, top to bottom, with a chevron at the right; open, its title over a hairline and its controls, ringed in the selection's line; and what a screen reader hears and how it moves.
- `DoerAccuracyBySlotTests.swift` · 44 — The pronoun chart's counts: every row that asks who the doer is, under the pronoun the word really had.
- `DoerQuestionStyleSettingTests.swift` · 105 — The setting that asks the doer by gender, person and number: its stored names, its row on More, and the quiz it opens.
- `DoerRowNameTests.swift` · 111 — The word on the doer's row, Pronoun or Subject: its developer setting, and that the word reaches the quiz card, the answer sheet, the Explain card, the dropped-row line and Results.
- `DrillCardTests.swift` · 84 — What a drill card draws: every text it is given, top to bottom in order, the switch between the drills, a filled Start that a reason disables, and the reason under it.
- `FloatingStartRowTests.swift` · 76 — What the floating row draws: the length capsule with tap-target segments, a gold 52pt Start to its right filling the row, and, while Start can't run, Start off and the reason on a line above the row.
- `FullTableCards.swift` · 81 — Questions about a word of any verb, its rows' right chips given by hand, for the tests of the Full table's chart and note.
- `FullTableChartTests.swift` · 71 — Which chart the Full table opens on: the word's own, but marfūʿ for a هُنَّ or أَنْتُنَّ present.
- `FullTableNoteTests.swift` · 150 — The note over the Full table's grid: which words have one, and what it names.
- `FullTablePeekBenchTests.swift` · 17 — The table peek's gallery pages: the names scripts pass to show each one alone.
- `FullTablePeekTests.swift` · 27 — The table peek: its heading, the citation then which chart, and the dimmed quiz that goes back when tapped.
- `FullTableSettingsTests.swift` · 172 — The Full table settings and the sections: stored names, starting values, options, each setting's section, and the grid labelling they make.
- `GuidesSeenStoreInMemory.swift` · 14 — A store for the guides' seen facts that keeps them in memory only, for the tests.
- `GuidesSeenTests.swift` · 86 — The guides' seen facts: nothing seen on a fresh install, each fact kept under its pinned name, read back after a relaunch, and forgotten by the debug row.
- `HandBuiltAnswer.swift` · 28 — One answer of a hand-built history: when it was given, and the verdict of each of its rows.
- `HandBuiltHistory.swift` · 100 — A saved history built by hand in an in-memory store, through the records' own inits, so a stat reads exactly the rows a test names.
- `HandBuiltRow.swift` · 28 — One saved answer of a hand-built history with a single row, of any word and quiz type.
- `HeldRecount.swift` · 103 — A recount a test lets through plan by plan, so it chooses which count lands first, and guards that stop a lost recount or a Start left waiting from hanging a test.
- `HistoryContainer.swift` · 65 — An empty saved history in memory, and the words its tests file verdicts under.
- `HistoryListModelTests.swift` · 159 — The History list: saved sessions newest first under their local days, a page at a time, each titled by what started it and scored in questions.
- `HistoryQuestionModelTests.swift` · 187 — A saved question shown exactly as offered: every chip or option in its saved order, what was picked and what was right, the sheet's words, and the cells Full table outlines.
- `HistoryRecorderTests.swift` · 266 — The history recorder hooked to a quiz run: each answer saved as it is given, a session with none never saved, the two replays saved as theirs, and a failed save that leaves the run going on.
- `HistoryRig.swift` · 97 — The History screens' models over a recorded history in memory, with a calendar, a clock and a quiz door a test controls.
- `HistoryRoundTripTests.swift` · 65 — What the writer saves is what the stats count: Home, Results and More after one card, and again after Delete my history.
- `HistorySchemaTests.swift` · 112 — The saved history's stored names: its version, its entities, every column and every link, typed out.
- `HistoryServiceTests.swift` · 272 — The history writer in an in-memory store: a session is saved with its first answer, each answer at once with a row per verdict, and Delete my history removes everything.
- `HistorySessionModelTests.swift` · 313 — A saved session's screen: its header, every question in its place a page at a time, and Same setup again with why it can't start.
- `HistorySmokeTests.swift` · 79 — The History screens over a seeded store: every session the debug seeder writes opens, and every one of its answers shows, as a list row and as its own screen.
- `HistoryStoreTests.swift` · 111 — The three saved records in a store: a parse card's five rows share one answer, a raw-value column can be queried, and deleting cascades.
- `HistoryTimingTests.swift` · 89 — How long a long endless session takes to open: 300 parse cards in a store on disk. Runs only when asked for.
- `HistoryWordingTests.swift` · 91 — How History words a session: its title by kind, its score, its day and time, how long it ran, its setup and what the setup lost.
- `HomeModelDrillTests.swift` · 124 — Home's drills over the real lexicon: each Start opens its drill's own pool as that drill, a drill with no word or no question says why and opens nothing, a second tap waits, and a setting that changes the plan walks again.
- `HomeModelTests.swift` · 149 — Home's model over an in-memory store: nothing read before Home is shown, the drill the switch starts on in each case of the last drill, the switch kept across refreshes until a new drill is played, and when the weak spots row shows.
- `HomeQuoteTests.swift` · 34 — The quotations Home shows: the app's bundled quotes.json decodes to every one, each with a known kind.
- `HomeRig.swift` · 68 — Home models over a hand-built history and the real lexicon and service, for the Home model tests.
- `HomeWordingTests.swift` · 37 — Home's own words: Quick practice's title, line and switch, each row's title, why a drill can't start, and a quotation's kind.
- `LastDrillPresetTests.swift` · 73 — Home's last drill: the drill of the latest session a Home drill started, whatever was played since.
- `LexiconWordSpecs.swift` · 26 — The word spec every test makes its words with: a real verb of the bundled lexicon.
- `ListGroupTests.swift` · 50 — What a list group draws: a bordered raised box, with one hairline across between each two rows and none after the last.
- `ListRowTests.swift` · 56 — What a list row draws: at least 64pt high, its subtitle under the title, a faint chevron at its right edge, and for a one-line row an icon tile before the title and no line under it.
- `LocalClock.swift` · 34 — Calendars in named time zones, and the instants their wall clocks show, for the tests that cross a local midnight.
- `MeterWeightTests.swift` · 24 — The meter's two weights: how tall each is, and what fills it.
- `MidadButtonStyleTests.swift` · 101 — The button kinds' sizes and colours: which are full width, how tall each is, which is a link, and each one's label, fill and border, enabled and disabled.
- `MoreDebugModelTests.swift` · 95 — The debug page's model: the developer levers, each changeable, and each verb type's backing and recorded read. Nothing here draws anything.
- `MoreDebugSeedHistoryTests.swift` · 231 — The debug Seed history lever: a batch of real sessions over the last weeks, written through the history service.
- `MoreDebugWordingTests.swift` · 31 — The words the debug page writes: each backing, each recorded read, and the names on the page and on its row.
- `MoreHistoryModelTests.swift` · 160 — More's Delete my history over an in-memory store: the count the row shows, the true count asked before a delete, every session and answer gone after it, and a failed count or delete saying so. Nothing here draws anything.
- `MoreModelTests.swift` · 198 — The More model: which settings rows it lists, what choosing does, the fonts' licences and the version. Nothing here draws anything; each control's taps are checked here instead.
- `MoreStudySectionTests.swift` · 65 — The Study section's segmented controls: what each shows selected, and what a tap on a segment saves. Nothing here draws anything.
- `MoreWordingTests.swift` · 135 — The words and options the More sections write: the labels, a row's segments, the Licences subtitle, the version, and Delete my history's row and question.
- `NumberWordingTests.swift` · 17 — A count and an accuracy as the screens write them: a thousands comma, and whole percent.
- `OverallAccuracyTests.swift` · 46 — All-time accuracy: right rows out of all rows, and none at all before the first answer.
- `PackageLinkTests.swift` · 21 — The packages the app's tests import are linked into the tests as well as the app, so each one is a framework of its own that both load.
- `ParadigmGridHitOutlineTests.swift` · 36 — Where the line round a hit cell runs: on the cell's edges inside the grid, half its weight in from the grid's own edge.
- `ParadigmGridLabelColumnsTests.swift` · 59 — Which label columns each labelling asks of the paradigm grid, on which side, in which order.
- `ParadigmGridLabellingTests.swift` · 231 — What the paradigm grid draws for a labelling: the person labels, the m / f marks, the gender tint and stripe, and the hit over the tint.
- `ParadigmGridLayoutTests.swift` · 93 — The paradigm grid's two layouts: rows, spans, each row's person and gender, where the person changes, and where each cell goes.
- `ParadigmGridPersonLabelTests.swift` · 37 — A person's label on the paradigm grid: the lines each label language draws, and the wording the quiz gives each person and gender.
- `ParadigmGridRowRoomTests.swift` · 20 — How much shorter the paradigm grid is with its rows closed up.
- `ParadigmGridTests.swift` · 311 — What the paradigm grid draws: a cell's fill, its columns, heads, rules and span, a hit outlined in select, never the sign.
- `ParseAxisAsksAboutThePronounTests.swift` · 15 — The parse card's rows that ask about the pronoun, one by one.
- `PillTests.swift` · 28 — The pill's height: 30pt with its Arabic or without, so a row of pills is even; and a pill from its label draws as one from its words.
- `PixelShare.swift` · 64 — How much of a drawn view, or of one part of it, is one colour, for looks whose colour a blended text edge can also make.
- `PlanDraft+Tenses.swift` · 20 — A first-open Practice draft with only the tenses a test names, for the tests of what applies to it.
- `PracticeCardAnswersTests.swift` · 191 — Each Practice card's answer as pills: the kind of question; the verb types, all of them, or none, then the forms with runs shortened, all, or none; the tenses, voices while they apply and moods with the muḍāriʿ, the ticked derived noun kinds; each saying so when nothing is ticked.
- `PracticeCardTests.swift` · 44 — Practice's three cards: their order, which one a tap leaves open, and when the closed cards show their line.
- `PracticeChartScopeSectionTests.swift` · 196 — The charts card's three axes from the draft: labels, the Arabic on every chip, Iʿrāb and Voice's applies rules and the reason each shows in its sentence's place, chips in each axis's order keeping their choice, each tapping its own value; each axis drawn in its place, its chips tapping through to the draft; and the section's height with the muḍāriʿ on and off.
- `PracticeDerivedNounTypeSectionTests.swift` · 34 — The derived noun chips from the draft: one per kind in case order, the glossary's English and Arabic, ticked as the draft has them, each tapping its own kind.
- `PracticeFormSectionTests.swift` · 45 — The form chips: every form the engine conjugates, in form order, numeral and wazn, ticked from the draft, each toggling its own form.
- `PracticeHomeBenchTests.swift` · 15 — The Practice and Home components' gallery pages: the names scripts pass to show each one alone.
- `PracticeModelDoerStyleTests.swift` · 127 — The Practice model counts for the doer question choice the next quiz will use: the first count, a recount, a change caught on appearing, and Start's count.
- `PracticeModelRecountTests.swift` · 263 — The Practice model's recounts: the count shown until a newer one lands, an older one dropped, a cancel, a setting caught, and Start's count.
- `PracticeModelStartTests.swift` · 137 — Start: it waits for the draft's count and plays its pool, as custom or endless; Write the word with no Arabic keyboard opens nothing; a start that draws no question says so until the draft changes; a second tap while one waits does nothing.
- `PracticeModelTests.swift` · 142 — Each Practice control changes the draft as PlanDraft does, then recounts it with the counter, as the app does.
- `PracticeQuizTypeRowTests.swift` · 55 — One row of the question card at rest, chosen and not, and how the choice moves between rows.
- `PracticeQuizTypeSectionTests.swift` · 38 — The question card's rows: four, in the quiz types' order, the draft's one chosen, each choosing its own type.
- `PracticeRig.swift` · 55 — Practice models built on the real lexicon and the bundled corpus, as AppModel makes one, for the Practice tests.
- `PracticeScreenCardsTests.swift` · 78 — The Practice screen's three cards: all three are always drawn and always open; the third holds the chart axes, or the derived noun kinds for a derived noun quiz, and the draft keeps both sets of choices.
- `PracticeSetupAsksSheetTests.swift` · 168 — What the setup pop-up lists, from a real count: the kinds asked in the rules' order, each kind not asked with what it always is or its rule's reason, and the one line and no rows for a setup that gives nothing. It shows no count.
- `PracticeStartRowSectionTests.swift` · 155 — The floating row from a real count: Start ready on a setup that gives a question, off with the line to widen on one that gives none, off with its own line after a Start that drew nothing; the lengths, their reads and taps; the drawn row; and the row's length and Start tapped.
- `PracticeVerbTypeSectionTests.swift` · 75 — The verb-type chips: a chip for each group with a playable type, in the groups' order, picked from the draft, each toggling its own group.
- `PracticeWordingTests.swift` · 117 — Practice's own words: the title and the line under it, the cards' titles and lines, the answers' words and the forms' runs, the group labels and their sentences, the lines that bring a row back, the derived noun card's words, and the lines for a setup or a start that draws nothing.
- `PromptCardTests.swift` · 114 — The prompt card's two sizes, the derived verb's and the root tiles' sizes, and the rule that no letter on it is the sign's red.
- `PromptFactListTests.swift` · 48 — The spec card's list of facts: one row per fact, each at least its size's height, stacked at the largest text.
- `PronounCardRunStarts.swift` · 39 — The runs the app's tests start or make without naming a doer style: each asks the doer by pronoun.
- `QuestionCountsTests.swift` · 63 — Every count shown to the student counts questions, while accuracy counts verdict rows: one parse card and one typed answer.
- `QuizAskHintSectionTests.swift` · 27 — The hint under the prompt card: the sentence alone, or followed by a ticked vowelled word and a crossed bare one.
- `QuizBarTests.swift` · 103 — What the quiz bar draws: the ticks in their fills, left to right, the count, no right or wrong; the endless score; its height.
- `QuizBarTickTests.swift` · 40 — The quiz bar's ticks: done, now and upcoming by place, never right or wrong.
- `QuizComponentsBenchTests.swift` · 26 — The quiz components' gallery pages: the names scripts pass to show each one alone.
- `QuizCopyFullTableFromACardTests.swift` · 46 — The words of the full table opened from an Explain card: the line that says the answer, and the cells' captions.
- `QuizCopyFullTableNoteTests.swift` · 18 — The Full table's note, word for word.
- `QuizCopyTests.swift` · 132 — The Quiz screen's own words: the bar's count, the rows-missed line, the diff's note, a tip's line, and the button and alert words.
- `QuizCopyWhyCardTests.swift` · 78 — The Explain card's own words: its button and heads, the line for each reason a pick makes no word, and the line for each count of right chips found.
- `QuizDerivedRequestPromptTests.swift` · 42 — A pick-the-derivative question's prompt card: the verb, the gloss quoted, and the noun wanted as pills.
- `QuizDerivedWordPromptTests.swift` · 13 — A which-derivative or which-form question's prompt card: the noun as it is, and its gloss quoted.
- `QuizGuideTests.swift` · 176 — When a callout shows and when the guide is over: one step at a time at its own stage, the two checked steps in turn on one question, Next and Skip at every step, Continue passing the question's checked steps, and never again once ended, skipped or held back.
- `QuizGuideWordingTests.swift` · 106 — The callout table: every quiz type has an entry, Break down the word and Write the word have their four steps in order with their targets and words, and the two one-tap types have none.
- `QuizLengthChoicePlanLengthTests.swift` · 23 — Each Settings quiz length, as the plan's length it stands for.
- `QuizMeaningPromptTests.swift` · 17 — A match-the-meaning question's prompt card: the reading quoted, and the root's tiles.
- `QuizModelAnswerAreaTests.swift` · 209 — The Quiz model's answers, word for word: each chip's and option's label, each row's place and note, and every look before and after Check.
- `QuizModelAnswers.swift` · 82 — Answering whatever question a Quiz model has on screen, right or wrong, the way a student taps it.
- `QuizModelBarTests.swift` · 103 — The Quiz model's bar: ticks and a count for a set length, the score for endless, the rows the session dropped, and whether ✕ asks first.
- `QuizModelFieldLetGoTests.swift` · 117 — The answer field's last write, as it lets go of the keyboard after Check, Quit or End quiz: it changes nothing and stops nothing.
- `QuizModelQuestions.swift` · 184 — Questions written out by hand for the Quiz model's tests, so each label, look and sentence can be checked word for word.
- `QuizModelRuns.swift` · 118 — Quiz runs for the Quiz model's tests: seeded runs drawn from the bundled lexicon, runs of given questions, and one that drops Voice.
- `QuizModelSheetFactsTests.swift` · 89 — How a question's feedback is laid out on the answer sheet: the root and verb beside the word, the pronoun's parts under it, the rest in the grid under their row names.
- `QuizModelSheetTests.swift` · 230 — The Quiz model's answer sheet, word for word: the verdict, the rows missed, a typed miss, the tips, the chart and Continue.
- `QuizModelSplitDoerTests.swift` · 131 — The Quiz and Results models on a card that asks the doer's gender, person and number: its rows, its sheet, the Full table's outlined cells, and a miss.
- `QuizModelTests.swift` · 331 — The Quiz model over a seeded question of every kind: what it shows before Check, after a right answer and after a wrong one.
- `QuizModelWhyTests.swift` · 213 — The Quiz model's Explain cards: one per missed parse row with something to say, through the real lexicon and service.
- `QuizPeekModelTests.swift` · 103 — The Full table peek's model: the verb's citation, the chart's label, and every cell of the chart in order, the right ones outlined or a Pronoun card's picks marked.
- `QuizPopUpTests.swift` · 36 — What is open over the quiz, and what is left of it once the table goes back down.
- `QuizPromptSectionTests.swift` · 134 — The prompt section draws, for each prompt kind at each size, the card that kind maps to, from its own view.
- `QuizSpecPromptTests.swift` · 132 — A write-the-word question's prompt card: the root's tiles, the gloss quoted, the label, and the cell wanted as a list of facts.
- `QuizTypeArabicKeyboardTests.swift` · 34 — The Arabic keyboard gate, with the installed keyboards handed in: only Write the word waits for it, and any keyboard whose language starts with ar lets it through.
- `QuizWordPromptTests.swift` · 13 — A parse question's prompt card: the word as it is, and its gloss quoted.
- `QuizWordingTests.swift` · 27 — The words the Quiz sections write that the glossary lacks: a root's letters.
- `QuoteTests.swift` · 131 — What a quote draws: the Arabic, then its translation between curly quotation marks, then the source's kind and the source, centred, with no box.
- `QuotedAsMeaningTests.swift` · 19 — A meaning in curly quotation marks, as every screen quotes one.
- `ReadOnlyHistory.swift` · 39 — A saved history on disk that can be read but never saved to, so every save fails.
- `RecordedHistory.swift` · 69 — A saved history in memory written by the real writer from real answers, with the stats and the history browser that read it.
- `RenderedView.swift` · 92 — A view drawn offscreen, for the few tests that check what a view draws.
- `RenderedViewArea.swift` · 19 — How much of a drawn view is one colour, for finding a filled box or a line of faint text.
- `RenderedViewBounds.swift` · 21 — Where one colour sits in a drawn view, for finding which side a part is on and how far it reaches.
- `RenderedViewDifference.swift` · 28 — Where two drawings of one view differ, for finding where a part is drawn and that it is drawn at all.
- `RenderedViewRuns.swift` · 70 — Unbroken stretches of one colour in a drawn view: the longest, for finding a struck line, and each one along a line, for weighing rules.
- `RenderedViewScan.swift` · 74 — One walk over a drawn view's pixels, which finds how much, where and how long a set of pixels is.
- `RenderedViewSpan.swift` · 17 — Where across a drawn view one colour is found, for finding where a rule or a word sits.
- `RenderedViewSwatch.swift` · 17 — The pixel a colour is drawn as, for checking what one point of a drawn view shows.
- `ReportTests.swift` · 127 — *(no opening comment)*
- `ResultsAnswers.swift` · 250 — Answers built by hand, one for each kind of question, and a finished run made of them, for the Results model's tests.
- `ResultsByQuestionTests.swift` · 62 — Results' By question, from answers built by hand: a parse card counted once in each row, the rows worst first, and the ties.
- `ResultsExplanationTests.swift` · 87 — The pop-up each line of a miss card opens, from answers built by hand: a parse row's is the quiz's Explain card, a choice's and a typed answer's are worded from the miss.
- `ResultsMissCardTests.swift` · 26 — What a typed miss's card draws: the letter where the writing first differs, marked on the right word even when the word typed stops short of it.
- `ResultsMissTests.swift` · 138 — A Results miss, from answers built by hand: the word each kind of question was about, what was said beside what was right, and the chart its pop-up's table opens.
- `ResultsModelTests.swift` · 198 — The Results model over seeded runs played to the end: all right, all wrong, a parse session, a written one, an endless one and one with no answers.
- `ResultsRuns.swift` · 93 — Quiz runs drawn from real pools with a seeded source and played to the end, for the Results model's tests.
- `ResultsSaidTests.swift` · 64 — A miss card's sentences, from answers built by hand: what was given beside what was right, each answer a phrase of its own.
- `ResultsStreakTests.swift` · 49 — Results' day streak: read once from saved history when the model is made, and left out when the read fails.
- `ResultsWordingTests.swift` · 73 — What Results writes that the glossary doesn't: the setup label for every kind of session, the score, the misses heading, the streak line, and each way out's button.
- `RootTileSizeTests.swift` · 12 — Which root tiles cast a shadow: the small ones in a list row lie flat.
- `RunningTextTests.swift` · 117 — Where RunningText finds the Arabic in an English sentence, and that each run it finds is isolated, in the Arabic ink and size.
- `SampleAnswers+SplitDoer.swift` · 74 — The تَنْصُرُ parse card with its doer asked as gender, person and number: seven rows, three of them the split doer.
- `SampleAnswers.swift` · 114 — Answers made by SarfQuiz's own inits, one per way of answering, for the tests that save them through HistoryService.
- `SampleFacts.swift` · 41 — The answer-sheet facts the app's tests build feedback from, written out in letters.
- `SampleWordSources.swift` · 10 — The word sources the app's tests give an answer sheet, with the quiz's names for VoiceOver.
- `SampleWords.swift` · 29 — Words of the bundled lexicon that differ in form, verb type and bāb, for the tests that group saved rows by them.
- `SavedAnswerReadTests.swift` · 83 — A saved answer read back: the Answer it was written from, or, when this version can't decode it, its time, while its rows still count.
- `SavedPlanReplayTests.swift` · 56 — A saved plan replayed against what the app plays: the app says which verb types are playable, and SarfQuiz decides what the replay keeps.
- `SavedSessionTests.swift` · 45 — A saved session: its kind kept as its raw value, its plan kept as the plan's own JSON.
- `SavedVerdictTests.swift` · 76 — A verdict's index row: each fact of the word, the quiz type and the category, saved as its raw value.
- `ScreenTitleTests.swift` · 48 — What a screen title draws: the English in ink, its Arabic after it in muted ink, and its line under it in muted ink.
- `SectionLabelTests.swift` · 24 — What a section label draws at its far end: the verdict mark, in its colour.
- `SegmentedRowSizeTests.swift` · 25 — The segmented row's two sizes: the regular row fills the width; the small one sits beside a label at its own width.
- `SegmentedRowTests.swift` · 39 — What a segmented row draws: the selected segment lifts off its track, and a disabled one is struck through only when asked.
- `SessionCountTests.swift` · 51 — The overview's counts: sessions with an answer, and answers counted as verdict rows.
- `SessionDetailTests.swift` · 91 — One saved session in full: every answer read back in the order given, and its plan read back for Same setup again.
- `SessionRowTests.swift` · 80 — What a session row draws: 64pt high, subtitle under the title, score and chevron at the right, the quiet unreadable variant with neither, fitting a list group, and the score under the words at the largest text.
- `SessionSummariesTests.swift` · 122 — The history list: saved sessions newest first, a page at a time, each scored in questions, not verdict rows.
- `SettingOptionsTests.swift` · 99 — Each setting's choices and their labels, and reading and writing a setting by option without knowing its type. Nothing here draws anything.
- `SettingsTests.swift` · 219 — The settings: what they start as, what is saved, and what the content gate makes of them. Nothing here draws anything.
- `SetupAsksBlockTests.swift` · 82 — What the rows draw: the Asked row with a tick per kind, the Not asked row only when a kind is not asked, one line and no rows when nothing is asked, and the rows' labels in one column.
- `ShadowLayers.swift` · 43 — A shadow's layers as plain values, so a test can say which shadow a look casts.
- `SharedPiecesBenchTests.swift` · 13 — The shared pieces' gallery bench: the name scripts pass to show it alone.
- `SheetDragTests.swift` · 118 — A dragged panel let go: which stop it settles at, from the drag and the finger's speed, and how it gets there.
- `SheetSurfaceTests.swift` · 46 — The top of the sheet panel: the bar drawn still, the tinted pull bar, or no bar.
- `SignTextTests.swift` · 60 — Which letters SignText colours: whole grapheme clusters, by their place in the text.
- `StatTileGridTests.swift` · 93 — What the stat tile grid draws: three columns, a short last row keeping their widths, an absent value in faint ink, a second caption, equal heights in a row, and one column at the largest text.
- `StatsAndHistoryTests.swift` · 140 — The Stats | History page and its ways in: reachable only while the detailedStats setting is on, as it starts, Stats first, and both segments' models kept while the segment control switches.
- `StatsComponentsBenchTests.swift` · 16 — The Stats components gallery pages: their ids, which the screenshot script takes, and that each is a page the gallery accepts.
- `StatsModelDrillTests.swift` · 213 — Drill these now on the stats segment: the weakest spot alone, a Form spot beside the forms mixed up with it, and why a spot can't be drilled.
- `StatsModelResetMistakesTests.swift` · 129 — Resetting the stats also clears the common mistakes: they count only answers given at or after the reset's date, on confirming and on every later load, and the reset button shows for a mistake alone.
- `StatsModelTests.swift` · 270 — The stats segment's model over hand-built history: the tiles, the map, the pronoun chart, the weak spots and their reset.
- `StatsRig.swift` · 81 — A stats model over a test's history in memory, with what it read and what it opened written down.
- `StatsSampleAnswers.swift` · 38 — Answers of a parse card that asks only which form a word is, for the tests of a Form weak spot's drill.
- `StatsSnapshotTests.swift` · 90 — One read of history for the stats segment counts exactly what the stats queries count, over seeded histories of real sessions.
- `StatsSnapshotTimingTests.swift` · 140 — How long the stats segment takes to load on a long history: 20,000 verdict rows in a store on disk, read once off the main thread. Runs only when asked for.
- `StatsWidthTests.swift` · 56 — The Stats sections at a phone's width: none may ask for more than the screen gives it.
- `StatsWordingTests.swift` · 195 — The stats segment's words: the mistake cards, the lines left-out answers get, and why Drill these now is off.
- `StoredQuestionCountTests.swift` · 39 — The count Delete my history shows: every stored question, so a parse card is one.
- `StoredValues.swift` · 19 — The values of one type a view holds, found through Mirror, so a test can tap what a section hands its component.
- `TabPagerControllerTests.swift` · 256 — The pager's bookkeeping: which screens and stills are in the view hierarchy, what the tab bar selects, what it tells the app, and when it pages.
- `TabPagingTests.swift` · 91 — The pager's arithmetic: where each tab's page lies, which tabs a swipe uncovers, where a released swipe lands, and when it may page.
- `TabStacksTests.swift` · 106 — What Home and More have pushed over their screens, and when each tab is at its root. Nothing here draws anything.
- `TablesCompareAlignmentTests.swift` · 118 — Two charts lined up by pronoun: rows a chart lacks, the count of rows that differ, the differing-rows filter, and the letters each row marks.
- `TablesCompareDeltaTests.swift` · 188 — The comparison's delta: how it is normalised against the left chart, how the right chart is built from it, why one is missing, and what happens to it when the left chart changes.
- `TablesCompareFlowTests.swift` · 199 — Opening and closing a comparison, the Compare charts setting, the editor's rows, and choosing another verb for the right side.
- `TablesCompareLexiconSweepTests.swift` · 92 — Every preset over every chart of every verb in the lexicon: each one offered gives a right chart, and the charts that come out spelt the same as the left are listed, as an audit of the engines.
- `TablesComparePresetTests.swift` · 195 — The comparison's five presets: the delta each writes from each kind of left chart, when each is greyed out and why, which is on, and what a tap does.
- `TablesCompareWordingTests.swift` · 101 — The comparison's words: the right side's name, the column headings, the sentences that stand in for a missing chart, and the editor's chip labels.
- `TablesRig+Compare.swift` · 42 — The Tables rig's helpers for an open comparison.
- `TablesRig.swift` · 46 — A Tables model built on the real lexicon and the bundled corpus, for the Tables tests.
- `TablesSearchListingTests.swift` · 107 — What the Tables search shows: the starters with nothing typed, the first 50 matches with a line when there are more, and the same list in the comparison's search.
- `TablesSearchTests.swift` · 139 — The Tables search: which verbs it lists, in what order, and what a row says.
- `TablesSelectionTests.swift` · 324 — The Tables choices: the verb, its form, the three pickers, the passive, and the table that waits for its button.
- `TablesStartOverTests.swift` · 73 — Starting Tables over, as a second tap on its tab does: the tab as it was first opened.
- `TablesStarterVerbsTests.swift` · 42 — The starter verbs the Tables search lists with nothing typed: written out, in order, each in both lexicons and playable by default.
- `TablesWordingTests.swift` · 245 — The words and options the Tables sections write: the line over the button, a row's subtitle, the reason under the voice row, the three pickers' segments.
- `TapRecorder.swift` · 20 — The values a Practice section's chips or cards were tapped with, in order, for the tests of what each tap calls.
- `TickBoxTests.swift` · 52 — The tick box: which answer is ticked, its size and colours on an option and on a chip, and its tick. The expected looks are bundle.css's `.sq-option__box` and `.sq-chip__box`.
- `Tip+Named.swift` · 14 — A tip of the shipped book by its id, for tests that expect one.
- `TipLineTextTests.swift` · 148 — How a tip's line is drawn: its example right to left inside one isolate, a particle kept with its verb, and every line one height.
- `TypedAnswerFieldTests.swift` · 57 — The typed-answer field: what can be checked, and what it draws: once checked the word in the verdict's colours, never greyed; the focus ring only while focused; a box at least 64pt high.
- `TypedAnswerLookTests.swift` · 46 — The typed-answer field's four looks: which one it is in, and the colours and shadow of each. The expected looks are bundle.css's `.sq-input` states.
- `VerdictMarkTests.swift` · 26 — The ✓ and ✕: which symbol each draws, in which colour, on the answer sheet and elsewhere, and what VoiceOver says.
- `WeakSpotsResetStoreInMemory.swift` · 15 — A store for the weak spots' reset date that keeps it in memory only, for the tests.
- `WeakSpotsResetTests.swift` · 81 — The date weak spots count from: nil until a reset, the moment of the reset after it, and cleared by Delete my history.
- `WeakSpotsTests.swift` · 156 — The weak spots: the category by form cells with the lowest accuracy, over the caller's floor, since the caller's date.
- `WelcomeModelTests.swift` · 61 — The welcome screen's example (يَكْتُبُونَ, its parse card labels, the pick beside it, the quiz's own tip) and its Start, which lands on Home.
- `WelcomeVisitTests.swift` · 75 — When the welcome screen shows: at launch until it has been left once, again from More, never on a screenshot launch; and where leaving it lands.
- `WelcomeWordingTests.swift` · 26 — The welcome screen's own words, More's How it works row, and the app's tagline both it and Home read.
- `WhyRightAnswersTests.swift` · 26 — The right answer's word: what is read before it in the sign ink, the word itself uncoloured, in one run of text.
- `WhySideBySideTests.swift` · 36 — The side-by-side's word: the letters that differ in the given ink, the rest uncoloured, in one run of text.

*1151 files.*
