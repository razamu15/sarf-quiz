// The values the debug page's model hands to it. Only in a debug build.

#if DEBUG
import SarfCore
import SarfQuiz

extension MoreDebugModel {
    /// One verb type group as the debug page lists it.
    ///
    ///     ajwaf   Hollow أَجْوَف   engine   not recorded
    ///
    /// Used by: the debug page's verb types.
    struct VerbTypeRow: Identifiable {
        let group: VerbTypeGroup
        /// The name a student knows the type by.
        let term: Term
        /// Where its words come from.
        let engineBacking: EngineBacking
        let engineReadState: EngineReadState

        var id: VerbTypeGroup { group }
    }
}
#endif
