// The Arabic words of a tip's example, checked against the words the engine writes.

@testable import SarfQuiz

enum TipExamples {
    /// Each example word of these tips that no chart word spells. A particle in
    /// front (لَنْ يَكْتُبَا) is taken off first.
    ///
    ///     doerMudariHuma "يَكْتُبَانِ · لَنْ يَكْتُبَا"   →   [] when the engine writes both
    ///
    /// Used by: DoerTipGridTests, GenderTipGridTests, PersonTipGridTests, NumberTipGridTests.
    static func notWritten(by tips: [Tip], in words: [ChartWord]) -> [String] {
        let spellings = Set(words.map(\.spelling))
        return tips.flatMap { tip -> [String] in
            guard let example = tip.arabicExample else { return [] }
            return example.components(separatedBy: " · ")
                .map { $0.replacingOccurrences(of: "لَنْ ", with: "") }
                .filter { !spellings.contains($0) }
                .map { "\(tip.id): \($0)" }
        }
    }
}
