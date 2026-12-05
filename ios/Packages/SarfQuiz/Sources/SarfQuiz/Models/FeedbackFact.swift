// One fact about the word on the answer sheet: what kind it is, its Arabic and its English.

/// One thing the answer sheet says about the word, written in Arabic and in
/// English. A half the fact has none of is `nil`, never empty.
///
///     tense    arabic مُضَارِع           english present
///     form     arabic nil                english Form I
///     meaning  arabic nil                english to help
///
/// Used by: Feedback, the builders (make them), the answer sheet.
public struct FeedbackFact: Hashable, Sendable, Codable {
    public let kind: FeedbackFactKind
    public let arabic: String?
    public let english: String?

    init(_ kind: FeedbackFactKind, arabic: String?, english: String?) {
        self.kind = kind
        self.arabic = arabic
        self.english = english
    }
}
