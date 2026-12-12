// The Which form it is from row's tips on real questions: a wrong form on each kind of noun, read through the public lookup.

import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

@Suite("DerivedFormTips on real questions")
struct DerivedFormTipsTests {
    private let questions: TipQuestions

    init() throws {
        questions = try TipQuestions()
    }

    /// مُسْتَخْرِج gets Form X's participle tip, whichever wrong form is said.
    @Test func aFormXParticiple() throws {
        let question = try questions.derived("خرج", .x, .ismFail, asking: derivedFormQuestion(about:in:using:))
        let wrong = try TipQuestions.options(of: question).filter { !$0.isCorrect }
        #expect(!wrong.isEmpty)
        for option in wrong {
            #expect(try TipQuestions.tip(answering: question, with: .choice(picked: [option.key])) == .named("derived-form-x-participle"))
        }
    }

    /// كَاتِب gets Form I's participle tip.
    @Test func aFormIParticiple() throws {
        #expect(try tip("كتب", .i, .ismFail) == .named("derived-form-i-participle"))
    }

    /// مُكْتِب gets Form IV's: كتب's last two root letters are not split by the تَ Form VIII adds.
    @Test func aFormIVParticiple() throws {
        #expect(try tip("كتب", .iv, .ismFail) == .named("derived-form-iv-participle"))
    }

    /// إِكْرَام gets Form IV's maṣdar tip, and كِتَابَة Form I's.
    @Test func aMasdar() throws {
        #expect(try tip("كرم", .iv, .masdar) == .named("derived-form-iv-masdar"))
        #expect(try tip("كتب", .i, .masdar) == .named("derived-form-i-masdar"))
    }

    /// مُقِيل gets no tip: a hollow verb's Form IV has no sukūn on its first root letter.
    @Test func aHollowFormIVParticipleGetsNoTip() throws {
        #expect(try tip("قول", .iv, .ismFail) == nil)
    }

    /// The tip for this verb's noun of this type, its first wrong form said.
    private func tip(_ rootKey: String, _ form: VerbForm, _ type: DerivedNounType) throws -> Tip? {
        let question = try questions.derived(rootKey, form, type, asking: derivedFormQuestion(about:in:using:))
        let wrong = try #require(try TipQuestions.options(of: question).first { !$0.isCorrect })
        return try TipQuestions.tip(answering: question, with: .choice(picked: [wrong.key]))
    }
}
