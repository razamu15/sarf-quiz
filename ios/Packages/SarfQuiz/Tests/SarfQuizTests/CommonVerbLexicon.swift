// A three-root lexicon with one verb marked common, for the tests of the common verbs.

import Foundation
@testable import SarfCore

/// كتب in forms I and II, its Form I marked common; نصر and جلس, جلس marked too.
///
/// Used by: QuizPlanVerbRangeTests, CoverageExamplesTests.
enum CommonVerbLexicon {
    static func load() throws -> LexiconService {
        try LexiconService.load(from: Data(#"""
            {"roots":[
              {"root":["ك","ت","ب"],"type":"salim","forms":{
                "I":{"bab":"au","trans":true,"masdar":"كِتَابَة","meanings":["to write"],"common":true},
                "II":{"trans":true,"meanings":["to make write"]}}},
              {"root":["ن","ص","ر"],"type":"salim","forms":{
                "I":{"bab":"au","trans":true,"masdar":"نَصْر","meanings":["to help"]}}},
              {"root":["ج","ل","س"],"type":"salim","forms":{
                "I":{"bab":"ai","trans":false,"masdar":"جُلُوس","meanings":["to sit"],"common":true}}}
            ]}
            """#.utf8))
    }
}
