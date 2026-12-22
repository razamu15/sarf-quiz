// Each Practice card's answer as pills: the kind of question; the verb types, all of them, or none, then the forms with runs shortened, all, or none; the tenses, voices while they apply and moods with the muḍāriʿ, the ticked derived noun kinds; each saying so when nothing is ticked.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct PracticeCardAnswersTests {
    /// The types the app plays as it ships: mahmūz and lafīf held back.
    let shipped: [VerbType]
    let rig: PracticeRig

    init() throws {
        rig = try PracticeRig()
        shipped = rig.lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false),
                                             conjugation: rig.conjugation)
    }

    private let firstOpen = PlanDraft.firstOpen(length: .fixed(15))

    // MARK: The kind of question

    @Test(arguments: QuizType.allCases)
    func theQuestionCardSaysTheDraftsTypeWithItsArabic(_ quizType: QuizType) {
        var draft = firstOpen
        draft.quizType = quizType
        #expect(PracticeCardAnswers.quizType(draft) == [PillLabel(quizType.term.english, arabic: quizType.term.arabic)])
    }

    @Test func onFirstOpenTheQuestionIsParseTheWord() {
        #expect(PracticeCardAnswers.quizType(firstOpen) == [PillLabel("Break down the word", arabic: "تَحْلِيل صَرْفِي")])
    }

    // MARK: The verbs

    @Test func onFirstOpenTheVerbsAreSoundAndThreeForms() {
        #expect(PracticeCardAnswers.verbs(firstOpen, playableTypes: shipped)
            == [PillLabel("Sound", arabic: "سَالِم"), PillLabel("Forms I, II, X")])
    }

    /// Each ticked group, in the groups' order, with its Arabic.
    @Test func eachTickedGroupIsAPillInGroupOrder() {
        var draft = firstOpen
        draft.toggle(.naqis, playableTypes: shipped)
        draft.toggle(.ajwaf, playableTypes: shipped)
        #expect(PracticeCardAnswers.verbs(draft, playableTypes: shipped) == [
            PillLabel("Sound", arabic: "سَالِم"), PillLabel("Hollow", arabic: "أَجْوَف"),
            PillLabel("Defective", arabic: "نَاقِص"), PillLabel("Forms I, II, X"),
        ])
    }

    /// Every offered group, and every offered form, each read as one pill.
    @Test func everythingTickedIsTwoPills() {
        var draft = firstOpen
        for group in [VerbTypeGroup.mudaaf, .mithal, .ajwaf, .naqis] {
            draft.toggle(group, playableTypes: shipped)
        }
        for form in [VerbForm.iii, .iv, .v, .vi, .vii, .viii] {
            draft.toggle(form)
        }
        #expect(PracticeCardAnswers.verbs(draft, playableTypes: shipped)
            == [PillLabel("All five verb types"), PillLabel("All forms")])
    }

    /// With mahmūz released there are six groups to tick, and all six say so.
    @Test func everyReleasedGroupTickedCountsThem() {
        let released = rig.lexicon.availableTypes(gate: ContentGate(mahmuz: true, lafif: false),
                                                  conjugation: rig.conjugation)
        var draft = firstOpen
        for group in [VerbTypeGroup.mahmuz, .mudaaf, .mithal, .ajwaf, .naqis] {
            draft.toggle(group, playableTypes: released)
        }
        #expect(PracticeCardAnswers.verbs(draft, playableTypes: released).first == PillLabel("All six verb types"))
        // Mahmūz held back again: five offered, all still ticked.
        #expect(PracticeCardAnswers.verbs(draft, playableTypes: shipped).first == PillLabel("All five verb types"))
    }

    /// Nothing ticked on either row: each row says so.
    @Test func nothingTickedSaysSoForEachRow() {
        var draft = firstOpen
        draft.toggle(.salim, playableTypes: shipped)
        for form in [VerbForm.i, .ii, .x] {
            draft.toggle(form)
        }
        #expect(PracticeCardAnswers.verbs(draft, playableTypes: shipped)
            == [PillLabel("No verb type ticked"), PillLabel("No form ticked")])
    }

    /// Forms I to IV ticked read as one run.
    @Test func aRunOfFormsIsShortened() {
        var draft = firstOpen
        for form in [VerbForm.x, .iii, .iv] {
            draft.toggle(form)
        }
        #expect(PracticeCardAnswers.verbs(draft, playableTypes: shipped).last == PillLabel("Forms I–IV"))
        draft.toggle(VerbForm.iv)
        draft.toggle(VerbForm.iii)
        draft.toggle(VerbForm.i)
        #expect(PracticeCardAnswers.verbs(draft, playableTypes: shipped).last == PillLabel("Form II"))
    }

    // MARK: The charts

    @Test func onFirstOpenTheChartsAreTwoTensesAVoiceAndAMood() {
        #expect(PracticeCardAnswers.charts(firstOpen)
            == [PillLabel("māḍī"), PillLabel("muḍāriʿ"), PillLabel("maʿrūf"), PillLabel("marfūʿ")])
    }

    /// Without the muḍāriʿ the moods are not said, though the draft keeps them.
    @Test func theMadiAloneSaysNoMood() {
        let draft = PlanDraft.firstOpen(ticking: [.madi])
        #expect(PracticeCardAnswers.charts(draft) == [PillLabel("māḍī"), PillLabel("maʿrūf")])
        #expect(draft.moods == [.raf])
    }

    /// The amr alone has no voice and no mood to say.
    @Test func theAmrAloneIsOnePill() {
        #expect(PracticeCardAnswers.charts(PlanDraft.firstOpen(ticking: [.amr])) == [PillLabel("amr")])
    }

    /// No tense: one pill saying so, and nothing about voice or mood, which can't apply.
    @Test func noTenseSaysSo() {
        #expect(PracticeCardAnswers.charts(PlanDraft.firstOpen(ticking: [])) == [PillLabel("No tense ticked")])
    }

    /// A voice or mood row that applies with nothing ticked says so in its place.
    @Test func aRowThatAppliesWithNothingTickedSaysSo() {
        var draft = firstOpen
        draft.toggle(Voice.malum)
        draft.toggle(Mood.raf)
        #expect(PracticeCardAnswers.charts(draft) == [
            PillLabel("māḍī"), PillLabel("muḍāriʿ"), PillLabel("No voice ticked"), PillLabel("No iʿrāb ticked"),
        ])
    }

    /// Everything ticked: each tense, voice and mood in its own order.
    @Test func everythingTickedIsEveryNameInOrder() {
        var draft = firstOpen
        draft.toggle(Tense.amr)
        draft.toggle(Voice.majhul)
        draft.toggle(Mood.jazm)
        draft.toggle(Mood.nasb)
        #expect(PracticeCardAnswers.charts(draft).map(\.english)
            == ["māḍī", "muḍāriʿ", "amr", "maʿrūf", "majhūl", "marfūʿ", "manṣūb", "majzūm"])
        #expect(PracticeCardAnswers.charts(draft).allSatisfy { $0.arabic == nil })
    }

    // MARK: The derived nouns

    @Test func onFirstOpenEveryDerivedNounIsSaid() {
        #expect(PracticeCardAnswers.derivedNounTypes(firstOpen)
            == [PillLabel("ism fāʿil"), PillLabel("ism mafʿūl"), PillLabel("maṣdar"),
                PillLabel("ism ẓarf"), PillLabel("ism āla")])
    }

    /// One kind ticked is one pill; two keep the glossary's case order, not the order ticked.
    @Test func theTickedKindsAreSaidInCaseOrder() {
        var draft = firstOpen
        for type in DerivedNounType.allCases where type != .masdar { draft.toggle(type) }
        #expect(PracticeCardAnswers.derivedNounTypes(draft) == [PillLabel("maṣdar")])
        draft.toggle(DerivedNounType.ismFail)
        #expect(PracticeCardAnswers.derivedNounTypes(draft) == [PillLabel("ism fāʿil"), PillLabel("maṣdar")])
        #expect(PracticeCardAnswers.derivedNounTypes(draft).allSatisfy { $0.arabic == nil })
    }

    @Test func noDerivedNounTickedSaysSo() {
        var draft = firstOpen
        for type in DerivedNounType.allCases { draft.toggle(type) }
        #expect(PracticeCardAnswers.derivedNounTypes(draft) == [PillLabel("No derived noun ticked")])
    }

    /// The third card says the charts for a kind whose words sit in charts, and the derived nouns for the rest.
    @Test(arguments: QuizType.allCases)
    func theThirdCardFollowsTheQuizType(_ quizType: QuizType) {
        var draft = firstOpen
        draft.quizType = quizType
        #expect(PracticeCardAnswers.thirdCard(draft)
            == (quizType == .derived ? PracticeCardAnswers.derivedNounTypes(draft) : PracticeCardAnswers.charts(draft)))
    }

    /// No card's answer is ever empty.
    @Test(arguments: [Set<Tense>(), [.madi], [.mudari], [.amr], [.madi, .mudari, .amr]])
    func noAnswerIsEmpty(_ tenses: Set<Tense>) {
        let draft = PlanDraft.firstOpen(ticking: tenses)
        #expect(!PracticeCardAnswers.quizType(draft).isEmpty)
        #expect(!PracticeCardAnswers.verbs(draft, playableTypes: shipped).isEmpty)
        #expect(!PracticeCardAnswers.charts(draft).isEmpty)
        #expect(!PracticeCardAnswers.derivedNounTypes(draft).isEmpty)
    }

    // MARK: What is covered

    @Test func onTheCommonVerbsTheVerbsAreOnePill() {
        let beginner = Coverage.startingPoint(for: .beginner)
        let partial = rig.partial(beginner)
        let answer = PracticeCardAnswers.verbs(rig.draft(following: beginner), playableTypes: shipped, partial: partial)
        #expect(answer.map(\.english) == ["Common verbs"])
        #expect(answer.first?.arabic?.split(separator: " ").count == 3)
    }

    /// One covered form and one covered voice go without saying; a ticked row that is drawn does not.
    @Test func aRowWithOneCoveredValueIsNotNamed() {
        let intermediate = Coverage.startingPoint(for: .intermediate)
        let draft = rig.draft(following: intermediate)
        let partial = rig.partial(intermediate)
        #expect(PracticeCardAnswers.verbs(draft, playableTypes: shipped, partial: partial)
            == [PillLabel("Sound", arabic: "سَالِم"), PillLabel("Doubled", arabic: "مُضَاعَف")],
                "both covered kinds are named: they are not every verb type")
        #expect(PracticeCardAnswers.thirdCard(draft, partial: partial).map(\.english)
            == ["māḍī", "muḍāriʿ", "marfūʿ", "manṣūb", "majzūm"])
    }

    /// One table on its own is one pill: its name and first words.
    @Test func theOneTableCoveredIsOnePill() {
        let beginner = Coverage.startingPoint(for: .beginner)
        #expect(PracticeCardAnswers.thirdCard(rig.draft(following: beginner), partial: rig.partial(beginner))
            == [PillLabel("The past", arabic: "كَتَبَ كَتَبَا كَتَبُوا")])
    }
}
