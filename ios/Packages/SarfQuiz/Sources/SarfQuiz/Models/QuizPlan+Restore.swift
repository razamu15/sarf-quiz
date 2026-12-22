// Reading a saved plan back, for "run this setup again".

import Foundation
import SarfCore

/// The axes of a plan whose choices can go missing.
public enum PlanAxis: Hashable, Sendable {
    case tense, voice, mood, form, verbType, derivedNounType
}

/// One choice from a saved plan that was left out when it came back.
///
///     DroppedChoice(axis: .verbType, value: "naqis_mixed")
///
/// Used by: the replay buttons (they tell the student what was left out).
public struct DroppedChoice: Hashable, Sendable {
    public let axis: PlanAxis
    public let value: String
}

/// A saved plan read back: the plan, and what had to be left out of it.
public struct RestoredPlan: Sendable {
    public let plan: QuizPlan
    public let dropped: [DroppedChoice]
}

/// Why a saved plan can't be read back at all.
public enum PlanRestoreError: Error, Equatable, Sendable {
    /// Not a plan this version wrote.
    case unreadable
    /// A quiz type that no longer exists. Nothing stands in for it.
    case unknownQuizType(String)
}

extension QuizPlan {
    /// A saved plan, checked against what the app offers today.
    ///
    /// A tense, voice, mood, form, verb type or derived noun type that no longer exists is left out and
    /// listed in `dropped`, so a smaller quiz is never run without saying so. So is
    /// a verb type missing from `playableTypes`.
    ///
    /// Used by: the history replay button and "new round, same setup".
    public static func restore(from saved: Data, playableTypes: [VerbType]) throws -> RestoredPlan {
        let stored: Stored
        do {
            stored = try JSONDecoder().decode(Stored.self, from: saved)
        } catch {
            throw PlanRestoreError.unreadable
        }
        guard let quizType = QuizType(rawValue: stored.quizType) else {
            throw PlanRestoreError.unknownQuizType(stored.quizType)
        }

        var dropped: [DroppedChoice] = []
        let plan = QuizPlan(
            quizType: quizType,
            tenses: keep(.tense, stored.tenses, dropping: &dropped),
            voices: keep(.voice, stored.voices, dropping: &dropped),
            moods: keep(.mood, stored.moods, dropping: &dropped),
            forms: keep(.form, stored.forms, dropping: &dropped),
            verbTypes: keep(.verbType, stored.verbTypes, offered: playableTypes, dropping: &dropped),
            derivedNounTypes: keep(.derivedNounType, stored.derivedNounTypes ?? Self.derivedNounTypesOfAPlanWithNone,
                                   dropping: &dropped),
            length: stored.length,
            // A plan saved with no range drew from every verb.
            verbRange: stored.verbRange ?? .everyVerb)
        return RestoredPlan(plan: plan, dropped: dropped)
    }

    /// What `encode(to:)` writes, with every name still a string so one that no
    /// longer exists can be read and reported.
    private struct Stored: Decodable {
        let quizType: String
        let tenses: [String]
        let voices: [String]
        let moods: [String]
        let forms: [String]
        let verbTypes: [String]
        /// Missing from a plan saved before the kinds could be chosen.
        let derivedNounTypes: [String]?
        let length: Length
        /// Missing from a plan on every verb. A range this version doesn't know makes the
        /// plan unreadable, rather than drawing from more verbs than it asked for.
        let verbRange: VerbRange?
    }

    // A plan saved before the kinds could be chosen drew three kinds, so a missing
    // list is those three, not every kind there is now.
    private static let derivedNounTypesOfAPlanWithNone = ["ismFail", "ismMaful", "masdar"]

    /// The saved names that are still offered, as values. The rest go in `dropped`.
    private static func keep<Value>(
        _ axis: PlanAxis, _ saved: [String], offered: [Value] = Array(Value.allCases),
        dropping dropped: inout [DroppedChoice]
    ) -> Set<Value> where Value: RawRepresentable & CaseIterable & Hashable, Value.RawValue == String {
        var kept: Set<Value> = []
        for name in saved {
            if let value = Value(rawValue: name), offered.contains(value) {
                kept.insert(value)
            } else {
                dropped.append(DroppedChoice(axis: axis, value: name))
            }
        }
        return kept
    }
}
