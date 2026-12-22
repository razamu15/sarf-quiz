// The verbs a student has covered: the short set of common verbs, or whole verb types.

import SarfCore

/// The verbs a student has covered.
///
///     commonVerbs                        the common sound verbs: كَتَبَ نَصَرَ ضَرَبَ …
///     verbTypes([.salim, .ajwafWaw, .ajwafYa])   every sound and hollow verb
///
/// It holds engine types (`ajwafWaw`), never the group a student picks (`ajwaf`).
///
/// Used by: Coverage.verbs; CoverageTests.
public enum CoveredVerbs: Hashable, Sendable {
    case commonVerbs
    case verbTypes(Set<VerbType>)
}

/// Saved as the word `"commonVerbs"`, or as the list of verb types (`["salim", "mudaaf"]`).
/// A name that is neither is an error, so nothing stands in for it.
extension CoveredVerbs: Codable {
    private static let commonVerbsName = "commonVerbs"

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let name = try? container.decode(String.self) {
            guard name == Self.commonVerbsName else {
                throw DecodingError.dataCorruptedError(
                    in: container, debugDescription: "\"\(name)\" is no set of verbs")
            }
            self = .commonVerbs
        } else {
            self = .verbTypes(Set(try container.decode([VerbType].self)))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .commonVerbs:          try container.encode(Self.commonVerbsName)
        case .verbTypes(let types): try container.encode(VerbType.allCases.filter { types.contains($0) })
        }
    }
}
