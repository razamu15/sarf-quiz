// What the debug page shows: the developer levers, and where each verb type's
// words come from. Only in a debug build.

#if DEBUG
import SarfCore
import SarfQuiz

/// The developer levers, each changeable, and each verb type's backing and
/// whether its engine has been read.
///
///     model.leverRows.map(\.title)        →   ["AI explanations", "Detailed stats", …]
///     model.choose(on, for: mahmuzRow)     // settings[.mahmuzVerbs] is now true
///     model.verbTypeRows[0]                →   Sound سَالِم · engine · read
///
/// It holds no state of its own: every row is read as the page draws.
///
/// Used by: MoreModel.debug (for the debug page), the debug page.
@MainActor
struct MoreDebugModel {
    let settings: Settings

    /// One row per developer-section setting, in the order the settings table lists them.
    ///
    /// Used by: the debug page, one lever row each; MoreDebugModelTests.
    var leverRows: [MoreModel.SettingRow] {
        MoreModel.SettingRow.rows(in: .developer, of: settings)
    }

    /// Saves a lever's new value. A verb lever changes what can be drilled at
    /// once: the app reads it each time it asks.
    ///
    /// Used by: the debug page, as a lever's segment is tapped; MoreDebugModelTests.
    func choose(_ option: SettingOption, for row: MoreModel.SettingRow) {
        row.entry.choose(option, in: settings)
    }

    /// Every verb type group in its own order, with where its words come from
    /// and what is recorded of its engine's read.
    ///
    /// Used by: the debug page, one verb type row each; MoreDebugModelTests.
    var verbTypeRows: [VerbTypeRow] {
        VerbTypeGroup.allCases.map { group in
            VerbTypeRow(group: group, term: group.term, engineBacking: engineBacking(for: group),
                        engineReadState: group.engineReadState)
        }
    }
}

extension MoreModel {
    /// The debug page's model, saving to the same settings.
    ///
    /// Used by: the More screen's Debug row.
    var debug: MoreDebugModel { MoreDebugModel(settings: settings) }
}
#endif
