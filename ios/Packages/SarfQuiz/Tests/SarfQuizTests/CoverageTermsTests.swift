// The names of the tables, the families of verbs and the levels, typed out.

import Testing
@testable import SarfQuiz

@Suite("Coverage terms")
struct CoverageTermsTests {
    @Test func tables() {
        #expect(CoveredTable.allCases.map(\.term) == [
            Term("The past", "مَاضٍ"), Term("The present", "مُضَارِع"),
            Term("Manṣūb and majzūm", "مَنْصُوب وَمَجْزُوم"), Term("The command", "أَمْر"),
            Term("The past passive", "مَاضٍ مَجْهُول"), Term("The present passive", "مُضَارِع مَجْهُول"),
            Term("Derived nouns", "المُشْتَقَّات"),
        ])
        #expect(CoveredTable.allCases.map(\.latinName)
                == ["māḍī", "muḍāriʿ", nil, "amr", "māḍī majhūl", "muḍāriʿ majhūl", "mushtaqqāt"])
    }

    /// A family of one group is named as the group is.
    @Test func families() {
        #expect(VerbTypeFamily.weak.term == Term("Weak", "مُعْتَلّ"))
        for family in VerbTypeFamily.allCases where family.groups.count == 1 {
            #expect(family.term == family.groups[0].term)
        }
    }

    @Test func levels() {
        #expect(StudentLevel.allCases.map(\.term)
                == [Term("Beginner", "مُبْتَدِئ"), Term("Intermediate", "مُتَوَسِّط"), Term("Advanced", "مُتَقَدِّم")])
    }
}
