# tipgrid-form · the Form and Tense rows' tips, written out by form and verb type

*Branch `u/tipgrid-form` · base `26c22b58` (`u/tipgrid-base`) · kind: Logic (SarfQuiz only) · merged at `<commit>` (I fill
this in at merge)*

`f07dc2d5` is the cherry-picked `wiring: tipgrid-doer` (the extra `TipMistake` readings). Nothing else shared was
touched: no `wiring: tipgrid-form` commit was needed.

## Needs the owner

1. **"Added to the root" leans on the student knowing the root.** اِنْتَصَرَ, اِسْتَمَعَ and نَصَرَ have a root ن, س or
   ن where Form VII, X or a muḍāriʿ prefix puts one. `form-viii` says so ("even when the word opens like Form VII or
   X"), and `tense-prefix-in-front` is checked by a test on نَصَرَ, but the sentences still need the root to be read.
   Fine for a parse card, which shows the word, not the root?
2. **Hamza-first roots in Forms III and IV.** آخَذَ (III) and آمَنَ (IV) are written alike in the māḍī and amr, and
   `form-iii-or-iv-hamza-first` says so. But the grid is by form it was, so a mahmūz Form IV word still gets
   `form-iv-hamza-in-front`, whose "hamza added in front" is hidden inside the madda of آمَنَ. And `form-iii-or-vi`'s
   "an alif after the first root letter" is not visible in آمَنَ either. The grid has no root side to tell hamza-first
   from hamza-middle; a later medial-hamza Form III root would get the hamza-first tip, which would not apply. Want a
   hamza-position side, or a softer sentence?
3. **Doubled Form V** gets plain `form-ii-or-v`, not `form-doubled-shadda`: تَمَدَّدَ keeps both د, so the shadda really is on
   the middle letter. Only doubled Form I and II use the doubled tip. Agree?
4. **The helper alif is not an "added letter".** `form-i-in-amr` and `tense-helper-alif` say so. A student who counts
   the alif of اُكْتُبْ as added would pick Form IV or VII. Is "helper alif" the term you want?
5. **`tense-amr-keeps-majzum-vowels` ignores seat and weak-letter changes.** خُذْ (تَأْخُذْ), كُلْ, مُرْ and Form VIII
   mithāl اِيجَلْ drop or change letters, not vowels. True of every vowel, but not of every letter. Open with "Apart from
   the hamza and weak letters, …"?
6. **Two-tense words on the Tense row name the two right tenses, not the third that was picked.** تَعَلَّمُوا picked
   muḍāriʿ gets "These letters spell a māḍī and an amr alike, so either is right" and nothing on why it is no muḍāriʿ.
7. **Old tips not carried over** (as the brief said): `mudari-prefix-letters`, `madi-carries-its-pronoun-behind`,
   `amr-is-majzum-minus-prefix`, `form-is-the-pattern-not-the-root`, `form-ii-against-iv`. Their ideas live on in
   `tense-prefix-in-front`, `tense-amr-keeps-majzum-vowels` and the Form grids; say if any should come back as is.

## What was built

| File | What it is |
|---|---|
| `Tips/Tables/FormTips.swift` | The eighteen Form tips, and the lookup: several forms right, then the grid for the word's tense. |
| `Tips/Tables/FormTips+WrongFormInMadi.swift` | Grid: form it was by verb type, māḍī words. |
| `Tips/Tables/FormTips+WrongFormInMudari.swift` | Grid, the same sides, muḍāriʿ words. |
| `Tips/Tables/FormTips+WrongFormInAmr.swift` | Grid, the same sides, amr words. |
| `Tips/Tables/TenseTips.swift` | The eleven Tense tips, and the lookup: two tenses right, then the pair mixed up. |
| `Tips/Tables/TenseTips+MadiAndMudariMixedUp.swift` | Grid by form. |
| `Tips/Tables/TenseTips+MadiAndAmrMixedUp.swift` | Grid by form. |
| `Tips/Tables/TenseTips+MudariAndAmrMixedUp.swift` | Grid by form. |
| `Tests/…/FormTipsTests.swift`, `TenseTipsTests.swift` | One test per kind of mistake, on real words, through both public calls. |
| `Tests/…/FormTipGridTests.swift`, `TenseTipGridTests.swift` | The cell check, the hole check, the report checks. |
| `Tests/…/FormTipReport.swift`, `TenseTipReport.swift` | The reports. |
| `docs/tips/form.md`, `docs/tips/tense.md` | Generated. |

**Internal names other units may call**: `FormTips.cell(for:)` and `TenseTips.cell(for:)` (both through
`Tip.cell(for:)`), `FormTips.wrongFormCell(on:)`, `FormTips.severalRightCell(for:)`, the grids
`FormTips.wrongFormInMadi`, `.wrongFormInMudari`, `.wrongFormInAmr`, `TenseTips.madiAndMudariMixedUp`,
`.madiAndAmrMixedUp`, `.mudariAndAmrMixedUp`.

### Decided and written down

- **A word several forms spell** (only Forms I and IV muḍāriʿ majhūl: يُكْتَبُ) gets `form-i-or-iv-in-mudari` from an
  explicit branch on the two forms right. Any other set of forms is none; no engine word reaches one.
- **A word two tenses spell, on the Form row**, reads the grid of its drawn tense. Both readings are the same form, so
  the tip is the same either way (CHOICE comment in `FormTips.swift`).
- **A word two tenses spell, on the Tense row**, gets the tip for that pair: māḍī and amr (تَعَلَّمُوا, Forms V and VI,
  and some doubled and hollow words), or māḍī and muḍāriʿ (أُكْتِبَ). No word is a muḍāriʿ and an amr alike, so that
  case is none.

## Every tip worded

Word counts are from the reports. Form counts a word once. Tense counts a word once for each grid its tense is in.

| id | Sentence | Example | Cells | Words |
|---|---|---|---|---|
| `form-i-adds-nothing` | No letter added to the root means Form I. | كَتَبَ · كُتِبَ | Māḍī, Form I, every type but doubled and hollow. | 1,918 |
| `form-i-hollow` | In a hollow verb, an alif or yāʾ in the middle is the root's own wāw or yāʾ, not an added letter. With nothing added, the word is Form I. | قَالَ · قِيلَ | Māḍī, Form I, both hollow types. | 504 |
| `form-doubled-shadda` | In a doubled verb, a shadda that only joins the two same root letters is no sign of Form II. Form II doubles the middle letter and keeps the last one after it. | مَدَّ · مَدَّدَ | Doubled: Form I māḍī and amr, Form II every tense. | 2,740 |
| `form-i-in-amr` | No letter added to the root means Form I. An alif in front of its amr is only a helper, where the first root letter has a sukūn. | اُكْتُبْ · قُلْ | Amr, Form I, all but doubled. | 696 |
| `form-i-or-iv-in-mudari` | With no letter added to the root, a fatḥa on the prefix means Form I and a ḍamma means Form IV. In the majhūl both take a ḍamma, so the two are written alike. | يَكْتُبُ · يُكْتِبُ | Muḍāriʿ, Forms I and IV; and Forms I and IV both right. | 15,792 |
| `form-ii-or-v` | A shadda on the middle root letter means Form II. With a ت in front, it is Form V. | عَلَّمَ · تَعَلَّمَ | Māḍī and amr, Forms II and V (doubled II excepted). | 4,052 |
| `form-ii-or-v-in-mudari` | A shadda on the middle root letter means Form II. With a ت after the prefix, it is Form V. | يُعَلِّمُ · يَتَعَلَّمُ | Muḍāriʿ, Forms II and V (doubled II excepted). | 9,618 |
| `form-iii-or-vi` | An alif after the first root letter means Form III. With a ت in front, it is Form VI. In the majhūl māḍī the alif becomes a wāw. | كَاتَبَ · كُوتِبَ | Māḍī and amr, Forms III and VI, all but hollow (and mahmūz III). | 1,910 |
| `form-iii-or-vi-in-mudari` | An alif after the first root letter means Form III. With a ت after the prefix, it is Form VI. | يُكَاتِبُ · يَتَكَاتَبُ | Muḍāriʿ, Forms III and VI, all but hollow. | 4,620 |
| `form-iii-or-vi-hollow` | In a hollow verb, the root's wāw or yāʾ written out after a long vowel means Form III. With a ت in front, it is Form VI. | قَاوَلَ · قُووِلَ | Māḍī and amr, Forms III and VI, hollow. | 370 |
| `form-iii-or-vi-hollow-in-mudari` | In a hollow verb, the root's wāw or yāʾ written out after a long ā means Form III. With a ت after the prefix, it is Form VI. | يُقَاوِلُ · يَتَقَاوَلُ | Muḍāriʿ, Forms III and VI, hollow. | 840 |
| `form-iii-or-iv-hamza-first` | In a root that opens on a hamza, Forms III and IV are written alike in the māḍī and the amr. The muḍāriʿ tells them apart: يُؤَاخِذُ is Form III, يُؤْمِنُ is Form IV. | آخَذَ · آمَنَ | Māḍī and amr, Form III, mahmūz (owner item 2). | 68 |
| `form-iv-hamza-in-front` | A hamza added in front of the root means Form IV. | أَكْتَبَ · أُكْتِبَ | Māḍī and amr, Form IV, every type. | 2,656 |
| `form-vii` | A ن added in front of the root means Form VII. | كَسَرَ · اِنْكَسَرَ | Māḍī and amr, Form VII. | 260 |
| `form-vii-in-mudari` | A ن added between the prefix and the root means Form VII. | يَكْسِرُ · يَنْكَسِرُ | Muḍāriʿ, Form VII. | 546 |
| `form-viii` | A ت added after the first root letter means Form VIII, even when the word opens like Form VII or X. | اِنْتَصَرَ · يَسْتَمِعُ | Form VIII, every tense, all but mithāl. | 2,656 |
| `form-viii-assimilated` | In an assimilated verb, the root's first letter turns into Form VIII's ت, which then carries a shadda. | اِتَّصَلَ · يَتَّصِلُ | Form VIII, every tense, both mithāl types. | 484 |
| `form-x` | A س and a ت added in front of the root mean Form X. | اِسْتَكْتَبَ · يَسْتَكْتِبُ | Form X, every tense. | 4,836 |
| `tense-madi-and-amr-alike` | These letters spell a māḍī and an amr alike, so either is right. | تَعَلَّمُوا | Before any grid: māḍī and amr both right. | 1,139 |
| `tense-madi-and-mudari-alike` | These letters spell a māḍī and a muḍāriʿ alike, so either is right. | أُكْتِبَ | Before any grid: māḍī and muḍāriʿ both right. | 161 |
| `tense-prefix-in-front` | In Forms I, II and III, one of أ ن ي ت in front of the root means a muḍāriʿ. A māḍī puts nothing there. | نَصَرَ · يَنْصُرُ | Māḍī/muḍāriʿ, Forms I–III. | 26,454 |
| `tense-form-iv-hamza` | In Form IV the hamza in front of a māḍī is the form's own. A muḍāriʿ drops it for its prefix, which takes a ḍamma. | أَكْتَبَ · يُكْتِبُ | Māḍī/muḍāriʿ, Form IV. | 8,519 |
| `tense-form-v-or-vi-ta` | In Forms V and VI the ت in front of a māḍī is the form's own. A muḍāriʿ puts its prefix before it. | تَعَلَّمَ · يَتَعَلَّمُ | Māḍī/muḍāriʿ, Forms V and VI. | 7,374 |
| `tense-helper-alif` | In Forms VII, VIII and X a māḍī opens on a helper alif. A muḍāriʿ has its prefix there instead. | اِنْكَسَرَ · يَنْكَسِرُ | Māḍī/muḍāriʿ, Forms VII, VIII, X. | 8,128 |
| `tense-amr-keeps-majzum-vowels` | An amr keeps the vowels of its majzūm muḍāriʿ, with the prefix taken off. | تَكْتُبْ · اُكْتُبْ | Māḍī/amr, every form but V, VI, IX (owner item 5). | 13,198 |
| `tense-form-v-or-vi-ending` | In Forms V and VI the amr and the māḍī differ only at the end. The amr ends as its majzūm muḍāriʿ does. | تَعَلَّمْ · تَعَلَّمَ | Māḍī/amr, Forms V and VI. | 1,809 |
| `tense-prefix-kept-in-jazm` | A muḍāriʿ keeps its prefix when it is majzūm. An amr has none. | تَكْتُبْ · اُكْتُبْ | Muḍāriʿ/amr, every form but IV, V, VI, IX. | 28,114 |
| `tense-form-iv-amr` | In Form IV the amr opens on أَ with a fatḥa. A muḍāriʿ's prefix takes a ḍamma, even when it is majzūm. | أَكْتِبْ · أُكْتِبْ | Muḍāriʿ/amr, Form IV. | 6,909 |
| `tense-form-v-or-vi-amr` | In Forms V and VI the ت in front of an amr is the form's own. A muḍāriʿ puts its prefix before it, even when it is majzūm. | تَعَلَّمْ · تَتَعَلَّمْ | Muḍāriʿ/amr, Forms V and VI. | 6,027 |

Each tip was checked against every engine word that can reach its cell (a scratch script over a dump of every
lexicon word, and every made-up-root word for (form, type) pairs the lexicon lacks; not kept): the letters in front
of the root, the shadda, the alif after the first letter, the ت after it, and the prefix vowels each sit only where
the tip says. Every example is an engine word.

## Cells written as none

- **Form IX, both rows**: the engine writes no Form IX word.
- **Lafīf, both types, every Form cell**: no engine writes them. The Tense grids have no type side, so they cover lafīf
  already, unchecked.
- **Several forms right other than I and IV**, and **a muḍāriʿ and an amr both right**: no word reaches them.

Both reports list these under "no word reaches"; no none cell is reached by a word.

## Choices to veto

| Choice | Where | The other way |
|---|---|---|
| Form grids are tense by form it was by verb type; the tip names the right form's sign whatever form was said. | Form grid files | A grid by the pair of forms mixed up (e.g. II said for V): 81 pairs a tense, mostly the same tip. |
| Tense grids are pair of tenses mixed up by form, with no verb-type side. Every cell held for every type. | Tense grid files | Add a type side now, in case a type needs its own sentence later. |
| Two tenses right and several forms right are branches before the grids, not grids. | `TenseTips.cell(for:)`, `FormTips.severalRightCell(for:)` | A grid for them too, almost every cell none. |
| The Tense lookup stops (preconditionFailure) when no pair matches, as Iʿrāb's does; Form's can't miss. | `TenseTips.cell(for:)` | Return none, as Voice does. |
| The reports read every word on the widest pool, and Tense counts a word once per grid its tense is in. | `FormTipReport`, `TenseTipReport` | One landing per word, which hides two of the three Tense grids. |
| The reports' `place` and `name` copy Voice's two private formatters. | both reports | Move them into `TipGridReport`, a shared file. |
| The lookup tests build their own cards (every tense, voice and mood), since `TipCards` lacks the forms and jazm. | `FormTipsTests`, `TenseTipsTests` | Widen `TipCards`, a shared file. |

## Tests run

| Command | Result |
|---|---|
| `swift build --package-path …/SarfQuiz` | Builds. |
| `AWZAN_WRITE_TIPS=1 swift test --package-path …/SarfQuiz --filter "FormTipGridTests\|TenseTipGridTests"` | Wrote `docs/tips/form.md` and `docs/tips/tense.md`; 8 tests pass. |
| `swift test --package-path …/SarfQuiz --filter "FormTip\|TenseTip"` | 28 tests in 6 suites pass: 11 Form lookup, 6 Tense lookup, 4 + 4 grid, and three older tests whose names match (`ukhtibaGetsTheTwoTenseTip`, two in `TipTwoTenseRowTests`). |

## Not checked

- No app tests, not the whole SarfQuiz or SarfCore suite.
- Whether each tip's English reads well to a student. Every sentence is a draft.
- The lafīf cells, and Form IX.
- Pools smaller than the widest, except the lookup tests' cards.
- Nothing on screen calls the new lookups yet.
