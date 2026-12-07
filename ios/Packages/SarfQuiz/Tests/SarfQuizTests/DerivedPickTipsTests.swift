// The Pick the derivative row's tips on real questions: another form's noun and another noun of the verb, read through the public lookup.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("DerivedPickTips on real questions")
struct DerivedPickTipsTests {
    private let questions: TipQuestions

    init() throws {
        questions = try TipQuestions()
    }

    /// Another form's ism fāʿil picked for مُسْتَخْرِج gets Form X's participle tip.
    @Test func anotherFormsNounPicked() throws {
        let question = try questions.derived("خرج", .x, .ismFail, asking: derivedPickQuestion(about:in:using:))
        let other = try #require(try TipQuestions.options(of: question).first { $0.wordSpec?.form != .x })
        #expect(try TipQuestions.tip(answering: question, with: .choice(picked: [other.key])) == .derivedFormXParticiple)
    }

    /// مُسْتَخْرَج picked for مُسْتَخْرِج gets the kasra-or-fatḥa tip, and
    /// اِسْتِخْرَاج the tip on the maṣdar.
    @Test func anotherNounOfTheVerbPicked() throws {
        let question = try questions.derived("خرج", .x, .ismFail, asking: derivedPickQuestion(about:in:using:))
        #expect(try TipQuestions.tip(answering: question, with: .choice(picked: [.word("مُسْتَخْرَج")]))
            == .derivedKindKasraOrFatha)
        #expect(try TipQuestions.tip(answering: question, with: .choice(picked: [.word("اِسْتِخْرَاج")]))
            == .derivedKindParticiplesOpenWithMu)
    }
}
