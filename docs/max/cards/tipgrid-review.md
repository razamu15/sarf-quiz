# Card: tipgrid-review

The owner's review of the tip rebuild, applied on `u/tipgrid-merge` (2 reworded, 0 dropped, 35 answered).
The sheet's text changes (Q05 to Q07) are on their own card, `tipgrid-sheet.md`.

## Suites run

| Suite | Result |
|---|---|
| SarfQuiz | 970 tests in 151 suites passed, 1 known issue (expected) |
| App (Awzan) | 1342 tests in 180 suites, `** TEST SUCCEEDED **` |

Not run: SarfCore (untouched) and the prototype's smoke (untouched).

## Reworded

| Tip | Now reads |
|---|---|
| `tense-prefix-in-front` | If there is one of the ʿalāmat al-muḍāriʿ أ ن ي ت in front of the root it means the verb is a muḍāriʿ. |
| `voice-before-the-last-letter` | In Forms II, III and IV the prefix has a ḍamma in both voices. Look at the ʿayn kalima: kasra is maʿrūf, fatḥa is majhūl. |

Both are the owner's sentences with the transliteration put in the house diacritics, and "a the verb" made "the verb".

## Answers

| Q | Answer | What changed |
|---|---|---|
| Q01 | Fix the grading | The Iʿrāb row reads every pronoun of the drawn chart spelt like the word: تَرْمِينَ is marfūʿ and mabnī. The sheet's readings follow. New tip `irab-marfu-and-mabni-alike`. |
| Q02 | Arabic terms | 27 sentences say nāqiṣ, ajwaf, muḍāʿaf, mithāl. Tip ids and Swift names keep the English words. |
| Q03 | "the last root letter" | `voice-damma-then-kasra`. |
| Q04 | Add an id test | `TipGridTests.noTwoTipsShareAnId`. |
| Q05–Q07 | Fix the text view, pair right to left, no rule | `tipgrid-sheet.md`. |
| Q08 | Leave until the phone test | Nothing. |
| Q09 | Check on main | The header breaks on main too (`tipgrid-review/main-sheet-largest-text.png`), so it is older than the tips. Not fixed here. |
| Q10, Q12, Q15, Q17–Q21, Q25, Q32, Q33 | Keep | Nothing. |
| Q11 | Leave, logged | `FUTURE FIX, hamza-first Form IV` in `FormTips+WrongFormInMadi.swift`. |
| Q13 | Hamzat al-waṣl | `tense-helper-alif` is now `tense-hamzat-al-wasl`; `form-i-in-amr` says it too. |
| Q14 | Doubled-shadda tip | Forms I and IV muḍāʿaf in the muḍāriʿ Form grid. |
| Q16 | Say why the other tense is wrong | `tense-madi-and-amr-alike` and `tense-madi-and-mudari-alike` reworded; new `tense-madi-and-amr-alike-form-v-or-vi`. Each pair is now a grid by form. |
| Q22 | A قُلْتُ-type tip, as a future fix | `FUTURE FIX, a قُلْتُ-type voice tip` in `VoiceTips+MixedUpInMadi.swift`. No tip written. |
| Q23 | Keep them none | Nothing. |
| Q24 | "Anything else is maʿrūf." | `voice-damma-then-kasra`. |
| Q26 | A nāqiṣ dual tip | `doer-mudari-huma-defective`, `doer-mudari-huma-feminine-or-antuma-defective`, `doer-amr-antuma-defective`. |
| Q27 | Written-the-same whenever several are right | The doer row, whatever was picked. |
| Q28 | A first-person tip | `gender-first-person-both`. |
| Q29 | Written-the-same on Gender | A new both-were-right table for each tense; يَدْعُونَ reads `doer-same-hum-hunna`. |
| Q30 | Both-are-right on Number | `number-anti-antunna-both`. |
| Q31 | None for ajwaf and nāqiṣ Form I | Four cells of the maṣdar grid, with a FUTURE FIX. |
| Q34 | Reuse the doer row's sentences | 74 cells of Write the word's māḍī-ending grid. |
| Q35 | Reuse the doer and Form tips | Pick the verb from its meaning, for a wrong doer or form. |

Seven tips are new, so there are 196.

## Leaves for later

- **A nūn al-niswa word drawn from another mood's chart.** يَدْعُونَ drawn as هُنَّ from the manṣūb chart still
  reads that chart alone, so marfūʿ is not marked right and three Iʿrāb cells stay none. The doer row has the same gap.
- **Hamza-first Form IV** (Q11): آمَنَ reads the plain Form IV tip.
- **A قُلْتُ-type voice tip** (Q22): needs a check per word, since the grid has no side for the bāb.
- **A Form I maṣdar tip for ajwaf and nāqiṣ** (Q31).
- **The sheet header at the largest text size** (Q09): on main already; its own change.
- **Tip ids and Swift names** still say defective, hollow and doubled.

## Not checked

- The new tips and the تَرْمِينَ grading by eye in the simulator. They are covered by the SarfQuiz suite and the reports.
- The prototype, which has no tips.
