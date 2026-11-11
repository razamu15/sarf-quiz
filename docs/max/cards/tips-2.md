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
