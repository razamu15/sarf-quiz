// What a session draws its words from, and for how long.

import SarfCore

/// The setup of one session: which words to draw and how many questions to ask.
///
///     quizType   identify
///     tenses     madi, mudari      ┐
///     voices     malum             ├ the charts: past active, present active marfūʿ
///     moods      raf               ┘
///     forms      I, II, X
///     verbTypes  salim, mudaaf
///     derivedNounTypes  ismFail, masdar     (a derived-noun quiz only)
///     length     fixed(10)
///     verbRange  everyVerb
///
/// It names words, not questions: the quiz decides what is worth asking about the
/// words it draws.
///
/// An axis with nothing in it admits no words. `moods` only matters when `mudari`
/// is in `tenses`; it is kept as the student set it either way. `derivedNounTypes`
/// only matters for the derived-noun quiz and is kept the same way.
///
/// `verbTypes` holds engine types (`ajwafWaw`), not the groups a student picks
/// (`ajwaf`).
///
/// Encodable but not Decodable: a saved plan comes back through `restore(from:)`,
/// which checks it.
///
/// Used by: the Practice draft and the drills (they make plans), the word pool
/// (it reads them), the saved sessions.
public struct QuizPlan: Hashable, Sendable {
    public let quizType: QuizType
    public let tenses: Set<Tense>
    public let voices: Set<Voice>
    public let moods: Set<Mood>
    public let forms: Set<VerbForm>
    public let verbTypes: Set<VerbType>
    /// The kinds of derived noun a derived-noun quiz asks about.
    public let derivedNounTypes: Set<DerivedNounType>
    public let length: Length
    /// Whether it draws from every verb its types and forms admit, or the common ones alone.
    public let verbRange: VerbRange

    // CHOICE: a plan made without a verb range draws from every verb, as a plan saved
    // without one does.
    public init(quizType: QuizType, tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>,
                forms: Set<VerbForm>, verbTypes: Set<VerbType>, derivedNounTypes: Set<DerivedNounType>,
                length: Length, verbRange: VerbRange = .everyVerb) {
        self.quizType = quizType
        self.tenses = tenses
        self.voices = voices
        self.moods = moods
        self.forms = forms
        self.verbTypes = verbTypes
        self.derivedNounTypes = derivedNounTypes
        self.length = length
        self.verbRange = verbRange
    }

    /// How many questions a session asks.
    public enum Length: Hashable, Sendable {
        /// A set number, at least 1.
        case fixed(Int)
        /// Until the student stops.
        case endless
    }

    /// The charts these axes admit, in the order the Tables screen shows them.
    ///
    ///     tenses madi, amr · voices malum, majhul   →   past active, past passive, command
    ///
    /// The command is one chart whatever the voices and moods say.
    ///
    /// Used by: the word pool.
    public var charts: [ChartShape] {
        ChartShape.all.filter { shape in
            guard tenses.contains(shape.tense) else { return false }
            switch (shape.tense, shape.mood) {
            case (.madi, _):
                return voices.contains(shape.voice)
            case (.mudari, let mood?):
                return voices.contains(shape.voice) && moods.contains(mood)
            case (.mudari, nil):
                preconditionFailure("a muḍāriʿ chart always has a mood")
            case (.amr, _):
                return true
            }
        }
    }
}

// CHOICE: the verb range is written only when it is not every verb, so a plan on every
// verb is saved in the same bytes as one saved before there was a range.
// How a plan is saved: each axis as a list in the order of its cases, so the same
// plan is always the same bytes.
extension QuizPlan: Encodable {
    private enum CodingKeys: String, CodingKey {
        case quizType, tenses, voices, moods, forms, verbTypes, derivedNounTypes, length, verbRange
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(quizType, forKey: .quizType)
        try container.encode(tenses.inCaseOrder, forKey: .tenses)
        try container.encode(voices.inCaseOrder, forKey: .voices)
        try container.encode(moods.inCaseOrder, forKey: .moods)
        try container.encode(forms.inCaseOrder, forKey: .forms)
        try container.encode(verbTypes.inCaseOrder, forKey: .verbTypes)
        try container.encode(derivedNounTypes.inCaseOrder, forKey: .derivedNounTypes)
        try container.encode(length, forKey: .length)
        switch verbRange {
        case .everyVerb:   break
        case .commonVerbs: try container.encode(verbRange, forKey: .verbRange)
        }
    }
}

private extension Set where Element: CaseIterable {
    var inCaseOrder: [Element] { Element.allCases.filter { contains($0) } }
}

/// A length is saved as its number (`10`) or the word `"endless"`.
extension QuizPlan.Length: Codable {
    private static let endlessName = "endless"

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let count = try? container.decode(Int.self) {
            guard count >= 1 else {
                throw DecodingError.dataCorruptedError(
                    in: container, debugDescription: "a quiz of \(count) questions")
            }
            self = .fixed(count)
        } else if (try? container.decode(String.self)) == Self.endlessName {
            self = .endless
        } else {
            throw DecodingError.dataCorruptedError(
                in: container, debugDescription: "a quiz length is a number or \"\(Self.endlessName)\"")
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .fixed(let count): try container.encode(count)
        case .endless:          try container.encode(Self.endlessName)
        }
    }
}
