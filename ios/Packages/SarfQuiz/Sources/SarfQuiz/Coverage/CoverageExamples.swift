// The words that show what each table is, made from كتب, and three of the common verbs.

import SarfCore

/// Example words for the coverage screens. A word that can't be made is left out, so a list
/// may be shorter than three, or empty.
///
///     words(for: .past)   كَتَبَ كَتَبَا كَتَبُوا
///     commonVerbs         كَتَبَ نَصَرَ ضَرَبَ
///
/// Used by: AppModel.coverageExamples (holds the one), the coverage lists, Home's card,
/// Practice's cards, the sheet of what is not covered yet; CoverageExamplesTests.
public struct CoverageExamples: Hashable, Sendable {
    private let wordsByTable: [CoveredTable: [String]]
    /// The first three common verbs, each by its past he.
    public let commonVerbs: [String]

    /// Up to three words of a table; empty when none could be made.
    public func words(for table: CoveredTable) -> [String] {
        wordsByTable[table] ?? []
    }

    /// The root every table's words are made from.
    private static let rootKey = "كتب"

    /// Makes the words with the conjugation service. No common verb is given when the
    /// lexicon marks none.
    ///
    /// Used by: AppModel, at launch; CoverageExamplesTests.
    public static func make(lexicon: LexiconService, conjugation: ConjugationService) -> CoverageExamples {
        let commonVerbs = lexicon.candidates(types: [.salim], forms: [.i])
            .filter { $0.root.forms[$0.form]?.isCommon == true }
            .prefix(3)
            .compactMap { conjugation.conjugate(ConjugationSpec(root: $0.root, form: $0.form, shape: .madiMalum), slot: .p3ms) }
        guard let root = lexicon.root(forKey: rootKey) else {
            return CoverageExamples(wordsByTable: [:], commonVerbs: commonVerbs)
        }
        let wordsByTable = CoveredTable.allCases.map { ($0, words(of: $0, root: root, conjugation: conjugation)) }
        return CoverageExamples(wordsByTable: Dictionary(uniqueKeysWithValues: wordsByTable), commonVerbs: commonVerbs)
    }

    // CHOICE: manṣūb and majzūm share a table, so its three are he in each mood and they,
    // which is spelt alike in both. The derived nouns' three are the first three kinds.
    /// Up to three words of one table: the first three rows of its chart.
    ///
    ///     mansubAndMajzum   يَكْتُبَ  يَكْتُبْ  يَكْتُبُوا
    ///     derivedNouns      كَاتِب  مَكْتُوب  كِتَابَة
    ///
    /// Used by: make(lexicon:conjugation:).
    private static func words(of table: CoveredTable, root: Root, conjugation: ConjugationService) -> [String] {
        func word(_ tense: Tense, _ voice: Voice, _ mood: Mood?, _ slot: PronounSlot) -> String? {
            ChartShape(tense: tense, voice: voice, mood: mood).flatMap {
                conjugation.conjugate(ConjugationSpec(root: root, form: .i, shape: $0), slot: slot)
            }
        }
        func noun(_ type: DerivedNounType) -> String? {
            conjugation.derivedNoun(root, form: .i, type: type)
        }
        let words: [String?] = switch table {
        case .past:
            [word(.madi, .malum, nil, .p3ms), word(.madi, .malum, nil, .p3md), word(.madi, .malum, nil, .p3mp)]
        case .present:
            [word(.mudari, .malum, .raf, .p3ms), word(.mudari, .malum, .raf, .p3md), word(.mudari, .malum, .raf, .p3mp)]
        case .mansubAndMajzum:
            [word(.mudari, .malum, .nasb, .p3ms), word(.mudari, .malum, .jazm, .p3ms),
             word(.mudari, .malum, .nasb, .p3mp)]
        case .command:
            [word(.amr, .malum, nil, .p2ms), word(.amr, .malum, nil, .p2md), word(.amr, .malum, nil, .p2mp)]
        case .passivePast:
            [word(.madi, .majhul, nil, .p3ms), word(.madi, .majhul, nil, .p3md), word(.madi, .majhul, nil, .p3mp)]
        case .passivePresent:
            [word(.mudari, .majhul, .raf, .p3ms), word(.mudari, .majhul, .raf, .p3md),
             word(.mudari, .majhul, .raf, .p3mp)]
        case .derivedNouns:
            [noun(.ismFail), noun(.ismMaful), noun(.masdar)]
        }
        return words.compactMap { $0 }
    }
}
