// The words the quiz gives its own ids, typed out from the spec (03-practice.md, questions.md, 02-quiz.md).

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Quiz terms")
struct QuizTermsTests {
    @Test func quizTypes() {
        #expect(QuizType.identify.term == Term("Break down the word", "تَحْلِيل صَرْفِي"))
        #expect(QuizType.produce.term == Term("Write the word", "صِيَاغَة"))
        #expect(QuizType.derived.term == Term("Derived nouns", "المُشْتَقَّات"))
        #expect(QuizType.fromMeaning.term == Term("Match the meaning", "مِنَ المَعْنَى"))
    }

    @Test func quizTypeShortLabels() {
        #expect(QuizType.allCases.map(\.shortLabel) == ["Breakdown", "Write", "Derived", "Meaning"])
    }

    /// Four short names side by side must not read as one name twice.
    @Test func noTwoQuizTypesShareAShortLabel() {
        #expect(Set(QuizType.allCases.map(\.shortLabel)).count == QuizType.allCases.count)
    }

    @Test func quizTypeSummaries() {
        #expect(QuizType.identify.summary == "You see a word — name its form, tense, iʿrāb, voice and doer.")
        #expect(QuizType.produce.summary == "You're given the grammar — type the Arabic.")
        #expect(QuizType.derived.summary == "From a verb, pick a noun it makes, such as its ism fāʿil or ism ẓarf.")
        #expect(QuizType.fromMeaning.summary == "You read an English meaning — choose the Arabic word that says it.")
    }

    /// Word for word as `01-home.md` writes them.
    @Test func drillNames() {
        #expect(DrillPreset.allCases.map(\.term) == [Term("Sound verbs", "سَالِم"), Term("Weak verbs", "مُعْتَلّ"),
                                                     Term("Mazīd fīhi", "مَزِيد فِيه")])
    }

    /// The labels of Home's Quick practice switch.
    @Test func drillShortLabels() {
        #expect(DrillPreset.allCases.map(\.shortLabel) == ["Sound", "Weak", "Mazīd"])
    }

    @Test func parseRowLabels() {
        #expect(ParseAxis.allCases.map { $0.label(doerRowName: .pronoun) }
                == ["Form", "Tense", "Iʿrāb", "Voice", "Pronoun", "Gender", "Person", "Number"])
        #expect(ParseAxis.allCases.map { $0.label(doerRowName: .subject) }
                == ["Form", "Tense", "Iʿrāb", "Voice", "Subject", "Gender", "Person", "Number"])
    }

    /// The two words the doer's row can be called, as the glossary says them.
    @Test func theDoerRowNameWords() {
        #expect(DoerRowName.allCases == [.pronoun, .subject])
        #expect(DoerRowName.allCases.map(\.word) == ["Pronoun", "Subject"])
    }

        @Test func irabChips() {
        #expect(IrabState.raf.term == Term("marfūʿ", "مَرْفُوع"))
        #expect(IrabState.nasb.term == Term("manṣūb", "مَنْصُوب"))
        #expect(IrabState.jazm.term == Term("majzūm", "مَجْزُوم"))
        #expect(IrabState.mabni.term == Term("mabnī", "مَبْنِيّ", note: "no iʿrāb"))
    }

    /// Only mabnī has a note; a sentence keeps it after a dash.
    @Test func mabniSaysWhatItMeans() {
        #expect(IrabState.allCases.filter { $0.term.note != nil } == [.mabni])
        #expect(IrabState.mabni.term.englishWithNote == "mabnī — no iʿrāb")
        #expect(IrabState.raf.term.englishWithNote == "marfūʿ")
    }

    /// The three moods read the same on the iʿrāb row as on Tables' picker.
    @Test func irabChipsOfTheMoodsAreTheMoodsTerms() throws {
        for mood in Mood.allCases {
            let state = try #require(IrabState(rawValue: mood.rawValue), "\(mood)")
            #expect(state.term == mood.term, "\(mood)")
        }
    }

    @Test func selectionInstructions() {
        #expect(SelectionRule.one.instruction == nil)
        #expect(SelectionRule.many.instruction == "select all that apply")
    }

    @Test func verdictLabels() {
        #expect(JudgementCategory.allCases.map { $0.label(doerRowName: .pronoun) } == [
            "Form", "Tense", "Iʿrāb", "Voice", "Pronoun", "Gender", "Person", "Number",
            "Pick the derivative", "Which derivative it is", "Which form it is from",
            "Write the word", "Pick the verb from its meaning",
        ])
        #expect(JudgementCategory.allCases.map { $0.label(doerRowName: .subject) } == [
            "Form", "Tense", "Iʿrāb", "Voice", "Subject", "Gender", "Person", "Number",
            "Pick the derivative", "Which derivative it is", "Which form it is from",
            "Write the word", "Pick the verb from its meaning",
        ])
    }

    @Test func verdictShortLabels() {
        #expect(JudgementCategory.allCases.map { $0.shortLabel(doerRowName: .pronoun) } == [
            "Form", "Tense", "Iʿrāb", "Voice", "Pronoun", "Gender", "Person", "Number",
            "Derivative", "Kind", "Source form", "Write", "Meaning",
        ])
        #expect(JudgementCategory.allCases.map { $0.shortLabel(doerRowName: .subject) } == [
            "Form", "Tense", "Iʿrāb", "Voice", "Subject", "Gender", "Person", "Number",
            "Derivative", "Kind", "Source form", "Write", "Meaning",
        ])
    }

    /// The collapsed line lists short labels side by side, so two alike would read as one kind twice.
    @Test func noTwoVerdictsShareAShortLabel() {
        for doerRowName in DoerRowName.allCases {
            let labels = JudgementCategory.allCases.map { $0.shortLabel(doerRowName: doerRowName) }
            #expect(Set(labels).count == labels.count, "\(doerRowName)")
        }
    }

    /// A parse row and the verdict it counts as have one name: By question says
    /// what the card's row said.
    @Test func aRowIsNamedAsItsVerdict() {
        for doerRowName in DoerRowName.allCases {
            for axis in ParseAxis.allCases {
                #expect(axis.label(doerRowName: doerRowName) == JudgementCategory(axis).label(doerRowName: doerRowName),
                        "\(axis), \(doerRowName)")
            }
        }
    }

    /// Two verdict categories with one name would be one row twice in By question.
    @Test func noTwoVerdictsShareALabel() {
        for doerRowName in DoerRowName.allCases {
            let labels = JudgementCategory.allCases.map { $0.label(doerRowName: doerRowName) }
            #expect(Set(labels).count == labels.count, "\(doerRowName)")
        }
    }

    @Test func hints() throws {
        #expect(try QuestionSamples.parseCard().hint == "Pick an answer in every row, then tap Check.")
        #expect(try QuestionSamples.produce().hint == "Put a ḥaraka on every letter:")
        #expect(try QuestionSamples.derivedKind().hint == "Select the type of derived noun that this word is.")
        #expect(try question(.derivedForm, about: .ismFail).hint == "Select the verb form it's built on.")
        #expect(try QuestionSamples.fromMeaning().hint == "Tap the Arabic verb that has this meaning.")
    }

    /// The pick-the-derivative hint names the noun the question is about, as its ask does.
    @Test func aPickTheDerivativeHintNamesItsNoun() throws {
        #expect(try QuestionSamples.derivedPick().hint == "Tap the correct ism mafʿūl.")
        #expect(try question(.derivedPick, about: .ismFail).hint == "Tap the correct ism fāʿil.")
        #expect(try question(.derivedPick, about: .masdar).hint == "Tap the correct maṣdar.")
    }

    /// Only a hint that sends the student to Check says so, and the choice hints don't:
    /// every choice kind takes one pick, which a tap answers.
    @Test func onlyTheHintsOfQuestionsThatNeedCheckMentionIt() throws {
        for rule in [ChoiceRule.derivedPick, .derivedKind, .derivedForm, .fromMeaning] {
            #expect(rule.selectionRule == .one)
        }
        #expect(try QuestionSamples.derivedPick().hint.contains("Check") == false)
        #expect(try QuestionSamples.derivedKind().hint.contains("Check") == false)
        #expect(try question(.derivedForm, about: .ismFail).hint.contains("Check") == false)
        #expect(try QuestionSamples.fromMeaning().hint.contains("Check") == false)
        #expect(try QuestionSamples.parseCard().hint.contains("Check"))
    }

    @Test func asks() throws {
        #expect(try QuestionSamples.parseCard().ask == "Break down this word")
        #expect(try QuestionSamples.produce().ask == "Write this verb")
        #expect(try QuestionSamples.fromMeaning().ask == "Which verb says this?")
        #expect(try QuestionSamples.derivedKind().ask == "Which derivative is this?")
        #expect(try question(.derivedForm, about: .ismFail).ask == "Which form is this derivative from?")
    }

    /// The pick-the-derivative ask names the noun the question is about.
    @Test func aPickTheDerivativeAskNamesItsNoun() throws {
        #expect(try QuestionSamples.derivedPick().ask == "Which is the receiver noun (ism mafʿūl) of this verb?")
        #expect(try question(.derivedPick, about: .ismFail).ask == "Which is the doer noun (ism fāʿil) of this verb?")
        #expect(try question(.derivedPick, about: .masdar).ask == "Which is the verbal noun (maṣdar) of this verb?")
    }

    /// A question about a derived noun of نصر, Form I: only its category and word
    /// spec matter to the ask and the hint.
    ///
    /// Used by: asks, aPickTheDerivativeAskNamesItsNoun, hints, aPickTheDerivativeHintNamesItsNoun,
    /// onlyTheHintsOfQuestionsThatNeedCheckMentionIt.
    private func question(_ category: QuestionCategory, about type: DerivedNounType) throws -> Question {
        let root = try #require(try LexiconService.load().root(forKey: "نصر"))
        return Question(
            category: category,
            wordSpec: WordSpec(root: root, form: .i, position: .derivedNoun(type: type)),
            prompt: .derivedWord(text: "نَاصِر", gloss: "to help"),
            response: .choice(selectionRule: .one, options: []),
            feedback: Feedback(readings: [], word: "نَاصِر", citation: "نَصَرَ يَنْصُرُ", facts: [], notes: []))
    }
}
