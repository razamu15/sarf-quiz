// The Gender, Person and Number rows asked of one word: the pool's values in case order, each reading's right.

import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = SplitDoerSamples

@Suite("Gender, Person and Number for one word")
struct SplitDoerRowTests {
    /// تَنْصُرُ is she and you (m): both genders, the 2nd and 3rd persons, the singular.
    @Test func taNsuruTakesBothReadings() throws {
        let pool = try Samples.pool(Samples.firstOpen)
        let taNsuru = try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        #expect(taNsuru.word == "تَنْصُرُ")

        let gender = try Samples.row(.gender, for: taNsuru, in: pool)
        #expect(gender.selectionRule == .many)
        #expect(gender.options.map(\.key) == [.grammaticalGender(.masculine), .grammaticalGender(.feminine)])
        #expect(gender.correctKeys == [.grammaticalGender(.masculine), .grammaticalGender(.feminine)])

        let person = try Samples.row(.person, for: taNsuru, in: pool)
        #expect(person.selectionRule == .many)
        #expect(person.options.map(\.key)
            == [.grammaticalPerson(.first), .grammaticalPerson(.second), .grammaticalPerson(.third)])
        #expect(person.correctKeys == [.grammaticalPerson(.second), .grammaticalPerson(.third)])

        let number = try Samples.row(.number, for: taNsuru, in: pool)
        #expect(number.selectionRule == .many)
        #expect(number.options.map(\.key)
            == [.grammaticalNumber(.singular), .grammaticalNumber(.dual), .grammaticalNumber(.plural)])
        #expect(number.correctKeys == [.grammaticalNumber(.singular)])
    }

    /// Drawn as you (m) instead, the same spelling gives the same rows.
    @Test func eitherCellOfTaNsuruGivesTheSameRows() throws {
        let pool = try Samples.pool(Samples.firstOpen)
        let asShe = try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        let asYou = try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p2ms)
        for axis in [ParseAxis.gender, .person, .number] {
            #expect(try Samples.row(axis, for: asShe, in: pool) == Samples.row(axis, for: asYou, in: pool), "\(axis)")
        }
    }

    /// أَنْصُرُ is first person: a man and a woman say it alike, so both genders are right.
    @Test func aFirstPersonWordTakesBothGenders() throws {
        let pool = try Samples.pool(Samples.firstOpen)
        let ansuru = try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p1s)
        #expect(ansuru.word == "أَنْصُرُ")
        #expect(try Samples.row(.gender, for: ansuru, in: pool).correctKeys
            == [.grammaticalGender(.masculine), .grammaticalGender(.feminine)])
        #expect(try Samples.row(.person, for: ansuru, in: pool).correctKeys == [.grammaticalPerson(.first)])
        #expect(try Samples.row(.number, for: ansuru, in: pool).correctKeys == [.grammaticalNumber(.singular)])
    }

    /// نَنْصُرُ is plural, and both genders.
    @Test func weTakesThePluralAndBothGenders() throws {
        let pool = try Samples.pool(Samples.firstOpen)
        let nansuru = try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p1p)
        #expect(nansuru.word == "نَنْصُرُ")
        #expect(try Samples.row(.number, for: nansuru, in: pool).correctKeys
            == [.grammaticalNumber(.plural)])
        #expect(try Samples.row(.gender, for: nansuru, in: pool).correctKeys
            == [.grammaticalGender(.masculine), .grammaticalGender(.feminine)])
        #expect(try Samples.row(.person, for: nansuru, in: pool).correctKeys == [.grammaticalPerson(.first)])
    }

    /// يَنْصُرَانِ is they two (m) alone.
    @Test func aDualOfOneReading() throws {
        let pool = try Samples.pool(Samples.firstOpen)
        let yansurani = try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p3md)
        #expect(yansurani.word == "يَنْصُرَانِ")
        #expect(try Samples.row(.gender, for: yansurani, in: pool).correctKeys == [.grammaticalGender(.masculine)])
        #expect(try Samples.row(.person, for: yansurani, in: pool).correctKeys == [.grammaticalPerson(.third)])
        #expect(try Samples.row(.number, for: yansurani, in: pool).correctKeys == [.grammaticalNumber(.dual)])
    }

    /// تَنْصُرَانِ is they two (f), you two (m) and you two (f).
    @Test func aDualOfThreeReadings() throws {
        let pool = try Samples.pool(Samples.firstOpen)
        let tansurani = try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p3fd)
        #expect(tansurani.word == "تَنْصُرَانِ")
        #expect(try Samples.row(.gender, for: tansurani, in: pool).correctKeys
            == [.grammaticalGender(.masculine), .grammaticalGender(.feminine)])
        #expect(try Samples.row(.person, for: tansurani, in: pool).correctKeys
            == [.grammaticalPerson(.second), .grammaticalPerson(.third)])
        #expect(try Samples.row(.number, for: tansurani, in: pool).correctKeys == [.grammaticalNumber(.dual)])
    }

    /// تَكَاتَبُوا is past هُمْ and command أَنْتُمْ: another tense's reading counts too.
    @Test func aWordOfTwoTensesTakesBothReadings() throws {
        let pool = try Samples.pool(Samples.pastAndCommandVI)
        let takatabu = try Samples.drawn("كتب", .vi, .madi, .malum, nil, .p3mp)
        #expect(takatabu.word == "تَكَاتَبُوا")
        #expect(try Samples.row(.gender, for: takatabu, in: pool).correctKeys == [.grammaticalGender(.masculine)])
        #expect(try Samples.row(.person, for: takatabu, in: pool).correctKeys
            == [.grammaticalPerson(.second), .grammaticalPerson(.third)])
        #expect(try Samples.row(.number, for: takatabu, in: pool).correctKeys == [.grammaticalNumber(.plural)])
    }

    /// تَرْمِينَ is you (f) and you (f, 3+): one spelling, two numbers.
    @Test func aWordOfTwoNumbers() throws {
        let pool = try Samples.pool(Samples.defectivePresent)
        let tarmina = try Samples.drawn("رمي", .i, .mudari, .malum, .raf, .p2fs)
        let plural = try Samples.drawn("رمي", .i, .mudari, .malum, .raf, .p2fp)
        #expect(tarmina.word == "تَرْمِينَ")
        #expect(plural.word == tarmina.word)
        #expect(try Samples.row(.number, for: tarmina, in: pool).correctKeys
            == [.grammaticalNumber(.singular), .grammaticalNumber(.plural)])
        #expect(try Samples.row(.gender, for: tarmina, in: pool).correctKeys == [.grammaticalGender(.feminine)])
        #expect(try Samples.row(.person, for: tarmina, in: pool).correctKeys == [.grammaticalPerson(.second)])
    }

    /// The command has only the second person, so that is all the Person row offers.
    @Test func eachRowOffersOnlyThePoolsValues() throws {
        let pool = try Samples.pool(Samples.commandOnly)
        let unsur = try Samples.drawn("نصر", .i, .amr, .malum, nil, .p2ms)
        #expect(try Samples.row(.person, for: unsur, in: pool).options.map(\.key) == [.grammaticalPerson(.second)])
        #expect(try Samples.row(.gender, for: unsur, in: pool).options.count == 2)
        #expect(try Samples.row(.number, for: unsur, in: pool).options.count == 3)
    }

    /// The three rows take nothing from the random source: their chips are in case order.
    @Test func theThreeRowsDrawNoRandomNumbers() throws {
        let pool = try Samples.pool(Samples.firstOpen)
        let taNsuru = try Samples.drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        for rule in ParseAxisRule.allSplittingTheDoer where [.gender, .person, .number].contains(rule.axis) {
            var random = SeededRandomSource(seed: 3)
            _ = rule.row(for: taNsuru, in: pool, using: &random)
            var untouched = SeededRandomSource(seed: 3)
            #expect(random.next() == untouched.next(), "\(rule.axis)")
        }
    }
}
