// How one form of a root behaves: its meaning, and the few facts the engines
// can't work out from the letters alone.

/// How one specific form (Form I, II, V, VII, ...) behaves for a single root.
/// A root has one `RootForm` for each form it is used in.
///
///     كتب, Form II: "to make (someone) write", takes an object
///
/// Optional fields are nil when they don't apply; they are never filled with a
/// default.
///
/// Used by: Root.forms, the engines (bab, faaDrops, masdar, isTransitive), the
/// meaning builder and the question makers (quizMeaning, english), Tables
/// (meanings).
public struct RootForm: Hashable, Sendable, Decodable {
    /// Form I only: which of the six patterns the verb follows. Nil for II–X.
    public let bab: Bab?

    /// Whether the verb takes an object. A passive only makes sense if it does.
    /// (`trans` in roots.json.)
    public let isTransitive: Bool

    /// The verbal noun. A Form I masdar can't be worked out from the letters, so
    /// it is stored. The engine only reads it for Form I.
    public let masdar: String?

    /// Form I only: the ism ẓarf of a verb that doesn't follow the rule. سَجَدَ has مَسْجِد,
    /// where its pattern gives مَسْجَد. Nil for a verb that follows it, which is nearly all.
    public let irregularIsmZarf: String?

    /// Form I only: the tool nouns in use, the one the quiz asks first. No rule says which of
    /// the patterns a verb uses, or whether it has one, so they are stored.
    ///
    ///     نظر   مِنْظَار "telescope" · مِنْظَر "eyeglasses"
    ///     جلس   none
    ///
    /// Used by: ConjugationService.derivedNoun (the word), the meaning builder (its English).
    public let toolNouns: [ToolNoun]

    /// For a few verbs whose first letter is و: does it drop in the present?
    /// وَسِعَ يَسَعُ drops it (`true`); وَجِلَ يَوْجَلُ keeps it (`false`). Nil means
    /// not stated.
    public let faaDrops: Bool?

    /// Whether the verb is one of the common ones a beginner's quizzes draw from:
    /// كَتَبَ is, كَتَّبَ is not. (`common` in roots.json, written only when true.)
    ///
    /// Used by: the quiz word pool, for a plan on the common verbs; CoverageExamples.
    public let isCommon: Bool

    /// Every English meaning of the form, in order: ["to copy", "to subscribe"].
    /// The first is the one the quiz asks. A form read from roots.json has at
    /// least one; only a form made up in code has none.
    public let meanings: [String]

    /// The meaning the quiz asks: the first of `meanings`, "to write".
    /// Stops the app on a form made up in code, which has no meaning to show.
    ///
    /// Used by: EnglishVerb (every reading), the parse, write-the-word and
    /// derived-noun question makers (the line under the word on the card).
    public var quizMeaning: String {
        guard let first = meanings.first else {
            preconditionFailure("a form made up in code has no meaning; only a lexicon form can be shown")
        }
        return first
    }

    /// The English verb parts of the first meaning, used to build readings. Nil
    /// for "to be ..." meanings. (`en` in roots.json.)
    public let english: EnglishForms?

    /// For forms built in code (the reference root, the made-up root of
    /// `ConjugationService.root(_:asIfInForm:)`, test roots).
    init(bab: Bab?, isTransitive: Bool, masdar: String?, faaDrops: Bool?, meanings: [String], english: EnglishForms?,
         irregularIsmZarf: String? = nil, toolNouns: [ToolNoun] = [], isCommon: Bool = false) {
        self.bab = bab
        self.isTransitive = isTransitive
        self.masdar = masdar
        self.faaDrops = faaDrops
        self.meanings = meanings
        self.english = english
        self.irregularIsmZarf = irregularIsmZarf
        self.toolNouns = toolNouns
        self.isCommon = isCommon
    }

    private enum CodingKeys: String, CodingKey {
        case bab, masdar, faaDrops, meanings
        case isTransitive = "trans"
        case english = "en"
        case irregularIsmZarf = "ismZarf"
        case toolNouns = "ismAla"
        case isCommon = "common"
    }

    /// `trans` and `meanings` must be present, and `meanings` must hold at least
    /// one meaning that isn't blank; the rest may be missing. A verb with no tool
    /// noun has no `ismAla`, so one written empty is an error, and so is `common` written false.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        bab = try container.decodeIfPresent(Bab.self, forKey: .bab)
        isTransitive = try container.decode(Bool.self, forKey: .isTransitive)
        masdar = try container.decodeIfPresent(String.self, forKey: .masdar)
        faaDrops = try container.decodeIfPresent(Bool.self, forKey: .faaDrops)
        meanings = try container.decode([String].self, forKey: .meanings)
        if meanings.isEmpty || meanings.contains(where: { $0.allSatisfy(\.isWhitespace) }) {
            throw DecodingError.dataCorruptedError(
                forKey: .meanings, in: container,
                debugDescription: "a form needs at least one meaning, and none blank: \(meanings)")
        }
        english = try container.decodeIfPresent(EnglishForms.self, forKey: .english)
        irregularIsmZarf = try container.decodeIfPresent(String.self, forKey: .irregularIsmZarf)
        let toolNouns = try container.decodeIfPresent([ToolNoun].self, forKey: .toolNouns)
        if toolNouns?.isEmpty == true {
            throw DecodingError.dataCorruptedError(
                forKey: .toolNouns, in: container, debugDescription: "leave ismAla out when the verb has no tool noun")
        }
        self.toolNouns = toolNouns ?? []
        let common = try container.decodeIfPresent(Bool.self, forKey: .isCommon)
        if common == false {
            throw DecodingError.dataCorruptedError(
                forKey: .isCommon, in: container, debugDescription: "leave common out when the verb is not a common one")
        }
        isCommon = common != nil
    }
}

/// A tool noun in use, and what it is in English: مِفْتَاح "key". Its English is the tool's own
/// name, which can't be worked out from the verb's.
///
/// Used by: RootForm.toolNouns.
public struct ToolNoun: Hashable, Sendable, Decodable {
    public let word: String
    public let meaning: String
}

/// The parts of an English verb: wrote, written, writes, writing.
///
/// Used by: the meaning builder.
public struct EnglishForms: Hashable, Sendable, Decodable {
    /// "wrote"
    public let past: String

    /// "written". Only transitive verbs have one.
    public let pastParticiple: String?

    /// "writes"
    public let thirdPersonPresent: String

    /// "writing"
    public let gerund: String

    /// roots.json uses short keys: past, pp, pres3, ing.
    private enum CodingKeys: String, CodingKey {
        case past
        case pastParticiple = "pp"
        case thirdPersonPresent = "pres3"
        case gerund = "ing"
    }
}
