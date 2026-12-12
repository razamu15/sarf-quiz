// The word sources the app's tests give an answer sheet, with the quiz's names for VoiceOver.

@testable import Awzan

extension AnswerSheetWordSource {
    /// A source named Root and Verb, with the parts a test gives.
    static func sample(root: [String]? = nil, verb: String? = nil, note: String? = nil) -> AnswerSheetWordSource {
        AnswerSheetWordSource(rootName: "Root", rootLetters: root, verbName: "Verb", verb: verb, verbNote: note)
    }
}
