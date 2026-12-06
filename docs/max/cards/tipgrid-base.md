# tipgrid-base · tip grids beside the old tips, and the Voice row written out in full

*Branch `u/tipgrid-base` · base `e94801c1` · kind: Logic (SarfQuiz only) · merged at `<commit>` (I fill this in at
merge)*

## Needs the owner

1. **Hollow Form I past, the nine shortened pronouns, are none** (قُلْتُ · قِلْتُ, سِرْتُ, نِمْتُ). The maʿrūf opens on
   a ḍamma (قُلْتُ) or a kasra (سِرْتُ, نِمْتُ), and ajwaf yāʾ is the same in both voices (بِعْتُ, which gets the
   written-the-same tip). No one short sign holds across them. The old table gave قُلْتُ · قِلْتُ a tip.
2. **Three places the old table had a tip in one direction only are now none both ways**:
   - Form VIII doubled, the five merged past pronouns: اِشْتَقَّ · اُشْتُقَّ. The majhūl has a ḍamma on the tāʾ and no
     kasra, so the ḍamma-then-kasra tip is false.
   - Nāqiṣ هُمْ in the past, every form: دَعَوْا · دُعُوا. No kasra before the last letter.
   - Forms II–IV nāqiṣ present هُمْ and أَنْتُمْ: يُسَمُّونَ · يُسَمَّوْنَ. The maʿrūf has a ḍamma, not a kasra, so the
     before-the-last-letter tip is false.
3. **Form III doubled present** is spelled the same in both voices (يُرَادُّ) except هُنَّ and أَنْتُنَّ
   (يُرَادِدْنَ · يُرَادَدْنَ). The twelve merged pronouns get the written-the-same tip from the row, so their grid
   cells are none. The two that differ get the before-the-last-letter tip.
4. **Form IX is none** in both tenses. The engine writes no Form IX words.
5. **"Before the last letter" means before the last root letter.** That covers كُتِبَتْ, يُكَتِّبُونَ and the jazm
   يُسَمِّ, where the vowel sits on the last written letter. Hollow Form IV uses ī and ā (يُقِيلُ · يُقَالُ). Is that
   wording clear enough, or should the sentence say "the last root letter"?
6. **Two of your drafts were reworded** to make them true of every word their cells cover:
   - Hollow: "In a Form I hollow verb that keeps its long vowel, …". Your draft did not say which pronouns.
   - Doubled: "In a Form I doubled verb written with a shadda, …". Your draft did not limit it to the merged words.
7. **The ḍamma-then-kasra draft does not say what maʿrūf looks like.** I kept it as you wrote it. A second sentence
   is possible, but the maʿrūf past opens on a fatḥa in Forms I–VI and on a kasra in VII–X. Would one sentence cover
   both, or should the tip stay one-sided?
8. **`Tip.category` is no longer public.** The brief asked that Tip keep only id, english and arabicExample. The app
   never reads it, and the app and its tests still build.

## What was built

| File | What it is |
|---|---|
| `Tips/Tip.swift` | Tip is now id, english and arabicExample. |
| `Tips/TriggeredTip.swift` | The old table's row: tip, category and trigger. Also `Tip.all`, `shown(for:)` and `first(answering:in:)`, all unchanged. |
| `Tips/TriggeredTip+All.swift`, `+QuestionKinds.swift` | The old tables, renamed. Their rows are unchanged. |
| `Tips/TipMistake.swift` | One missed row, read: mixed up, one said for another, left out, several right, spells another tense too, and the three typed-word tests. |
| `Tips/TipTrigger.swift` | Its tests now delegate to TipMistake. |
| `Tips/TipCell.swift` | A cell holds a tip, none, or a split by pronoun. |
| `Tips/TipsByPronoun.swift` | A split with all fourteen pronouns named as fields. |
| `Tips/MissedRowTip.swift` | A missed row's category and its tip. |
| `Tips/Tip+Lookup.swift` | The two public calls, and one switch that sends each category to its table. |
| `Tips/Tables/VoiceTips.swift` | The seven Voice tips, and the Voice lookup. |
| `Tips/Tables/VoiceTips+MixedUpInMadi.swift`, `+MixedUpInMudari.swift` | The two grids, 10 forms by 11 verb types, every cell written. |
| `Tips/Tables/*Tips.swift` (12 others) | Stubs that answer none. |
| `Tests/…/TipGridTests.swift` | The cell check, and a check that the report is current. |
| `ChartWord.swift`, `TipGridReport.swift`, `VoiceTipReport.swift` | Test helpers: every chart word, the report layout, the Voice report. |
| `TipCards.swift`, `TipMistakeTests`, `TipLookupTests`, `VoiceTipsTests` | Card builder and tests. |
| `docs/tips/voice.md` | Generated. Each tip with its words, then the none cells. |

**Public API**:
- `Tip.forEachMissedRow(of: Answer) -> [MissedRowTip]`: every missed row's tip, in card order, no cap.
- `Tip.answering(_: Confusion, in: Question) -> Tip?`: the tip for one row's mistake.
- `MissedRowTip`, which has `category: JudgementCategory` and `tip: Tip`.

**Adding a row**:
1. Fill in `Tables/<Row>Tips.swift`. It returns `TipCell?`, and nil means a hole.
2. Add a test to `TipGridTests` that calls `TipGridReport.holes(in:lookUp:)`.
3. Add a `<Row>TipReport` that builds a `TipLanding` for each word, and pass it to `TipGridReport.text` and `check`.

## Every tip worded

| id | Sentence | Example | Cells | Words |
|---|---|---|---|---|
| `voice-two-tenses` | These letters also spell a word in another tense, so the row takes both readings. | أُكْتِبَ · لَنْ أُكْتِبَ | Checked before the grids: the row takes several voices and the Tense row takes another tense. | 275 |
| `voice-written-the-same` | This word is written the same in both voices. Both are right. | بِعْتُ | Checked before the grids: several voices are right, in one tense. | 302 |
| `voice-before-the-last-letter` | In Forms II, III and IV the prefix has a ḍamma in both voices. Look before the last letter: kasra is maʿrūf, fatḥa is majhūl. | يُكْتِبُ · يُكْتَبُ | Present, Forms II–IV. Nāqiṣ, all but هُمْ and أَنْتُمْ. Form III muḍāʿaf, only هُنَّ and أَنْتُنَّ. | 16,311 |
| `voice-prefix-damma` | A ḍamma on the prefix means majhūl. Any other vowel means maʿrūf. | يُكْتَبُ · يَكْتُبُ | Present, Forms I and V–VIII and X, every verb type except lafīf. | 21,210 |
| `voice-hollow-first-vowel` | In a Form I hollow verb that keeps its long vowel, a kasra on the first letter means majhūl. A fatḥa means maʿrūf. | قِيلَ · قَالَ | Past, Form I ajwaf wāw and yāʾ, the five pronouns that keep the long vowel. | 176 |
| `voice-doubled-damma` | In a Form I doubled verb written with a shadda, a ḍamma on the first letter means majhūl. The kasra is lost in the shadda. | مُدَّ · مَدَّ | Past, Form I muḍāʿaf, the five merged pronouns. | 198 |
| `voice-damma-then-kasra` | A ḍamma on the first letter and a kasra before the last means majhūl. | كُتِبَ · كَتَبَ | Past, every other cell except the ones listed below. | 11,724 |

The word counts come from `docs/tips/voice.md`. They include words with no passive, which are still asked if the
pool offers majhūl.

## Cells written as none

- **The amr**: it has one voice.
- **Lafīf, both types, every form, both tenses**: no engine writes them yet.
- **Form IX, both tenses**: no words.
- **Past, nāqiṣ هُمْ, every form**: no kasra before the last letter (دُعُوا).
- **Past, Form I ajwaf, the nine shortened pronouns**: no one sign holds (owner item 1).
- **Past, Form VIII muḍāʿaf, the five merged pronouns**: no kasra (اُشْتُقَّ).
- **Present, Forms II–IV nāqiṣ, هُمْ and أَنْتُمْ**: the maʿrūf has a ḍamma (يُسَمُّونَ).
- **Present, Form III muḍāʿaf, the twelve merged pronouns**: both voices are written alike, so the row gives the
  written-the-same tip instead.

## Choices to veto

| Choice | Where | The other way |
|---|---|---|
| TipMistake is a struct of tests that each row asks in its own order. | `TipMistake.swift` (CHOICE) | One enum of mistake kinds, which every row would have to switch over in full. |
| The old table is kept as `TriggeredTip`, and `Tip.all` stays for the app's tests. | `TriggeredTip.swift` | Delete it now. The app still calls `shown(for:)`. |
| The lookup is a parameter of an internal overload, so order and skipping are tested on their own. | `Tip+Lookup.swift` (CHOICE) | Test only through the real tables. |
| `said(x, for: y)` counts x as said even when y was also picked. | `TipMistake.said` | Require y not picked. |
| A split is a named static that several cells share (`defectiveInMadi`). | the grid files | Write the 14 pronouns out in every cell. That gives 20 copies of the same split. |
| A grid is a dictionary, so a hole compiles. The cell check catches it, and a hole shows no tip. | the grid files | A switch per form, which would not compile with a hole but runs to about 1,000 lines. |
| `AWZAN_WRITE_TIPS` is its own variable. | `TipGridReport.swift` | Reuse `AWZAN_WRITE_AUDIT`. |
| The report reads each word on a card that holds every chart. | `VoiceTipReport.swift` | Read it for one particular plan. |
| The two-tense test is read off the Tense row, as before. On بِعْنَ and زِدْنَ the Voice row shows the two-tense tip, not the written-the-same one. Both are true. | `TipMistake.spellsAnotherTenseToo` (ACCEPTED TRADE-OFF) | — |

## Tests run

| Command | Result |
|---|---|
| `swift test --package-path …/SarfQuiz --filter Tip` | 104 tests in 12 suites, all pass. |
| `AWZAN_WRITE_TIPS=1 swift test … --filter TipGridTests` | Wrote `docs/tips/voice.md`. Then reran without the variable: 4 tests pass. |
| `xcodebuild build-for-testing -scheme Awzan` (generic simulator, scratch derived data) | Test build succeeded. The app and its tests compile. No app tests were run. |

## Not checked

- No app tests, and not the whole SarfQuiz or SarfCore suite.
- Whether each tip's English reads well to a student. Every sentence is a draft.
- The lafīf cells, which have no words to check them against.
- Made-up roots for the (form, verb type) pairs the lexicon lacks. I surveyed them once with the engine, and the
  tips held, but no test checks them.
- Nothing on screen calls the new lookup yet. The app still shows the old tips.
