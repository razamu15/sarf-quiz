// Five sample questions, one per prompt kind and covering every response mode, with the JSON each is saved as.
//
// The words are real cells and derived nouns of نصر and خرج, and so is every
// word option. The options, readings and explanations are written by hand: these
// pin the saved shape, not a builder.

import SarfCore
import Testing
@testable import SarfQuiz

/// The five sample questions, and the JSON each is saved as.
///
/// Used by: the saved shape's tests (QuestionStorageTests, AnswerStorageTests),
/// grading's (GradingTests, GradingTypedTests, GradingStopTests, GradingSmokeTests,
/// SingleCorrectTests, AnswerVerdictsTests), the tips' (TipTests, TipTriggerTests,
/// ConfusionTests), the glossary's (QuizTermsTests), the run's (QuizRunSamples,
/// QuizRunTests, QuizRunStartTests, QuizRunAnsweringTests, QuizRunStopTests,
/// QuizRunObservationTests, QuestionSourceTests, QuestionStreamTests,
/// RecentQuestionTests, SubmissionBlankTests, RunPublicAccessTests) and the cover's
/// (QuizCoverSamples, QuizCoverStopTests, QuizCoverFlowTests, QuizRunStarterStartTests).
enum QuestionSamples {
    // MARK: The words

    /// A root from the bundled lexicon, or the test fails.
    ///
    /// Used by: `cell` and `derivedNoun` below.
    private static func root(_ key: String) throws -> Root {
        try #require(try LexiconService.load().root(forKey: key), "\(key) is not in the lexicon")
    }

    /// One of the nine charts, or the test fails.
    ///
    /// Used by: `cell` below.
    private static func chart(_ tense: Tense, _ voice: Voice, _ mood: Mood?) throws -> ChartShape {
        try #require(ChartShape(tense: tense, voice: voice, mood: mood))
    }

    /// One chart cell of a root in the lexicon: نصر, Form I, present active marfūʿ, 3fs.
    ///
    /// Used by: the samples below, for the drawn word and each word option.
    private static func cell(_ rootKey: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                     _ slot: PronounSlot) throws -> WordSpec {
        WordSpec(root: try root(rootKey), form: form,
                 position: .chartCell(shape: try chart(tense, voice, mood), slot: slot))
    }

    /// One derived noun of a root in the lexicon: خرج, Form X, ism mafʿūl.
    ///
    /// Used by: the samples below, for the drawn word and each word option.
    private static func derivedNoun(_ rootKey: String, _ form: VerbForm, _ type: DerivedNounType) throws -> WordSpec {
        WordSpec(root: try root(rootKey), form: form, position: .derivedNoun(type: type))
    }

    /// An option whose key says what it is: a chip, a noun type, a form.
    ///
    /// Used by: the parse card and the which-derivative sample.
    private static func option(_ key: OptionKey, _ isCorrect: Bool) -> AnswerOption {
        AnswerOption(key: key, wordSpec: nil, isCorrect: isCorrect, governingParticle: nil)
    }

    /// A word option made from `spec`, with no particle before it.
    ///
    /// Used by: the meaning and pick-the-derivative samples.
    private static func word(_ text: String, _ isCorrect: Bool, from spec: WordSpec) -> AnswerOption {
        AnswerOption(key: .word(text), wordSpec: spec, isCorrect: isCorrect, governingParticle: nil)
    }

    /// A meaning option made from `spec`, its verb governed by `particle`.
    ///
    /// Used by: the meaning sample.
    private static func governed(_ text: String, _ isCorrect: Bool, from spec: WordSpec, by particle: String) -> AnswerOption {
        AnswerOption(key: .word(text), wordSpec: spec, isCorrect: isCorrect, governingParticle: particle)
    }

    // MARK: parse · word prompt · parse response

    /// تَنْصُرُ: she helps, or you (m) help. The doer row has two right chips.
    ///
    /// Used by: the saved shape (QuestionStorageTests, AnswerStorageTests), grading
    /// (AnswerVerdictsTests, GradingTests, GradingStopTests, GradingSmokeTests), the
    /// tips (TipTests, TipTriggerTests, ConfusionTests), the glossary (QuizTermsTests),
    /// the run (QuizRunSamples, QuizRunTests, QuizRunStartTests, QuizRunAnsweringTests,
    /// QuizRunStopTests, QuizRunObservationTests, QuestionSourceTests,
    /// QuestionStreamTests, RecentQuestionTests, SubmissionBlankTests,
    /// RunPublicAccessTests) and the cover (QuizCoverSamples, QuizCoverStopTests,
    /// QuizCoverFlowTests, QuizRunStarterStartTests).
    static func parseCard() throws -> Question {
        Question(
            category: .parse,
            wordSpec: try cell("نصر", .i, .mudari, .malum, .raf, .p3fs),
            prompt: .word(text: "تَنْصُرُ", gloss: "to help"),
            response: .parse(rows: [
                AxisRow(axis: .form, selectionRule: .one, options: [
                    option(.form(.i), true), option(.form(.iii), false), option(.form(.viii), false),
                ]),
                AxisRow(axis: .tense, selectionRule: .one, options: [
                    option(.tense(.madi), false), option(.tense(.mudari), true), option(.tense(.amr), false),
                ]),
                AxisRow(axis: .mood, selectionRule: .many, options: [
                    option(.irabState(.raf), true), option(.irabState(.nasb), false),
                    option(.irabState(.jazm), false), option(.irabState(.mabni), false),
                ]),
                AxisRow(axis: .voice, selectionRule: .many, options: [
                    option(.voice(.malum), true), option(.voice(.majhul), false),
                ]),
                AxisRow(axis: .doer, selectionRule: .many, options: [
                    option(.pronounSlot(.p3ms), false), option(.pronounSlot(.p3fs), true),
                    option(.pronounSlot(.p2ms), true), option(.pronounSlot(.p2fs), false),
                ]),
            ]),
            feedback: Feedback(
                readings: ["she helps / will help", "you (m) help / will help"],
                word: "تَنْصُرُ", citation: "نَصَرَ يَنْصُرُ",
                facts: [.formI, .present, .maruf, .marfu, .doer("هِيَ", "she"), .fathaDamma],
                notes: ["One written form, several readings: who the doer can be."]))
    }

    static let parseCardJSON = #"{"category":"parse","#
        + #""feedback":{"citation":"نَصَرَ يَنْصُرُ","facts":[{"arabic":"الثلاثي المجرد","english":"Form I","kind":"form"},{"arabic":"مُضَارِع","english":"present","kind":"tense"},{"arabic":"مَعْرُوف","english":"maʿrūf","kind":"voice"},{"arabic":"مَرْفُوع","english":"marfūʿ","kind":"irabState"},{"arabic":"هِيَ","english":"she","kind":"doer"},{"arabic":"نَصَرَ يَنْصُرُ","english":"fatḥa / ḍamma","kind":"bab"}],"notes":["One written form, several readings: who the doer can be."],"readings":["she helps / will help","you (m) help / will help"],"word":"تَنْصُرُ"},"#
        + #""prompt":{"word":{"gloss":"to help","text":"تَنْصُرُ"}},"#
        + #""response":{"parse":{"rows":["#
        + #"{"axis":"form","options":[{"isCorrect":true,"key":{"form":"I"}},{"isCorrect":false,"key":{"form":"III"}},{"isCorrect":false,"key":{"form":"VIII"}}],"selectionRule":"one"},"#
        + #"{"axis":"tense","options":[{"isCorrect":false,"key":{"tense":"madi"}},{"isCorrect":true,"key":{"tense":"mudari"}},{"isCorrect":false,"key":{"tense":"amr"}}],"selectionRule":"one"},"#
        + #"{"axis":"mood","options":[{"isCorrect":true,"key":{"irabState":"raf"}},{"isCorrect":false,"key":{"irabState":"nasb"}},{"isCorrect":false,"key":{"irabState":"jazm"}},{"isCorrect":false,"key":{"irabState":"mabni"}}],"selectionRule":"many"},"#
        + #"{"axis":"voice","options":[{"isCorrect":true,"key":{"voice":"malum"}},{"isCorrect":false,"key":{"voice":"majhul"}}],"selectionRule":"many"},"#
        + #"{"axis":"doer","options":[{"isCorrect":false,"key":{"pronounSlot":"3ms"}},{"isCorrect":true,"key":{"pronounSlot":"3fs"}},{"isCorrect":true,"key":{"pronounSlot":"2ms"}},{"isCorrect":false,"key":{"pronounSlot":"2fs"}}],"selectionRule":"many"}"#
        + #"]}},"#
        + #""wordSpec":{"bab":"au","form":"I","position":{"chartCell":{"shape":{"mood":"raf","tense":"mudari","voice":"malum"},"slot":"3fs"}},"rootKey":"نصر","verbType":"salim"}}"#

    // MARK: produce · spec prompt · typed response

    /// Write يَنْصُرَ: Form I, present active manṣūb, he.
    ///
    /// Used by: the saved shape (QuestionStorageTests, AnswerStorageTests), grading
    /// (AnswerVerdictsTests, GradingTypedTests, GradingStopTests), the tips (TipTests,
    /// TipTriggerTests, ConfusionTests), the glossary (QuizTermsTests) and the run
    /// (QuizRunSamples, QuizRunTests, QuizRunStartTests, QuizRunAnsweringTests,
    /// QuizRunStopTests, QuizRunObservationTests, QuestionStreamTests,
    /// RecentQuestionTests, SubmissionBlankTests, RunPublicAccessTests).
    static func produce() throws -> Question {
        Question(
            category: .produce,
            wordSpec: try cell("نصر", .i, .mudari, .malum, .nasb, .p3ms),
            prompt: .spec(gloss: "to help"),
            response: .typed(acceptedWord: "يَنْصُرَ"),
            feedback: Feedback(readings: ["he will not help"],
                               word: "يَنْصُرَ", citation: "نَصَرَ يَنْصُرُ",
                               facts: [.formI, .meaning("to help")], notes: []))
    }

    static let produceJSON = #"{"category":"produce","#
        + #""feedback":{"citation":"نَصَرَ يَنْصُرُ","facts":[{"arabic":"الثلاثي المجرد","english":"Form I","kind":"form"},{"english":"to help","kind":"meaning"}],"notes":[],"readings":["he will not help"],"word":"يَنْصُرَ"},"#
        + #""prompt":{"spec":{"gloss":"to help"}},"#
        + #""response":{"typed":{"acceptedWord":"يَنْصُرَ"}},"#
        + #""wordSpec":{"bab":"au","form":"I","position":{"chartCell":{"shape":{"mood":"nasb","tense":"mudari","voice":"malum"},"slot":"3ms"}},"rootKey":"نصر","verbType":"salim"}}"#

    // MARK: fromMeaning · meaning prompt · choice response, with particles

    /// "she will not be helped": لَنْ تُنْصَرَ. Two options carry a particle.
    ///
    /// Used by: the saved shape (QuestionStorageTests, AnswerStorageTests), grading
    /// (AnswerVerdictsTests, GradingTests, GradingStopTests, SingleCorrectTests), the
    /// tips (TipTests, TipTriggerTests), the glossary (QuizTermsTests) and the run
    /// (QuizRunAnsweringTests, QuizRunStopTests, RecentQuestionTests,
    /// SubmissionBlankTests).
    static func fromMeaning() throws -> Question {
        let drawn = try cell("نصر", .i, .mudari, .majhul, .nasb, .p3fs)
        return Question(
            category: .fromMeaning,
            wordSpec: drawn,
            prompt: .meaning(reading: "she will not be helped"),
            response: .choice(selectionRule: .one, options: [
                governed("تَنْصُرْ", false, from: try cell("نصر", .i, .mudari, .malum, .jazm, .p3fs), by: "لَمْ"),
                word("نُصِرَتْ", false, from: try cell("نصر", .i, .madi, .majhul, nil, .p3fs)),
                governed("تُنْصَرَ", true, from: drawn, by: "لَنْ"),
                word("تُنْصَرُ", false, from: try cell("نصر", .i, .mudari, .majhul, .raf, .p3fs)),
            ]),
            feedback: Feedback(readings: ["she will not be helped"],
                               word: "تُنْصَرَ", citation: "نَصَرَ يَنْصُرُ",
                               facts: [.formI, .present, .majhul, .mansub, .doer("هِيَ", "she")],
                               notes: ["As in لَنْ تُنْصَرَ — لَنْ negates the future."]))
    }

    static let fromMeaningJSON = #"{"category":"fromMeaning","#
        + #""feedback":{"citation":"نَصَرَ يَنْصُرُ","facts":[{"arabic":"الثلاثي المجرد","english":"Form I","kind":"form"},{"arabic":"مُضَارِع","english":"present","kind":"tense"},{"arabic":"مَجْهُول","english":"majhūl","kind":"voice"},{"arabic":"مَنْصُوب","english":"manṣūb","kind":"irabState"},{"arabic":"هِيَ","english":"she","kind":"doer"}],"notes":["As in لَنْ تُنْصَرَ — لَنْ negates the future."],"readings":["she will not be helped"],"word":"تُنْصَرَ"},"#
        + #""prompt":{"meaning":{"reading":"she will not be helped"}},"#
        + #""response":{"choice":{"options":["#
        + #"{"governingParticle":"لَمْ","isCorrect":false,"key":{"word":"تَنْصُرْ"},"#
        + #""wordSpec":{"bab":"au","form":"I","position":{"chartCell":{"shape":{"mood":"jazm","tense":"mudari","voice":"malum"},"slot":"3fs"}},"rootKey":"نصر","verbType":"salim"}},"#
        + #"{"isCorrect":false,"key":{"word":"نُصِرَتْ"},"#
        + #""wordSpec":{"bab":"au","form":"I","position":{"chartCell":{"shape":{"mood":null,"tense":"madi","voice":"majhul"},"slot":"3fs"}},"rootKey":"نصر","verbType":"salim"}},"#
        + #"{"governingParticle":"لَنْ","isCorrect":true,"key":{"word":"تُنْصَرَ"},"#
        + #""wordSpec":{"bab":"au","form":"I","position":{"chartCell":{"shape":{"mood":"nasb","tense":"mudari","voice":"majhul"},"slot":"3fs"}},"rootKey":"نصر","verbType":"salim"}},"#
        + #"{"isCorrect":false,"key":{"word":"تُنْصَرُ"},"#
        + #""wordSpec":{"bab":"au","form":"I","position":{"chartCell":{"shape":{"mood":"raf","tense":"mudari","voice":"majhul"},"slot":"3fs"}},"rootKey":"نصر","verbType":"salim"}}"#
        + #"],"selectionRule":"one"}},"#
        + #""wordSpec":{"bab":"au","form":"I","position":{"chartCell":{"shape":{"mood":"nasb","tense":"mudari","voice":"majhul"},"slot":"3fs"}},"rootKey":"نصر","verbType":"salim"}}"#

    // MARK: derivedPick · derivedRequest prompt · choice response of words

    /// The ism mafʿūl of اِسْتَخْرَجَ: مُسْتَخْرَج, one vowel from its ism fāʿil.
    ///
    /// Used by: the saved shape (QuestionStorageTests, AnswerStorageTests), grading
    /// (AnswerVerdictsTests, GradingTests), the tips (TipTests, TipTriggerTests,
    /// ConfusionTests), the glossary (QuizTermsTests) and the run (RecentQuestionTests).
    static func derivedPick() throws -> Question {
        let drawn = try derivedNoun("خرج", .x, .ismMaful)
        return Question(
            category: .derivedPick,
            wordSpec: drawn,
            prompt: .derivedRequest(verb: "اِسْتَخْرَجَ", gloss: "to extract"),
            response: .choice(selectionRule: .one, options: [
                word("مُسْتَخْرِج", false, from: try derivedNoun("خرج", .x, .ismFail)),
                word("مُسْتَخْرَج", true, from: drawn),
                word("اِسْتِخْرَاج", false, from: try derivedNoun("خرج", .x, .masdar)),
                word("مُخْرَج", false, from: try derivedNoun("خرج", .iv, .ismMaful)),
            ]),
            feedback: Feedback(readings: ["that which is extracted"],
                               word: "مُسْتَخْرَج", citation: "اِسْتَخْرَجَ يَسْتَخْرِجُ",
                               facts: [.formX, .ismMaful], notes: []))
    }

    static let derivedPickJSON = #"{"category":"derivedPick","#
        + #""feedback":{"citation":"اِسْتَخْرَجَ يَسْتَخْرِجُ","facts":[{"arabic":"بَابُ الاسْتِفْعَال","english":"Form X","kind":"form"},{"arabic":"اسْم مَفْعُول","english":"receiver noun","kind":"derivedNounType"}],"notes":[],"readings":["that which is extracted"],"word":"مُسْتَخْرَج"},"#
        + #""prompt":{"derivedRequest":{"gloss":"to extract","verb":"اِسْتَخْرَجَ"}},"#
        + #""response":{"choice":{"options":["#
        + #"{"isCorrect":false,"key":{"word":"مُسْتَخْرِج"},"#
        + #""wordSpec":{"form":"X","position":{"derivedNoun":{"type":"ismFail"}},"rootKey":"خرج","verbType":"salim"}},"#
        + #"{"isCorrect":true,"key":{"word":"مُسْتَخْرَج"},"#
        + #""wordSpec":{"form":"X","position":{"derivedNoun":{"type":"ismMaful"}},"rootKey":"خرج","verbType":"salim"}},"#
        + #"{"isCorrect":false,"key":{"word":"اِسْتِخْرَاج"},"#
        + #""wordSpec":{"form":"X","position":{"derivedNoun":{"type":"masdar"}},"rootKey":"خرج","verbType":"salim"}},"#
        + #"{"isCorrect":false,"key":{"word":"مُخْرَج"},"#
        + #""wordSpec":{"form":"IV","position":{"derivedNoun":{"type":"ismMaful"}},"rootKey":"خرج","verbType":"salim"}}"#
        + #"],"selectionRule":"one"}},"#
        + #""wordSpec":{"form":"X","position":{"derivedNoun":{"type":"ismMaful"}},"rootKey":"خرج","verbType":"salim"}}"#

    // MARK: derivedKind · derivedWord prompt · choice response of noun types

    /// نَاصِر: which derivative is it? The ism fāʿil.
    ///
    /// Used by: the saved shape (QuestionStorageTests, AnswerStorageTests), grading
    /// (AnswerVerdictsTests, GradingTests, GradingStopTests), the tips (TipTests,
    /// ConfusionTests), the glossary (QuizTermsTests) and the run (RecentQuestionTests,
    /// SubmissionBlankTests).
    static func derivedKind() throws -> Question {
        Question(
            category: .derivedKind,
            wordSpec: try derivedNoun("نصر", .i, .ismFail),
            prompt: .derivedWord(text: "نَاصِر", gloss: "to help"),
            response: .choice(selectionRule: .one, options: [
                option(.derivedNounType(.masdar), false),
                option(.derivedNounType(.ismFail), true),
                option(.derivedNounType(.ismMaful), false),
            ]),
            feedback: Feedback(readings: ["one who helps"],
                               word: "نَاصِر", citation: "نَصَرَ يَنْصُرُ",
                               facts: [.formI, .ismFail], notes: []))
    }

    static let derivedKindJSON = #"{"category":"derivedKind","#
        + #""feedback":{"citation":"نَصَرَ يَنْصُرُ","facts":[{"arabic":"الثلاثي المجرد","english":"Form I","kind":"form"},{"arabic":"اسْم فَاعِل","english":"doer noun","kind":"derivedNounType"}],"notes":[],"readings":["one who helps"],"word":"نَاصِر"},"#
        + #""prompt":{"derivedWord":{"gloss":"to help","text":"نَاصِر"}},"#
        + #""response":{"choice":{"options":["#
        + #"{"isCorrect":false,"key":{"derivedNounType":"masdar"}},"#
        + #"{"isCorrect":true,"key":{"derivedNounType":"ismFail"}},"#
        + #"{"isCorrect":false,"key":{"derivedNounType":"ismMaful"}}"#
        + #"],"selectionRule":"one"}},"#
        + #""wordSpec":{"bab":"au","form":"I","position":{"derivedNoun":{"type":"ismFail"}},"rootKey":"نصر","verbType":"salim"}}"#
}
