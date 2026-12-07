// The values of one type a view holds, found through Mirror, so a test can tap what a section hands its component.

/// Every value of a type held in a view's stored properties, at any depth, in the
/// order they are declared. A match is not searched inside.
///
///     StoredValues.all(ChartScopeAxis.self, in: PracticeChartScopeSection(model: model).body)
///     // the Tense, Iʿrāb and Voice axes, each chip with its tap
///
/// Found by type, never by a field's name, so a rename inside the component doesn't
/// break it.
///
/// Used by: PracticeChartScopeSectionTests and PracticeStartRowSectionTests, to tap the
/// chips, the length row and Start that a section's body hands its component.
enum StoredValues {
    static func all<Value>(_ type: Value.Type, in view: Any) -> [Value] {
        if let match = view as? Value { return [match] }
        return Mirror(reflecting: view).children.flatMap { all(type, in: $0.value) }
    }
}
