// Five sample questions, one per prompt kind and covering every response mode, with the JSON each is saved as.
//
// The words are real cells of نصر and خرج. The options, readings and
// explanations are written by hand: these pin the saved shape, not a builder.

import SarfCore
import Testing
@testable import SarfQuiz

enum QuestionSamples {
    // MARK: The words

    static func root(_ key: String) throws -> Root {
        try #require(try LexiconService.load().root(forKey: key), "\(key) is not in the lexicon")
    }

    static func chart(_ tense: Tense, _ voice: Voice, _ mood: Mood?) throws -> ChartShape {
        try #require(ChartShape(tense: tense, voice: voice, mood: mood))
    }

    /// An option with no particle before it.
    static func option(_ key: OptionKey, _ isCorrect: Bool) -> AnswerOption {
        AnswerOption(key: key, isCorrect: isCorrect, governingParticle: nil)
    }

    /// A meaning option whose verb is governed by `particle`.
    static func governed(_ key: OptionKey, _ isCorrect: Bool, by particle: String) -> AnswerOption {
        AnswerOption(key: key, isCorrect: isCorrect, governingParticle: particle)
    }

    // MARK: parse · word prompt · parse response

    /// تَنْصُرُ: she helps, or you (m) help. The doer row has two right chips.
    static func parseCard() throws -> Question {
        Question(
            category: .parse,
            wordSpec: WordSpec(root: try root("نصر"), form: .i,
                               position: .chartCell(shape: try chart(.mudari, .malum, .raf), slot: .p3fs)),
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
                explanation: "تَنْصُرُ — Form I · فِعْل مُضَارِع · مَعْلُوم · مَرْفُوع, from نَصَرَ يَنْصُرُ. One written form, several readings: who the doer can be."))
    }

    static let parseCardJSON = #"{"category":"parse","#
        + #""feedback":{"explanation":"تَنْصُرُ — Form I · فِعْل مُضَارِع · مَعْلُوم · مَرْفُوع, from نَصَرَ يَنْصُرُ. One written form, several readings: who the doer can be.","readings":["she helps / will help","you (m) help / will help"]},"#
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
    static func produce() throws -> Question {
        Question(
            category: .produce,
            wordSpec: WordSpec(root: try root("نصر"), form: .i,
                               position: .chartCell(shape: try chart(.mudari, .malum, .nasb), slot: .p3ms)),
            prompt: .spec(gloss: "to help"),
            response: .typed(acceptedWord: "يَنْصُرَ"),
            feedback: Feedback(readings: ["he will not help"],
                               explanation: #"يَنْصُرَ — نَصَرَ يَنْصُرُ, "to help"."#))
    }

    static let produceJSON = #"{"category":"produce","#
        + #""feedback":{"explanation":"يَنْصُرَ — نَصَرَ يَنْصُرُ, \"to help\".","readings":["he will not help"]},"#
        + #""prompt":{"spec":{"gloss":"to help"}},"#
        + #""response":{"typed":{"acceptedWord":"يَنْصُرَ"}},"#
        + #""wordSpec":{"bab":"au","form":"I","position":{"chartCell":{"shape":{"mood":"nasb","tense":"mudari","voice":"malum"},"slot":"3ms"}},"rootKey":"نصر","verbType":"salim"}}"#

    // MARK: fromMeaning · meaning prompt · choice response, with particles

    /// "she will not be helped": لَنْ تُنْصَرَ. Two options carry a particle.
    static func fromMeaning() throws -> Question {
        Question(
            category: .fromMeaning,
            wordSpec: WordSpec(root: try root("نصر"), form: .i,
                               position: .chartCell(shape: try chart(.mudari, .majhul, .nasb), slot: .p3fs)),
            prompt: .meaning(reading: "she will not be helped"),
            response: .choice(selectionRule: .one, options: [
                governed(.word("تَنْصُرْ"), false, by: "لَمْ"),
                option(.word("نُصِرَتْ"), false),
                governed(.word("تُنْصَرَ"), true, by: "لَنْ"),
                option(.word("تُنْصَرُ"), false),
            ]),
            feedback: Feedback(readings: ["she will not be helped"],
                               explanation: #"تُنْصَرَ — "she will not be helped": فِعْل مُضَارِع مَجْهُول مَنْصُوب, هِيَ (she), as in لَنْ تُنْصَرَ — لَنْ negates the future. From نَصَرَ يَنْصُرُ."#))
    }

    static let fromMeaningJSON = #"{"category":"fromMeaning","#
        + #""feedback":{"explanation":"تُنْصَرَ — \"she will not be helped\": فِعْل مُضَارِع مَجْهُول مَنْصُوب, هِيَ (she), as in لَنْ تُنْصَرَ — لَنْ negates the future. From نَصَرَ يَنْصُرُ.","readings":["she will not be helped"]},"#
        + #""prompt":{"meaning":{"reading":"she will not be helped"}},"#
        + #""response":{"choice":{"options":["#
        + #"{"governingParticle":"لَمْ","isCorrect":false,"key":{"word":"تَنْصُرْ"}},"#
        + #"{"isCorrect":false,"key":{"word":"نُصِرَتْ"}},"#
        + #"{"governingParticle":"لَنْ","isCorrect":true,"key":{"word":"تُنْصَرَ"}},"#
        + #"{"isCorrect":false,"key":{"word":"تُنْصَرُ"}}"#
        + #"],"selectionRule":"one"}},"#
        + #""wordSpec":{"bab":"au","form":"I","position":{"chartCell":{"shape":{"mood":"nasb","tense":"mudari","voice":"majhul"},"slot":"3fs"}},"rootKey":"نصر","verbType":"salim"}}"#

    // MARK: derivedPick · derivedRequest prompt · choice response of words

    /// The ism mafʿūl of اِسْتَخْرَجَ: مُسْتَخْرَج, one vowel from its ism fāʿil.
    static func derivedPick() throws -> Question {
        Question(
            category: .derivedPick,
            wordSpec: WordSpec(root: try root("خرج"), form: .x, position: .derivedNoun(type: .ismMaful)),
            prompt: .derivedRequest(verb: "اِسْتَخْرَجَ", gloss: "to extract"),
            response: .choice(selectionRule: .one, options: [
                option(.word("مُسْتَخْرِج"), false),
                option(.word("مُسْتَخْرَج"), true),
                option(.word("اِسْتِخْرَاج"), false),
                option(.word("مُخْرَج"), false),
            ]),
            feedback: Feedback(readings: ["that which is extracted"],
                               explanation: "مُسْتَخْرَج is the اسْم مَفْعُول of اِسْتَخْرَجَ يَسْتَخْرِجُ."))
    }

    static let derivedPickJSON = #"{"category":"derivedPick","#
        + #""feedback":{"explanation":"مُسْتَخْرَج is the اسْم مَفْعُول of اِسْتَخْرَجَ يَسْتَخْرِجُ.","readings":["that which is extracted"]},"#
        + #""prompt":{"derivedRequest":{"gloss":"to extract","verb":"اِسْتَخْرَجَ"}},"#
        + #""response":{"choice":{"options":["#
        + #"{"isCorrect":false,"key":{"word":"مُسْتَخْرِج"}},"#
        + #"{"isCorrect":true,"key":{"word":"مُسْتَخْرَج"}},"#
        + #"{"isCorrect":false,"key":{"word":"اِسْتِخْرَاج"}},"#
        + #"{"isCorrect":false,"key":{"word":"مُخْرَج"}}"#
        + #"],"selectionRule":"one"}},"#
        + #""wordSpec":{"form":"X","position":{"derivedNoun":{"type":"ismMaful"}},"rootKey":"خرج","verbType":"salim"}}"#

    // MARK: derivedKind · derivedWord prompt · choice response of noun types

    /// نَاصِر: which derivative is it? The ism fāʿil.
    static func derivedKind() throws -> Question {
        Question(
            category: .derivedKind,
            wordSpec: WordSpec(root: try root("نصر"), form: .i, position: .derivedNoun(type: .ismFail)),
            prompt: .derivedWord(text: "نَاصِر", gloss: "to help"),
            response: .choice(selectionRule: .one, options: [
                option(.derivedNounType(.masdar), false),
                option(.derivedNounType(.ismFail), true),
                option(.derivedNounType(.ismMaful), false),
            ]),
            feedback: Feedback(readings: ["one who helps"],
                               explanation: "نَاصِر is the اسْم فَاعِل of نَصَرَ يَنْصُرُ."))
    }

    static let derivedKindJSON = #"{"category":"derivedKind","#
        + #""feedback":{"explanation":"نَاصِر is the اسْم فَاعِل of نَصَرَ يَنْصُرُ.","readings":["one who helps"]},"#
        + #""prompt":{"derivedWord":{"gloss":"to help","text":"نَاصِر"}},"#
        + #""response":{"choice":{"options":["#
        + #"{"isCorrect":false,"key":{"derivedNounType":"masdar"}},"#
        + #"{"isCorrect":true,"key":{"derivedNounType":"ismFail"}},"#
        + #"{"isCorrect":false,"key":{"derivedNounType":"ismMaful"}}"#
        + #"],"selectionRule":"one"}},"#
        + #""wordSpec":{"bab":"au","form":"I","position":{"derivedNoun":{"type":"ismFail"}},"rootKey":"نصر","verbType":"salim"}}"#
}
