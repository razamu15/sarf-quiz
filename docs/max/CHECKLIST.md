# Checklist

Every writer works to this list. Every checker reads the diff against it, item by item, and says on the card which
items it checked. The house rules in `CLAUDE.md` still apply. Where they and this list differ, this list wins: it holds
the newer rules from the owner's reviews of the Swift.

## Domain

1. **Absence is a value.** `nil` means "does not apply". No `-1`, no `Infinity`, no `""`, no plausible stand-in.
2. **Never default or silently correct domain data.** No `?? .au`. A missing fact stays `nil` until the code that
   has the context decides, or it fails loudly.
3. **Validate once, at a boundary.** `ConjugationService` owns every conjugation precondition. `grade()` owns every
   correctness judgement. No screen decides whether an answer is right.
4. **State a fact on the object that has it.** Don't infer it from another field's shape, or from a `nil`.
5. **Verb types have two layers.** Saved data and plans hold the granular `VerbType` (`ajwafWaw`). A student picks a
   `VerbTypeGroup`, which is expanded to its types at the UI boundary. Inside `SarfCore`, engines are registered per
   group; that is not a breach. `VerbTypeGroup` is not `Codable`.
6. **Never edit authored data**: lexicon roots, grammar stems, grammar tables. If one looks wrong, report it on the
   card.

## Shape

7. **Mirror the data.** Branches follow the grammar table's own order. No generic walkers, no helpers that wrap one
   lookup, no abstraction added to remove a branch, no optimisation without a measurement.
8. **Duplicated data is fine; duplicated logic is not.** Tables are written out per chart so each can be checked
   against a paper handout.
9. **Grammar files hold tables only.** Logic goes in the conjugator.
10. **Declarative tables over branching.** Adding a case should be one row.
11. **One type per file, named after it.** Files under 400 lines, shorter preferred. Every file name under
    `ios/Awzan` is unique; a section's name starts with its screen's name.
12. **Layers.** `DesignSystem` knows no domain type. A section takes the narrowest value it needs and calls no
    service. Only an `XModel` calls `SarfCore`, `SarfQuiz` or a service. `SarfCore` has no display strings and no
    settings. `SarfQuiz` imports no SwiftUI.
13. **State is derived, never applied.** An option's look (right, wrong, dimmed) is worked out from the answer each
    time the view draws, never set on the option once and remembered.
14. **Port literally first.** A refactor is its own commit. Engines get no tidy-up commit during the sprint.
15. **Practice never builds a plan.** Screens change a draft; one `draftPlan()` call makes the plan.

## Names

16. **Names stand alone** and say the domain concept: `nounType`, `verbFormStems`, never `kind` or `stems`. A field
    follows its type's name (`derivedNounType`). No suffix a reader has to already know.
17. **A stored name is forever**: a raw value, a `Codable` key, a saved setting. Pin each one with a test.

## Comments

18. **Every file starts with a one-line comment** saying what it is. The map reads it.
19. **A doc comment on a type or function**: one or two plain sentences, a tiny example if it helps (a short Arabic
    word is fine), then `Used by:`. Always keep `Used by:`.
20. **No context the reader lacks**: no slice or chunk numbers, no plan or doc section references, no decision ids,
    no "the JS does X", no history of bugs or rejected alternatives. Tests may say where an expected value came from
    (`smoke.mjs`, the corpus).
21. **An edge case gets one short line at most.** Inline comments only where a line would puzzle someone, in one
    sentence.
22. **A choice the docs didn't settle** is a `CHOICE:` comment in the code where it applies (`ACCEPTED TRADE-OFF:`
    for a known cost), and a row under *Choices to veto* on the card.
23. **A deferred problem** is a `FUTURE FIX, <short name>:` comment and a line under *Leaves for later*. Never fix it off-scope
    silently; never drop it silently.

## Tests and working safely

24. **Tests go in the package's or the app's test folder**, one file per thing tested and named after it, in Swift
    Testing, headless where the code allows.
25. **Every deliberate break the checker makes must fail a test** (gate 2).
26. **Parity dumps live in your scratch folder** (`BRIEF.md`), never in the repo. Never `git stash`.
27. **Stage files by name.** Never `git add -A` or `git add .`.
28. **Edit only the files your brief lists.** A change to a shared file goes in one separate commit titled
    `wiring: <unit>`.
29. **Tests on the right machine.** Package tests: `swift test --package-path <package>`. App tests: only on the
    agents' simulator, through `ios/tools/agent-app-test.sh` (see `BRIEF.md`). Never the booted iPhone 17 Pro.
    Never start the web preview.
30. **Generated files only through their generators**: `roots.json`, `golden-corpus.json`, the token files.
    `docs/max/MAP.md` is rebuilt at merge; never run the map script in a unit.
31. **Absolute paths only.** Never `cd` into another worktree or the main checkout.

## Added from your reviews

32. **An engine names sālim's tables for what it shares with sālim.** Where a form's stems or an ending set are
    sālim's, the engine returns `SalimGrammar.stems(for:)` or `SalimGrammar.ending(_:_:)`. It writes out only the
    rows where it differs, and rule 8 holds for those. Example: ajwaf's `case .ii: return .sound(SalimGrammar.stems(for:
    .ii))`. From the R2 calibration read, 2026-11-07 (ledger D5).
