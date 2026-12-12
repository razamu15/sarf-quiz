// The Full table's note, word for word.

import SarfCore
import Testing
@testable import Awzan

struct QuizCopyFullTableNoteTests {
    @Test func theSentences() {
        #expect(QuizCopy.fullTableNote(.mabniPresent(slot: .p2fp, word: "تُحَلَّيْنَ"))
                == "أَنْتُنَّ is mabnī: تُحَلَّيْنَ is the same word in marfūʿ, manṣūb and majzūm.")
        #expect(QuizCopy.fullTableNote(.mabniPresent(slot: .p3fp, word: "يَنْصُرْنَ"))
                == "هُنَّ is mabnī: يَنْصُرْنَ is the same word in marfūʿ, manṣūb and majzūm.")
        #expect(QuizCopy.fullTableNote(.sameWordInOtherMoods(slots: [.p2fs], word: "تُسَامِي", moods: [.nasb, .jazm]))
                == "أَنْتِ is تُسَامِي too, in manṣūb and majzūm.")
        #expect(QuizCopy.fullTableNote(.sameWordInOtherMoods(slots: [.p3fs, .p2ms], word: "تُسَامِي", moods: [.raf]))
                == "هِيَ and أَنْتَ are تُسَامِي too, in marfūʿ.")
    }
}
