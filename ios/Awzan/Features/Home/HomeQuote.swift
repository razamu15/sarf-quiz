// One of the quotations Home shows under its drills, and the bundled file they are read from.

import Foundation

/// A quotation as `quotes.json` holds it: the Arabic, its English, what kind of
/// source it is and where in it.
///
///     quran · وَقُل رَّبِّ زِدْنِي عِلْمًا · "And say: My Lord, increase me in knowledge." · Sūrat Ṭāhā 20:114
///
/// Used by: HomeModel (picks one each time Home is shown), the Home quote section,
/// AppModel.makeHomeModel (hands it the bundled ones), HomeQuoteTests.
struct HomeQuote: Decodable, Equatable, Sendable {
    /// What kind of source a quotation is from. The file's `kind`.
    ///
    /// Used by: HomeQuote; HomeWording, which names each one.
    enum SourceKind: String, Decodable, CaseIterable, Sendable {
        case quran, hadith, athar, scholar
    }

    let sourceKind: SourceKind
    let arabic: String
    let translation: String
    /// Where in the source: `Sūrat Ṭāhā 20:114`, `Ṣaḥīḥ Muslim 2699`.
    let source: String

    // The file's own short keys, which are stored names.
    private enum CodingKeys: String, CodingKey {
        case sourceKind = "kind"
        case arabic = "ar"
        case translation = "en"
        case source
    }

    /// The file's shape: a note for whoever edits it, then the quotations.
    private struct QuotesFile: Decodable {
        let quotes: [HomeQuote]
    }

    // CHOICE: a file that is missing, doesn't decode or holds no quotation stops
    // the app. It is bundled with the app, so it can't fail on one phone and not
    // another, and HomeQuoteTests reads it.
    // FUTURE FIX, one quotes file: the app's quotes.json is a copy of the
    // prototype's data/quotes.json. The content export should write it, with a
    // --check, so an edit to one reaches the other.
    /// Every quotation in the app's `quotes.json`, read once, the first time it
    /// is asked for.
    ///
    /// Used by: AppModel.makeHomeModel, HomeQuoteTests.
    static let bundled: [HomeQuote] = {
        guard let url = Bundle.main.url(forResource: "quotes", withExtension: "json") else {
            preconditionFailure("quotes.json is not in the app bundle")
        }
        let quotes: [HomeQuote]
        do {
            quotes = try JSONDecoder().decode(QuotesFile.self, from: Data(contentsOf: url)).quotes
        } catch {
            preconditionFailure("quotes.json does not decode: \(error)")
        }
        precondition(!quotes.isEmpty, "quotes.json holds no quotation")
        return quotes
    }()
}
