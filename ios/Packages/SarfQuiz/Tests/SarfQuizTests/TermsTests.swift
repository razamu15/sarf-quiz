// The names the screens label things with. Each is typed out here from the
// design, so a changed word shows.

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
    }

    /// The Arabic half is the bare word. "فِعْل" in front of it belongs to a sentence, not the name.
    @Test func arabicHalvesAreOneWord() {
        let all = Tense.allCases.map(\.term) + Voice.allCases.map(\.term)
            + Mood.allCases.map(\.term) + VerbTypeGroup.allCases.map(\.term)
        #expect(all.allSatisfy { !$0.arabic.contains(" ") })
    }
}
