# Card: tipgrid-test

Final test of the merged tip rebuild on `u/tipgrid-merge`, against base `e94801c1`.
Simulator: Awzan Agents only. Screenshots are in `tipgrid-test-shots/`.

## Suites run

| Suite | Result |
|---|---|
| SarfCore | 478 tests in 93 suites passed, 2 known issues (expected) |
| SarfQuiz | 967 tests in 151 suites passed, 1 known issue (expected) |
| App (Awzan) | 1329 tests in 179 suites, `** TEST SUCCEEDED **` |
| web-prototype smoke | 546 passed, 0 failed |

Nothing failed, so no base worktree was needed.

Greps: under `ios/` there is no `TriggeredTip`, `TipTrigger`, `PastVoiceSigns`,
`Tip.all`, `Tip.shown`, `Tip.first(answering` or `tips.json` left.
`web-prototype/js/tips` is gone.

## Seen in the simulator

Every tip below was read against the word and found true, unless it is listed
under *Tips that read wrong*.

Parse the word, pronoun doer style (shots 01–07):
- A card with four rows missed showed four tips, and a card with five rows missed showed five.
- A card with only the Iʿrāb row missed showed one tip.
- A Voice row whose grid cell is none showed no tip and no gap.

Parse the word, gender/person/number style:
- تُظَلَّلَا, all 7 rows missed: 7 tips (shots 08–11).
  - Form: doubled shadda. Tense: the prefix in front. Iʿrāb: the nūn.
  - Voice: Forms II/III/IV. Gender: the dual is both genders. Person: تـ. Number: the dual ending.
- يُتَمُّونَ, all 7 rows missed: 7 tips (shots 12–14).
- تُمَسِّي, 3 rows missed (Form, Iʿrāb, Number): 3 tips (shots 15–16).
- تُسْتَثْنَى, Voice only: 1 tip (shot 17).
- تَسْتَقْضُونَ, Person only: 1 tip.

Results, Stats and History:
- Results (shots 18–19, 27): each miss card shows the first missed row's tip, the same as the sheet.
- Stats (shot 20): the mistake cards load with tips.
- History (shot 21): question detail shows all 7 tips, identical to the sheet.

Derived nouns (shots 22–27):
- Pick the derivative:
  - هَائِب picked for the maṣdar of هَابَ: tip derivedKindFormIMasdar.
  - تَعْدِيد picked for اِسْتِعْدَاد: tip "اِسْتِـ before the root means Form X".
  - مُمِيت picked for the ism mafʿūl of أَمَاتَ: tip about the hollow IV/X yāʾ against alif.
- Which derivative:
  - maṣdar picked for رَاضِي: tip derivedKindFormIMasdar.
  - ism fāʿil picked for مَحْلُول: tip about the alif after the first letter against the mīm in front.

Match the meaning (shots 28–29):
- لَنْ تُمَرَّرْنَ picked for a meaning with no 'not': tip 'Will not' is لَنْ.
- نُبَاتُ picked for 'they lodged': tip on past against present.

Night appearance (shots 32–33): Stats and History tips are readable.
Text size xxxL (shot 31): the tip wraps and reads fine.

## Tips that read wrong

None is plainly false. These read misleading or incomplete:

1. **Form I or IV, on a doubled muḍāriʿ** (`FormTips.formIOrIVInMudari`).
   - On تُمَسِّي (Form I) with Form II picked, the tip talks about the prefix vowel.
     The shadda is what misled, and the tip does not mention it.
   - The tip says I and IV "are written alike" in the majhūl. The card marked only Form I right,
     because the lexicon has no Form IV مسّ.
   - The same happens on يُتَمُّونَ, which is Form IV only.
   - Shot 15.
2. **numberSingularInMudari** says a muḍāriʿ ending in ـينَ is singular.
   - On تَرْمِينَ (أَنْتِ and أَنْتُنَّ), with plural picked alone, this tip shows.
   - It does not say that word is plural too.
   - The grid's own doc comment lists this case. Reasoned from the code; not reached in the simulator.
3. **derivedKindFormIMasdar on hollow and defective Form I.** The tip says "A word on neither
   [فَاعِل nor مَفْعُول] is the maṣdar". The ism mafʿūl مَهِيب, مَقُول or مَرْمِيّ does not visibly sit on
   مَفْعُول. In shot 22, مَهِيب was one of the options.
4. **GenderTips, plural 3rd person.** On يَدْعُونَ (هُمْ and هُنَّ), with masculine picked alone, the tip is
   "ـْنَ is feminine", not a written-the-same tip. Reasoned from the code.
5. **Display (not wording)** (shots 10, 14, 19, 24, 25, 28, 29). A sentence that ends in Arabic puts its
   period or "(f)." on the wrong side, as in "هُمَا (f).".
   - Example lists such as "كَاتِب · مَكْتُوب" are laid out left to right. An Arabic reader therefore
     meets them in the reverse of the order the sentence names them.
   - A line break can split لَنْ from its verb.
   - This is likely in the tip text view, not the tables.

## Fixed here

Nothing. No failing test, stale expectation, crash or wrong wiring was found.

## Not fixed, needs a decision

- Items 1–4 above: whether to reword or split the cells.
- Item 5: bidi isolation for the tip's Arabic runs and example list.
- At the largest accessibility text size, the answer sheet header breaks (shot 30).
  - "Not quite" collapses beside "Full table", and the meaning wraps a few letters per line.
  - Continue and the tips are pushed off screen, and the sheet does not scroll.
  - This was not checked on base, so it may predate the rebuild.
- The sheet opens collapsed, and the expanded sheet keeps the readings fixed, so the tips area is small
  and needs a lot of scrolling.
- `TipMistake.pickedWordSpec` preconditions on an old saved answer whose option has no word spec.
  Stats and History would crash on such an answer. The screens card already raised this.
- A quiz quit partway is saved to History (for example "0 of 2"). This is probably by design.

## Not checked

- **Write the word** in the simulator.
  - Practice asks to add the Arabic keyboard in system Settings, and I did not change the simulator's settings.
  - ProduceTips is covered only by the SarfQuiz suite (`ProduceTipsTests`, `ProduceTipGridTests`), which passed.
- **Which form it is from**: no such card came up in the Derived nouns quiz.
- The تَرْمِينَ and يَدْعُونَ cases (items 2 and 4) were reasoned from the code, not seen.
- The sheet at accessibility text sizes on base `e94801c1`.
- The prototype in a browser: only the smoke suite ran.
