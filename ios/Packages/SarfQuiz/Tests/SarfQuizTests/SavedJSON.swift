// How the storage tests write and read a saved value: sorted keys and readable dates, so the same value is always the same text.

import Foundation

/// One way to write and read a saved value in the tests.
///
/// Used by: the option key, question and answer storage tests (OptionKeyTests,
/// QuestionStorageTests, AnswerStorageTests); the round trips of GradingSmokeTests
/// and ParseQuestionSmokeTests.
enum SavedJSON {
    /// Sorted keys, and dates as ISO 8601 so the JSON can be read. Which date
    /// format history uses is the store's call.
    ///
    /// Used by: every pinned-JSON test, the read-back tests, and the smoke round trips
    /// (GradingSmokeTests, ParseQuestionSmokeTests).
    static func encode(_ value: some Encodable) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .iso8601
        return String(decoding: try encoder.encode(value), as: UTF8.self)
    }

    /// The same dates, read back.
    ///
    /// Used by: the read-back and refusal tests, and the smoke round trips
    /// (GradingSmokeTests, ParseQuestionSmokeTests).
    static func decode<Value: Decodable>(_ type: Value.Type, from json: String) throws -> Value {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(type, from: Data(json.utf8))
    }
}
