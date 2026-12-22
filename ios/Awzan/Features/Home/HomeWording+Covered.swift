// The words of Home's Quick practice card for what the student has covered.

import SarfCore
import SarfQuiz

extension HomeWording {
    /// Shown under Start, which is off, when only the derived nouns are covered.
    static let noTableToAsk = "Quick practice asks verb tables. Add one to start."

    /// The line under the title.
    ///
    ///     1   The table you’ve covered.
    ///     3   A mix of what you’ve covered.
    ///
    /// Used by: the Home covered practice section.
    static func coveredLine(askedTableCount: Int) -> String {
        askedTableCount == 1 ? "The table you’ve covered." : "A mix of what you’ve covered."
    }

    /// The line at the card's foot, for a student who has covered everything.
    ///
    /// Used by: the Home quick practice section.
    static let coveringEverythingLine: [CardFootLinkPart] = [.plain("Covering"), .strong("everything")]

    /// The line at the card's foot, for a student part way through. The derived nouns count.
    ///
    ///     1 of 7 tables covered · Add
    ///     7 of 7 tables covered · Add verbs
    ///
    /// Used by: the Home covered practice section.
    static func tablesCoveredLine(_ coverage: Coverage, adding topic: NotCoveredYetTopic) -> [CardFootLinkPart] {
        let add = switch topic {
        case .tables: "Add"
        case .verbs:  "Add verbs"
        }
        return [.strong("\(coverage.tables.count) of \(CoveredTable.allCases.count) tables"), .plain("covered"),
                .dot, .action(add)]
    }

    /// The verbs a mix is drawn from, and its forms when there is one beyond Form I. Nil when
    /// there is nothing to name.
    ///
    ///     Common verbs.
    ///     Sound and doubled verbs.
    ///     Sound verbs. Forms I and II.
    ///
    /// Used by: the Home covered practice section.
    static func coveredVerbsLine(_ coverage: Coverage, playableTypes: [VerbType]) -> String? {
        let sentences = [verbsSentence(coverage, playableTypes: playableTypes), formsSentence(coverage)].compactMap { $0 }
        return sentences.isEmpty ? nil : sentences.joined(separator: " ")
    }

    private static func verbsSentence(_ coverage: Coverage, playableTypes: [VerbType]) -> String? {
        switch coverage.verbs {
        case .commonVerbs:
            return "Common verbs."
        case .verbTypes:
            let names = verbNames(coverage, playableTypes: playableTypes)
            guard let first = names.first else { return nil }
            return "\(listed([first] + names.dropFirst().map { $0.lowercased() })) verbs."
        }
    }

    /// The kinds of verb covered, a whole family by its own name, and one covered in part by
    /// its groups.
    ///
    ///     all the weak types   Weak
    ///     ajwaf alone          Hollow
    ///
    /// Used by: verbsSentence(_:playableTypes:).
    private static func verbNames(_ coverage: Coverage, playableTypes: [VerbType]) -> [String] {
        VerbTypeFamily.offered(playableTypes: playableTypes).flatMap { family in
            if coverage.covers(family, playableTypes: playableTypes) { return [family.term.english] }
            return family.groups
                .filter { group in coverage.covers(group) && group.verbTypes.contains(where: playableTypes.contains) }
                .map(\.term.english)
        }
    }

    private static func formsSentence(_ coverage: Coverage) -> String? {
        let numerals = VerbForm.offeredForms.filter(coverage.forms.contains).map(\.term.english)
        if coverage.forms.isSubset(of: [.i]) { return nil }
        if coverage.formsNotCovered.isEmpty { return "Every form." }
        return numerals.count == 1 ? "Form \(numerals[0])." : "Forms \(listed(numerals))."
    }

    /// Words as a sentence lists them: `Sound, doubled and weak`.
    ///
    /// Used by: verbsSentence(_:playableTypes:), formsSentence(_:).
    private static func listed(_ words: [String]) -> String {
        guard let last = words.last, words.count > 1 else { return words.joined() }
        return "\(words.dropLast().joined(separator: ", ")) and \(last)"
    }
}

extension HomeModel.CannotStartReason {
    /// Why Start is off on the card for what is covered, in one line under it.
    ///
    /// Used by: the Home covered practice section.
    var explanationForTheCoveredMix: String {
        switch self {
        case .noWords:        "None of the verbs you’ve covered can be drawn yet."
        case .gaveNoQuestion: "What you’ve covered could not make a question."
        }
    }
}
