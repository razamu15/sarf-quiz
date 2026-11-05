// The names the screens label things with. Each is typed out here from the
// design, the spec or glossary.js, so a changed word shows.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Terms")
struct TermsTests {
    @Test func tenses() {
        #expect(Tense.madi.term == Term("māḍī", "مَاضٍ"))
        #expect(Tense.mudari.term == Term("muḍāriʿ", "مُضَارِع"))
        #expect(Tense.amr.term == Term("amr", "أَمْر"))
    }

    /// The parse card's chips and the write-the-word pills say the tense in English.
    @Test func tenseTranslations() {
        #expect(Tense.madi.translation == "past")
        #expect(Tense.mudari.translation == "present")
        #expect(Tense.amr.translation == "command")
    }

    @Test func voices() {
        #expect(Voice.malum.term == Term("maʿrūf", "مَعْرُوف"))
        #expect(Voice.majhul.term == Term("majhūl", "مَجْهُول"))
    }

    @Test func moods() {
        #expect(Mood.raf.term == Term("marfūʿ", "مَرْفُوع"))
        #expect(Mood.nasb.term == Term("manṣūb", "مَنْصُوب"))
        #expect(Mood.jazm.term == Term("majzūm", "مَجْزُوم"))
    }

    @Test func verbTypeGroups() {
        let expected: [VerbTypeGroup: Term] = [
            .salim: Term("Sound", "سَالِم"),
            .mahmuz: Term("Hamzated", "مَهْمُوز"),
            .mudaaf: Term("Doubled", "مُضَاعَف"),
            .mithal: Term("Assimilated", "مِثَال"),
            .ajwaf: Term("Hollow", "أَجْوَف"),
            .naqis: Term("Defective", "نَاقِص"),
            .lafif: Term("Lafīf", "لَفِيف"),
        ]
        #expect(VerbTypeGroup.allCases.count == expected.count)
        for group in VerbTypeGroup.allCases {
            #expect(group.term == expected[group], "\(group)")
        }
    }

    @Test func pronouns() {
        let expected: [PronounSlot: Term] = [
            .p3ms: Term("he", "هُوَ"), .p3md: Term("they two (m)", "هُمَا"), .p3mp: Term("they (m, 3+)", "هُمْ"),
            .p3fs: Term("she", "هِيَ"), .p3fd: Term("they two (f)", "هُمَا"), .p3fp: Term("they (f, 3+)", "هُنَّ"),
            .p2ms: Term("you (m)", "أَنْتَ"), .p2md: Term("you two (m)", "أَنْتُمَا"), .p2mp: Term("you (m, 3+)", "أَنْتُمْ"),
            .p2fs: Term("you (f)", "أَنْتِ"), .p2fd: Term("you two (f)", "أَنْتُمَا"), .p2fp: Term("you (f, 3+)", "أَنْتُنَّ"),
            .p1s: Term("I", "أَنَا"), .p1p: Term("we", "نَحْنُ"),
        ]
        #expect(PronounSlot.allCases.count == expected.count)
        for slot in PronounSlot.allCases {
            #expect(slot.term == expected[slot], "\(slot)")
        }
    }

    @Test func formChips() {
        let expected: [VerbForm: Term] = [
            .i: Term("I", "مُجَرَّد"), .ii: Term("II", "فَعَّلَ"), .iii: Term("III", "فَاعَلَ"),
            .iv: Term("IV", "أَفْعَلَ"), .v: Term("V", "تَفَعَّلَ"), .vi: Term("VI", "تَفَاعَلَ"),
            .vii: Term("VII", "اِنْفَعَلَ"), .viii: Term("VIII", "اِفْتَعَلَ"), .ix: Term("IX", "اِفْعَلَّ"),
            .x: Term("X", "اِسْتَفْعَلَ"),
        ]
        #expect(VerbForm.allCases.count == expected.count)
        for form in VerbForm.allCases {
            #expect(form.term == expected[form], "\(form)")
        }
    }

    /// A form chip's numeral is the form's own id, and II to X name the pattern the
    /// engine builds on ف ع ل. Form I has none without a bāb, so مُجَرَّد is the glossary's.
    @Test func formChipsAgreeWithTheEngine() throws {
        let service = try ConjugationService.load()
        for form in VerbForm.allCases {
            #expect(form.term.english == form.rawValue, "\(form)")
            if form == .i {
                #expect(service.waznName(form: form, bab: nil) == nil)
            } else {
                #expect(service.waznName(form: form, bab: nil) == form.term.arabic, "\(form)")
            }
        }
    }

    /// The design's pills read Form I and Form X (PromptCard); the which-form
    /// options give Form N beside the Arabic name (questions.md).
    @Test func formNames() {
        let expected: [VerbForm: String] = [
            .i: "Form I", .ii: "Form II", .iii: "Form III", .iv: "Form IV", .v: "Form V",
            .vi: "Form VI", .vii: "Form VII", .viii: "Form VIII", .ix: "Form IX", .x: "Form X",
        ]
        #expect(VerbForm.allCases.count == expected.count)
        for form in VerbForm.allCases {
            #expect(form.name == expected[form], "\(form)")
            #expect(form.fullName.english.hasPrefix("\(form.name) ("), "\(form)")
        }
    }

    @Test func formFullNames() {
        let expected: [VerbForm: Term] = [
            .i: Term("Form I (mujarrad)", "الثلاثي المجرد"),
            .ii: Term("Form II (tafʿīl)", "بَابُ التَّفْعِيل"),
            .iii: Term("Form III (mufāʿala)", "بَابُ المُفَاعَلَة"),
            .iv: Term("Form IV (ifʿāl)", "بَابُ الإِفْعَال"),
            .v: Term("Form V (tafaʿʿul)", "بَابُ التَّفَعُّل"),
            .vi: Term("Form VI (tafāʿul)", "بَابُ التَّفَاعُل"),
            .vii: Term("Form VII (infiʿāl)", "بَابُ الانْفِعَال"),
            .viii: Term("Form VIII (iftiʿāl)", "بَابُ الافْتِعَال"),
            .ix: Term("Form IX (ifʿilāl)", "بَابُ الافْعِلَال"),
            .x: Term("Form X (istifʿāl)", "بَابُ الاسْتِفْعَال"),
        ]
        #expect(VerbForm.allCases.count == expected.count)
        for form in VerbForm.allCases {
            #expect(form.fullName == expected[form], "\(form)")
            #expect(form.fullName.english.hasPrefix("Form \(form.rawValue) ("), "\(form)")
        }
    }

    @Test func derivedNouns() {
        #expect(DerivedNounType.ismFail.term == Term("ism fāʿil", "اسْم فَاعِل"))
        #expect(DerivedNounType.ismMaful.term == Term("ism mafʿūl", "اسْم مَفْعُول"))
        #expect(DerivedNounType.masdar.term == Term("maṣdar", "مَصْدَر"))
        #expect(DerivedNounType.ismFail.translation == "doer noun")
        #expect(DerivedNounType.ismMaful.translation == "receiver noun")
        #expect(DerivedNounType.masdar.translation == "verbal noun")
    }

    @Test func babs() {
        let expected: [Bab: Term] = [
            .au: Term("fatḥa / ḍamma", "نَصَرَ يَنْصُرُ"), .ai: Term("fatḥa / kasra", "ضَرَبَ يَضْرِبُ"),
            .aa: Term("fatḥa / fatḥa", "فَتَحَ يَفْتَحُ"), .ia: Term("kasra / fatḥa", "سَمِعَ يَسْمَعُ"),
            .uu: Term("ḍamma / ḍamma", "كَرُمَ يَكْرُمُ"), .ii: Term("kasra / kasra", "حَسِبَ يَحْسِبُ"),
        ]
        #expect(Bab.allCases.count == expected.count)
        for bab in Bab.allCases {
            #expect(bab.term == expected[bab], "\(bab)")
        }
    }

    /// The English names the two vowels the bāb declares, so the typed-out label
    /// can't drift from them (smoke.mjs checks the same).
    @Test func babNamesItsOwnVowels() {
        func name(_ haraka: Haraka) -> String {
            switch haraka {
            case .fatha: return "fatḥa"
            case .damma: return "ḍamma"
            case .kasra: return "kasra"
            }
        }
        for bab in Bab.allCases {
            #expect(bab.term.english == "\(name(bab.madiVowel)) / \(name(bab.mudariVowel))", "\(bab)")
        }
    }

    /// Each bāb's verb is a root in the lexicon with that bāb, and its Arabic is
    /// the engine's citation of it.
    @Test func babVerbsAreTheLexiconsOwn() throws {
        let lexicon = try LexiconService.load()
        let service = try ConjugationService.load()
        let rootKeys: [Bab: String] = [.au: "نصر", .ai: "ضرب", .aa: "فتح", .ia: "سمع", .uu: "كرم", .ii: "حسب"]
        for bab in Bab.allCases {
            let rootKey = try #require(rootKeys[bab], "\(bab)")
            let root = try #require(lexicon.root(forKey: rootKey), "\(bab)")
            #expect(root.bab(for: .i) == bab, "\(bab)")
            #expect(service.citation(root, form: .i) == bab.term.arabic, "\(bab)")
        }
    }

    /// The Arabic repeats (هُمَا is both duals of the third person), so only the
    /// English has to tell fourteen pronouns apart.
    @Test func pronounsAreToldApartByTheirEnglish() {
        #expect(Set(PronounSlot.allCases.map(\.term.english)).count == 14)
        #expect(Set(PronounSlot.allCases.map(\.term.arabic)).count == 12)
    }

    /// Two ideas with one name would be one chip twice.
    @Test func noTwoTermsOfASetShareAName() {
        func distinct(_ terms: [Term]) -> Bool {
            Set(terms.map(\.english)).count == terms.count && Set(terms.map(\.arabic)).count == terms.count
        }
        #expect(distinct(Tense.allCases.map(\.term)))
        #expect(distinct(Voice.allCases.map(\.term)))
        #expect(distinct(Mood.allCases.map(\.term)))
        #expect(distinct(VerbTypeGroup.allCases.map(\.term)))
        #expect(distinct(VerbForm.allCases.map(\.term)))
        #expect(distinct(VerbForm.allCases.map(\.fullName)))
        #expect(Set(VerbForm.allCases.map(\.name)).count == VerbForm.allCases.count)
        #expect(distinct(DerivedNounType.allCases.map(\.term)))
        #expect(Set(Tense.allCases.map(\.translation)).count == Tense.allCases.count)
        #expect(Set(DerivedNounType.allCases.map(\.translation)).count == DerivedNounType.allCases.count)
    }

    /// The Arabic half is the bare word. "فِعْل" in front of it belongs to a sentence, not the name.
    @Test func arabicHalvesAreOneWord() {
        let all = Tense.allCases.map(\.term) + Voice.allCases.map(\.term)
            + Mood.allCases.map(\.term) + VerbTypeGroup.allCases.map(\.term)
        #expect(all.allSatisfy { !$0.arabic.contains(" ") })
    }
}
