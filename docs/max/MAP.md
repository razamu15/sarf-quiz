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
- `Root.swift` · 117 — A root as the lexicon holds it, and a root paired with one of its forms.
- `RootForm.swift` · 90 — How one form of a root behaves: its meaning, and the few facts the engines can't work out from the letters alone.
- `VerbType.swift` · 54 — Verb types, at two levels:
- `Vocabulary.swift` · 63 — The small fixed sets the rest of the code is built from: pronoun slots, verb forms (I–X) and the three derived nouns.

**Text/**

- `ArabicText.swift` · 38 — Helpers for Arabic words that aren't about conjugation.

**Lexicon/**

- `Classification.swift` · 35 — Works out a root's verb type from its letters.
- `ContentGate.swift` · 37 — Which verb types a student can drill.
- `LexiconService.swift` · 110 — Loads roots.json, checks it, and answers questions about the roots.

**Grammar/**

- `AjwafGrammar.swift` · 285 — The ajwaf tables: the stems, the endings and the derived-noun stems.
- `GoverningParticle.swift` · 43 — The particles that govern a muḍāriʿ, and the mood each one forces on it.
- `MahmuzGrammar.swift` · 98 — The mahmūz tables: sālim's stems, endings and nouns, and two tables of its own.
- `MithalGrammar.swift` · 250 — The mithāl tables: the stems, the endings and the derived-noun stems.
- `MudaafGrammar.swift` · 393 — The muḍāʿaf tables: the stems, the endings and the derived-noun stems.
- `NaqisGrammar+Endings.swift` · 106 — The nāqiṣ endings: sālim's, except the rows whose ending lands on the weak lām.
- `NaqisGrammar+Nouns.swift` · 115 — The nāqiṣ derived-noun templates (al-mushtaqqāt), one form to a row, Form I to Form X.
- `NaqisGrammar.swift` · 317 — The nāqiṣ stem tables, and the two small tables the conjugator reads beside them.
- `SalimGrammar.swift` · 320 — The sālim tables: the stems, the endings and the derived-noun stems.
- `SharedGrammar.swift` · 252 — Grammar facts that hold for every verb type.

**Conjugation/**

- `ConjugationService+AsIfInForm.swift` · 47 — A derived noun as a form's pattern makes it from a root, whether or not the root is used in that form.
- `ConjugationService+Citation.swift` · 23 — How a verb is named.
- `ConjugationService+Load.swift` · 54 — Building the service the app uses.
- `ConjugationService+Wazn.swift` · 64 — The patterns (awzan): the same words, built on the reference root ف-ع-ل.
- `ConjugationService.swift` · 154 — The one door to conjugation.
- `EngineBacking.swift` · 38 — Where each verb group's words come from.
- `VerbTypeConjugator.swift` · 39 — The engine for one verb group.

**Conjugation/Corpus/**

- `ContentHash.swift` · 18 — The hash the corpus records for the roots.json it was exported from.
- `CorpusConjugator.swift` · 33 — A conjugator that reads the corpus instead of building words.
- `GoldenCorpus.swift` · 162 — golden-corpus.json: every word the JS service gave for the lexicon, decoded and checked.

**Conjugation/Engines/**

- `AjwafConjugator.swift` · 114 — The engine for hollow (ajwaf) verbs.
- `HamzaSeating.swift` · 214 — The pass that seats each hamza of a finished word on its carrier.
- `MahmuzConjugator.swift` · 77 — The engine for mahmūz verbs, whose one irregular radical is a hamza.
- `MithalConjugator.swift` · 144 — The engine for mithāl verbs, whose fāʾ is و or ي.
- `MudaafConjugator.swift` · 82 — The engine for doubled (muḍāʿaf) verbs.
- `NaqisConjugator.swift` · 263 — The engine for defective (nāqiṣ) verbs, whose lām is و or ي.
- `SalimConjugator.swift` · 56 — The engine for sound (sālim) verbs.
- `Templates.swift` · 121 — The mechanical steps every engine performs on a word.

## SarfQuiz — quiz rules and their wording

`ios/Packages/SarfQuiz/Sources/SarfQuiz/`

**Models/**

- `Answer.swift` · 37 — One question answered: the question whole, what was given, the verdict, and when.
- `AnswerOption.swift` · 41 — One option a question offers: what it stands for, which word it is, whether it is right, and any particle shown with it.
- `AxisJudgement.swift` · 29 — One row of a parse card, judged.
- `AxisRow.swift` · 38 — One row of a parse card: which axis it asks, how it is picked, and its chips in order.
- `DrillPreset.swift` · 18 — Home's three drills, by the id a session saves when one starts it.
- `Feedback.swift` · 27 — What the answer sheet says about the word once the answer is in.
- `GivenAnswer.swift` · 27 — What the student gave, as an answer keeps it: one case per response mode.
- `IrabState.swift` · 15 — The four answers the iʿrāb row offers: the three moods, or mabnī.
- `JudgementCategory.swift` · 49 — What one right-or-wrong verdict counts toward: a row of a parse card, or a whole question.
- `OptionKey.swift` · 93 — What an answer option stands for: the typed value that is graded and saved.
- `ParseAxis.swift` · 20 — The five rows of a parse card; each one's id is saved with every parse answer.
- `PlanDraft+Applies.swift` · 43 — Which of Practice's chart rows can apply to the draft as it is now: voice, iʿrāb, and the chart scope as a whole.
- `PlanDraft.swift` · 126 — The Practice screen's choices before Start: what each control changes, and the one call that makes them a plan.
- `Prompt.swift` · 35 — What the card above the answers shows: one of five kinds.
- `Question.swift` · 51 — One question exactly as it was asked: its kind, its word, what it showed, how it is answered.
- `QuestionCategory.swift` · 36 — The six kinds of question the quiz asks; each one's id is saved with every answer.
- `QuizPlan+Restore.swift` · 93 — Reading a saved plan back, for "run this setup again".
- `QuizPlan.swift` · 131 — What a session draws its words from, and for how long.
- `QuizType.swift` · 17 — The four kinds of quiz.
- `RandomSource.swift` · 14 — Where every random choice in the quiz comes from.
- `Response.swift` · 22 — How a question is answered, and what counts as right: one of three modes.
- `SeededRandomSource.swift` · 28 — A random source that gives the same numbers for the same seed, every run.
- `SelectionRule.swift` · 16 — Whether a question takes one pick or several.
- `SessionKind.swift` · 63 — What started a session; it is saved with the session as one string.
- `SingleCorrect.swift` · 20 — The response most choice questions take: one right option among wrong ones, shuffled together.
- `Submission.swift` · 22 — What the quiz run hands grade(): the student's picks or text, before they are judged.
- `SystemRandomNumberGenerator+RandomSource.swift` · 10 — The app's random source: the system's own generator.
- `WordSpec.swift` · 76 — Which word a question is about, written as keys so it stays true after the lexicon changes.

**Glossary/**

- `QuizTerms.swift` · 177 — The words the quiz gives its own ids: quiz types, Home's drills, parse rows, iʿrāb chips, verdict categories, asks and hints.
- `Term.swift` · 20 — A grammar word as the app writes it: in Latin letters and in Arabic.
- `Terms.swift` · 238 — The names of the grammar ideas the screens label things with.

**Builders/**

- `Array+ShuffledFromTheEnd.swift` · 22 — A shuffle from the last position down, whose order is pinned by the numbers it is handed.
- `ChoiceRule.swift` · 42 — How each kind of choice question offers its options: one pick or several, and how many wrong ones.
- `DerivedFormQuestion.swift` · 52 — Which form it is from: a derived noun shown, and which form of its root it is made in.
- `DerivedKindQuestion.swift` · 56 — Which derivative it is: a derived noun shown, and which of the three noun types it is.
- `DerivedPickQuestion.swift` · 73 — Pick the derivative: a verb and the derived noun wanted, and the noun picked from up to four words.
- `DerivedQuestionFromSomeVerb.swift` · 26 — The draw the three derived-noun questions share: verbs picked from the pool until one can carry the question.
- `DerivedQuestionParts.swift` · 45 — What the three derived-noun questions say alike about their noun: its word spec, its verb's gloss and name, its English.
- `FromMeaningQuestion.swift` · 96 — The match-the-meaning question: an English reading, and four words of one root to pick the one that says it.
- `ParseQuestion.swift` · 105 — The parse card: one drawn word, every live parse row asked of it at once, and the sheet's sentence about it.
- `ParseReadings.swift` · 118 — The readings a parse card's sheet lists: the English of every cell its right chips name that is spelt as the word.
- `ProduceQuestion.swift` · 52 — The write-the-word question: a chart cell described on the card, and the engine's own spelling the one answer.

**Cover/**

- `QuizCover.swift` · 126 — One showing of the quiz cover over the tabs, from Start to Done: the page it shows, and every way it moves on.
- `QuizCoverPage.swift` · 29 — Which page the quiz cover shows: a run's questions, or the Results of a run that has ended.
- `QuizRunStarter.swift` · 61 — What every quiz run the app starts is handed: a new recorder for each, the random source and the clock.

**Drills/**

- `DrillPreset+Plan.swift` · 66 — Each Home drill's plan: five parse cards from its verb types and forms, narrowed to the types playable now.
- `DrillVerbTypes.swift` · 19 — Which verb types a Home drill draws from: the types of some groups, or every playable type.

**Grading/**

- `Answer+Verdicts.swift` · 26 — Each right-or-wrong verdict in one answer, and the category it counts toward.
- `Grading.swift` · 133 — The one judge of an answer: what the student did, matched to the question's right answers, as a dated Answer.

**Meaning/**

- `EnglishVerb.swift` · 62 — The English pieces a reading is built from, read off one form's gloss and its English verb parts.
- `GoverningParticle+English.swift` · 41 — What each governing particle does to a verb's English: لَنْ negates the future, لَمْ the past.
- `MeaningService.swift` · 166 — The English reading of a word, and the particle that makes a manṣūb or majzūm muḍāriʿ sayable in English.
- `PronounSlot+EnglishAgreement.swift` · 49 — How an English verb agrees with each pronoun: was or were; am, is or are; writes or write.

**Pool/**

- `ChartCellSummary.swift` · 28 — How many real chart cells a pool holds, and which values they take.
- `ConjugationService+DerivedNouns.swift` · 22 — The derived nouns one verb makes, as a list in type order.
- `DerivedNoun.swift` · 15 — One derived noun a verb makes: which noun it is, and the word.
- `DerivedNounSummary.swift` · 23 — How many derived nouns a pool holds, and which values they take.
- `DrawRequirement+Check.swift` · 34 — Whether a drawn word has what a parse row needs of it.
- `DrawRequirement.swift` · 21 — What a drawn word must have so that a parse row can be asked of it.
- `DrawnWord.swift` · 28 — One chart cell drawn from a pool: where it is, and the word the engine wrote there.
- `PoolContents.swift` · 15 — What a pool's walk found: chart cells, or derived nouns.
- `WordPool+Draw.swift` · 32 — Drawing one real chart cell from a pool at random, meeting what the live parse rows need.
- `WordPool+Walk.swift` · 70 — Making a pool from a plan: one walk over its verbs, counting every real word and the values they take.
- `WordPool.swift` · 62 — Every word a plan admits, found in one walk: which verbs, how many words, and the values they take.

**Recount/**

- `CountedSetup.swift` · 55 — One count of a Practice setup: the words its plan admits, what they are worth asking, and how many questions that makes.
- `SetupCounter+Count.swift` · 32 — Counting a Practice setup: one walk of its pool, then what the pool asks and how many questions it gives.
- `SetupCounter.swift` · 31 — What counts a Practice setup: it walks the plan's pool and decides what the pool asks, tied to no actor.

**Rules/**

- `ChartCellFact.swift` · 11 — Which of a pool's chart-cell facts a rule counts.
- `DerivedNounFact.swift` · 11 — Which of a pool's derived-noun facts a rule counts.
- `IrabState+Mood.swift` · 17 — A muʿrab word's iʿrāb, read off its chart's mood.
- `LiveRule+Pool.swift` · 43 — Whether a pool gives a parse row or a kind of question two or more answers, so it is worth asking.
- `LiveRule.swift` · 23 — When a parse row or a kind of question is worth asking, and what it says when it isn't.
- `ParseAxisRule+Row.swift` · 164 — One parse row asked of one drawn word: its chips, in the order shown, and which of them are right.
- `ParseAxisRule.swift` · 68 — The five rows of a parse card as rules: how each is picked, when it is live, and what it needs of the drawn word.
- `QuestionCount+Pool.swift` · 29 — Counting a pool's questions: its words for a parse session, its words × live kinds otherwise.
- `QuestionCount.swift` · 16 — How many questions a pool can give, in the unit the setup bar names.
- `QuestionRule.swift` · 52 — The kinds of question outside the parse card as rules: when each is worth asking.
- `Relevance+Decide.swift` · 94 — Deciding what a pool is worth asking: each rule of the session's registry, live or retired, and why.
- `Relevance.swift` · 46 — What a pool is worth asking: the live parse rows or kinds of question, and the retired ones with why.
- `RetiredRule.swift` · 13 — One parse row or kind of question a session will not ask, and why.
- `RetirementReason.swift` · 18 — Why a parse row or kind of question is not asked: the pool, or the session.

**Run/**

- `CardWord.swift` · 20 — The word a card is about, for telling a repeat: the spelling it shows, or the cell it describes.
- `NoHistoryRecorder.swift` · 15 — A recorder that keeps nothing a run tells it: for tests and previews.
- `QuestionDispatch.swift` · 40 — Which builder makes the next question: the parse card with every live row, or one live kind at random.
- `QuestionSource.swift` · 27 — How a run gets its questions: all drawn at the start, drawn one at a time, or given.
- `QuestionStream+Next.swift` · 69 — Drawing a session's next question: one not asked lately, with a parse row dropped when no word fits them all.
- `QuestionStream.swift` · 41 — Where a run draws its questions from, one at a time: what the session stopped asking, what it asked lately, and its random source.
- `QuizRun+Answering.swift` · 135 — What the student does to a run: pick or type, check, go on, and end the session.
- `QuizRun+Start.swift` · 96 — The two ways a session begins: drawing its questions from a pool, or asking the questions it is given.
- `QuizRun.swift` · 160 — One quiz session from its first question to its last answer: what it asks, what was answered, and what started it.
- `QuizScore.swift` · 16 — How many words a run got right, out of how many it answered.
- `RecentQuestion.swift` · 31 — One question the stream asked lately, as what makes another question the same one: its kind and its word.
- `SessionRecorder.swift` · 29 — What a run tells as it goes: that a session began, each answer the moment it is given, and that the session ended.
- `Submission+Blank.swift` · 18 — What a question's answer holds before the student picks or types anything.

**Tips/**

- `Confusion.swift` · 77 — One wrong verdict as the tips read it: what was given, against what was wanted.
- `MissedRowTip.swift` · 16 — One missed row of an answer with the tip it gets, for the screens to show under the row's name.
- `Tip+Lookup.swift` · 70 — The tips an answer gets: each missed row looks up its own table, and its cell names a tip or none.
- `Tip.swift` · 31 — One recognition tip: the rule behind a wrong answer, in a sentence or two, with its Arabic example.
- `TipCell.swift` · 42 — What one cell of a tip grid holds: a tip, no tip on purpose, or a tip for each pronoun.
- `TipMistake.swift` · 194 — Which mistake a missed row is, as a row's tip lookup reads it: picks against right keys, on the word asked.
- `TipsByPronoun.swift` · 41 — A grid cell split by pronoun: the tip, or none, for each of the fourteen.

**Tips/Tables/**

- `DerivedFormTips+IsmFail.swift` · 148 — The Which form it is from grid for an ism fāʿil: one cell for every form it was in and verb type.
- `DerivedFormTips+IsmMaful.swift` · 148 — The Which form it is from grid for an ism mafʿūl: one cell for every form it was in and verb type.
- `DerivedFormTips+Masdar.swift` · 148 — The Which form it is from grid for a maṣdar: one cell for every form it was in and verb type.
- `DerivedFormTips.swift` · 140 — The Which form it is from row's tips, each written once, and the lookup from a form said wrongly to its cell.
- `DerivedKindTips+MasdarAndParticipleMixedUp.swift` · 148 — The Which derivative it is grid for the maṣdar and a participle mixed up: one cell for every form and verb type.
- `DerivedKindTips+ParticiplesMixedUp.swift` · 149 — The Which derivative it is grid for the two participles mixed up: one cell for every form and verb type.
- `DerivedKindTips.swift` · 85 — The Which derivative it is row's tips, each written once, and the lookup from a noun type said wrongly to its cell.
- `DerivedPickTips.swift` · 31 — The Pick the derivative row's lookup: a wrong word is another form's noun or another noun of the verb, and each reads the row that names its sign.
- `DoerTips+ItWasInAmr.swift` · 140 — The doer row's grid for an amr: the pronoun it was, by verb type, each cell naming that pronoun's ending.
- `DoerTips+ItWasInMadi.swift` · 306 — The doer row's grid for a māḍī: the pronoun it was, by verb type, each cell naming that pronoun's ending.
- `DoerTips+ItWasInMudari.swift` · 328 — The doer row's grid for a muḍāriʿ: the pronoun it was, by verb type, each cell naming that pronoun's prefix and ending.
- `DoerTips+WrittenTheSame.swift` · 122 — The doer row's written-the-same tips: several pronouns right on one spelling, by verb type and the pronouns that share it.
- `DoerTips.swift` · 75 — The Who the doer can be row's lookup: the two tips checked before any grid, then the grid of the pronoun it was.
- `FormTips+WrongFormInAmr.swift` · 149 — The Form grid for the amr: the form it was and its verb type, the cell naming that form's sign.
- `FormTips+WrongFormInMadi.swift` · 149 — The Form grid for the māḍī: the form it was and its verb type, the cell naming that form's sign.
- `FormTips+WrongFormInMudari.swift` · 149 — The Form grid for the muḍāriʿ: the form it was and its verb type, the cell naming that form's sign.
- `FormTips.swift` · 172 — The Form row's tips, each written once, and the lookup from a Form mistake to its cell.
- `FromMeaningTips.swift` · 68 — The Pick the verb from its meaning row's tips, each written once, and the lookup from the word picked to its cell.
- `GenderTips.swift` · 174 — The Gender row's tips, each written once, and the lookup from a Gender mistake to the signs of the gender it was.
- `IrabTips+MabniSaidForAState.swift` · 174 — The Iʿrāb grid for mabnī said for a muḍāriʿ that takes iʿrāb: one cell for each pronoun and verb type.
- `IrabTips+MansubAndMajzumMixedUp.swift` · 175 — The Iʿrāb grid for manṣūb and majzūm mixed up: one cell for each pronoun that takes iʿrāb and every verb type.
- `IrabTips+MarfuAndMajzumMixedUp.swift` · 174 — The Iʿrāb grid for marfūʿ and majzūm mixed up: one cell for each pronoun that takes iʿrāb and every verb type.
- `IrabTips+MarfuAndMansubMixedUp.swift` · 175 — The Iʿrāb grid for marfūʿ and manṣūb mixed up: one cell for each pronoun that takes iʿrāb and every verb type.
- `IrabTips+NunAlNiswaAnsweredAsAState.swift` · 45 — The Iʿrāb grid for a muḍāriʿ of nūn al-niswa answered as a state: one cell for each of its two pronouns and every verb type.
- `IrabTips+SeveralRightOnOneEnding.swift` · 176 — The Iʿrāb grid for a word that is several states at once, answered with one left out.
- `IrabTips.swift` · 164 — The Iʿrāb row's tips, each written once, and the lookup from an Iʿrāb mistake to its cell.
- `NumberTips.swift` · 117 — The Number row's tips, each written once, and the lookup from a Number mistake to the endings of the number it was.
- `PersonTips.swift` · 106 — The Person row's tips, each written once, and the lookup from a Person mistake to the signs of the person it was.
- `ProduceTips+EndingInAmr.swift` · 95 — The Write the word grid for the ending of an amr: one cell for every pronoun and verb type.
- `ProduceTips+EndingInMadi.swift` · 200 — The Write the word grid for the ending of a māḍī: one cell for every pronoun and verb type.
- `ProduceTips+EndingInMajzum.swift` · 200 — The Write the word grid for the ending of a majzūm muḍāriʿ: one cell for every pronoun and verb type.
- `ProduceTips+EndingInMansub.swift` · 200 — The Write the word grid for the ending of a manṣūb muḍāriʿ: one cell for every pronoun and verb type.
- `ProduceTips+EndingInMarfu.swift` · 200 — The Write the word grid for the ending of a marfūʿ muḍāriʿ: one cell for every pronoun and verb type.
- `ProduceTips+LettersByForm.swift` · 148 — The Write the word grid for letters typed wrongly: one cell for every form and verb type.
- `ProduceTips+VowelsInAmr.swift` · 147 — The Write the word grid for the vowels inside an amr: one cell for every form and verb type.
- `ProduceTips+VowelsInMadiMajhul.swift` · 147 — The Write the word grid for the vowels inside a majhūl māḍī: one cell for every form and verb type.
- `ProduceTips+VowelsInMadiMaruf.swift` · 148 — The Write the word grid for the vowels inside a maʿrūf māḍī: one cell for every form and verb type.
- `ProduceTips+VowelsInMudariMajhul.swift` · 147 — The Write the word grid for the vowels inside a majhūl muḍāriʿ: one cell for every form and verb type.
- `ProduceTips+VowelsInMudariMaruf.swift` · 148 — The Write the word grid for the vowels inside a maʿrūf muḍāriʿ: one cell for every form and verb type.
- `ProduceTips.swift` · 286 — The Write the word row's tips, each written once, and the lookup from a typed word to its cell.
- `TenseTips+MadiAndAmrMixedUp.swift` · 27 — The Tense grid for the māḍī and the amr mixed up: one cell for each form.
- `TenseTips+MadiAndMudariMixedUp.swift` · 28 — The Tense grid for the māḍī and the muḍāriʿ mixed up: one cell for each form.
- `TenseTips+MudariAndAmrMixedUp.swift` · 28 — The Tense grid for the muḍāriʿ and the amr mixed up: one cell for each form.
- `TenseTips.swift` · 110 — The Tense row's tips, each written once, and the lookup from a Tense mistake to its cell.
- `VoiceTips+MixedUpInMadi.swift` · 198 — The Voice grid for a māḍī: maʿrūf and majhūl mixed up, one cell for every form and verb type.
- `VoiceTips+MixedUpInMudari.swift` · 177 — The Voice grid for a muḍāriʿ: maʿrūf and majhūl mixed up, one cell for every form and verb type.
- `VoiceTips.swift` · 95 — The Voice row's tips, each written once, and the lookup from a Voice mistake to its cell.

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
- `DesignSystemGallery.swift` · 257 — A developer page showing every text style, colour, shadow and family of components on one scrollable screen, for checking them by eye (in Night mode, or at the largest text size). It is not part of the real app.

**DesignSystem/Components/**

- `AnswerCrossFade.swift` · 40 — The 120ms cross-fade between an answer's states, dropped under reduced motion.
- `AnswerDiff.swift` · 131 — A typed answer that missed, stacked over the right word, with the first letter they differ at marked.
- `AnswerOptionButton.swift` · 224 — One answer to a choice question, full width and at least 60pt tall: English leading, Arabic trailing.
- `AnswerPicking.swift` · 51 — Whether a set of answers takes one pick or several, and so whether each answer shows a tick box.
- `AnswerSheet.swift` · 371 — The feedback that rises from the bottom once a question is graded: the verdict, the word explained, and Continue.
- `AnswerSheetDetails.swift` · 57 — The answer sheet's middle: a typed miss's diff, the explanation, and the tips with their one lightbulb.
- `AnswerSheetHeight.swift` · 21 — The answer sheet's two heights: short, with the head and Continue, or tall, with every block.
- `AnswerSheetNotePart.swift` · 17 — One stretch of the line under the answer sheet's verdict: its own words, or an axis name set in semibold.
- `AnswerState+VerdictText.swift` · 19 — How an answer's verdict word is printed: after the label before it, or on its own.
- `AnswerState.swift` · 199 — The six states an answer option or an answer chip can be in, and the look of each.
- `AxisGroup.swift` · 161 — One axis of a chart or a parse: its label, its chips in a wrapping row, and an optional hint.
- `AxisLevel.swift` · 21 — Whether a group of chips stands on its own, or belongs to the group above it.
- `AxisStack.swift` · 32 — The column of axis groups that both the chart scope and the parse card are.
- `ChartScope.swift` · 95 — Practice's three chart axes (Tense, Iʿrāb under it, Voice) and the count of charts they add up to.
- `ChartScopeAxis.swift` · 38 — One axis of Practice's chart scope as drawn: its label, its note and hint, whether it applies, and its chips.
- `ChartScopeChip.swift` · 24 — One chip of a chart-scope axis: what it says, whether it is chosen, and what a tap does.
- `Chip.swift` · 191 — The chip: a bilingual button in a wrapping row, for choosing from a set where every option stays visible, or for answering one row of a parse card.
- `ChipRole.swift` · 177 — What a chip is doing, choosing from a set or answering a question, and the look each gives it.
- `DrillCard.swift` · 127 — The card for one drill: what it is, how long, what it asks, and the button that starts it.
- `FlowLayout.swift` · 71 — A layout that places items left to right and wraps onto the next line when the line is full.
- `FullTablePeek.swift` · 122 — The whole chart, peeked at over the quiz from the answer sheet, and closed back to the question.
- `GroundBehindTheStatusBar.swift` · 21 — A strip of ground behind the status bar, so a tab's content scrolled up passes under it, not under the clock.
- `Hint.swift` · 63 — The muted line under a control that says why it is the way it is.
- `ListGroup.swift` · 69 — A bordered group of list rows on the raised surface, with a hairline between each row.
- `ListRow.swift` · 96 — One tappable row of a list group: a title with an optional Arabic name, a line under it, and a chevron.
- `Meter.swift` · 86 — A thin bar that fills from 0 to 1: an accuracy beside its number.
- `MidadButton.swift` · 181 — The button styles. Use one primary button per screen.
- `ParadigmGrid.swift` · 306 — A whole conjugation chart at a glance: three columns read right to left, a cell per pronoun.
- `ParadigmList.swift` · 97 — The conjugation table as a vertical list: one row per pronoun, with the word on the right.
- `Pill.swift` · 89 — A read-only capsule naming one fact: a step of a recipe, a question kind, a count.
- `PromptCard.swift` · 241 — The raised card at the top of a question: the subject being asked about, in one of five layouts.
- `QuizBar.swift` · 169 — The bar above a quiz: the way out, where you are, and how many.
- `Quote.swift` · 90 — A short quotation set as type alone: the Arabic, its translation, and where it comes from.
- `RetiredQuestionKind.swift` · 20 — A question kind a Practice setup no longer asks, and the reason, both in the rule's own words.
- `RootTiles.swift` · 117 — A root shown as three separate letter tiles, with the first letter on the right.
- `RunningText.swift` · 149 — An English sentence with Arabic words inside it, each Arabic run isolated and set in the Arabic face.
- `ScreenTitle.swift` · 65 — A tab's title in the serif, with an optional Arabic name beside it.
- `SectionLabel.swift` · 82 — The small muted label above a group of controls ("Form", "Tense", "Voice").
- `SegmentedRow.swift` · 213 — A row of segments where exactly one is selected, for choosing between a few fixed options (tense, voice, mood).
- `SetupBar.swift` · 179 — Practice's pinned bar: what this setup asks and how much of it there is, how many to play, and Start.
- `SetupBarAsks.swift` · 28 — What a Practice setup will ask: the question kinds that are live, or a line saying none is.
- `SheetGrabBar.swift` · 18 — The bar at the top of a sheet: drawn and still, or a handle that opens or closes the sheet.
- `SheetSurface.swift` · 114 — The raised panel that rises from the bottom of the quiz: the answer sheet's and the table peek's.
- `SignText.swift` · 128 — Arabic with the letters that carry the grammar coloured `sign`, after the answer.
- `StatFigure.swift` · 20 — One number of the stat strip and what it counts: `5` · `day streak`.
- `StatStrip.swift` · 141 — Home's stats card: streak, this week and accuracy, and the weakest question under them.
- `StatStripContent.swift` · 13 — What the stat strip shows: a student's numbers, or a line saying there are none yet.
- `TickBox.swift` · 145 — The square before an answer on a set that takes several picks: empty, or ticked once picked.
- `TypedAnswerBox.swift` · 41 — The typed answer's box: the Arabic centred, right to left, in one of the field's four looks.
- `TypedAnswerField.swift` · 111 — The field a student types a fully vowelled Arabic word into, and its verdict once checked.
- `TypedAnswerLook.swift` · 77 — The four looks of the typed-answer field: idle, focused, and right or wrong once checked.
- `VerdictMark.swift` · 76 — The ✓ and ✕ that say right or wrong, each in its own colour.
- `WeakestQuestion.swift` · 31 — The stat strip's second row: the question a student gets wrong most, and how often they get it right.
- `WordBar.swift` · 130 — The bar at the top of Tables. It is either a search field, or shows the chosen verb.

**DesignSystem/Gallery/**

- `AnswerBench.swift` · 134 — The gallery's pages for the answer components: options, chips and axis groups, the typed answer.
- `AnswerStateSwatch.swift` · 76 — A sample of one answer state on one surface, for checking AnswerState's looks by eye.
- `GalleryBench.swift` · 22 — One family of components on the design-system gallery, under one title.
- `PracticeHomeBench.swift` · 277 — The gallery's pages for the Practice and Home components: chart scope, setup bar, stats, drills, list rows, quote, titles.
- `QuizComponentsBench.swift` · 283 — The gallery's pages for the quiz's components: the bar, the prompt card, the answer sheet, the diff, the grid and the peek.
- `SharedPiecesBench.swift` · 86 — The gallery's bench for the pieces every screen shares: answer states, pills, meters, the sign, hints, labels, the small buttons and the small segmented row.
- `TablesComponentsBench.swift` · 74 — The gallery's bench for the components the Tables screen uses.
- `TypedAnswerSample.swift` · 29 — One typed-answer field for the gallery and the tests, holding its own word and focus.

**Services/Settings/**

- `ContentGate+Settings.swift` · 15 — Which held-back verb types the settings have released.
- `Setting.swift` · 112 — What a setting is. The settings themselves are listed in SettingsTable.swift.
- `SettingOption.swift` · 19 — One value of a setting, as a screen that doesn't know the setting's type lists it.
- `SettingValues.swift` · 51 — The kinds of value a setting holds, other than on/off.
- `Settings.swift` · 54 — The app's settings, saved on the device.
- `SettingsTable.swift` · 49 — Every setting in the app, in one place. Adding one is a case in `SettingID`, a row here, and a line in `Settings.entries`. A `user` one then shows on the More tab, with its value type's choices, and no edit to the screen.

**App/**

- `AppModel.swift` · 128 — What the whole app shares: the verbs, the settings, saved history, the selected tab, and each tab's own state.
- `AppRoot.swift` · 149 — The first thing on screen: the app, or why it could not start.
- `AppTab.swift` · 30 — The app's four tabs.
- `Appearance+ColorScheme.swift` · 18 — How the appearance setting becomes a colour scheme.
- `AwzanApp.swift` · 26 — Awzan (أوزان, "patterns"): the app target. It holds UI and platform code only; the logic lives in the SarfCore and SarfQuiz packages.
- `RootView.swift` · 50 — The main screen: four tabs.

**Features/Tables/**

- `ChartLineSection.swift` · 58 — The line that names the chart, and the button that opens it.
- `ChartPickersSection.swift` · 59 — The three pickers that choose the chart: tense, voice and iʿrāb.
- `ChartTableSection.swift` · 28 — The table: one row for each pronoun.
- `FormChipsSection.swift` · 38 — A chip for every form the chosen verb has.
- `TablesModel+Chart.swift` · 69 — The chart the shown verb and the pickers name, and what the screen needs to draw them.
- `TablesModel+Search.swift` · 46 — The verbs the search lists.
- `TablesModel+Types.swift` · 123 — The values the Tables model hands to its screen.
- `TablesModel.swift` · 136 — What the Tables tab remembers: the verb, its form, the chart's pickers, and whether the table is showing.
- `TablesPreviewSupport.swift` · 49 — A model on the real verbs, for the Tables previews. Not part of the real app.
- `TablesScreen.swift` · 64 — The Tables tab.
- `TablesSegments.swift` · 25 — The options of the three pickers, as the segmented rows take them.
- `TablesWording.swift` · 91 — The words the Tables sections write, kept apart from the views so they can be tested without drawing anything.
- `VerbResultsSection.swift` · 84 — The list of verbs under the search field.
- `WordBarSection.swift` · 63 — The bar under the title: a search field, or the verb that was chosen.

**Features/Practice/**

- `PracticeChartScopeSection.swift` · 130 — The chart scope: Tense, Iʿrāb under it, Voice, and the count of charts they add up to; nothing for Derived nouns.
- `PracticeChip.swift` · 24 — One chip of a Practice row as its section hands it over: what it says, whether the draft has it, and what a tap does.
- `PracticeFormSection.swift` · 71 — "Form": a chip for each form Practice offers, the numeral and the wazn, as the Tables screen names them.
- `PracticeModel+ChartsInScope.swift` · 20 — The charts the Practice draft's tenses, voices and moods add up to, for the chart scope's count.
- `PracticeModel+Preview.swift` · 35 — A Practice model on the real verbs, for the Practice previews. Not part of the real app.
- `PracticeModel.swift` · 232 — The Practice tab's draft, the last count of it that landed, each control's change to the draft, and Start, which plays the draft's count.
- `PracticeQuizTypeCard.swift` · 95 — One kind of quiz as a Practice card: its name with its Arabic beside it, one line on what it asks, and whether it is chosen.
- `PracticeQuizTypeSection.swift` · 69 — "What kind of question": the four quiz-type cards, two by two, the draft's one chosen.
- `PracticeScreen.swift` · 82 — The Practice tab: the setup, top to bottom, with the setup bar pinned under it, and Start.
- `PracticeSetupBarSection.swift` · 140 — The pinned setup bar: what the last count asks and how much of it there is, how many to play, and Start.
- `PracticeStartOutcome.swift` · 23 — What a tap on Practice's Start came to.
- `PracticeVerbTypeSection.swift` · 102 — "Verb type": a chip for each group a student can play, and one sentence naming the groups that come later.
- `PracticeWording.swift` · 113 — The words the Practice sections write that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.
- `QuizLengthChoice+PlanLength.swift` · 22 — The quiz length a Settings choice stands for, as a plan holds it.

**Features/Quiz/**

- `AppModel+Quiz.swift` · 23 — How a tab puts the quiz cover up: a run is started first, so the cover never opens empty.
- `QuizAnswerSheetSection.swift` · 48 — The answer sheet once a question is checked: the model's verdict, readings, typed diff, explanation and tips, with Full table, Continue and the handle between its two heights.
- `QuizArabicKeyboardSheet.swift` · 94 — The sheet that asks for the Arabic keyboard before Write the word: why, the path to add it, Open Settings, and Not now.
- `QuizAskSection.swift` · 31 — The question in one sentence under the prompt card, and how to answer it.
- `QuizBarSection.swift` · 43 — The bar over the quiz: the way out, where the session stands, and a line for each parse row it stopped asking.
- `QuizChoiceAnswers.swift` · 53 — The options of a choice question, full width, one under another, each drawn in the look the Quiz model gives it.
- `QuizCoverScreen.swift` · 54 — The quiz cover's one view: the Quiz screen or Results, as the cover's page says.
- `QuizDerivedRequestPrompt.swift` · 72 — The prompt card of a pick-the-derivative question: the verb, its gloss, and the noun wanted as pills.
- `QuizDerivedWordPrompt.swift` · 37 — The prompt card of a which-derivative or which-form question: the derived noun, and its gloss.
- `QuizMeaningPrompt.swift` · 52 — The prompt card of a match-the-meaning question: the English reading, and the root's tiles.
- `QuizModel+AnswerArea.swift` · 153 — The answers under the ask: each option's and chip's label and look, worked out from the picks and the answer.
- `QuizModel+Bar.swift` · 31 — The bar above the question: where the session stands, and the parse rows it has stopped asking.
- `QuizModel+Sheet.swift` · 105 — The answer sheet once a question is checked: the verdict, the rows missed, a typed miss, the tips, the chart, and what Continue does.
- `QuizModel+Types.swift` · 255 — The values the Quiz model hands to its screen: the bar, the ask, the answers, Check and the answer sheet.
- `QuizModel.swift` · 172 — What the Quiz screen shows, read off one quiz run, and the five things a student does to it.
- `QuizOpening.swift` · 19 — What came of a tab's Start putting the quiz cover up.
- `QuizParseAnswers.swift` · 98 — The parse card's rows: every chip to tap before Check; after it, a right row down to its pick and a missed row open.
- `QuizPeekModel.swift` · 80 — What the Full table peek shows over the quiz: the verb's name, the chart in words, and every cell of the chart, the ones met outlined.
- `QuizPromptPreview.swift` · 54 — The frame the Quiz prompt previews draw in, and the words they are about. Not part of the real app.
- `QuizPromptSection.swift` · 87 — The card at the top of a question, drawn by the view for its prompt's kind.
- `QuizScreen.swift` · 339 — The Quiz screen: one question at a time, from the bar to the answer sheet, inside the quiz cover.
- `QuizSpecPrompt.swift` · 96 — The prompt card of a write-the-word question: the root, its gloss, and the word wanted as pills.
- `QuizType+ArabicKeyboard.swift` · 28 — Whether a quiz of a type must wait for the Arabic keyboard: Write the word, on a phone with no Arabic keyboard.
- `QuizTypedAnswer.swift` · 31 — The field a Write the word answer is typed into: what is typed so far, and its verdict once checked.
- `QuizWordPrompt.swift` · 37 — The prompt card of a parse question: the conjugated word, and its gloss.
- `QuizWording.swift` · 283 — The words the Quiz screen, its sections and its model write that the glossary doesn't have.

**Features/Results/**

- `ResultsButtonsSection.swift` · 44 — Results' ways out, docked at the bottom: Drill these again when something was missed, Same setup again, Done.
- `ResultsByQuestionSection.swift` · 47 — Results' By question: each question kind the session judged, by its label, with a meter and right over answered.
- `ResultsCopy.swift` · 73 — The words Results' screen and sections print that the glossary doesn't have: its title, its section labels, its links and its counts in words.
- `ResultsMissCard.swift` · 109 — One miss card: the word and its reading, what was said beside what was right, the tip, and a way into the table.
- `ResultsMissSentence.swift` · 43 — One sentence of a miss card: muted English, each answer it names set apart in ink, an Arabic answer in the Arabic face.
- `ResultsMissesSection.swift` · 30 — Results' misses: the heading that counts them, and a card for each, in the order asked.
- `ResultsModel+Misses.swift` · 109 — How Results reads one wrong answer: the word it was about, what was said beside what was right, and its tip.
- `ResultsModel+Said.swift` · 79 — How a miss card says what was given beside what was right: one sentence for a choice, one per row for a parse card, and its tip's line.
- `ResultsModel+Types.swift` · 132 — The values the Results model hands its screen: a miss, what was said in it and how its sentence reads, a vocabulary entry and a way out.
- `ResultsModel.swift` · 186 — What Results shows of a finished quiz run: the score, the misses, By question, the vocabulary, the streak and the ways out.
- `ResultsScoreSection.swift` · 31 — Results' score line: the words right over the words answered, with the setup that produced it beside it.
- `ResultsScreen.swift` · 180 — Results, the quiz cover's last page: the score, the misses first, By question, the vocabulary, the streak and the ways out.
- `ResultsStreakLine.swift` · 25 — Results' streak line: one muted line, not a badge, or nothing when there is no streak to tell.
- `ResultsVocabularySection.swift` · 54 — Results' vocabulary: each word the session asked about, beside its reading, a rule between rows.
- `ResultsWording.swift` · 127 — The words Results writes from its model that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

**Features/Home/**

- `AppModel+Home.swift` · 19 — Home's model, as the app makes it from its history, its verbs and its quiz cover.
- `HomeDrillListSection.swift` · 35 — Home's other two drills, as a quiet list under the one in front.
- `HomeHeroSection.swift` · 24 — Home's drill in front: its card, its two pills and its Start.
- `HomeModel+Types.swift` · 83 — The values Home's model hands its sections: each read of history, the stat strip's numbers, the drill in front, and why a drill can't start.
- `HomeModel.swift` · 199 — What Home shows: the numbers read from saved history, the drill in front, and the quotation.
- `HomeQuote.swift` · 62 — One of the quotations Home shows under its drills, and the bundled file they are read from.
- `HomeQuoteSection.swift` · 16 — Home's quotation, set as type under the drills.
- `HomeScreen.swift` · 67 — The Home tab.
- `HomeStatsReads.swift` · 33 — The five reads Home makes of saved history, each a function so a test can make one fail.
- `HomeStatsSection.swift` · 41 — Home's stat strip: the three numbers and the weakest question, or "No drills yet".
- `HomeWording.swift` · 160 — The words Home writes that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

**Features/More/**

- `AppModel+More.swift` · 16 — The More tab's model, as the app makes it from its own settings.
- `EngineReadState.swift` · 39 — Whether each verb type's engine has been read by the owner, as recorded. Only in a debug build.
- `MoreAboutSection.swift` · 59 — About the app: the fonts' licences and the version.
- `MoreDebugModel+Types.swift` · 24 — The values the debug page's model hands to it. Only in a debug build.
- `MoreDebugModel.swift` · 55 — What the debug page shows: the developer levers, and where each verb type's words come from. Only in a debug build.
- `MoreDebugPage.swift` · 92 — The debug page: the developer levers, and each verb type's engine. Only in a debug build.
- `MoreDebugSection.swift` · 29 — The More tab's way to the debug page. Only in a debug build.
- `MoreDebugWording.swift` · 42 — The words the debug page writes. Only in a debug build.
- `MoreHistoryModel+Types.swift` · 41 — The values More's history model hands to the Your data section.
- `MoreHistoryModel.swift` · 86 — More's Your data: how many answers this device stores, and deleting them all.
- `MoreLicencesPage.swift` · 71 — The licence texts of the bundled fonts, opened from More's Licences row.
- `MoreModel+Types.swift` · 83 — The values the More model hands to its screen.
- `MoreModel.swift` · 60 — What the More tab shows: the student's settings, the fonts' licences and the app's version.
- `MoreScreen.swift` · 54 — The More tab.
- `MoreSettingRow.swift` · 27 — One setting as a row: its name, and a segmented control of its values under it.
- `MoreStudySection.swift` · 38 — The student's settings: one row each, with its choices.
- `MoreWording.swift` · 108 — The words the More sections write, kept apart from the views so they can be tested without drawing anything.
- `MoreYourDataSection.swift` · 82 — What the app keeps about the student: the one row that deletes it all.

**Models/**

- `HistoryRecords.swift` · 18 — The saved records the app reads and writes: the current schema version's, by their plain names.
- `HistorySchemaV1.swift` · 27 — The saved history's schema, version 1: the three records it keeps, declared inside it.
- `SavedAnswer.swift` · 45 — One answered question as history keeps it: the whole Answer, when it was given, and its verdicts.
- `SavedSession.swift` · 55 — One quiz session as history keeps it: what started it, its plan, when it ran, and its answers.
- `SavedVerdict.swift` · 83 — One verdict as a row of the stats index: the word's facts, the quiz type, the category, and right or wrong.

**Services/History/**

- `Accuracy.swift` · 20 — Right out of answered, over some verdicts: saved ones, or a run's own.
- `CategoryAccuracy.swift` · 13 — One judgement category's accuracy, over the saved verdicts or a run's own answers.
- `HistoryRecorder.swift` · 107 — The app's recorder for one quiz run: it saves the session, each answer as it is given, and when it ended.
- `HistoryService.swift` · 91 — The one writer of saved history: it opens a session, saves each answer as it is given, closes it, and deletes it all.
- `SavedAnswer+Read.swift` · 19 — Reading a saved answer's bytes back into the Answer they were written from.
- `SavedAnswerReading.swift` · 18 — A saved answer read back: the Answer itself, or the fact that this version can't read it.
- `StatsService.swift` · 162 — Every number Home, Results and More show from saved history, counted from the saved rows each time it is asked.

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
- `ConjugationService+WithEngine.swift` · 36 — A service with one engine the app doesn't use yet, so a test can run it before its group is switched on.
- `ConjugationServiceTests.swift` · 345 — Tests for the conjugation service: what it sends to a conjugator, what it stops before one, and that its checks agree with the exported corpus.
- `CorpusComparison.swift` · 82 — What a service answers, compared with the golden corpus word by word. Shared by the engine parity tests.
- `CorpusComparisonTests.swift` · 152 — What the corpus comparison reports when an engine differs from the corpus by one answer.
- `CorpusLoaderTests.swift` · 248 — The corpus loader and its stand-in conjugator, on corpora small enough to read. The bundled files are checked in StandInTests.
- `DerivedNounAsIfInFormTests.swift` · 212 — A root's derived noun as if it were used in a form, checked against what the JS's made-up root gives.
- `EndingClassTests.swift` · 81 — The past and present ending classes of each slot, and the slots that mark the mood on the last radical. Typed by hand from vocabulary.js, then checked against the sālim endings.
- `ExportedVocabularyTests.swift` · 139 — Checks the vocabulary enums against the two JSON files: every type, form, bab, chart shape, slot and derived-noun key in the files must decode into an enum, and no enum case may go unused by the data.
- `GoverningParticleTests.swift` · 32 — The governing particles: each one's Arabic and the mood it forces, typed out from meaning-service.js.
- `GrammarTypesTests.swift` · 65 — The marks, and the shapes the grammar tables are written in.
- `HamzaSeatingTests.swift` · 251 — Tests for HamzaSeating. Each input is a word as an engine builds it, with its hamza bare; each expected word is what the JS seatHamzas gives for that input. Words are compared scalar by scalar.
- `LexiconTests.swift` · 217 — Tests for the lexicon: classify, the real roots.json, and the loader's refusals.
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
- `SalimEngineTests.swift` · 223 — The sālim engine, through the public service. The hand-typed words are the sālim ones from the JS smoke test (test/smoke.mjs, the `cases` list), typed there independently of the template constants, and ported unchanged.
- `SalimGrammarTests.swift` · 203 — The sālim tables, read directly. The stem checks are the ones in the JS smoke test (test/smoke.mjs, "The two seams every future conjugator will lean on"), ported one for one.
- `SalimParityTests.swift` · 59 — The sālim engine against the golden corpus, which is what the JS engine produced for the same lexicon. The exit for the sālim unit: zero difference.
- `ServiceFixtures.swift` · 118 — Shared by the conjugation tests: a stand-in conjugator, a service built from stand-ins, and small roots made in code.
- `StandInTests.swift` · 160 — The service built by `load()`, checked against the bundled corpus: every cell the JS service answered is answered the same way here. Then the stand-in itself, tried as each group's engine, against the same cells.
- `TemplatesTests.swift` · 229 — The steps every engine takes on a word. Expected words are typed out here as scalars (the marks in order), so a mark in the wrong place shows.
- `TestResources.swift` · 36 — Shared by the tests that read the bundled JSON files.
- `VocabularyTests.swift` · 204 — Tests for the vocabulary enums. The raw values and their order are pinned as literals, so changing one fails a test (saved data depends on them). ExportedVocabularyTests checks the same enums against the JSON files.
- `WithEngineTests.swift` · 88 — An engine tried through `withEngine` before the app uses it.

## Tests — SarfQuiz

`ios/Packages/SarfQuiz/Tests/`

**SarfQuizTests/**

- `AnswerStorageTests.swift` · 132 — How an answer is saved, one sample per response mode, with its question embedded whole.
- `AnswerVerdictsTests.swift` · 122 — An answer's verdicts: one per parse row, filed under its axis, or one for the whole question, filed under its category.
- `BundledCorpus.swift` · 37 — The roots hash SarfCore's bundled golden-corpus.json carries, for a parity test to tell a stale dump from a wrong answer.
- `ChartCellSummaryTests.swift` · 22 — A pool's chart cells, summed up: how many, and every value each fact takes.
- `ChoiceRuleTests.swift` · 50 — The four choice kinds' rules: one pick each, and how many wrong options, as the JS builders count them.
- `ConfusionTests.swift` · 93 — An answer's wrong verdicts as the tips read them: one per wrong parse row in card order, or the whole question's.
- `ConjugationServiceDerivedNounsTests.swift` · 61 — The derived nouns a verb makes: in type order, each one the service's, none it doesn't have.
- `CountedSetupTests.swift` · 272 — A count as the counter will hand it out: its pool, what it asks, how many, the plan it counted, and whether it gives nothing.
- `CoverPublicAccessTests.swift` · 44 — What the app makes, reads and calls of the quiz cover, through a plain import: one made internal, or renamed, stops this building.
- `DerivedFormQuestionTests.swift` · 215 — Which form it is from: a derived noun on the card, and forms that would write a different noun to choose from.
- `DerivedKindQuestionTests.swift` · 158 — Which derivative it is: a derived noun on the card, and the three noun types to choose from.
- `DerivedNounSummaryTests.swift` · 18 — A pool's derived nouns, summed up: how many, which kinds, and which forms they come from.
- `DerivedNounTests.swift` · 17 — A derived noun: which noun it is, and the word.
- `DerivedPickQuestionTests.swift` · 212 — Pick the derivative: the verb and the noun wanted on the card, the noun among up to three near misses.
- `DerivedQuestionFromSomeVerbTests.swift` · 92 — The derived-noun questions' shared draw: verbs from the pool, up to 60, until one carries the question.
- `DerivedQuestionParityTests.swift` · 340 — The three derived-noun questions about every verb of two standard plans, and where they give up, are the JS's (Fixtures/derived-questions.json), handed the JS's random numbers.
- `DerivedQuestionPartsTests.swift` · 88 — What the derived-noun questions say alike about their noun: its word spec, its verb's gloss and name, its English.
- `DerivedQuestionSamples.swift` · 101 — The pools, verbs and questions the derived-noun builders' tests ask about.
- `DerivedQuestionSmokeTests.swift` · 122 — The derived-noun questions' assertions from web-prototype/test/smoke.mjs, ported as they are.
- `DrawRequirementTests.swift` · 103 — What a parse row needs of the drawn word: the other voice exists, and another slot is spelt differently.
- `DrawnWordTests.swift` · 44 — A drawn word: its chart cell, the word the engine wrote, and the same cell as keys.
- `DrillPresetNoWordTwiceTests.swift` · 51 — A Home drill never shows a word twice, even from a pool of one verb whose cells share spellings.
- `DrillPresetPlanParityTests.swift` · 140 — Each Home drill's plan against the JS's (Fixtures/drill-plans.json), for four lists of playable types, and the words its pool holds.
- `DrillPresetPlanSmokeTests.swift` · 130 — The drills' assertions from web-prototype/test/smoke.mjs, ported as they are: each drill drawn as Home draws it.
- `DrillPresetPlanTests.swift` · 137 — Each Home drill's plan, and each drill started as Home starts it: its pool walked, drawn by the run's drawing start.
- `DumpedPlan.swift` · 30 — One plan in a JS dump under the Fixtures folder, under the JS's own names, and the QuizPlan it stands for.
- `EnglishAgreementTests.swift` · 34 — How English agrees a verb with each of the fourteen pronouns, typed out.
- `EnglishVerbTests.swift` · 89 — How a form's gloss and English parts become the pieces a reading is built from.
- `Fixture.swift` · 21 — Reads the JS dumps in Fixtures/, for the tests that check SarfQuiz against them.
- `FixtureTests.swift` · 24 — The Fixtures folder reaches the test bundle, and asking for a file that is not there fails the test.
- `FromMeaningQuestionParityTests.swift` · 266 — The match-the-meaning question is the JS's (Fixtures/from-meaning-questions.json), handed the JS's random numbers.
- `FromMeaningQuestionPropertyTests.swift` · 165 — What holds for every match-the-meaning question, over many seeded draws from many plans.
- `FromMeaningQuestionSmokeTests.swift` · 167 — The match-the-meaning assertions from web-prototype/test/smoke.mjs, ported as they are.
- `FromMeaningQuestionTests.swift` · 277 — The match-the-meaning maker on words chosen here: its prompt, its options, its sentence, and when it makes none.
- `GradingSmokeTests.swift` · 157 — smoke.mjs's grading assertions, ported with their own words: strict typed grading, and a parse card judged row by row.
- `GradingStopTests.swift` · 128 — grade() stops the app on a submission the screen can't send: one exit test per stop.
- `GradingTests.swift` · 255 — grade() on picks: one pick takes any right option, many picks exactly the right set, for a choice and a parse row alike; picks are saved in the order shown.
- `GradingTypedTests.swift` · 143 — grade() on a typed word: surrounding space and Unicode form don't count, every letter and ḥaraka does, and divergeAt says where.
- `LiveRulePoolTests.swift` · 116 — A live rule over a pool: always live, or live while its own fact takes two values; asked of the wrong pool, it stops.
- `MeaningParityTests.swift` · 140 — Every English reading the JS gives (Fixtures/meanings.json) is the one MeaningService gives, for every word there is.
- `MeaningServiceTests.swift` · 182 — The English readings and the governing particles, with smoke.mjs's meaning cases ported as they are.
- `OptionKeyTests.swift` · 64 — How an option key is saved: one field named after its case, for each of the seven.
- `ParseAxisLiveParityTests.swift` · 112 — The parse rows live and retired in each standard plan, with each one's reason, are the JS's (Fixtures/plan-pools.json).
- `ParseAxisRuleRowPropertyTests.swift` · 218 — What holds for every parse row of every drawn word: a right chip, chips of its own kind, and the right readings.
- `ParseAxisRuleRowTests.swift` · 399 — Each parse row asked of one word, typed out: its chips in order and which are right.
- `ParseAxisRuleTests.swift` · 47 — The five parse rows as rules, typed out: their order, how each is picked, when each is live, and what each needs of the draw.
- `ParseAxisRuleTwoTenseRowTests.swift` · 149 — The Voice and Iʿrāb rows of a word spelt alike in two tenses: they name every reading's value, as the doer row does.
- `ParseAxisSmokeTests.swift` · 100 — The parse rows' assertions from web-prototype/test/smoke.mjs, ported as they are: the voice and iʿrāb rows.
- `ParseQuestionParityTests.swift` · 206 — The parse card Swift makes for each word the JS drew (Fixtures/parse-questions.json) is the JS's card.
- `ParseQuestionPropertyTests.swift` · 314 — What holds for every parse card the entry draws: every live row, a right chip on each, the doer's spelling, every reading.
- `ParseQuestionSmokeTests.swift` · 204 — The parse card's assertions from web-prototype/test/smoke.mjs, ported as they are: what every built card carries.
- `ParseQuestionTests.swift` · 313 — The parse card for chosen words, typed out: its prompt, rows and explanation; and what its entry draws.
- `ParseReadingsTests.swift` · 321 — The readings a parse card's sheet lists, for chosen words: every reading the card grades right, the drawn cell's first.
- `ParseRows.swift` · 41 — What the grading tests read off a parse card: its rows, its answer's row judgements, and the picks that get every row right.
- `PlanDraftAppliesTests.swift` · 71 — Which chart rows can apply to a Practice draft: voice while a tense other than the amr is ticked, iʿrāb with the muḍāriʿ, the chart scope for every type but Derived nouns.
- `PlanDraftParityTests.swift` · 126 — The Swift draft against the JS one (Fixtures/draft-plans.json): the plan on first open, and after each chip of the Practice screen is tapped once.
- `PlanDraftTests.swift` · 192 — The Practice draft: where it starts, what each control changes, and the plan it makes.
- `PlanRestoreTests.swift` · 122 — A saved plan coming back: what is kept, what is left out and reported, and what can't be read at all.
- `PoolParityTests.swift` · 129 — The pool the walk makes for each standard plan is the JS's (Fixtures/plan-pools.json): as many verbs, as many words, and every value they take.
- `ProduceQuestionParityTests.swift` · 133 — The write-the-word question the maker asks about each word the JS drew is the JS's (Fixtures/produce-questions.json).
- `ProduceQuestionSmokeTests.swift` · 109 — The write-the-word assertions from web-prototype/test/smoke.mjs, ported as they are, asked of the questions the stream deals.
- `ProduceQuestionStopTests.swift` · 43 — Write the word stops the app on a word no draw can give: one from a form its root isn't used in, or of a verb with no citation.
- `ProduceQuestionTests.swift` · 197 — The write-the-word builder: three questions typed out, the entry's draw, and what every question it makes holds.
- `QuestionCountPoolTests.swift` · 80 — A pool's question count: words for a parse session, words × live kinds otherwise, and zero when nothing is live.
- `QuestionCountTests.swift` · 14 — How many questions a pool can give, and the unit the setup bar names.
- `QuestionDispatchTests.swift` · 130 — Dispatch asks the parse builder with every live row, or one live kind's own builder, and decides nothing itself.
- `QuestionRuleTests.swift` · 63 — The kinds of question outside the parse card as rules, typed out: one per kind, and when each is live.
- `QuestionSamples.swift` · 263 — Five sample questions, one per prompt kind and covering every response mode, with the JSON each is saved as.
- `QuestionSourceTests.swift` · 29 — The three ways a run gets its questions, each keeping what it was made with.
- `QuestionStorageTests.swift` · 104 — How a question is saved, one sample per prompt kind, typed out key by key.
- `QuestionStreamNextTests.swift` · 148 — A stream's next question: none of the last 30 again, dry after 250 failures, and a parse row dropped only where no word fits.
- `QuestionStreamSmokeTests.swift` · 36 — The stream checks from web-prototype/test/smoke.mjs, ported as they are: a set length is drawn whole, an endless stream keeps going, and every card is complete.
- `QuestionStreamTests.swift` · 29 — What a stream remembers between questions, by name, and its two numbers, from quiz-run.js.
- `QuestionVocabularyTests.swift` · 89 — The saved ids of the question vocabulary, typed out, and how they map onto each other.
- `QuizCoverFlowTests.swift` · 182 — The quiz cover from Start to Done: each intent ends the run, moves the page or closes the cover, and each run's recorder hears it.
- `QuizCoverPageTests.swift` · 31 — Each page of the quiz cover keeps the run it shows, and says which screen it is.
- `QuizCoverSamples.swift` · 88 — What the quiz cover's tests share: two runs made by hand, a starter whose runs keep nothing, and a cover on each page.
- `QuizCoverStopTests.swift` · 77 — The quiz cover stops the app on an intent it can't do: one for the other page, a finish with a question left, a drill of no misses.
- `QuizCoverTests.swift` · 83 — A new quiz cover shows the questions of the run it was given, keeps its starter, and is one showing, told apart by itself.
- `QuizPlanTests.swift` · 156 — A plan's charts, and how a plan is saved.
- `QuizRunAnsweringTests.swift` · 212 — Picking, typing, checking, going on and ending: each intent changes what it should, and history hears each answer at once.
- `QuizRunObservationTests.swift` · 36 — A view that read the run is told when an intent changes what it read: every field an intent changes is observed.
- `QuizRunSamples.swift` · 112 — What the quiz run's tests share: two plans, a pool, a run made by hand, a clock, two answers, and the right picks.
- `QuizRunStartTests.swift` · 220 — The two starts: a set length drawn at once, endless one at a time, given questions as they were, and the session opened.
- `QuizRunStarterStartTests.swift` · 76 — The run starter's two starts: each hands its run a new recorder, the random source and the clock, and a pool that gives nothing starts nothing.
- `QuizRunStarterTests.swift` · 41 — A run starter keeps the three things every run is handed (how to make its recorder, the random source, the clock), and has two starts.
- `QuizRunStopTests.swift` · 304 — A mistake in the code that drives a run stops the app, each with its own message; none of the stops is an assertion.
- `QuizRunTests.swift` · 192 — A run made by hand keeps every field it was made with, and what the screens read is read off them.
- `QuizScoreTests.swift` · 20 — A run's score: words right out of words answered, and the ones wrong read off them.
- `QuizTermsTests.swift` · 111 — The words the quiz gives its own ids, typed out from the spec (03-practice.md, questions.md, 02-quiz.md).
- `QuizTypeTests.swift` · 18 — The four quiz types' ids are saved in every answer, so each is typed out here.
- `RandomSourceTests.swift` · 47 — What every random source must be: a generator the standard shuffles take, and safe to hand to another thread.
- `RecentQuestionTests.swift` · 87 — What makes two questions the same for the stream: the same kind showing the same word.
- `RecorderKeepingALog.swift` · 42 — A recorder for tests that keeps a line for each thing a run tells it, and what it was told.
- `RelevanceDecideTests.swift` · 253 — Relevance decided from a pool: which parse rows or kinds are live, which retire and why, and what stops it.
- `RelevanceParityTests.swift` · 145 — Relevance and the count are the JS's (Fixtures/plan-pools.json): every rule of both registries, and each standard plan's verdicts.
- `RelevanceSmokeTests.swift` · 136 — Relevance's and the count's assertions from web-prototype/test/smoke.mjs, ported as they are.
- `RelevanceTests.swift` · 79 — What a pool is worth asking, as the setup bar reads it: the same shape for a parse card and for the other kinds.
- `ReplayedRandomNumbers.swift` · 40 — A random source for tests that hands out recorded numbers, in order, each read as the prototype read it.
- `RulesStopsTests.swift` · 37 — A stop in Sources/SarfQuiz/Rules is a preconditionFailure or a fatalError, never an assertion, which a release build drops.
- `RunConcurrencyTests.swift` · 50 — Where the run's types may live: the run is observed on the main actor, so is every recorder, and the rest can go to another thread.
- `RunPools.swift` · 110 — The pools the run's drawing tests draw from: plans walked over the bundled lexicon, and three pools made by hand.
- `RunPublicAccessTests.swift` · 47 — What the app reads and makes of a run, through a plain import: a read or an init made internal stops this building.
- `SavedJSON.swift` · 32 — How the storage tests write and read a saved value: sorted keys and readable dates, so the same value is always the same text.
- `SeededRandomSourceTests.swift` · 41 — The seeded source: SplitMix64's own numbers, the same for the same seed, different for another.
- `SendableTests.swift` · 39 — Every pool and rule value is safe to hand to another thread: the pool and relevance are made off the main one.
- `SessionKindTests.swift` · 67 — The saved names of what starts a session, and of Home's three drills, typed out.
- `SessionRecorderTests.swift` · 26 — What a run can tell a recorder, by name, and the recorder that keeps none of it.
- `SetupCounterCountTests.swift` · 132 — A counter's counts: each standard plan's is the JS's, a recount gives what a count gives, and a recount replaced before it starts gives nothing.
- `SetupCounterSmokeTests.swift` · 72 — The Practice count's assertions from web-prototype/test/smoke.mjs, ported as they are, through the counter.
- `SetupCounterTests.swift` · 38 — A counter keeps the lexicon and the service it walks with, and can be handed to another task.
- `ShuffledFromTheEndTests.swift` · 37 — The shuffle the derived-noun builders use: from the last position down, its order fixed by its numbers.
- `SingleCorrectTests.swift` · 128 — singleCorrect: one right option among wrong ones, each offered once in a shuffled order, answered with one tap.
- `StandardError.swift` · 19 — What a process an exit test stopped wrote to standard error, as text.
- `SteppingRandomSource.swift` · 19 — A random source for tests that steps through a fixed sequence, so every run gets the same numbers.
- `SubmissionBlankTests.swift` · 15 — A question comes on screen with nothing picked or typed, in its own response mode.
- `SubmissionTests.swift` · 27 — What the quiz run hands grade(): the picks as sets, so the order of taps is not part of them.
- `SystemRandomNumberGeneratorTests.swift` · 24 — The app's random source: the system's generator is one, and the standard shuffles take it.
- `TermsTests.swift` · 205 — The names the screens label things with. Each is typed out here from the design, the spec or glossary.js, so a changed word shows.
- `TipLookupSweepTests.swift` · 162 — Every builder's questions answered right and wrong, part right included, as smoke.mjs does, and their tips looked up.
- `WordPoolDrawTests.swift` · 154 — The draw: a real cell of the pool, meeting every requirement it was asked for, the same for the same seed.
- `WordPoolTests.swift` · 84 — A pool as the walk will hand it out: its plan, its verbs, what it holds, its service and how many words.
- `WordPoolWalkTests.swift` · 151 — The walk: which verbs a plan admits, how many real words they make, and which values those words take.
- `WordSpecTests.swift` · 146 — A word's identity, made from real roots, read one fact at a time, and saved and read back.

## Tests — Awzan

`ios/AwzanTests/`

**(top level)**

- `AnswerBenchTests.swift` · 15 — The answer components' gallery pages: the names scripts pass to show each one alone.
- `AnswerCrossFadeTests.swift` · 24 — The answer's cross-fade: 120ms for an answer, nothing under reduced motion or for a chip that is choosing.
- `AnswerDiffTests.swift` · 100 — The typed-answer diff: which cluster is marked on each line, the tint behind it, and each line's label in its mark's colour.
- `AnswerOptionButtonTests.swift` · 191 — What an answer option decides and prints: a button only until graded, its particle red only once graded, its fill, lift, mark, box, strike and word, its lone Arabic on the right, its 60pt.
- `AnswerPickingTests.swift` · 38 — Whether an answer shows a tick box, and what VoiceOver calls it, on a one-pick or a many-pick set.
- `AnswerSheetTests.swift` · 217 — The answer sheet: the readings line, the note's semibold names, the tips and their one lightbulb, the verdict's mark and colour, Full table, the diff slot, and its two heights.
- `AnswerStateTests.swift` · 136 — The six answer states: which one an answer is in, and the look of each on an option and on a chip. The expected looks are bundle.css's option and chip states.
- `AnswerStateVerdictTextTests.swift` · 18 — How an answer's verdict word is printed: `· missed` after a label, `missed` alone.
- `AnswersThisWeekTests.swift` · 71 — This week: the rows answered on today's local day or the six before it, by the reader's calendar.
- `AppModelHistoryStoreTests.swift` · 99 — The app model's store of saved history: one store, kept on the device in `Application Support/default.store` and saved to, of history's first schema, the store its history service saves into, and a store that can't be opened stopping the startup.
- `AppModelHomeTests.swift` · 58 — Home as the app makes it: a fresh app has no drills yet, and a drill started from Home goes up on the cover as that drill, then shows on Home once the cover closes.
- `AppModelMoreTests.swift` · 57 — How the app makes the More tab's models: from its own settings and its own history, so what More saves or deletes is what the rest of the app reads. Nothing here draws anything.
- `AppModelOpenQuizTests.swift` · 72 — A tab opens a quiz through the app model: a pool that gives nothing puts nothing up, and a run that does goes up on the cover, saving each answer to history.
- `AppModelPracticeStartTests.swift` · 49 — Practice's Start through the app model's openQuiz, as the screen calls it: the cover goes up on a run saved as custom, or endless for the ∞ length.
- `AppModelPracticeTests.swift` · 60 — How the app makes the Practice tab's model: the first-open draft at the settings' length, the app's playable types, and the counter's recount.
- `AppModelQuizTests.swift` · 55 — The app model holds the quiz cover on screen, at launch there is none, other files set it, a change to it is seen, and a tab opens one with a pool and a kind.
- `AppModelTests.swift` · 138 — The app's shared model: the verbs it loads, which types are playable, and the tabs. Nothing here draws anything.
- `AppRootLaunchQuizTests.swift` · 41 — AWZAN_QUIZ opens a quiz of the quiz type it names over the first-open verbs; without it, no quiz is up.
- `AppRootLaunchTabTests.swift` · 53 — The names AWZAN_TAB accepts, and the tab each opens. Nothing here draws anything.
- `AxisGroupTests.swift` · 77 — What an axis group draws: an `under` group sits 22pt in, behind a 2pt rule in `line` 8pt from the edge; a graded row's mark; a hint under the chips.
- `ChartScopeTests.swift` · 165 — What the chart scope draws: chips disabled in place with their choice shown, Tense, Iʿrāb behind its rule, then Voice, every chip, the note, the hint, the count and its words.
- `ChipRoleTests.swift` · 124 — The chip's two roles: choosing keeps the look Tables' chips have always had; answering takes the six answer states on the chip surface, with a tick box on a many row.
- `ChipTests.swift` · 100 — What a chip draws: 40pt high in every role, a tick box on a many row before grading, its verdict after the label once graded and in the mark's colour, a wrong pick's strike, and a chip the set lacks dimmed.
- `DayStreakTests.swift` · 159 — The day streak: local days in a row with an answer, counted back from today, by the reader's calendar.
- `DesignSystemGalleryTests.swift` · 63 — The design-system gallery's pages: the names AWZAN_GALLERY accepts, and what each page shows. Nothing here draws anything.
- `DrillCardTests.swift` · 116 — What a drill card draws: every text it is given, top to bottom in order, the title's Arabic beside it, a filled Start that a reason disables, the reason under it, and both pills.
- `FullTablePeekTests.swift` · 27 — The table peek: its heading, the citation then which chart, and the dimmed quiz that goes back when tapped.
- `HandBuiltAnswer.swift` · 28 — One answer of a hand-built history: when it was given, and the verdict of each of its rows.
- `HandBuiltHistory.swift` · 76 — A saved history built by hand in an in-memory store, through the records' own inits, so a stat reads exactly the rows a test names.
- `HeldRecount.swift` · 102 — A recount a test lets through plan by plan, so it chooses which count lands first, and guards that stop a lost recount or a Start left waiting from hanging a test.
- `HistoryContainer.swift` · 73 — An empty saved history in memory, and the words its tests file verdicts under.
- `HistoryRecorderTests.swift` · 266 — The history recorder hooked to a quiz run: each answer saved as it is given, a session with none never saved, the two replays saved as theirs, and a failed save that leaves the run going on.
- `HistoryRoundTripTests.swift` · 69 — What the writer saves is what the stats count: Home and More after one card, and again after Delete my history.
- `HistorySchemaTests.swift` · 112 — The saved history's stored names: its version, its entities, every column and every link, typed out.
- `HistoryServiceTests.swift` · 272 — The history writer in an in-memory store: a session is saved with its first answer, each answer at once with a row per verdict, and Delete my history removes everything.
- `HistoryStoreTests.swift` · 111 — The three saved records in a store: a parse card's five rows share one answer, a raw-value column can be queried, and deleting cascades.
- `HomeModelDrillTests.swift` · 124 — Home's drills over the real lexicon: each Start opens its drill's own pool as that drill, a drill with no word or no question says why and opens nothing, a second tap waits, and a setting that changes the plan walks again.
- `HomeModelTests.swift` · 145 — Home's model over an in-memory store: nothing read before Home is shown, "No drills yet" with no history, the numbers and the last drill after a session, and a failed read leaving only its own figure out.
- `HomeQuoteTests.swift` · 34 — The quotations Home shows: the app's bundled quotes.json decodes to every one, each with a known kind.
- `HomeRig.swift` · 67 — Home models over a hand-built history and the real lexicon and service, their clock stopped on one day, for the Home model tests.
- `HomeStatsSectionTests.swift` · 22 — Home's weakest row: the question's label and its accuracy, in words and for the meter, and no row while there is none to name.
- `HomeWordingTests.swift` · 60 — Home's own words: each drill's name and line as the spec writes them, the kicker for each drill in front, a figure or a dash, an accuracy in whole percent, and a quotation's kind.
- `LastDrillPresetTests.swift` · 71 — Home's hero: the drill of the latest session a Home drill started, whatever was played since.
- `ListGroupTests.swift` · 50 — What a list group draws: a bordered raised box, with one hairline across between each two rows and none after the last.
- `ListRowTests.swift` · 54 — What a list row draws: at least 64pt high, its subtitle under the title, its Arabic after the title, and a faint chevron at its right edge.
- `LocalClock.swift` · 34 — Calendars in named time zones, and the instants their wall clocks show, for the tests that cross a local midnight.
- `MeterWeightTests.swift` · 24 — The meter's two weights: how tall each is, and what fills it.
- `MidadButtonStyleTests.swift` · 85 — The button kinds' sizes and colours: which are full width, how tall each is, which is a link, and each one's label, fill and border, enabled and disabled.
- `MoreDebugModelTests.swift` · 85 — The debug page's model: the developer levers, each changeable, and each verb type's backing and recorded read. Nothing here draws anything.
- `MoreDebugWordingTests.swift` · 31 — The words the debug page writes: each backing, each recorded read, and the names on the page and on its row.
- `MoreHistoryModelTests.swift` · 160 — More's Delete my history over an in-memory store: the count the row shows, the true count asked before a delete, every session and answer gone after it, and a failed count or delete saying so. Nothing here draws anything.
- `MoreModelTests.swift` · 174 — The More model: which settings rows it lists, what choosing does, the fonts' licences and the version. Nothing here draws anything; each control's taps are checked here instead.
- `MoreStudySectionTests.swift` · 53 — The Study section's segmented controls: what each shows selected, and what a tap on a segment saves. Nothing here draws anything.
- `MoreWordingTests.swift` · 113 — The words and options the More sections write: the labels, a row's segments, the Licences subtitle, the version, and Delete my history's row and question.
- `OverallAccuracyTests.swift` · 46 — All-time accuracy: right rows out of all rows, and none at all before the first answer.
- `PackageLinkTests.swift` · 21 — The packages the app's tests import are linked into the tests as well as the app, so each one is a framework of its own that both load.
- `ParadigmGridLayoutTests.swift` · 55 — The paradigm grid's two layouts: rows, spans, where the person changes, and where each cell goes.
- `ParadigmGridTests.swift` · 169 — What the paradigm grid draws: a cell's fill, its columns, heads, rules and span, a hit outlined in select, never the sign.
- `PillTests.swift` · 18 — The pill's height: 30pt with its Arabic or without, so a row of pills is even.
- `PixelShare.swift` · 64 — How much of a drawn view, or of one part of it, is one colour, for looks whose colour a blended text edge can also make.
- `PlanDraft+Tenses.swift` · 20 — A first-open Practice draft with only the tenses a test names, for the tests of what applies to it.
- `PracticeChartScopeSectionTests.swift` · 189 — The chart scope's three axes from the draft: labels, notes and the amr's hint, which axes apply, chips in each axis's order keeping their choice, each tapping its own value; the chart count read off the draft; each axis drawn in its place, its chips tapping through to the draft; and no scope for Derived nouns.
- `PracticeFormSectionTests.swift` · 45 — The form chips: every form the engine conjugates, in form order, numeral and wazn, ticked from the draft, each toggling its own form.
- `PracticeHomeBenchTests.swift` · 15 — The Practice and Home components' gallery pages: the names scripts pass to show each one alone.
- `PracticeModelChartsInScopeTests.swift` · 54 — The charts the Practice draft adds up to, read at once from the draft, before the recount of a tap lands.
- `PracticeModelRecountTests.swift` · 263 — The Practice model's recounts: the count shown until a newer one lands, an older one dropped, a cancel, a setting caught, and Start's count.
- `PracticeModelStartTests.swift` · 137 — Start: it waits for the draft's count and plays its pool, as custom or endless; Write the word with no Arabic keyboard opens nothing; a start that draws no question says so until the draft changes; a second tap while one waits does nothing.
- `PracticeModelTests.swift` · 142 — Each Practice control changes the draft as PlanDraft does, then recounts it with the counter, as the app does.
- `PracticeQuizTypeSectionTests.swift` · 41 — The quiz-type cards: four, two to a row, in the quiz types' order, the draft's one chosen, each choosing its own type.
- `PracticeRig.swift` · 50 — Practice models built on the real lexicon and the bundled corpus, as AppModel makes one, for the Practice tests.
- `PracticeSetupBarSectionTests.swift` · 214 — The setup bar from a real count: the count in its unit, the live kinds in the rules' order or the line to widen, the line for a start that drew no question, each retired kind with its rule's reason, the lengths, the length row's reads and taps, each word drawn in its place, and the drawn bar's length row and Start tapped.
- `PracticeVerbTypeSectionTests.swift` · 83 — The verb-type chips: a chip for each group with a playable type, in the groups' order, picked from the draft, each toggling its own group; the rest named in one sentence.
- `PracticeWordingTests.swift` · 77 — Practice's own words: the title, the section and bar labels, the sentence naming the verb types that come later, the setup bar's count, the chart count, the line for a start that draws nothing, and the Arabic keyboard sheet.
- `PromptCardTests.swift` · 92 — The prompt card's two sizes, the derived verb's and the root tiles' sizes, and the rule that no letter on it is the sign's red.
- `QuizBarTests.swift` · 103 — What the quiz bar draws: the ticks in their fills, left to right, the count, no right or wrong; the endless score; its height.
- `QuizBarTickTests.swift` · 40 — The quiz bar's ticks: done, now and upcoming by place, never right or wrong.
- `QuizComponentsBenchTests.swift` · 27 — The quiz components' gallery pages: the names scripts pass to show each one alone.
- `QuizCopyTests.swift` · 126 — The Quiz screen's own words: the bar's count, the rows-missed line, the diff's note, a quoted reading, a tip's line, the chart's label, and the button and alert words.
- `QuizDerivedRequestPromptTests.swift` · 42 — A pick-the-derivative question's prompt card: the verb, the gloss quoted, and the noun wanted as pills.
- `QuizDerivedWordPromptTests.swift` · 13 — A which-derivative or which-form question's prompt card: the noun as it is, and its gloss quoted.
- `QuizLengthChoicePlanLengthTests.swift` · 24 — Each Settings quiz length, as the plan's length it stands for.
- `QuizMeaningPromptTests.swift` · 17 — A match-the-meaning question's prompt card: the reading quoted, and the root's tiles.
- `QuizModelAnswerAreaTests.swift` · 209 — The Quiz model's answers, word for word: each chip's and option's label, each row's place and note, and every look before and after Check.
- `QuizModelAnswers.swift` · 81 — Answering whatever question a Quiz model has on screen, right or wrong, the way a student taps it.
- `QuizModelBarTests.swift` · 103 — The Quiz model's bar: ticks and a count for a set length, the score for endless, the rows the session dropped, and whether ✕ asks first.
- `QuizModelQuestions.swift` · 186 — Questions written out by hand for the Quiz model's tests, so each label, look and sentence can be checked word for word.
- `QuizModelRuns.swift` · 125 — Quiz runs for the Quiz model's tests: seeded runs drawn from the bundled lexicon, runs of given questions, and one that drops Voice.
- `QuizModelSheetTests.swift` · 167 — The Quiz model's answer sheet, word for word: the verdict, the rows missed, the readings, a typed miss, the tips, the chart and Continue.
- `QuizModelTests.swift` · 302 — The Quiz model over a seeded question of every kind: what it shows before Check, after a right answer and after a wrong one.
- `QuizPeekModelTests.swift` · 65 — The Full table peek's model: the verb's citation, the chart's label, and every cell of the chart in order, the right ones outlined.
- `QuizPromptSectionTests.swift` · 116 — The prompt section draws, for each prompt kind at each size, the card that kind maps to, from its own view.
- `QuizPromptWords.swift` · 27 — The words the Quiz prompt tests are about, on roots of the bundled lexicon.
- `QuizSpecPromptTests.swift` · 107 — A write-the-word question's prompt card: the root's tiles, the gloss quoted, and the cell wanted as pills.
- `QuizTypeArabicKeyboardTests.swift` · 34 — The Arabic keyboard gate, with the installed keyboards handed in: only Write the word waits for it, and any keyboard whose language starts with ar lets it through.
- `QuizWordPromptTests.swift` · 13 — A parse question's prompt card: the word as it is, and its gloss quoted.
- `QuizWordingTests.swift` · 35 — The words the Quiz sections write that the glossary lacks: a quoted meaning, and a root's letters.
- `QuoteTests.swift` · 131 — What a quote draws: the Arabic, then its translation between curly quotation marks, then the source's kind and the source, centred, with no box.
- `ReadOnlyHistory.swift` · 39 — A saved history on disk that can be read but never saved to, so every save fails.
- `RenderedView.swift` · 91 — A view drawn offscreen, for the few tests that check what a view draws.
- `RenderedViewArea.swift` · 37 — How much of a drawn view is one colour, for finding a filled box or a line of faint text.
- `RenderedViewBounds.swift` · 43 — Where one colour sits in a drawn view, for finding which side a part is on and how far it reaches.
- `RenderedViewDifference.swift` · 42 — Where two drawings of one view differ, for finding where a part is drawn and that it is drawn at all.
- `RenderedViewRuns.swift` · 36 — The longest unbroken stretch of one colour across a drawn view, for finding a struck line.
- `RenderedViewSpan.swift` · 36 — Where across a drawn view one colour is found, for finding where a rule or a word sits.
- `RenderedViewSwatch.swift` · 18 — The pixel a colour is drawn as, for checking what one point of a drawn view shows.
- `ResultsAnswers.swift` · 236 — Answers built by hand, one for each kind of question, and a finished run made of them, for the Results model's tests.
- `ResultsByQuestionTests.swift` · 62 — Results' By question, from answers built by hand: a parse card counted once in each row, the rows worst first, and the ties.
- `ResultsMissCardTests.swift` · 25 — What a typed miss's card draws: the letter where the writing first differs, marked on the right word even when the word typed stops short of it.
- `ResultsMissTests.swift` · 152 — A Results miss, from answers built by hand: the word each kind of question was about, what was said beside what was right, the tip, and the chart See the table opens.
- `ResultsModelTests.swift` · 183 — The Results model over seeded runs played to the end: all right, all wrong, a parse session, a written one, an endless one and one with no answers.
- `ResultsRuns.swift` · 93 — Quiz runs drawn from real pools with a seeded source and played to the end, for the Results model's tests.
- `ResultsSaidTests.swift` · 71 — A miss card's sentences, from answers built by hand: what was given beside what was right, each answer a phrase of its own, and the tip's line.
- `ResultsStreakTests.swift` · 49 — Results' day streak: read once from saved history when the model is made, and left out when the read fails.
- `ResultsVocabularyTests.swift` · 106 — Results' vocabulary, from answers built by hand: one entry per root and written word, another form or derived noun its own entry, and no entry without a reading.
- `ResultsWordingTests.swift` · 76 — What Results writes that the glossary doesn't: the setup label for every kind of session, the score, the misses heading, the streak line, and each way out's button.
- `RootTileSizeTests.swift` · 12 — Which root tiles cast a shadow: the small ones in a list row lie flat.
- `RunningTextTests.swift` · 117 — Where RunningText finds the Arabic in an English sentence, and that each run it finds is isolated, in the Arabic ink and size.
- `SampleAnswers.swift` · 111 — Answers made by SarfQuiz's own inits, one per way of answering, for the tests that save them through HistoryService.
- `SavedAnswerReadTests.swift` · 66 — A saved answer read back: the Answer it was written from, or, when this version can't decode it, its time, while its rows still count.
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
- `SheetSurfaceTests.swift` · 32 — The top of the sheet panel: the bar drawn still, the bar as a handle, or no bar.
- `SignTextTests.swift` · 60 — Which letters SignText colours: whole grapheme clusters, by their place in the text.
- `StatStripTests.swift` · 143 — What the stat strip holds and draws: each number over its words in its column, the hairline and the weakest row in order when there is one, its meter, and the empty strip.
- `StoredAnswerCountTests.swift` · 40 — The count Delete my history shows: every stored row, so a parse card is five.
- `StoredValues.swift` · 19 — The values of one type a view holds, found through Mirror, so a test can tap what a section hands its component.
- `TablesRig.swift` · 43 — A Tables model built on the real lexicon and the bundled corpus, for the Tables tests.
- `TablesSearchTests.swift` · 139 — The Tables search: which verbs it lists, in what order, and what a row says.
- `TablesSelectionTests.swift` · 324 — The Tables choices: the verb, its form, the three pickers, the passive, and the table that waits for its button.
- `TablesWordingTests.swift` · 226 — The words and options the Tables sections write: the line over the button, a row's subtitle, the reason under the voice row, the three pickers' segments.
- `TapRecorder.swift` · 20 — The values a Practice section's chips or cards were tapped with, in order, for the tests of what each tap calls.
- `TickBoxTests.swift` · 52 — The tick box: which answer is ticked, its size and colours on an option and on a chip, and its tick. The expected looks are bundle.css's `.sq-option__box` and `.sq-chip__box`.
- `TypedAnswerFieldTests.swift` · 57 — The typed-answer field: what can be checked, and what it draws: once checked the word in the verdict's colours, never greyed; the focus ring only while focused; a box at least 64pt high.
- `TypedAnswerLookTests.swift` · 46 — The typed-answer field's four looks: which one it is in, and the colours and shadow of each. The expected looks are bundle.css's `.sq-input` states.
- `VerdictMarkTests.swift` · 19 — The ✓ and ✕: which symbol each draws, in which colour, and what VoiceOver says.
- `WeakestCategoryTests.swift` · 92 — The weakest category: the lowest accuracy among the categories with enough answers, compared exactly.

*660 files.*
