# tips-whole-app · the last test of the tip book, in the suites and in the running app

*Branch `u/tips-package` · tested at `abf8e048`, then again with the fixes below · simulator: Awzan Agents only*

## Needs the owner

Two small things about wording and cover, both the same on main. See *Tips to look at*.

## Suites

| Suite | Result | On main |
|---|---|---|
| SarfCore | 498 passed, 2 known issues | 498 |
| SarfQuiz | 933 passed, 1 known issue | 1,095 |
| SarfTips | 119 passed | not there |
| App | 1,511 passed, and 1,511 again after the fixes | 1,511 |
| Tip editor | 14 passed | not there |

No test failed at any point.

**SarfQuiz has 162 fewer tests:**

- 111 went to SarfTips, where they are 107. Four tested helpers that no longer exist, one tested that each row uses its
  own Swift table, and one new test was added.
- 51 checked the old Swift tip tables and went with them. The book's own check and the walk over every real word do that
  job now.
- SarfTips also has 12 new ones: the book's check, the example words and the walk.

## Seen in the simulator

Real quizzes from Home and Practice, answered wrong on purpose. Every tip was read against the word on screen, and every
one was true.

| Mistake | Word | Where |
|---|---|---|
| Form, tense, voice and pronoun, past | تَدَاوَلْتُنَّ | Sheet, Explain card (shot 1) |
| Two wrong pronouns at once, past | جَذَّفَتَا | Explain card |
| Two wrong pronouns written the same, past | عَطَّرْنَ | Sheet |
| Form, tense, iʿrāb, voice and pronoun, present | يُخَلِّطَانِ | Sheet, Explain card, History (shots 2, 3) |
| Iʿrāb half found, pronoun, present | يَشْحَنَا | Sheet |
| Pronoun alone, present | تُنَسِّلُونَ, تُفَقِّصْنَ | Sheet |
| Pronoun half found, present | تَقْلِمُ | Sheet |
| Gender, person and number rows | خِيرَا | Sheet |
| *Pick the verb from its meaning* | تُذْنِبُونَ for يَسْتَذْنِبُ | Sheet (shot 5) |
| *Which form is it from* | تَلْبِيط | Sheet |

- **Light and Night** both read. **Arabic examples** run right to left.
- **Text size:** nothing is cut off at the usual size. At a large accessibility size the sheet and the Explain card scroll
  to the whole tip and its example (shot 4).
- **A mistake with no tip:** ذِدْتِ answered maʿrūf. The sheet has only the crossed Voice pill, and the Explain card shows
  the two words and Got it. No empty box, no gap (shots 6, 7).
- **A right answer** shows no tip and no Explain button.
- **Saved answers:** History showed the same five tips for يُخَلِّطَانِ as the sheet. Results and Stats show one tip a card, and
  the ones I read were true.

## Loading the book

- 26 to 32 ms in a release build in the simulator, 44 ms in a debug build, once per run. It is on the main thread.
- On a first launch it happens while the welcome screen is made. On later launches it happens at the first wrong Check,
  seen with a timing print: nothing at start, nothing when the quiz opens, then 32 ms at Check.
- That is about two frames, and I saw no pause. Not timed on a real phone.
- All seven JSON files are inside the built app, the same bytes as in the repo.

## Fixed here

- `a9a6eb95`: comments that named callers which no longer call, in `TipMatrix` and `SharedGrammar`. The gallery's long word
  had a tip that is no longer in the book. It now has the book's.
- `43b7694d`: the product spec pointed to the deleted tips folder.

No behaviour changed, and no tip was reworded.

## Tips to look at

None is false.

1. **`tense-prefix-kept-in-jazm`**, shown for يُخَلِّطَانِ answered amr: "A muḍāriʿ keeps its prefix when it is majzūm." The
   word is marfūʿ, so the tip talks about a mood the student is not looking at. It shows for every mood.
2. ***Write the word*, one ending typed for another.** تَكْدَحُونَ typed for تَكْدَحْنَ gets no tip. The lookup only counts it
   as an ending mistake when the last letter is wrong, or letters are added or left off at the end. Otherwise it counts as
   wrong letters, and Form I has no tip for those. In Form II, يُقَدِّمُونَ typed for يُقَدِّمْنَ would get "Form II doubles the
   middle root letter", which is not the mistake. I read that second case from the code and did not see it on screen.

## Not fixed

- `product-spec/reference/questions.md` still says every wrong answer gets a tip. Some get none, so the line needs the
  owner's decision.
- `docs/max/MAP.md` lists line counts, and two files changed by a line or so. Run `ios/tools/map.mjs` after the merge.

## Not checked

- A real phone, for speed or for text.
- VoiceOver.
- The largest accessibility size in a real quiz. Only the gallery page was opened at it, and only its top was read.
- *Pick the derivative* and *Which derivative* on screen. Their tests passed.
