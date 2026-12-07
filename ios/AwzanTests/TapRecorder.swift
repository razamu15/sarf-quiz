// The values a Practice section's chips or cards were tapped with, in order, for the tests of what each tap calls.

/// Stands in for a model intent: each tap is noted, and nothing else happens.
///
///     let taps = TapRecorder<VerbForm>()
///     PracticeFormSection.chips(draft, toggle: taps.record).forEach { $0.action() }
///     taps.values    // [.i, .ii, .iii, …]
///
/// A class, so the main-actor closure a section takes can note into it.
///
/// Used by: PracticeQuizTypeSectionTests, PracticeVerbTypeSectionTests,
/// PracticeFormSectionTests, PracticeChartScopeSectionTests, PracticeStartRowSectionTests.
@MainActor
final class TapRecorder<Value> {
    private(set) var values: [Value] = []

    func record(_ value: Value) {
        values.append(value)
    }
}
