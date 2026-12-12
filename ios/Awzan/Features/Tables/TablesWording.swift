// The words the Tables sections write, kept apart from the views so they can be
// tested without drawing anything.

import SarfCore
import SarfQuiz

extension Root {
    /// The letters apart, as a root is written.
    ///
    ///     نصر   →   "ن ص ر"
    ///
    /// Used by: the Tables search, and the bar and rows when the engine has no
    /// citation to show.
    var spacedLetters: String { key.map(String.init).joined(separator: " ") }
}

extension TablesModel.ChartLine {
    /// The chart in words. The present adds its mood.
    ///
    ///     Form I · māḍī · maʿrūf
    ///     Form I · muḍāriʿ · maʿrūf · marfūʿ
    ///     Form I · amr
    ///
    /// Used by: the line above "View the table".
    var title: String { ChartWording.label(form: form, tense: tense, voice: voice, mood: mood) }

    /// "14 ṣiyagh", or "6 ṣiyagh" for the command.
    var countText: String { "\(rowCount) ṣiyagh" }
}

extension [String] {
    /// A form's meanings as the screens show them: one quoted line, in order.
    ///
    ///     ["to copy", "to subscribe"]   →   “to copy; to subscribe”
    ///
    /// Used by: the word bar, the search rows.
    var quotedAsMeanings: String { joined(separator: "; ").quotedAsMeaning }
}

extension TablesModel.SearchResult {
    /// The verb as its row names it: the citation, or the letters when the engine
    /// has no citation for the form the row opens in.
    var title: String { citation ?? root.spacedLetters }

    /// What the row says under the title.
    ///
    ///     “to help” · 5 forms · Sound
    var subtitle: String {
        [meanings.quotedAsMeanings, formCount == 1 ? "1 form" : "\(formCount) forms", group.term.english].joined(separator: " · ")
    }
}

extension TablesModel.ChartRow {
    /// The row as the table draws it: the word, with its pronoun.
    ///
    ///     p3ms, نَصَرَ   →   he  هُوَ  نَصَرَ
    ///
    /// Used by: the table.
    var paradigmRow: ParadigmRow {
        ParadigmRow(id: slot.rawValue, english: slot.term.english, arabic: slot.term.arabic, word: word)
    }
}

extension TablesModel.MajhulGap {
    /// The reason under the voice row: the fact, then why.
    ///
    ///     خَرَجَ has no majhūl. It is intransitive.
    var sentence: String {
        switch self {
        case .intransitive(let pastWord):
            return "\(pastWord ?? "This verb") has no majhūl. It is intransitive."
        }
    }
}

/// The sentences with no verb in them.
///
/// Used by: the pickers, the line under them, the search results and the lines around them.
enum TablesCopy {
    static let commandHasNoVoiceOrMood = "The amr has neither voice nor iʿrāb."
    static let noChart = "This verb has no chart for that selection."

    static func nothingMatches(_ query: String) -> String {
        "Nothing matches “\(query)”."
    }

    /// Above the starter verbs, with nothing typed.
    ///
    ///     Search by root letters or meaning to find any of 3,012 verbs.
    static func searchInstruction(verbCount: Int) -> String {
        "Search by root letters or meaning to find any of \(NumberWording.count(verbCount)) verbs."
    }

    /// Under a list that was cut short.
    ///
    ///     Showing 50 of 812 matches. Type more to narrow it.
    static func showingFirstMatches(shown: Int, of matched: Int) -> String {
        "Showing \(NumberWording.count(shown)) of \(NumberWording.count(matched)) matches. Type more to narrow it."
    }
}
