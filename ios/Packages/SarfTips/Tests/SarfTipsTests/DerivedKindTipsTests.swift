// The Which derivative it is row's tips on real questions: each kind of mix-up, read through the public lookup.

import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

@Suite("DerivedKindTips on real questions")
struct DerivedKindTipsTests {
    private let questions: TipQuestions

    init() throws {
        questions = try TipQuestions()
    }

    /// كَاتِب · مَكْتُوب, mixed up either way, get Form I's participle tip.
    @Test func formIsParticiplesMixedUp() throws {
        #expect(try tip("كتب", .i, .ismFail, said: .ismMaful) == .named("derived-kind-form-i-participles"))
        #expect(try tip("كتب", .i, .ismMaful, said: .ismFail) == .named("derived-kind-form-i-participles"))
    }

    /// مُسْتَخْرِج · مُسْتَخْرَج get the kasra-or-fatḥa tip.
    @Test func formXsParticiplesMixedUp() throws {
        #expect(try tip("خرج", .x, .ismFail, said: .ismMaful) == .named("derived-kind-kasra-or-fatha"))
        #expect(try tip("خرج", .x, .ismMaful, said: .ismFail) == .named("derived-kind-kasra-or-fatha"))
    }

    /// مُقِيل · مُقَال, a hollow verb's Form IV, get the yāʾ-or-alif tip.
    @Test func aHollowFormIVsParticiplesMixedUp() throws {
        #expect(try tip("قول", .iv, .ismFail, said: .ismMaful) == .named("derived-kind-hollow-ya-or-alif"))
    }

    /// The maṣdar and a participle mixed up: Form I's, Form III's, and Form X's
    /// each get their own tip.
    @Test func theMasdarAndAParticipleMixedUp() throws {
        #expect(try tip("كتب", .i, .masdar, said: .ismFail) == .named("derived-kind-form-i-masdar"))
        #expect(try tip("كتب", .iii, .masdar, said: .ismMaful) == .named("derived-kind-form-iii-masdar"))
        #expect(try tip("خرج", .x, .masdar, said: .ismFail) == .named("derived-kind-participles-open-with-mu"))
        #expect(try tip("خرج", .x, .ismFail, said: .masdar) == .named("derived-kind-participles-open-with-mu"))
    }

    /// مُنْقَدّ gets no tip: Form VII's doubled verb merges the last two letters,
    /// so no vowel before the last letter tells the participles apart.
    @Test func aDoubledFormVIIGetsNoTip() throws {
        #expect(try tip("قدد", .vii, .ismFail, said: .ismMaful) == nil)
    }

    /// The tip for this verb's noun of this type, the other type picked.
    private func tip(_ rootKey: String, _ form: VerbForm, _ type: DerivedNounType,
                     said: DerivedNounType) throws -> Tip? {
        let question = try questions.derived(rootKey, form, type, asking: derivedKindQuestion(about:in:using:))
        return try TipQuestions.tip(answering: question, with: .choice(picked: [.derivedNounType(said)]))
    }
}
