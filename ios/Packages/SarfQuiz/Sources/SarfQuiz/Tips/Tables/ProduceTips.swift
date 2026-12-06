// The Write the word row's tips, each written once, and the lookup from a typed word to its cell.

import SarfCore

extension Tip {
    // MARK: The ending

    static let produceRafDamma = Tip(
        id: "produce-raf-damma",
        english: "A marfūʿ muḍāriʿ ends in a ḍamma.",
        arabicExample: "يَكْتُبُ")

    static let produceRafNaqisBare = Tip(
        id: "produce-raf-naqis-bare",
        english: "In a defective verb the marfūʿ ends in a bare wāw, yāʾ or alif, with no vowel on it.",
        arabicExample: "يَدْعُو · يَرْمِي · يَنْسَى")

    static let produceNunKept = Tip(
        id: "produce-nun-kept",
        english: "Marfūʿ keeps the nūn at the end, with a kasra after the alif of two and a fatḥa elsewhere.",
        arabicExample: "يَكْتُبَانِ · يَكْتُبُونَ")

    static let produceNunAlNiswa = Tip(
        id: "produce-nun-al-niswa",
        english: "The nūn of هُنَّ and أَنْتُنَّ ends the muḍāriʿ in every mood, with a fatḥa.",
        arabicExample: "يَكْتُبْنَ · لَنْ يَكْتُبْنَ")

    static let produceNasbFatha = Tip(
        id: "produce-nasb-fatha",
        english: "A manṣūb muḍāriʿ ends in a fatḥa.",
        arabicExample: "لَنْ يَكْتُبَ")

    static let produceNasbNaqis = Tip(
        id: "produce-nasb-naqis",
        english: "In a defective verb, manṣūb puts a fatḥa on a last wāw or yāʾ. A last alif takes none.",
        arabicExample: "لَنْ يَرْمِيَ · لَنْ يَنْسَى")

    static let produceNunDropped = Tip(
        id: "produce-nun-dropped",
        english: "Manṣūb and majzūm drop the nūn of two, of the masculine plural and of أَنْتِ. "
            + "A plural wāw then takes an alif after it.",
        arabicExample: "يَكْتُبُونَ · لَنْ يَكْتُبُوا")

    static let produceJazmSukun = Tip(
        id: "produce-jazm-sukun",
        english: "A majzūm muḍāriʿ ends in a sukūn.",
        arabicExample: "لَمْ يَكْتُبْ")

    static let produceJazmHollow = Tip(
        id: "produce-jazm-hollow",
        english: "Majzūm puts a sukūn on the last letter. In a hollow verb, a long vowel before it drops.",
        arabicExample: "يَقُولُ · لَمْ يَقُلْ")

    static let produceJazmDoubled = Tip(
        id: "produce-jazm-doubled",
        english: "In a doubled verb whose last letter has a shadda, majzūm puts a fatḥa on it. "
            + "Without the shadda it takes a sukūn.",
        arabicExample: "لَمْ يَمُدَّ · لَمْ يُمَدِّدْ")

    static let produceJazmNaqisDrops = Tip(
        id: "produce-jazm-naqis-drops",
        english: "In a defective verb, majzūm drops the last wāw, yāʾ or alif.",
        arabicExample: "لَمْ يَدْعُ · لَمْ يَرْمِ · لَمْ يَنْسَ")

    static let produceMadiTa = Tip(
        id: "produce-madi-ta",
        english: "In the māḍī, ـتُ is أَنَا, ـتَ is أَنْتَ and ـتِ is أَنْتِ.",
        arabicExample: "كَتَبْتُ · كَتَبْتَ · كَتَبْتِ")

    static let produceMadiHuwaFatha = Tip(
        id: "produce-madi-huwa-fatha",
        english: "The māḍī of هُوَ ends in a fatḥa.",
        arabicExample: "كَتَبَ")

    static let produceMadiHiyaSukun = Tip(
        id: "produce-madi-hiya-sukun",
        english: "The māḍī of هِيَ ends in a tāʾ with a sukūn.",
        arabicExample: "كَتَبَتْ")

    static let produceMadiHumWawAlif = Tip(
        id: "produce-madi-hum-waw-alif",
        english: "The māḍī of هُمْ ends in a wāw with an alif written after it.",
        arabicExample: "كَتَبُوا")

    static let produceAmrEndsAsMajzum = Tip(
        id: "produce-amr-ends-as-majzum",
        english: "The amr ends as the majzūm muḍāriʿ does.",
        arabicExample: "لَمْ تَكْتُبْ · اُكْتُبْ")

    // MARK: The vowels before the end

    static let produceMudariFormIVowels = Tip(
        id: "produce-mudari-form-i-vowels",
        english: "In Form I the prefix takes a fatḥa, and the vowel before the last root letter comes with "
            + "the verb.",
        arabicExample: "يَكْتُبُ · يَضْرِبُ · يَفْتَحُ")

    static let produceMudariFormsIIToIVVowels = Tip(
        id: "produce-mudari-forms-ii-to-iv-vowels",
        english: "In Forms II, III and IV the prefix takes a ḍamma and the letter before the last root "
            + "letter a kasra.",
        arabicExample: "يُكَتِّبُ · يُكْرِمُ")

    static let produceMudariFormsVAndVIVowels = Tip(
        id: "produce-mudari-forms-v-and-vi-vowels",
        english: "In Forms V and VI the prefix and the letter before the last root letter both take a fatḥa.",
        arabicExample: "يَتَكَتَّبُ · يَتَكَاتَبُ")

    static let produceMudariFormsVIIToXVowels = Tip(
        id: "produce-mudari-forms-vii-to-x-vowels",
        english: "In Forms VII, VIII and X the prefix takes a fatḥa and the letter before the last root "
            + "letter a kasra.",
        arabicExample: "يَنْكَسِرُ · يَسْتَخْرِجُ")

    static let produceMudariMajhulVowels = Tip(
        id: "produce-mudari-majhul-vowels",
        english: "A majhūl muḍāriʿ takes a ḍamma on the prefix and a fatḥa before the last root letter.",
        arabicExample: "يُكْتَبُ · يُسْتَخْرَجُ")

    static let produceMudariPrefixVowel = Tip(
        id: "produce-mudari-prefix-vowel",
        english: "The muḍāriʿ prefix takes a ḍamma in Forms II, III and IV and in the majhūl, "
            + "and a fatḥa otherwise.",
        arabicExample: "يُكْرِمُ · يُكْتَبُ · يَكْتُبُ")

    static let produceMadiFormIVowels = Tip(
        id: "produce-madi-form-i-vowels",
        english: "In Form I the māḍī opens on a fatḥa, and the vowel before the last root letter comes "
            + "with the verb.",
        arabicExample: "كَتَبَ · شَرِبَ · كَرُمَ")

    static let produceMadiFormsIIToVIVowels = Tip(
        id: "produce-madi-forms-ii-to-vi-vowels",
        english: "In Forms II to VI the maʿrūf māḍī opens on a fatḥa and has a fatḥa before the last "
            + "root letter.",
        arabicExample: "كَتَّبَ · تَكَاتَبَ")

    static let produceMadiFormsVIIToXVowels = Tip(
        id: "produce-madi-forms-vii-to-x-vowels",
        english: "In Forms VII, VIII and X the maʿrūf māḍī opens on a kasra and has a fatḥa before the "
            + "last root letter.",
        arabicExample: "اِنْكَسَرَ · اِسْتَخْرَجَ")

    static let produceMadiMajhulVowels = Tip(
        id: "produce-madi-majhul-vowels",
        english: "A majhūl māḍī opens on a ḍamma and has a kasra before the last root letter.",
        arabicExample: "كُتِبَ · اُسْتُخْرِجَ")

    static let produceMadiFirstVowel = Tip(
        id: "produce-madi-first-vowel",
        english: "The māḍī opens on a ḍamma in the majhūl. In the maʿrūf it opens on a fatḥa in Forms I "
            + "to VI and a kasra in Forms VII to X.",
        arabicExample: "كُتِبَ · كَتَبَ · اِنْكَسَرَ")

    static let produceAmrFormIVowels = Tip(
        id: "produce-amr-form-i-vowels",
        english: "The amr's opening alif takes a ḍamma when the vowel before the last root letter is a "
            + "ḍamma, and a kasra otherwise.",
        arabicExample: "اُكْتُبْ · اِضْرِبْ")

    static let produceAmrDropsThePrefix = Tip(
        id: "produce-amr-drops-the-prefix",
        english: "The amr is the majzūm muḍāriʿ without its prefix.",
        arabicExample: "تُكَتِّبْ · كَتِّبْ")

    static let produceAmrFormIVVowels = Tip(
        id: "produce-amr-form-iv-vowels",
        english: "In Form IV the amr opens on a hamza with a fatḥa, then follows the majzūm muḍāriʿ.",
        arabicExample: "تُكْرِمْ · أَكْرِمْ")

    static let produceAmrFormsVIIToXVowels = Tip(
        id: "produce-amr-forms-vii-to-x-vowels",
        english: "In Forms VII, VIII and X the amr opens on an alif with a kasra, then follows the majzūm "
            + "muḍāriʿ.",
        arabicExample: "تَسْتَخْرِجْ · اِسْتَخْرِجْ")

    // MARK: The letters a form adds

    static let produceFormIILetters = Tip(
        id: "produce-form-ii-letters",
        english: "Form II doubles the middle root letter.",
        arabicExample: "كَتَّبَ · يُكَتِّبُ")

    static let produceFormIIILetters = Tip(
        id: "produce-form-iii-letters",
        english: "Form III puts an alif after the first root letter, or a wāw in the majhūl māḍī.",
        arabicExample: "كَاتَبَ · كُوتِبَ")

    static let produceFormIVLetters = Tip(
        id: "produce-form-iv-letters",
        english: "Form IV adds a hamza before the root in the māḍī and the amr. The muḍāriʿ has none.",
        arabicExample: "أَكْرَمَ · أَكْرِمْ · يُكْرِمُ")

    static let produceFormVLetters = Tip(
        id: "produce-form-v-letters",
        english: "Form V adds a tāʾ before the root and doubles the middle root letter.",
        arabicExample: "تَكَتَّبَ · يَتَكَتَّبُ")

    static let produceFormVILetters = Tip(
        id: "produce-form-vi-letters",
        english: "Form VI adds a tāʾ before the root and an alif after the first root letter, or a wāw in "
            + "the majhūl māḍī.",
        arabicExample: "تَكَاتَبَ · تُكُوتِبَ")

    static let produceFormVIILetters = Tip(
        id: "produce-form-vii-letters",
        english: "Form VII adds نْ before the root.",
        arabicExample: "اِنْكَسَرَ · يَنْكَسِرُ")

    static let produceFormVIIILetters = Tip(
        id: "produce-form-viii-letters",
        english: "Form VIII adds a tāʾ after the first root letter.",
        arabicExample: "اِكْتَتَبَ · يَكْتَتِبُ")

    static let produceFormXLetters = Tip(
        id: "produce-form-x-letters",
        english: "Form X adds سْت before the root.",
        arabicExample: "اِسْتَخْرَجَ · يَسْتَخْرِجُ")
}

// CHOICE: where the typed word first goes wrong picks the grid, not what was
// typed there. A miss at the end reads the ending grids, other vowels before
// it the vowel grids, and other letters before it the letters grid.
/// The Write the word row's lookup: where the typed word goes wrong picks the
/// grid, and the word asked picks the cell.
///
///     يَكْتُبَ typed for يَكْتُبُ          endingInMarfu[.p3ms][.salim]
///     يُكْتِبُ typed for يَكْتُبُ          vowelsInMudariMaruf[.i][.salim]
///     يَكْتُبُ typed for يُكَاتِبُ          lettersByForm[.iii][.salim]
///
/// Used by: Tip.cell(for:); the cell check and the report (ProduceTipGridTests,
/// ProduceTipReport).
enum ProduceTips {
    /// The cell a typed word lands on. Nil when the grid has no cell for the
    /// word: a hole.
    ///
    /// Used by: Tip.cell(for:).
    static func cell(for mistake: TipMistake) -> TipCell? {
        let word = mistake.wordSpec
        // يَكْتُبَ for يَكْتُبُ, or يَكْتُبْ for يَكْتُبُونَ.
        if mistake.divergesAtLastLetter || mistake.otherLettersAtTheEnd { return endingCell(on: word) }
        // يُكْتِبُ for يَكْتُبُ.
        if mistake.sameLettersOtherVowels { return vowelsCell(on: word) }
        // يَكْتُبُ for يُكَاتِبُ. A shadda left off is other vowels, not other letters.
        return lettersByForm[word.form]?[word.verbType]
    }

    /// The ending grid's cell for this word's tense, mood, pronoun and verb type.
    ///
    ///     لَنْ يَكْتُبَ   →   endingInMansub[.p3ms][.salim]
    ///
    /// Used by: cell(for:); the cell check and the report.
    static func endingCell(on word: WordSpec) -> TipCell? {
        guard let shape = word.shape, let slot = word.slot else {
            preconditionFailure("the Write the word row is asked of a chart word, and \(word.rootKey)'s is a derived noun")
        }
        switch (shape.tense, shape.mood) {
        case (.madi, _):         return endingInMadi[slot]?[word.verbType]
        case (.amr, _):          return endingInAmr[slot]?[word.verbType]
        case (.mudari, .raf):    return endingInMarfu[slot]?[word.verbType]
        case (.mudari, .nasb):   return endingInMansub[slot]?[word.verbType]
        case (.mudari, .jazm):   return endingInMajzum[slot]?[word.verbType]
        case (.mudari, nil):
            preconditionFailure("a muḍāriʿ chart has a mood, and \(word.rootKey)'s has none")
        }
    }

    /// The vowel grid's cell for this word's tense, voice, form and verb type.
    ///
    ///     يُكْتَبُ   →   vowelsInMudariMajhul[.i][.salim]
    ///
    /// Used by: cell(for:); the cell check and the report.
    static func vowelsCell(on word: WordSpec) -> TipCell? {
        guard let shape = word.shape else {
            preconditionFailure("the Write the word row is asked of a chart word, and \(word.rootKey)'s is a derived noun")
        }
        switch (shape.tense, shape.voice) {
        case (.madi, .malum):     return vowelsInMadiMaruf[word.form]?[word.verbType]
        case (.madi, .majhul):    return vowelsInMadiMajhul[word.form]?[word.verbType]
        case (.mudari, .malum):   return vowelsInMudariMaruf[word.form]?[word.verbType]
        case (.mudari, .majhul):  return vowelsInMudariMajhul[word.form]?[word.verbType]
        // The amr has one voice.
        case (.amr, _):           return vowelsInAmr[word.form]?[word.verbType]
        }
    }
}
