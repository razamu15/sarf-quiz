// The words of a Practice card's closed line: what the student has not covered yet, named or counted.

import SarfCore
import SarfQuiz

/// What a card leaves out, in a few words: by name when three names or fewer say it, and
/// counted otherwise.
///
///     charts   the command, the passive, derived nouns   ·   6 tables
///     verbs    hollow verbs, Form X   ·   3 kinds of verb, 8 forms   ·   more verbs, 8 forms
///
/// Used by: the Practice screen's Which verbs and Which charts cards;
/// PracticeNotCoveredWordingTests.
enum PracticeNotCoveredWording {
    static let title = "Not covered yet"

    /// The most names a line holds before it counts instead.
    private static let mostNames = 3

    /// What a card's line says after its title; nil when the card leaves nothing out, and
    /// then it has no line. The kind of question has none.
    ///
    /// Used by: the Practice screen; PracticeNotCoveredWordingTests.
    static func detail(of card: PracticeCard, partial: PracticePartialCoverage) -> String? {
        switch card {
        case .quizType: return nil
        case .verbs:    return verbs(partial.coverage, playableTypes: partial.playableTypes)
        case .charts:   return tables(partial.coverage.tablesNotCovered)
        }
    }

    // CHOICE: the tables are counted one by one, so the two passives are one name but two tables.
    /// The tables left out, in teaching order.
    ///
    /// Used by: detail(of:partial:).
    private static func tables(_ tables: [CoveredTable]) -> String? {
        guard !tables.isEmpty else { return nil }
        let bothPassives = tables.contains(.passivePast) && tables.contains(.passivePresent)
        let names: [String] = tables.compactMap { table in
            switch table {
            case .past:            return "the past"
            case .present:         return "the present"
            case .mansubAndMajzum: return "manṣūb and majzūm"
            case .command:         return "the command"
            case .passivePast:     return bothPassives ? "the passive" : "the past passive"
            case .passivePresent:  return bothPassives ? nil : "the present passive"
            case .derivedNouns:    return "derived nouns"
            }
        }
        return names.count <= mostNames ? names.joined(separator: ", ") : "\(tables.count) tables"
    }

    /// The kinds of verb left out, then the forms.
    ///
    /// Used by: detail(of:partial:).
    private static func verbs(_ coverage: Coverage, playableTypes: [VerbType]) -> String? {
        let groups = coverage.groupsNotCovered(playableTypes: playableTypes)
        let forms = coverage.formsNotCovered
        let isCounted = groups.count + forms.count > mostNames
        var parts: [String] = []
        switch coverage.verbs {
        // The rest of the sound verbs are missing too, so a count of kinds would mislead.
        case .commonVerbs:
            parts.append("more verbs")
        case .verbTypes:
            if isCounted {
                if !groups.isEmpty { parts.append(groups.count == 1 ? "1 kind of verb" : "\(groups.count) kinds of verb") }
            } else {
                parts += groups.map(name)
            }
        }
        if !forms.isEmpty {
            parts.append(isCounted ? (forms.count == 1 ? "1 form" : "\(forms.count) forms")
                                   : PracticeWording.forms(Set(forms)))
        }
        return parts.isEmpty ? nil : parts.joined(separator: ", ")
    }

    /// A kind of verb as it reads inside a line.
    ///
    /// Used by: verbs(_:playableTypes:).
    private static func name(_ group: VerbTypeGroup) -> String {
        switch group {
        case .salim:  return "sound verbs"
        case .mahmuz: return "hamzated verbs"
        case .mudaaf: return "doubled verbs"
        case .mithal: return "assimilated verbs"
        case .ajwaf:  return "hollow verbs"
        case .naqis:  return "defective verbs"
        case .lafif:  return "lafīf verbs"
        }
    }
}
