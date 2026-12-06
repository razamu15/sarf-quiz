# tipgrid-irab · the Iʿrāb row's tips, written out by pronoun and verb type

*Branch `u/tipgrid-irab` · base `26c22b58` (`u/tipgrid-base`) · kind: Logic (SarfQuiz only) · merged at `<commit>` (I fill
this in at merge)*

No shared file was touched. `TipMistake` already had every reading this row needs.

## Needs the owner

1. **Two pronouns written alike, one mabnī and one not, are marked by the drawn pronoun only.** The doer row takes
   both pronouns, but the Iʿrāb row takes only the drawn one's state. So تَرْمِينَ drawn as أَنْتِ is marfūʿ alone, and
   drawn as أَنْتُنَّ is mabnī alone, though the student cannot tell which was drawn. Same for يَدْعُونَ (هُمْ · هُنَّ)
   and تُدْعَيْنَ (أَنْتِ · أَنْتُنَّ). I wrote these cells as none (the list is below). The fix belongs in the
   grading (`ParseAxisRule+Row.swift`, the `.mood` case): take the states of every pronoun spelled alike, as the doer
   row does. Then these words become "mabnī and marfūʿ both right", which would want its own tip. Your call.
   - Nāqiṣ wāw هُنَّ and هُمْ / أَنْتُمْ collide only in Form I maʿrūf (يَدْعُونَ), but the grid has no form side, so
     the whole cell is none: 264 words each, about 36 of which collide.
2. **Muḍāʿaf in jazm.** The engine writes لَمْ يَمُدَّ (fatḥa), never لَمْ يَمْدُدْ or لَمْ يَمُدِّ. The tip teaches the
   engine's form. Forms II and V do not merge (لَمْ يُمَدِّدْ), so one sentence covers both. Is that what you want
   taught?
3. **"Defective" or "nāqiṣ".** The app's English for the type is *Defective* (Terms.swift), so the tips say "a
   defective verb". Your example said nāqiṣ. The Voice tips say "hollow" and "doubled".
4. **`irab-nun-kept-or-dropped` does not say where it applies.** It sits only on the dual, the masculine plural and
   أَنْتِ, but "the nūn at the end means marfūʿ" is not true of يَكْتُبْنَ. Should it open with "On a dual, a
   masculine plural or أَنْتِ, …"?
5. **An answer that is two mistakes gets the first pair's tip.** The pairs are checked marfūʿ/manṣūb, then
   marfūʿ/majzūm, then manṣūb/majzūm. يَكْتُبُ picked manṣūb and majzūm gets the ḍamma-or-fatḥa tip only. Every tip
   was checked true on every answer that reaches it, but it may not name every wrong chip.
6. **D34's four examples** now get: يَكْتُبَا picked all three → nūn tip; يَنْصُرُ picked marfūʿ and manṣūb →
   ḍamma-or-fatḥa; نَصَرَ picked mabnī and majzūm → past-and-command; يَنْسَى picked marfūʿ alone → the alif tip.
7. **The لَمْ tip is gone.** The old row "لَمْ is jussive in form, past in meaning" fired on every majzūm word, but the
   card never shows the particle. No cell names it.

## What was built

| File | What it is |
|---|---|
| `Tips/Tables/IrabTips.swift` | The thirteen tips, and the lookup: two-tense, then mabnī answered as a state, then the grids in a fixed order. |
| `Tips/Tables/IrabTips+NunAlNiswaAnsweredAsAState.swift` | Grid: هُنَّ and أَنْتُنَّ by verb type. |
| `Tips/Tables/IrabTips+MabniSaidForAState.swift` | Grid: the twelve muʿrab pronouns by verb type. |
| `Tips/Tables/IrabTips+MarfuAndMansubMixedUp.swift` | Grid, the same sides. |
| `Tips/Tables/IrabTips+MarfuAndMajzumMixedUp.swift` | Grid, the same sides. |
| `Tips/Tables/IrabTips+MansubAndMajzumMixedUp.swift` | Grid, the same sides. |
| `Tips/Tables/IrabTips+SeveralRightOnOneEnding.swift` | Grid, the same sides. |
| `Tests/…/IrabTipsTests.swift` | One test per kind of mistake, on real words, through both public calls. |
| `Tests/…/IrabTipGridTests.swift` | The cell check (mabnī words, and each muʿrab grid), the hole check, the report checks. |
| `Tests/…/IrabTipReport.swift` | The report: every cell each word lands on. |
| `docs/tips/irab.md` | Generated. |

**Internal names other units may call**: `IrabTips.cell(for:)` (through `Tip.cell(for:)`),
`IrabTips.mabniAnsweredAsAStateCell(on:)`, `IrabTips.cell(in:on:)`, and the six grids.

## Every tip worded

Words count a word once for each grid it lands in (see the report's header).

| id | Sentence | Example | Cells | Words |
|---|---|---|---|---|
| `irab-two-tenses` | These letters also spell a word in another tense, so the row takes the iʿrāb of both readings. | أُكْتِبَ · لَنْ أُكْتِبَ | Before any grid: the row's states come from two tenses. | 161 |
| `irab-past-and-command-mabni` | A māḍī or an amr is always mabnī. Only a muḍāriʿ is marfūʿ, manṣūb or majzūm. | نَصَرَ · اُنْصُرْ | Every māḍī and amr answered as a state. | 16,146 |
| `irab-nun-al-niswa-mabni` | The nūn of هُنَّ and أَنْتُنَّ makes a muḍāriʿ mabnī. Its ending stays the same after لَنْ and لَمْ. | يَكْتُبْنَ · لَمْ يَكْتُبْنَ | Nūn al-niswa grid, all but the three none cells. | 4,614 |
| `irab-mudari-takes-irab` | Only the nūn of هُنَّ and أَنْتُنَّ makes a muḍāriʿ mabnī. Any other muḍāriʿ is marfūʿ, manṣūb or majzūm. | يَكْتُبْنَ · يَكْتُبُ | Mabnī-said grid, all but four cells. | 31,653 |
| `irab-damma-or-fatha` | A ḍamma on the last letter is marfūʿ. A fatḥa is manṣūb. | يَكْتُبُ · لَنْ يَكْتُبَ | Marfūʿ/manṣūb, هُوَ هِيَ أَنْتَ أَنَا نَحْنُ, every type but nāqiṣ. | 7,641 |
| `irab-damma-or-sukun` | A ḍamma on the last letter is marfūʿ. A sukūn is majzūm. | يَكْتُبُ · لَمْ يَكْتُبْ | Marfūʿ/majzūm, the same five, sālim, mahmūz, mithāl, ajwaf. | 5,520 |
| `irab-fatha-or-sukun` | A fatḥa on the last letter is manṣūb. A sukūn is majzūm. | لَنْ يَكْتُبَ · لَمْ يَكْتُبْ | Manṣūb/majzūm, the same five and types. | 5,472 |
| `irab-nun-kept-or-dropped` | The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it. | يَكْتُبُونَ · لَنْ يَكْتُبُوا | Marfūʿ/manṣūb and marfūʿ/majzūm, the seven nūn pronouns, every type. | 38,346 |
| `irab-nun-dropped-in-both` | Without its nūn the word is manṣūb and majzūm alike, so both are right. | لَنْ يَكْتُبُوا · لَمْ يَكْتُبُوا | Several right, the seven nūn pronouns. | 12,782 |
| `irab-naqis-jazm-drops` | In a defective verb, a dropped last letter means majzūm. | يَدْعُو · لَمْ يَدْعُ | Marfūʿ/majzūm and manṣūb/majzūm, the five, nāqiṣ. | 5,087 |
| `irab-naqis-fatha` | In a defective verb, a fatḥa on the last wāw or yāʾ means manṣūb. With no vowel on it, the word is marfūʿ. | يَرْمِي · لَنْ يَرْمِيَ | Marfūʿ/manṣūb, the five, nāqiṣ (only wāw and yāʾ endings reach it). | 887 |
| `irab-naqis-alif` | In a defective verb ending in alif, the alif takes no fatḥa, so marfūʿ and manṣūb are written the same. Both are right. | يَنْسَى · لَنْ يَنْسَى | Several right, the five, nāqiṣ (only alif endings reach it). | 1,100 |
| `irab-doubled-jazm` | In a doubled verb whose last letter has a shadda, majzūm takes a fatḥa, as manṣūb does. Without the shadda it takes a sukūn. | لَمْ يَمُدَّ · لَمْ يُمَدِّدْ | Marfūʿ/majzūm, manṣūb/majzūm and several right, the five, muḍāʿaf. | 3,753 |

Each tip was checked against every engine word that can reach its cell, over every pool of moods and every pick
(a scratch script over the engine's dump, not kept): no word contradicts its tip.

## Cells written as none

- **Lafīf, both types, every grid**: no engine writes them.
- **Letters that also spell another pronoun of the other kind** (owner item 1): mabnī-said, nāqiṣ wāw هُمْ, أَنْتُمْ,
  أَنْتِ and nāqiṣ yāʾ أَنْتِ; nūn al-niswa, nāqiṣ wāw هُنَّ, أَنْتُنَّ and nāqiṣ yāʾ أَنْتُنَّ.
- **Never reached**: manṣūb/majzūm on the seven nūn pronouns (written alike); several right on the five ḥaraka
  pronouns of sālim, mahmūz, mithāl and ajwaf (the vowel tells all three apart). The report lists them under "no word
  reaches".

## Choices to veto

| Choice | Where | The other way |
|---|---|---|
| Grids are pronoun by verb type, for the three pairs of states mixed up either way round. | the grid files | One grid per state said wrongly, plus one for a state left out. A nāqiṣ cell would then mix the fatḥa and the dropped letter in one sentence. |
| Mabnī answered as a state is a branch on tense, with a grid only for nūn al-niswa. | `IrabTips.mabniAnsweredAsAStateCell` | A grid for the māḍī and amr too, every cell the same tip. |
| The lookup stops (preconditionFailure) after the last test, since `grade()` refuses a blank row and every other wrong answer is caught. | `IrabTips.cell(for:)` | Return none, as Voice does. |
| `irab-two-tenses` is its own tip with its own sentence, not Voice's. | `IrabTips.swift` | One shared two-tense tip, which needs a shared home. |
| The report counts a muʿrab word under every grid its ending can reach on the widest pool. | `IrabTipReport` | One landing per word, which hides most cells. |
| The report's `place` and `name` copy Voice's two private formatters. | `IrabTipReport` | Move them into `TipGridReport`, a shared file. |
| The lookup tests build their own cards (every tense, three moods, forms I II IV), since `TipCards` has no jazm. | `IrabTipsTests` | Widen `TipCards`, a shared file. |

## Tests run

| Command | Result |
|---|---|
| `swift build --package-path …/SarfQuiz` | Builds. |
| `AWZAN_WRITE_TIPS=1 swift test --package-path …/SarfQuiz --filter IrabTipGridTests` | Wrote `docs/tips/irab.md`; 5 tests pass. |
| `swift test --package-path …/SarfQuiz --filter IrabTip` | 17 tests in 3 suites pass (11 lookup, 5 grid, and one old `TipTests` test whose name matches). |

## Not checked

- No app tests, not the whole SarfQuiz or SarfCore suite.
- Whether each tip's English reads well to a student. Every sentence is a draft.
- The lafīf cells, and (form, verb type) pairs the lexicon lacks.
- Pools smaller than the widest, except one raf-and-jazm card in the lookup tests and the scratch script.
- Nothing on screen calls the new lookup yet.
