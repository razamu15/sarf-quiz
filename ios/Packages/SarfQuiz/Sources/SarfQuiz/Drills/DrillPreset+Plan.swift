// Each Home drill's plan: five parse cards from its verb types and forms, narrowed to the types playable now.

import SarfCore

extension DrillPreset {
    // CHOICE: internal, like the two properties below. Home asks a drill only for
    // its plan, and reads the number of words off the plan's length.
    /// How many words a drill asks about, one parse card each.
    ///
    /// Used by: plan(playableTypes:), as the plan's length; DrillPresetPlanSmokeTests
    /// (aDrillIsFiveParseCards, aMazidDrillOnOneFormDealsThatForm), as the cards a drill deals.
    static let wordsPerDrill = 5

    /// The verb types this drill draws from, before they are narrowed to the
    /// playable ones.
    ///
    ///     salim    sālim, muḍāʿaf, mahmūz
    ///     mutall   ajwaf, nāqiṣ, mithāl, lafīf
    ///     mazeed   every playable type
    ///
    /// Used by: plan(playableTypes:).
    var drillVerbTypes: DrillVerbTypes {
        switch self {
        case .salim:  return .groups([.salim, .mudaaf, .mahmuz])
        case .mutall: return .groups([.ajwaf, .naqis, .mithal, .lafif])
        case .mazeed: return .everyPlayableType
        }
    }

    /// The forms this drill draws from. Form IX is a mazīd form, but it gives no words.
    ///
    /// Used by: plan(playableTypes:).
    var forms: Set<VerbForm> {
        switch self {
        case .salim, .mutall: return [.i]
        case .mazeed:         return [.ii, .iii, .iv, .v, .vi, .vii, .viii, .ix, .x]
        }
    }

    /// This drill's plan: five words to parse, from the past active and the
    /// present active marfūʿ, in its verb types and forms, narrowed to the types
    /// playable now.
    ///
    ///     DrillPreset.salim.plan(playableTypes: [.salim, .mudaaf, .mithalWaw, …])
    ///     identify · madi, mudari · malum · raf · I · salim, mudaaf · fixed(5)     mahmūz is held back
    ///
    /// Home walks the plan's pool off the main thread, greys out a drill whose pool
    /// has no words, and starts one with
    /// `QuizRun.start(drawingFrom: pool, as: .preset(drill), …)`.
    ///
    /// Used by: Home (each drill's pool, its Start and the hero); RunPools.drillPlan,
    /// the run tests' drill.
    public func plan(playableTypes: [VerbType]) -> QuizPlan {
        // A type that is held back or has no engine adds nothing; the rest of the drill still plays.
        let verbTypes: [VerbType]
        switch drillVerbTypes {
        case .groups(let groups):
            verbTypes = groups.flatMap(\.verbTypes).filter { playableTypes.contains($0) }
        case .everyPlayableType:
            verbTypes = playableTypes
        }
        // One voice and one mood, so no drill asks Voice or the iʿrāb.
        return QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                        forms: forms, verbTypes: Set(verbTypes), length: .fixed(Self.wordsPerDrill))
    }
}
