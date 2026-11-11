# tips-2 · a two-tense row gets its own tip (D69), and the prefix tip goes by form (D70)

*Branch `u/tips-2` · base `386cbb8` · kind: Wording and Logic (tip rows and two trigger cases, in Swift and the JS,
with their fixture) · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

1. **"The readings span two tenses" is read off the card's Tense row, not stored on each row.** The exact test is
   per row: *does another tense's reading add a chip to this row?* Only the row builder knows that, so it would have
   to be saved on `AxisRow`. `AxisRow` is part of the Question skeleton (D6) and of the saved format, so I didn't
   change it. My version: the row takes more than one chip, and the card's Tense row takes another tense besides
   the word's own. It differs from the exact test on **4 of 50,978 cells** (shipped gate, widest pool): بِعْنَ and
   زِدْنَ, past هُنَّ (both voices, from the dropped ʿayn) and command أَنْتُنَّ. Their Voice row shows the two-tense tip
   where voice-collapses-in-writing used to show. Both tips are true, but the old one is more precise. **Do you
   want an `AxisRow` field for the exact test?**
2. **The reverse case in Forms II–IV.** A majhūl muḍāriʿ answered maʿlūm gets `majhul-mudari-shows-twice`. That tip
   doesn't use the fatḥa reasoning, and both its sentences are true in II–IV (يُكْتَبُ has the ḍamma and the fatḥa),
   so I left it alone. But its "check both ends" leans on the prefix, and in II–IV the prefix doesn't decide. **Should
   the Forms II–IV tip show there too?**
3. **`FUTURE FIX, kasra-opening pasts`.** `malum-madi-opens-on-a-fatha` says a maʿlūm māḍī opens on a fatḥa. That's
   false for Forms VII–X (اِكْتَتَبَ, اِسْتَكْتَبَ). It fires on Form VIII and X words in 12 dump lines. I named it and
   didn't fix it, since D70 doesn't cover it. The fix would have the same shape: Forms I–VI only.
4. **For the merge:** smoke is **573** (566 at the base), and `CLAUDE.md:32` and `BRIEF.md:38` still say 566. There
   are **38 tips** (34 + 4), and `product-spec/reference/questions.md:175` still says 34.

## What it is

- **D69.** Three new tips have the owner's words: `two-tense-voice-row-takes-both`, `two-tense-irab-row-takes-both`
  and `two-tense-doer-row-takes-both`. Each one leads its row's group. The six tips that give one tense's reason now
  stay off a two-tense row.
- **D70.** `malum-prefix-is-fatha` now shows only on Forms I and V–X. `forms-ii-to-iv-damma-in-both-voices` takes
  over in II–IV, with the same trigger otherwise.
- Both `FUTURE FIX, two-tense tips` comments are gone.

**The triggers, one sentence each:**

- **The two-tense tips:** a missed Voice, Iʿrāb or doer row that takes more than one chip, on a card whose Tense row
  takes another tense besides the word's own.
- **The six:** their old trigger, but never on such a row.
- **The prefix pair:** a maʿlūm muḍāriʿ answered with majhūl picked, in Forms I and V–X or in Forms II, III and IV.

**The six, each checked on أُكْتِبَ before I turned it off (smoke and the probe):**

| tip | fired on أُكْتِبَ when | why it's off |
|---|---|---|
| `one-ending-one-irab` | Iʿrāb picked naṣb, mabnī, rafʿ | it says "mabnī … is always picked alone", but the row wants mabnī and manṣūb |
| `mabni-takes-no-irab` | Iʿrāb picked naṣb, or nothing | it says "this word is mabnī", but the present reading is manṣūb |
| `select-every-matching-irab` | one of the two states picked | it blames a dropped nūn, an alif or a doubled letter |
| `voice-collapses-in-writing` | Voice picked one voice, or none | it blames an idghām or a dropped ʿayn |
| `malum-madi-opens-on-a-fatha` | drawn as the past, picked majhūl | the maʿlūm reading is the present, which opens on a ḍamma |
| `majhul-mudari-shows-twice` | drawn as the present, picked maʿlūm | the majhūl reading is the past |

These tips still fire there, and are true: `majhul-madi-first-and-last` (أُكْتِبَ is a majhūl past), `raf-keeps-the-nun`,
the doer tips, and on the present the Forms II–IV tip (the kasra before the last letter marks the maʿlūm).

## Picture

```
parse card of أُكْتِبَ               TipTrigger
 Tense  madi ✓ mudari ✓ ─────────▶ readingsSpanTwoTenses  ◀── this row's right keys > 1
 Voice  malum ✓ majhul ✓ (missed)    ├ fires  → two-tense-voice-row-takes-both
                                     └ readingsInOneTense(x) → x, except on this row  (the six)
 the drawn word's form ───────────▶ drawnInForms([…], x) → malum-prefix-is-fatha · forms-ii-to-iv-…
```

## Builds on

`Tip`, `TipTrigger`, `Confusion` and `AxisRow.correctKeys`. The Tense row's right chips come from
`cellsOfAnotherTense(spelling:in:)` (Swift) and `otherTenseCells()` (the JS), the same readings the Voice, Iʿrāb and
doer rows use (tense-row, two-tense-rows).

## Files

| file | owns | used by |
|---|---|---|
| `web-prototype/js/tips/tips.js` (323 → 383) | `readingsSpanTwoTenses`, the 4 tips, `FATHA_PREFIX_FORMS` / `DAMMA_PREFIX_FORMS`, the six guarded | quiz.js |
| `SarfQuiz/Tips/TipTrigger.swift` (170 → 207) | `readingsSpanTwoTenses`, `readingsInOneTense(_:)`, `drawnInForms(_:_:)` | `Tip.all` |
| `SarfQuiz/Tips/Tip+All.swift` (348 → 377) | the 4 rows, the six wrapped, both FUTURE FIXes | `Tip.fitting` |
| `TipTwoTenseRowTests` (new, 119), `TipPrefixVowelTests` (new, 89) | أُكْتِبَ's three rows, تَعَلَّمُوا; يُكْتِبُ, يَكْتُبُ, يَسْتَكْتِبُ | gate 1 |
| `TipTriggerTests`, `TipTests` | the three new cases; a trigger held inside another is read for both | gate 1 |
| `web-prototype/test/smoke.mjs` | 7 checks after the part-right iʿrāb block, same words | smoke |
| `web-prototype/tools/dump-tips.mjs`, `TipParityTests` | `tenseRowWanted` on each parse line, a seventh plan, the form in the dedupe | `tips.json` |
| `tips.json` | `wiring: tips-2`, regenerated by its script | the twin |

## Choices to veto

| # | the choice | instead it could | built on? | where |
|---|---|---|---|---|
| 1 | A two-tense row must take more than one chip. تَعَلَّمُوا (past and command, both maʿlūm) keeps `malum-madi-opens-on-a-fatha` on its Voice row, which takes maʿlūm alone | read D69 literally: every Voice, Iʿrāb and doer row of such a word, which takes that true tip off تَعَلَّمُوا (91 such Voice cells, 1,097 Iʿrāb) | no | `readingsSpanTwoTenses` (both) |
| 2 | Read off the card's Tense row. A card with no Tense row counts as one tense | an `AxisRow` field (*Needs the owner* 1) | yes: `tenseRowWanted` in `tips.json` | the same |
| 3 | Three tips, one per row, with the same words, because a tip has one category and is matched to the row's axis | one tip with a list of categories | yes: `tips.json`'s table | both tables |
| 4 | The doer row gets one too: أُكْتِبَ's هُوَ and أَنَا, تَكَاتَبُوا's هُمْ and أَنْتُمْ | Voice and Iʿrāb only, the rows where the six were | no | both tables |
| 5 | Each two-tense tip leads its group, so أُكْتِبَ's doer row shows it and `select-every-matching-pronoun` | put it last | no | both tables |
| 6 | Two wrapper triggers, `readingsInOneTense(_:)` and `drawnInForms(_:_:)`, holding the tip's old trigger | a new case for each combination | no | `TipTrigger.swift` |
| 7 | The forms are written out: I, V–X and II, III, IV. The id `forms-ii-to-iv-damma-in-both-voices` sits after `malum-prefix-is-fatha` | another id or place | yes: `tips.json` | both tables |
| 8 | The tips dump gets a seventh plan (Form IV's past and present, both voices, rafʿ and naṣb, sound and doubled), and its dedupe now counts the form and the Tense row | no plan, so no two-tense Voice or Iʿrāb line reaches the twin | yes: `tips.json` | `dump-tips.mjs` |

## Proof

- `node web-prototype/test/smoke.mjs`: **573 passed, 0 failed** (566 at the base). I ran it twice, the second time
  after the fix below.
- Every `web-prototype/tools/dump-*.mjs --check` and `export-content.mjs --check`: **up to date**.
- `swift test --package-path ios/Packages/SarfQuiz --filter 'Tip|Confusion|Parse'`: **213 tests in 36 suites passed**.
  The first run stopped on `grade()`'s precondition: my تَعَلَّمُوا check picked هُوَ, which its doer row didn't offer.
  It picks هُمْ alone now, in both suites. After the last dedupe change, `TipParityTests` passed again: **6 tests**.
- `tips.json`: **38 tips**, 8,428 distinct wrong judgements and 1,011 multi-row cards, from 1,814 questions. At the
  base it had 34 tips, 4,646 judgements and 750 cards. Every tip fires somewhere and is silent somewhere. The 325
  lines with no tip are all a blank row (nothing picked), as at the base (112), and the screen can't send a blank row.

**Not checked:** the app tests, the simulator (D55), and the whole SarfQuiz package. No app code changed, but the
sheet and Results' miss cards show these tips through `Tip.shown`, and nobody drove either one.

## Wiring

`wiring: tips-2` holds only `tips.json`, regenerated by `node tools/dump-tips.mjs`. The table gains 4 rows, every
parse line gains `tenseRowWanted`, and the seventh plan and the form in the dedupe add lines.

## Leaves for later

- `FUTURE FIX, kasra-opening pasts`, in `tips.js` and `Tip+All.swift` at `malum-madi-opens-on-a-fatha` (*Needs the
  owner* 3).
- This closes `FUTURE FIX, two-tense tips` from two-tense-rows.

## Follow-up (D72–D74)

*Base `8137ca1`. The owner's answers to Needs the owner 1, 2 and 3 above.*

**What changed:**

- **D72.** I added an `ACCEPTED TRADE-OFF` comment beside `readingsSpanTwoTenses`, in `tips.js` and in
  `TipTrigger.swift`. It names the 4 cells, بِعْنَ and زِدْنَ. `AxisRow` is unchanged.
- **D73.** `forms-ii-to-iv-damma-in-both-voices` now fires either way round on a II–IV muḍāriʿ. It comes right after
  the two-tense tip, so on the reverse mistake it leads `majhul-mudari-shows-twice`, as the two tips the sheet shows.
  In the dump that is 116 lines.
- **D74.** `malum-madi-opens-on-a-fatha` now shows only on Forms I–VI. The new `forms-vii-to-x-past-opens-on-a-kasra`
  has the owner's words. The `FUTURE FIX, kasra-opening pasts` comment is gone.
  - **Where it can fire:** VIII and X only (12 dump lines). Form VII has 13 roots and none has a passive. Form IX has
    no roots in the lexicon. So VII and IX never get a Voice row.
  - **The reverse case:** a majhūl VII–X past answered maʿlūm gets `majhul-madi-first-and-last`. It says "a ḍamma on
    the first letter and a kasra before the last", which is true in VII–X (اُنْتُظِرَ). It makes no fatḥa argument,
    so I left it.

**Files:**

- The tip rows changed in `tips.js` and `Tip+All.swift`.
- `TipTrigger.swift` gains `confusedOnTense(_:_:_:)`.
- `TipPastOpeningVowelTests` is new: اِنْتَظَرَ, اُنْتُظِرَ and كَتَبَ.
- `TipPrefixVowelTests` gains يُخْرَجُ, and `TipTriggerTests` and `TipTests` cover the new case.
- `smoke.mjs` gains 3 checks.
- `tips.json` is regenerated (`wiring: tips-2 (follow-up)`).

### Needs the owner

1. **`FUTURE FIX, hollow passives`.** Two tips are false for a Form I hollow majhūl, which opens on a kasra (قِيلَ,
   بِيعَ, خِيفَ):
   - `majhul-madi-first-and-last` says a majhūl māḍī takes a ḍamma on its first letter;
   - the second sentence of `malum-madi-opens-on-a-fatha` says the majhūl's ḍamma-then-kasra shows on the first
     letter.

   7 dump lines hit this (بيع, زيد, خوف). I named it in both tables and didn't fix it.
2. **For the merge:** smoke is **576** (573). There are **39 tips** (38). The same three lines as above still have the
   old numbers.

### Choices to veto

| # | the choice | instead it could | built on? | where |
|---|---|---|---|---|
| 1 | The whole Forms II–IV tip stays off a two-tense row, both ways round. So أُكْتِبَ drawn as the present and picked majhūl now shows the two-tense tip alone, where it showed that tip and the Forms II–IV tip | keep only the reverse case off | yes: `tips.json` | both tables |
| 2 | A new trigger case, `confusedOnTense(tense, a, b)`: the pair confused either way round, on the word's tense | two tips with the same words, or a general "either" wrapper | no | `TipTrigger.swift` |
| 3 | The Forms II–IV tip moves up to just after the two-tense tip. Nothing else fires beside it on the forward mistake, so the forward results don't change | leave it where it was and move `majhul-mudari-shows-twice` after it | yes: `tips.json` | both tables |
| 4 | The new tip sits after `malum-madi-opens-on-a-fatha` and stays off a two-tense row like it. The lists are written out: `FATHA_OPENING_PAST_FORMS` and `KASRA_OPENING_PAST_FORMS` in the JS, inline in Swift | another id or place | yes: `tips.json` | both tables |
| 5 | The worked word is اِنْتَظَرَ, not اِكْتَتَبَ. كتب has no Form VIII passive here, so اِكْتَتَبَ can't be drawn while the Voice row is asked. The tip's example stays the owner's اِكْتَتَبَ · اُكْتُتِبَ | — | no | smoke, `TipPastOpeningVowelTests` |

### Proof

- `node web-prototype/test/smoke.mjs`: **576 passed, 0 failed**.
- Every `dump-*.mjs --check` and `export-content.mjs --check`: **up to date**.
- `swift test --filter 'Tip|Confusion|Parse'`: **218 tests in 37 suites passed**.
- `tips.json`: **39 tips**, 8,428 judgements and 1,011 cards. The counts are unchanged and 130 lines moved. The 325
  lines with no tip are still all blank rows.

**Not checked:** the app tests, the simulator (D55) and the whole SarfQuiz package.

### Leaves for later

- `FUTURE FIX, hollow passives`, at `majhul-madi-first-and-last` in both tables.
- `FUTURE FIX, kasra-opening pasts` is closed.

## Follow-up (D75–D76)

*Base `c1b4922`.*

**What changed:**

- **A new helper, `pastVoiceSigns`.** It is `tips/past-voice-signs.js` in the JS and `PastVoiceSigns` in Swift. It sorts
  a past word by how its two voices differ, using the verb type, the form, and the slot's past ending class (the
  doubled engine's merged and unfolded slots):
  - `dammaFirstKasraBeforeLast`: كَتَبَ · كُتِبَ, a ḍamma first and a kasra before the last letter;
  - `hollowFirstVowel`: Form I hollow, قَالَ · قِيلَ;
  - `doubledKasraInShadda`: a merged cell of a doubled verb in Form I or VIII (مُدَّ, اُمْتُدَّ);
  - `defectivePluralNoKasra`: a defective plural, رَمَوْا · رُمُوا.
- `majhul-madi-first-and-last` and `malum-madi-opens-on-a-fatha` now show only on the first class.
- **Two new tips, in the owner's words:**
  - `hollow-past-first-vowel-decides` fires either way round, only where the Voice row takes one voice, so the two
    voices are spelled apart;
  - `doubled-past-damma-is-the-one-sign` fires either way round, on merged cells in Forms I–VI.

  Both stay off two-tense rows.
- `FUTURE FIX, hollow passives` is gone.

**The exact check.** Over every past cell with both voices, all gates on (4,760 cells), each class matches what the
two spellings carry. Smoke checks this, and so does `PastVoiceSignsTests`; the kasra test is "a kasra on any letter
after the first". Your `past-vowels.mjs` prints 26 lines on the old `tips.json` and none on the new one.

**The cells that change, by class:**

| class | cells | what they get now |
|---|---|---|
| Form I hollow, voices spelled apart | 95 (زُرْتِ · زِرْتِ, قَالَ · قِيلَ, بَاعُوا · بِيعُوا, لُمْنَا · لِمْنَا, ذُقْتِ · ذِقْتِ) | the hollow tip, either way round |
| Form I hollow, spelled alike | 45 (بِعْتَ, زِدْنَا, خِفْنَ, هِبْتُم, نِلْتُ) | `voice-collapses-in-writing` alone |
| Form I merged doubled | 90 (حَبَّ · حُبَّ, حَلَّتْ, رَدَّا, شَدَّتَا, هَمَّ, مَسَّتْ, بَثَّتَا, ضَمَّا, شَقُّوا) | the doubled tip, either way round |
| Form VIII merged doubled | 5 (اِشْتَقَّ · اُشْتُقَّ) | the Forms VII–X tip when maʿlūm is answered majhūl; nothing the other way (*Needs the owner* 1) |
| defective plural | 71 (رَمَوْا · رُمُوا, اِقْتَضَوْا · اُقْتُضُوا) | nothing, but the Forms VII–X tip on a VIII or X maʿlūm answered majhūl |

All 25 of the dump's words are among these.

### Needs the owner

1. **Some wrong Voice rows now get no tip.** The suites required a tip on every wrong answer. Two cases now get
   none:
   - a defective plural's Voice row, which is your decision (D76);
   - Form VIII's merged doubled majhūl answered maʿlūm (اُشْتُقَّ). The doubled tip keeps to Forms I–VI, because
     VIII's maʿlūm opens on a kasra and its tāʾ changes vowel too, so "one sign" isn't true there.

   Smoke and `TipSweepTests` now count these Voice rows apart, named in the test, so the rest still have to get a
   tip. **Would you like either of these instead?**
   - The Forms VII–X tip both ways round. It is true for every VII–X pair, and would cover اُشْتُقَّ and اُقْتُضُوا.
   - Words for a Forms I–VI defective-plural tip.
2. **`wiring: tips-2 (MadiEndingClass is public)`.** `SharedGrammar.swift`, an engine file, makes `MadiEndingClass`
   and `PronounSlot.madiEndingClass` public, as `mudariEndingClass` already is. It comes before the Swift commit,
   which needs it.
3. **For the merge:**
   - smoke is **583** (576) and there are **41 tips** (39), with the same three doc lines out of date;
   - `PastVoiceSignsTests` (2 tests) isn't matched by `--filter 'Tip|Confusion|Parse'`, so I ran it on its own.

### Choices to veto

| # | the choice | instead it could | built on? | where |
|---|---|---|---|---|
| 1 | The classes come from what the grammar declares (verb type, form, past ending class), not from the two spellings. A tip has the answer, not the conjugation service | give the tips the conjugation service, which changes `Tip.shown`'s signature | no | `pastVoiceSigns`, `PastVoiceSigns` |
| 2 | The doubled forms that hide the kasra are written out: I and VIII. IV and X move it back (أُمِدَّ), III and VI don't merge in the majhūl (مُودِدَ) | — | no | the same |
| 3 | A defective plural is 3mp alone. The majhūl keeps its kasra in 3fs and 3fd (رُمِيَتْ). The naqis engine's past dropping slots are 3mp, 3fs and 3fd, but that list is about the maʿlūm | use the engine's list | no | the same |
| 4 | The lafīf types count as defective plurals too, by their weak lām, though no engine writes them yet | leave them out until an engine does | no | the same |
| 5 | The doubled tip keeps to Forms I–VI (in practice Form I) | include VIII | no | both tables |
| 6 | "Spelled apart" is read off the Voice row taking one voice, with a new trigger case `oneKeyRight(_:)` | test the spellings | no | `TipTrigger.swift` |
| 7 | Two moves to keep files under 400 lines: `readingsSpanTwoTenses` to `tips/readings-span-two-tenses.js`, and `Tip.questionKindTips` to `Tip+QuestionKinds.swift`, word for word | let the files run long | no | refactor commits |
| 8 | The tips dump's dedupe now counts the verb type | — | yes: `tips.json` | `dump-tips.mjs` |

### Proof

- Smoke: **583 passed, 0 failed**. That includes 6 worked-word checks and the check over every past cell.
- Every `dump-*.mjs --check` and `export-content.mjs --check`: **up to date**.
- `swift test --filter 'Tip|Confusion|Parse'`: **223 tests in 37 suites passed**. `--filter PastVoiceSigns`: **3 tests
  in 2 suites passed**.
- `tips.json`: **41 tips**, 12,214 judgements and 1,095 cards. Only 2 lines with a pick get no tip, both اُقْتُضُوا
  answered maʿlūm.

**Not checked:** the app tests, the whole SarfQuiz package and the simulator. The wiring changes only an access
level in SarfCore.

### Leaves for later

- *Needs the owner* 1.
- `FUTURE FIX, hollow passives` is closed.
