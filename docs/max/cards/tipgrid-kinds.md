# tipgrid-kinds · tips for the five one-row cards: the derivative rows, Write the word and Pick the verb from its meaning

*Branch `u/tipgrid-kinds` · base `26c22b58` · kind: Logic, Wording · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

1. **Pick the derivative words no tips of its own.** A wrong word is either the same noun type from another form
   (مُخْرِج for مُسْتَخْرِج), which reads the Which form it is from grids, or another noun of the same verb
   (مُسْتَخْرَج), which reads the Which derivative it is grids. Both name the sign of the noun wanted. Should it have
   its own tips?
2. **Pick the verb from its meaning reuses the Voice grids** when only the voice is wrong (كُتِبَ for "he wrote" gets
   `voice-damma-then-kasra`). `VoiceTips.mixedUpCell(on:)`'s `Used by:` line does not name FromMeaningTips, because I
   could not edit that file.
3. **No English voice cue.** A tip like "'was written' is majhūl" would be false: maʿrūf Forms V and VII and many
   statives read like passives ("he was shattered", تَكَسَّرَ).
4. **لَنْ or لَمْ picked for a meaning with no "not"** gets the tip on the particle picked. A doer or form that alone
   is wrong gets none.
5. **Write the word: where the typed word goes wrong picks the grid.** A miss on the last letter, or letters added
   or left off at the end, reads the ending grids. Other vowels before it read the vowel grids, and other letters
   read the letters grid. A shadda left off counts as other vowels, not other letters, because the shared
   same-letters test strips the shadda. A letter typed in before the last one reads as a miss at the end
   (يَكْتُوبُ for يَكْتُبُ gets the ḍamma tip).
6. **The māḍī endings of eight pronouns are none** (هُمَا, هُنَّ, the duals and plurals of أَنْتَ and أَنْتِ, نَحْنُ),
   and so is the nāqiṣ هُوَ (دَعَا, رَمَى). No short sign was worth naming. Do you want them?
7. **"The last root letter"** is what the vowel tips say, as Voice's "before the last letter" means. Is that clear?
8. **Form IV's sālim ism fāʿil gets its tip.** A letter check put كتب IV's مُكْتِب beside VIII's مُكْتَتِب, because
   كتب's second root letter is a تاء. The tip now says "nothing added inside", which tells them apart.
9. **Cells no word reaches are none** (lafīf, Form IX, and form/type pairs the lexicon lacks). The tips could
   extend there once words exist.

## What was built

| File | What it is |
|---|---|
| `Tips/TipMistake.swift` | Two readings added in `wiring: tipgrid-kinds`: `pickedWordSpec` and `otherLettersAtTheEnd`. |
| `Tables/DerivedKindTips.swift` + 2 grids | 6 tips. `participlesMixedUp`, `masdarAndParticipleMixedUp`, both `[VerbForm: [VerbType: TipCell]]`. |
| `Tables/DerivedFormTips.swift` + 3 grids | 18 tips, one per form and noun kind. `formOfIsmFail`, `formOfIsmMaful`, `formOfMasdar`. |
| `Tables/DerivedPickTips.swift` | The lookup only. |
| `Tables/ProduceTips.swift` + 11 grids | 39 tips. Five ending grids by pronoun and verb type, five vowel grids and one letters grid by form and verb type. |
| `Tables/FromMeaningTips.swift` | 4 tips and the lookup. It has no grid, because no tip turns on the word's form or type. |
| Tests | `TipQuestions` (real builder questions, graded), five `<Row>TipsTests`, three `<Row>TipGridTests` + `<Row>TipReport`, plus `DerivedNounWord` (every derived noun, and the derived reports' layout). |
| `docs/tips/derived-kind.md`, `derived-form.md`, `produce.md` | Generated reports. |

**Names other code can call** (all internal): `TipMistake.pickedWordSpec`, `TipMistake.otherLettersAtTheEnd`,
`DerivedKindTips.mixedUpCell(_:_:on:)`, `DerivedFormTips.cell(on:)`, `ProduceTips.endingCell(on:)` and
`vowelsCell(on:)`, and the grids named above.

## Every tip worded

Each sentence and example is in the row's file and in its report. Word counts are in the reports.

| Row | Tips | Cells |
|---|---|---|
| Which derivative it is | `derived-kind-form-i-participles` (كَاتِب · مَكْتُوب), `-kasra-or-fatha` (مُكْرِم · مُكْرَم), `-hollow-ya-or-alif` (مُقِيل · مُقَال), `-form-i-masdar`, `-form-iii-masdar` (مُكَاتَبَة), `-participles-open-with-mu` (مُكَتِّب · تَكْتِيب) | Participles: Form I, then II–X with kasra or fatḥa, and hollow IV and X with yāʾ or alif. Maṣdar: Form I, Form III, then II and IV–X. |
| Which form it is from | `derived-form-<i…x>-participle`, `derived-form-<i…x>-masdar` (no IX) | The noun's own form. Each tip names that form's added letters. |
| Write the word: ending | `produce-raf-damma`, `-raf-naqis-bare`, `-nun-kept`, `-nun-al-niswa`, `-nasb-fatha`, `-nasb-naqis`, `-nun-dropped`, `-jazm-sukun`, `-jazm-hollow`, `-jazm-doubled`, `-jazm-naqis-drops`, `-madi-ta`, `-madi-huwa-fatha`, `-madi-hiya-sukun`, `-madi-hum-waw-alif`, `-amr-ends-as-majzum` | By tense, mood, pronoun and verb type. |
| Write the word: vowels | `produce-mudari-form-i-vowels`, `-forms-ii-to-iv-`, `-forms-v-and-vi-`, `-forms-vii-to-x-`, `-mudari-majhul-vowels`, `-mudari-prefix-vowel`, `-madi-form-i-vowels`, `-forms-ii-to-vi-`, `-forms-vii-to-x-`, `-madi-majhul-vowels`, `-madi-first-vowel`, `-amr-form-i-vowels`, `-amr-drops-the-prefix`, `-amr-form-iv-vowels`, `-amr-forms-vii-to-x-vowels` | By tense, voice, form and verb type. A weak cell whose full tip fails falls back to the prefix or first-vowel tip. |
| Write the word: letters | `produce-form-<ii…x>-letters` (no IX) | By form and verb type. |
| Pick the verb from its meaning | `from-meaning-will-not-is-lan`, `-did-not-is-lam`, `-past-or-present`, `-command-is-amr` | Checked in that order, then voice through the Voice grids. |

I checked each cell's claim against every lexicon word that lands on it, using the engine's output, before I wrote
the cell.

## Cells written as none

- **Every row:** lafīf, Form IX, and cells no word reaches.
- **Which derivative it is:** participles of doubled VI, VII and VIII (merged, مُمْتَدّ) and hollow VII (مُنْقَاد).
  Form III doubled participles are spelled alike, so the row takes both.
- **Which form it is from:** Form IV participles of doubled, mithāl and hollow verbs (مُمِدّ, مُوجِب, مُقِيل), which
  have no sukūn sign. Form VIII mithāl wāw (مُتَّصِل, اِتِّصَال).
- **Write the word, ending:** the eight māḍī pronouns and the nāqiṣ هُوَ from owner item 6.
- **Write the word, vowels:** amr I for mahmūz, mithāl wāw, doubled, hollow and nāqiṣ (خُذْ, جِبْ, مُدَّ, قُلْ, اُدْعُ);
  amr II mahmūz and nāqiṣ yāʾ; amr III mahmūz; amr IV mahmūz and both mithāl; māḍī maʿrūf I hollow, III and IV
  mahmūz; māḍī majhūl I hollow; muḍāriʿ maʿrūf I mahmūz.
- **Write the word, letters:** Form I (it adds none), IV mahmūz (آذَنَ), VIII mithāl wāw and hollow yāʾ.

## Choices to veto

| Choice | Where | The other way |
|---|---|---|
| Pick the derivative reads the other two rows' grids. | `DerivedPickTips.swift` (CHOICE) | Its own tips and grids. |
| Pick the verb from its meaning checks particle, then tense, then voice. | `FromMeaningTips.swift` (CHOICE) | Voice first. |
| Where the typed word goes wrong picks the grid. | `ProduceTips.swift` (CHOICE) | Look at what was typed there. |
| The ending grids hold one cell across all forms and both voices. | `ProduceTips+Ending*.swift` | Split them by form too. |
| A tip goes in a cell only if its claim holds for every word that lands there. Otherwise the cell is none, or gets a weaker fallback tip. | every grid | Allow exceptions. |

## Tests run

| Command | Result |
|---|---|
| `swift build --package-path …/SarfQuiz` | Builds. |
| `AWZAN_WRITE_TIPS=1 swift test … --filter "DerivedPickTip\|DerivedKindTip\|DerivedFormTip\|ProduceTip\|FromMeaningTip"` | Wrote the three reports. |
| The same, without the variable | 40 tests in 8 suites pass. |

## Not checked

- No app tests, no whole suites, no simulator.
- I checked the claims in scratch scripts against the engine's dump. No Swift test checks a tip's sentence against
  its words. The tests check only that every cell is written, which tip a cell gives, and that the reports are current.
- Whether each English sentence reads well to a student.
- Nothing on screen calls these lookups yet.
