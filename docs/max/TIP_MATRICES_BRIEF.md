# The tip matrices: common brief

Read `ios/Packages/SarfTips/README.md` first: it is the contract for the data every unit shares. Then your unit below.
`docs/max/TIPS_BRIEF.md` still holds for tip wording, house rules, where you work, commits and the card you hand back,
except where this page differs: tips are now JSON, not Swift, and they live in their own package.

**The owner's words:** "i like the 5 matrices that we have in our latest state … make sure that all the tip related
stuff is within a self contained part of the code with a simple api. … i want to create a UI, an easy to use UI, where
i can see the matrices visually and intuitively in a way that makes sense. and i can easily see and edit the tips
inside each matrices, and so that i can easily look at and verify that stuff."

The five matrices are drawn in `/Users/saad/Desktop/sarf-quiz-app/.lavish/tip-layouts/index.html`, sections *Latest*
and *Why voice has its own matrix*.

**Token budget is tight.** Read only what you need, print only what you need, do not run whole suites, and do not
start agents of your own. Commit as you go, so nothing is lost if you are cut off.

## Unit 1: `tips-package`

Build the Swift package `ios/Packages/SarfTips` (depends on SarfCore and SarfQuiz) and delete `SarfQuiz/Tips/`.

1. Before deleting anything, write the parity baseline to your scratch folder: for every word of the bundled lexicon's
   parse cards, and each wrong pick a row can take, the tip id the current code gives. Also the other question types.
2. `TipBook` decodes `Resources/Book/` once (`.copy` the folder) and checks it: unknown tip id, missing or extra box
   in a split, missing cell off the diagonal, duplicate id, a table the code asks for that is not there, a table
   nobody asks for, an unused tip. Each is a named error. The bundled book is loaded in one `static let` that stops
   the app with that error. `Tip.forEachMissedRow(of:)` and `Tip.answering(_:in:)` keep their names.
3. One lookup file per row, plain branches as now. No tip id appears in Swift; code asks for a matrix cell or a table.
   `Confusion` stays in SarfQuiz, because Stats reads it too; make public only what the new package needs.
4. The Pronoun row's new rule:
   - two tenses spell the word: the table `pronounTwoTenses`;
   - wrong picks all on one line: `cells[line of the word's own pronoun][that line]`, whatever else was picked or left out;
   - otherwise, several pronouns were right: the table `pronounWrittenTheSame`;
   - otherwise: `noSinglePick[line of the word's own pronoun]`.
5. The Form row: several forms right, the table `formIAndIVWrittenTheSame`; otherwise `cells[was][picked]`.
   *Pick the verb from its meaning* now reads the pronoun and form matrices with the verb picked against the one wanted.
6. `IntroductionExample.irabTip` uses a tip from inside SarfQuiz. Move what needs the tip out to the caller or to
   SarfTips, whichever is smaller. Link the package to the app and test targets in `Awzan.xcodeproj` by hand, as
   SarfQuiz is linked, and add `import SarfTips` where the app needs it.
7. Move the tip tests across. Tests name tips by id; a test-only `Tip.named("…")` is fine. Drop tests that only
   repeat what the book's check proves. The per-row report files in `docs/tips/` go: the editor replaces them. Keep
   one check that walks every real word, imported lexicon included: no hole, and no word landing on `noWords`.
8. Parity: rerun the baseline. The matrices are seeded with today's tips, so the only differences allowed are the
   ones rule 4 makes where several pronouns were right and a wrong one was picked. Say how many on your card.

Commit the package building with its data and lookup as early as you can; unit 3 starts from it.

## Unit 2: `tips-editor`

Build `ios/Packages/SarfTips/Editor/`: a small Node server with no dependencies (`serve.mjs`, port 4175) and a page in
plain HTML, CSS and JS modules. Add `tip-editor` to `.claude/launch.json`. It reads and writes the JSON in
`Sources/SarfTips/Resources/Book/` directly, so a saved edit is what the next app build ships. Write the files back
with `JSON.stringify(x, null, 2)` and a final newline, so an edit's git diff is only the edit.

Who uses it: the owner, who knows the Arabic well, has little time, and has asked for explanations to be drawn rather
than described. He will use it on a laptop to read every tip, fix wording and mark what he has checked.

**What he must be able to do**

1. Pick one of the five matrices, and a tense where there are several. One line says what the matrix is for, in plain
   words: "Opened when the Pronoun row is wrong."
2. See the whole matrix on one screen: what it was down the side, what was picked along the top, both labelled, with
   Arabic pronouns, form patterns (فَعَّلَ) and plain tense names. Each cell draws its inside small, so a cell whose
   boxes share one tip looks different from a split one. A missing tip stands out. Boxes no word reaches are quiet.
3. Click a cell. A panel beside the matrix says "It was هُمْ. They picked هُنَّ.", draws the inside large with its axes
   labelled, and shows the tip of the box chosen: real example words for both sides from the engine, the tip as the
   app shows it, and the sentence and the Arabic example in fields he can edit in place.
4. Save with one action, with undo for the last change. Say what else the edit changes before he saves ("This tip is
   in 4 other boxes", listed on demand), and let him make the change for **only this box**, which gives it its own tip.
5. When he changes a sentence that also stands word for word inside other tips, offer to change it in those too.
6. Give a box a different existing tip (search by text), write a tip where there is none, split a cell or a box by
   any axis that still applies, and join a split back into one tip. Changing a cell also changes its mirror (it was B,
   they picked A) unless he turns that off.
7. Mark a tip as checked. Keep that in `Editor/checked.json` as the tip's id and a hash of its text, so an edited tip
   goes back to unchecked. Show progress for each matrix, and a Next unchecked button.
8. Move between cells with the arrow keys, and find any tip by its text.
9. The other tables (`other-tables.json`) sit under one quieter sixth item, as a list of tables with the same panel.

**Example words** come from the web prototype's engine (`web-prototype/js/`, the way its own tools import it), worked
out once when the server starts. For a box, take words of that box's kind for what it was, and the same verb with the
picked value changed for what was picked; show a few, not one, and prefer common verbs. If the picked value can make
no word, say so.

**The look** is the project's own design system, Midād (`design/midad/`): its tokens, fonts and colours. Light and
dark. Large Arabic with room for its marks, and never Arabic letter-spacing. Plain words for every label: no ids, no
"cell", "box" or "split by naqis" where a plainer phrase does, and no helper text that only repeats a label. The id can
sit small in the panel, because he quotes ids back to us.

The server checks every write with the README's rules and refuses a bad one with a message that says what is wrong.
It only listens on localhost, and only ever writes inside the Book folder and `checked.json`. Refuse a save when the
file changed on disk since the page loaded it, and offer to reload. Give the book operations (edit, split, join,
mirror, own copy) a small test file run with `node --test`. Drive the page yourself with Playwright or the built-in
browser on a **copy** of the book, look at screenshots in light and dark, and fix what looks wrong.

## Unit 3: `tips-content`

The pronoun matrix is already written (239 tips, by a script that checked every sign against every engine word). This
unit writes the **form matrix**: 36 pairs of forms in each tense, Form IX aside, plus the boxes that need their own.

Today every cell of a row holds the same tip, about the form it was. Each cell should now tell the two forms apart:
what sign the one has and what sign the other has. Same shape as the pronoun tips: one short sentence for each form's
sign, the same sentence wherever that form appears in that kind of word, a first sentence only where it helps ("Both
have a ت in front."), and an Arabic example with the two words, in matrix order. Both directions share one tip.

- Start from today's `form-*` tips: they are the owner's wording. Reuse their phrases.
- The sign changes with the tense. Form IV's hamza is there in أَكْرَمَ and gone in يُكْرِمُ. Form V and VI have their ت
  after the prefix in the muḍāriʿ. In the amr, Form I, VII, VIII and X open on a hamzat al-waṣl.
- **Split only the cells that need it**, by `verbType`, `voice`, or both. Known cases: Form I ajwaf (قَالَ has an alif
  and is not III); muḍāʿaf I against II (مَدَّ, مَدَّدَ); mithāl VIII (اِتَّصَلَ); hamza-first III against IV (آخَذَ, آمَنَ);
  ajwaf III and VI in the majhūl (قُووِلَ against قُوِّلَ), which the owner raised himself; Form III majhūl (كُوتِبَ), whose
  alif is a wāw; Forms I and IV in the muḍāriʿ majhūl, which are written the same; II, III and IV in the muḍāriʿ,
  whose prefix has a ḍamma in both voices.
- Also the Voice matrix, Form III ajwaf in the past, majhūl: today it holds the general "ḍamma then kasra" tip. Give
  it one that says the alif turns into a wāw: قَاوَلَ, قُووِلَ. Do the same for Form VI if the engine has words.
- Check every sentence against every word its boxes cover, with the engine, the way `pronoun-tips.mjs` does. A sentence
  that fails for some words gets a split or is reworded. Where no true short sentence exists, leave `notWritten` and
  list it on the card. A wrong tip is worse than a missing one.
- Delete tips nothing uses any more.
