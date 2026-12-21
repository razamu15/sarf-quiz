// The sheet's row counting what is left, and the names on its cards.

import Testing
@testable import Awzan

struct NotCoveredYetWordingTests {
    @Test func theRowCountsTables() {
        #expect(NotCoveredYetWording.more([.table(.command), .table(.passivePast)]) == "2 more tables")
        #expect(NotCoveredYetWording.more([.table(.derivedNouns)]) == "1 more table")
    }

    @Test func theRowCountsKindsAndFormsApart() {
        #expect(NotCoveredYetWording.more([.verbTypeGroup(.ajwaf), .verbTypeGroup(.naqis), .form(.ii)])
            == "2 more kinds of verb and 1 form")
        #expect(NotCoveredYetWording.more([.verbTypeGroup(.naqis), .form(.ii), .form(.iii)])
            == "1 more kind of verb and 2 forms")
        #expect(NotCoveredYetWording.more([.verbTypeGroup(.naqis)]) == "1 more kind of verb")
        #expect(NotCoveredYetWording.more([.form(.x)]) == "1 more form")
        #expect(NotCoveredYetWording.more([.form(.viii), .form(.x)]) == "2 more forms")
    }

    @Test func eachCardsName() {
        #expect(NotCoveredYetWording.name(.table(.present)) == "The present")
        #expect(NotCoveredYetWording.name(.allSoundVerbs) == "All sound verbs")
        #expect(NotCoveredYetWording.name(.verbTypeGroup(.salim)) == "Sound")
        #expect(NotCoveredYetWording.name(.form(.ii)) == "Form II")
    }
}
