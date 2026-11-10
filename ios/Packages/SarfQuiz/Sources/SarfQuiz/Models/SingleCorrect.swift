// The response most choice questions take: one right option among wrong ones, shuffled together.

/// One right option among wrong ones, shuffled together; a tap answers it.
///
///     right لَنْ تُنْصَرَ · wrong تُنْصَرُ, نُصِرَتْ, لَمْ تَنْصُرْ   →   the four in a random order, one pick
///
/// Each option carries what it stands for, so the answer saves what was picked,
/// never where it sat. A right option marked wrong, a wrong one marked right, or
/// a key offered twice is a mistake in the builder, and stops the app.
///
/// Used by: fromMeaningQuestion, derivedPickQuestion and derivedFormQuestion, each
/// question's maker; SingleCorrectTests.
func singleCorrect(_ right: AnswerOption, among wrong: [AnswerOption],
                   using random: inout some RandomSource) -> Response {
    precondition(right.isCorrect, "the right option \(right.key) is marked wrong")
    precondition(!wrong.contains(where: \.isCorrect), "a wrong option is marked right")
    let options = [right] + wrong
    precondition(Set(options.map(\.key)).count == options.count, "an option key is offered twice")
    return .choice(selectionRule: .one, options: options.shuffled(using: &random))
}
