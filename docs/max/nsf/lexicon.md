# Unit `lexicon`: mark the common verbs

Worktree `/Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-nsf-lexicon`, branch `u/nsf-lexicon`.
Read `docs/max/NSF_BRIEF.md` first, then `docs/LEXICON_IMPORT_PLAN.md` ("Three kinds of file, each with one
writer") and `web-prototype/js/lexicon/roots.js`. This unit is data and JavaScript tooling only. No Swift.

## What is being built

A beginner's quizzes draw from a short set of common sound verbs. The owner decided the mark sits on the verb's own
record: `I: { bab: 'au', meanings: ['to write'], common: true }`, on the Form I record, written only when true.

The 22 verbs: كتب نصر ضرب فتح سمع علم جلس خرج شرب درس نظر جمع كسر عمل غفر حكم ذهب دخل فهم حفظ رجع لعب.

- The first 16 are in the hand-written reference set (`web-prototype/js/lexicon/roots/salim.js`). All 22 are in
  the imported lexicon (`web-prototype/js/lexicon/imported/salim.json`).
- لعب has no Form I record in the imported lexicon, so the app does not have لَعِبَ. Complete it by hand:
  bāb `ia` (لَعِبَ يَلْعَبُ), maṣdar لَعِب, intransitive, meaning "to play", English played / plays / playing. Mark its
  facts as hand-sourced the way the import plan says a hand correction is marked, so a re-merge keeps them. List it
  on your card for the owner to check.

## Do

1. Mark Form I of the 16 in `roots/salim.js` and of the 22 in `imported/salim.json`.
2. Make every reader and writer carry the mark and nothing else change:
   the record validation in `js/lexicon/`, `tools/export-content.mjs` (→ `roots.json`),
   `tools/lexicon-import/merge.mjs` and its helpers (a re-merge must keep a mark made by hand in the imported
   file, and bring a mark over from the hand-written roots), `tools/lexicon-import/export-app-lexicon.mjs`
   (→ `lexicon.json`; add `common` to the fields the app reads). A mark of `false` is rejected: leave it out.
3. Regenerate `roots.json` and `lexicon.json` with the scripts. Never edit a generated file by hand.
4. Before you touch anything, take the parity snapshot (`docs/ARCHITECTURE.md` §10) and dump every word the app
   lexicon gives. After: the reference set's parity diff is zero, `golden-corpus.json` is byte-identical, and the app
   lexicon's only new words are لعب Form I's. Put the diff counts on your card.
5. The owner edits the lexicon between sessions. Stage your files by name, and if the snapshot baseline does not
   match the committed files before you start, stop and say so.

## Tests

`node web-prototype/test/smoke.mjs` (0 failed), `export-content.mjs --check`, `export-app-lexicon.mjs --check`, and
the import tools' own tests (`tools/lexicon-import/test*.mjs`), with a new test that a hand-made mark survives a
merge and reaches both JSON files. Then `swift test --package-path <worktree>/ios/Packages/SarfCore --filter Lexicon`
to show the Swift loaders still read both files (the Swift field is another unit's; an unknown key is ignored).

## Done when

Both JSON files carry `"common": true` on exactly the 16 and the 22, لَعِبَ is in the app lexicon, every check above
is green, and your card says how the mark travels from the source files to each JSON file.
