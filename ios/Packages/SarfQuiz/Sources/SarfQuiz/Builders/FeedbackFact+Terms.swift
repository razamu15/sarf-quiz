// The glossary's words as answer-sheet facts: one maker for each kind.

import SarfCore

extension FeedbackFact {
    /// The root, by its three letters in Arabic: قدم.
    ///
    /// Used by: rootAndFormFacts(of:in:), for the six builders.
    init(root: Root) {
        self.init(.root, arabic: root.key, english: nil)
    }

    /// The form: Form II, with its bāb's Arabic name.
    ///
    ///     ii   Form II · بَابُ التَّفْعِيل
    ///
    /// Used by: rootAndFormFacts(of:in:), for the six builders.
    init(form: VerbForm) {
        self.init(.form, arabic: form.fullName.arabic, english: form.name)
    }

    /// The tense, as its chip says it: مُضَارِع, present.
    ///
    /// Used by: the parse, from-meaning builders.
    init(tense: Tense) {
        self.init(.tense, arabic: tense.term.arabic, english: tense.translation)
    }

    /// The voice, as its chip says it: مَعْرُوف, maʿrūf.
    ///
    /// Used by: the parse, from-meaning builders.
    init(voice: Voice) {
        self.init(.voice, arabic: voice.term.arabic, english: voice.term.english)
    }

    /// The ending, as the iʿrāb chip says it, with its note: مَرْفُوع, marfūʿ; مَبْنِيّ, mabnī — no iʿrāb.
    ///
    /// Used by: the parse, from-meaning builders.
    init(irabState: IrabState) {
        self.init(.irabState, arabic: irabState.term.arabic, english: irabState.term.englishWithNote)
    }

    /// The pronoun: هِيَ, she.
    ///
    /// Used by: doerFacts(drawn:everyPronounOfTheWord:), for the parse and from-meaning builders.
    init(doer slot: PronounSlot) {
        self.init(.doer, arabic: slot.term.arabic, english: slot.term.english)
    }

    /// The pronoun's gender, as the Gender chip says it: مُؤَنَّث, feminine.
    ///
    /// Used by: doerFacts(drawn:everyPronounOfTheWord:).
    init(doerGender gender: GrammaticalGender) {
        self.init(.doerGender, arabic: gender.term.arabic, english: gender.term.english)
    }

    /// The pronoun's number, as the Number chip says it: مُثَنًّى, dual.
    ///
    /// Used by: doerFacts(drawn:everyPronounOfTheWord:).
    init(doerNumber number: GrammaticalNumber) {
        self.init(.doerNumber, arabic: number.term.arabic, english: number.term.english)
    }

    /// The pronoun's person, as the Person chip says it: غَائِب, 3rd.
    ///
    /// Used by: doerFacts(drawn:everyPronounOfTheWord:).
    init(doerPerson person: GrammaticalPerson) {
        self.init(.doerPerson, arabic: person.term.arabic, english: person.term.english)
    }

    /// The bāb, named by its verb: نَصَرَ يَنْصُرُ, fatḥa / ḍamma.
    ///
    /// Used by: the parse builder.
    init(bab: Bab) {
        self.init(.bab, arabic: bab.term.arabic, english: bab.term.english)
    }

    /// What the verb means, in English only: to help.
    ///
    /// Used by: the write-the-word builder.
    init(verbMeaning gloss: String) {
        self.init(.meaning, arabic: nil, english: gloss)
    }

    /// The noun type, as the options say it: اسْم فَاعِل, doer noun.
    ///
    /// Used by: the three derived-noun builders.
    init(derivedNounType: DerivedNounType) {
        self.init(.derivedNounType, arabic: derivedNounType.term.arabic, english: derivedNounType.translation)
    }
}
