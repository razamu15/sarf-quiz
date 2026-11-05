// Which of a pool's derived-noun facts a rule counts.

/// One fact of a pool's derived nouns, named so a rule can say which one it
/// counts. Each names one set of `DerivedNounSummary`.
///
///     forms   "Which form it is from" is live while the nouns come from two forms
///
/// Used by: LiveRule, relevance (it counts the named set).
public enum DerivedNounFact: Hashable, Sendable {
    case derivedNounTypes, forms
}
