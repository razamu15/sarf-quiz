// One typed-answer field for the gallery and the tests, holding its own word and focus.

import SwiftUI

/// A typed-answer field with its own word and focus, as the quiz screen will hold
/// them. Nothing raises its focus, so a gallery page shows it idle with no keyboard
/// over the page; a tap focuses it and typing changes its word.
///
///     TypedAnswerSample(typed: "تَدْرُسَ", isRight: false)
///
/// CHOICE: the gallery, the previews and the tests all draw a live field through
/// this one sample, so none of them writes its own holder for the word and focus.
///
/// Used by: AnswerBench's typed-answer page, the field's previews through it, and
/// TypedAnswerFieldTests.
struct TypedAnswerSample: View {
    let isRight: Bool?
    @State private var typed: String
    @FocusState private var isFocused: Bool

    init(typed: String, isRight: Bool?) {
        self.isRight = isRight
        _typed = State(initialValue: typed)
    }

    var body: some View {
        TypedAnswerField("Your answer", placeholder: "…", text: $typed, isFocused: $isFocused, isRight: isRight) {}
    }
}
