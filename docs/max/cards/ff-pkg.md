# Future-fix tidy-up: SarfQuiz package

## ff-pkg-1: one copy of each SarfQuiz test helper

### Done

Five commits on `u/ff-pkg`, all in `ios/Packages/SarfQuiz/Tests/SarfQuizTests/`. No source file of the package changed.

- **`one requireSendable`** (`6e62b687`): the four private copies in `SendableTests`, `RunConcurrencyTests`,
  `QuizCoverTests` and `RandomSourceTests` are gone. The one copy is internal, in `RequireSendable.swift`. All four had
  the same signature and an empty body.
- **`one seeded source`** (`ee561c16`): `SingleCorrectTests`' private `SeededSource` is gone. `SeededRandomSource` is
  already in the package (`Models/SeededRandomSource.swift`, public, used by the app and its tests), and the two stepped
  identically (SplitMix64, same constants, same order). The eight call sites now say `SeededRandomSource`.
- **`one test source`** (`84a7e6ea`): `RandomSourceTests`' private `SteppingSource` is gone; it uses
  `SteppingRandomSource`. Both start at 0 and add the same constant, returning the new state. `RandomSourceTests` is
  now in `SteppingRandomSource`'s `Used by:`.
- **`one replaying source`** (`c91a1866`): `FromMeaningQuestionParityTests`' private `JSRandomNumbers` is gone; it uses
  `ReplayedRandomNumbers`. Line by line the same: `numbers`, `used`, `ranOut`, `init(_:)`, and `next()` returning
  `UInt64(numbers[used]) << 32`, or `1` with `ranOut` set once the numbers run out. Both uses (maker and entry) are
  unchanged. It is now in `ReplayedRandomNumbers`' `Used by:`.
- **`one corpus hash reader`** (`197909b7`): `PoolParityTests`, `ParseQuestionParityTests`,
  `DerivedQuestionParityTests` and `FromMeaningQuestionParityTests` now call `BundledCorpus.rootsHash()`, as
  `DrillPresetPlanParityTests` already did. Their four private `CorpusHash` types and four copies of the bundle lookup
  are gone. The `ACCEPTED TRADE-OFF` comment stays once, in `BundledCorpus`. The stale-dump messages are unchanged.

### Not done and why

Nothing left out.

Two comments said more than was true:

- `one test source` said both files would move to `SeededRandomSource`. They did not: `SteppingRandomSource` does not
  mix its state, so its numbers differ from SplitMix64's, and the stream tests that use it depend on them. The copy in
  `RandomSourceTests` matched `SteppingRandomSource` exactly, so that is what it uses.
- `one corpus hash reader` named three tests. There were four; the fourth is `FromMeaningQuestionParityTests`
  (also found in the earlier S4-9 review).

### Tests run

`swift test --package-path .../u-ff-pkg/ios/Packages/SarfQuiz`

- Before: 1018 tests in 157 suites, passed, 1 known issue (`aMissingFixtureFailsTheTest`, expected).
- After: 1018 tests in 157 suites, passed, the same 1 known issue.

No assertion was changed or removed.

### Names chosen

- New file `RequireSendable.swift`, holding `func requireSendable<Value: Sendable>(_: Value.Type)`. The function name
  is the one the four copies already had.
- No other new names. The surviving types are `SeededRandomSource`, `SteppingRandomSource`, `ReplayedRandomNumbers`
  and `BundledCorpus.rootsHash()`.

### Not checked

- `docs/max/MAP.md` does not list `RequireSendable.swift`; it is outside this unit's area, so I left it.
- Older cards (`skeleton-pool`, `skeleton-run`, `s4-9`, `derived-fixes`, `s2-2-2-3`) still describe these
  `FUTURE FIX` comments as open. They are records, so I left them.
- I did not run the SarfCore or app suites, as the brief says.
