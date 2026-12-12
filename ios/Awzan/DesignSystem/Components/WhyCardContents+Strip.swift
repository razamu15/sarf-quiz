// What an Explain card keeps of its contents when it shrinks to a strip over the table.

extension WhyCardContents {
    /// The answers the strip names: each right answer, found or left out, with its pronoun;
    /// or the wrong picks, then what is right.
    ///
    ///     she picked of she and you (m)     ✓ she هِيَ    ＋ you (m) أَنْتَ
    ///     he picked for the same word       ✕ he هُوَ    ✓ she هِيَ    ✓ you (m) أَنْتَ
    ///
    /// A pick the right column names too was right, so it is not crossed.
    ///
    /// Used by: WhyCard, for its strip; WhyCardStripTests.
    var stripAnswers: [WhyCardStripAnswer] {
        switch self {
        case .pickedAgainstRight(_, let picked, _, let right, _):
            return picked.filter { !right.contains($0) }.map { WhyCardStripAnswer(mark: .wrong, label: $0) }
                + right.map { WhyCardStripAnswer(mark: .right, label: $0) }
        case .rightAnswers(_, let answers):
            return answers.map { answer in
                WhyCardStripAnswer(mark: answer.isPicked ? .right : .missed,
                                   label: ChipLabel(english: answer.name, arabic: answer.pronoun))
            }
        }
    }
}
