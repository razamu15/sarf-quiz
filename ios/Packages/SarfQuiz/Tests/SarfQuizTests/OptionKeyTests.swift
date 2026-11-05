// How an option key is saved: one field named after its case, for each of the seven.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private func json(_ value: some Encodable) throws -> String { try SavedJSON.encode(value) }

private func key(from saved: String) throws -> OptionKey {
    try SavedJSON.decode(OptionKey.self, from: saved)
}

@Suite("Saved option keys")
struct OptionKeyStorageTests {
    @Test func eachKindOfKeyIsSavedLikeThis() throws {
        #expect(try json(OptionKey.form(.viii)) == #"{"form":"VIII"}"#)
        #expect(try json(OptionKey.tense(.mudari)) == #"{"tense":"mudari"}"#)
        #expect(try json(OptionKey.irabState(.mabni)) == #"{"irabState":"mabni"}"#)
        #expect(try json(OptionKey.voice(.majhul)) == #"{"voice":"majhul"}"#)
        #expect(try json(OptionKey.pronounSlot(.p2fs)) == #"{"pronounSlot":"2fs"}"#)
        #expect(try json(OptionKey.derivedNounType(.ismMaful)) == #"{"derivedNounType":"ismMaful"}"#)
        #expect(try json(OptionKey.word("مُسْتَخْرَج")) == #"{"word":"مُسْتَخْرَج"}"#)
    }

    /// Every value of every kind comes back as itself, and as no other kind.
    @Test func everyKeyReadsBackEqual() throws {
        var keys: [OptionKey] = []
        keys += VerbForm.allCases.map { .form($0) }
        keys += Tense.allCases.map { .tense($0) }
        keys += IrabState.allCases.map { .irabState($0) }
        keys += Voice.allCases.map { .voice($0) }
        keys += PronounSlot.allCases.map { .pronounSlot($0) }
        keys += DerivedNounType.allCases.map { .derivedNounType($0) }
        keys += ["نَصَرَ", "تُنْصَرَ", "مُسْتَخْرَج"].map { .word($0) }
        for original in keys {
            #expect(try key(from: try json(original)) == original)
        }
        #expect(Set(keys).count == keys.count)
    }

    /// A key names exactly one thing: no field, an unknown field, two fields, or
    /// a known field beside an unknown one can't be read.
    @Test func aKeyThatIsNotOneKnownFieldIsRefused() {
        for saved in [#"{}"#, #"{"bab":"au"}"#, #"{"tense":"madi","voice":"malum"}"#, #"{"tense":"madi","bab":"au"}"#] {
            #expect(throws: DecodingError.self) { try key(from: saved) }
        }
    }

    /// A word key is one bare word. Empty, padded or with its particle joined, it
    /// is refused rather than trimmed.
    @Test func aWordKeyThatIsNotOneBareWordIsRefused() {
        for saved in [#"{"word":""}"#, #"{"word":" نَصَرَ"}"#, #"{"word":"نَصَرَ\n"}"#, #"{"word":"لَنْ تُنْصَرَ"}"#] {
            #expect(throws: DecodingError.self) { try key(from: saved) }
        }
    }

    /// The value must be one of its kind's: a tense chip can't hold a voice.
    @Test func aValueOfTheWrongKindIsRefused() {
        for saved in [#"{"tense":"malum"}"#, #"{"irabState":"mood"}"#, #"{"form":"XI"}"#, #"{"pronounSlot":"3ms "}"#] {
            #expect(throws: DecodingError.self) { try key(from: saved) }
        }
    }
}
