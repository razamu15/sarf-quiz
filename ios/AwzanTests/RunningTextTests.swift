// Where RunningText finds the Arabic in an English sentence, and that each run it finds is isolated, in the Arabic ink and size.

import SwiftUI
import Testing
@testable import Awzan

struct RunningTextTests {
    private func runs(_ text: String) -> [RunningTextRun] {
        RunningText.runs(of: text)
    }

    private func arabic(_ text: String) -> RunningTextRun { RunningTextRun(text: text, isArabic: true) }
    private func english(_ text: String) -> RunningTextRun { RunningTextRun(text: text, isArabic: false) }

    @Test func englishAloneIsOnePlainRun() {
        #expect(runs("It diverges at letter 4.") == [english("It diverges at letter 4.")])
    }

    @Test func nothingIsNoRuns() {
        #expect(runs("") == [])
    }

    /// The sheet's explanation of تَنْصُرُ starts with the word, so it starts with a run.
    @Test func aSentenceThatStartsWithArabicStartsWithItsRun() {
        #expect(runs("تَنْصُرُ is فِعْل مُضَارِع, Form I") == [
            arabic("تَنْصُرُ"), english(" is "), arabic("فِعْل مُضَارِع"), english(", Form I"),
        ])
    }

    /// فِعْل مُضَارِع مَعْلُوم مَرْفُوع is one phrase, so it is one run.
    @Test func arabicWordsWithSpacesBetweenThemAreOneRun() {
        #expect(runs("is فِعْل مُضَارِع مَعْلُوم مَرْفُوع.") == [
            english("is "), arabic("فِعْل مُضَارِع مَعْلُوم مَرْفُوع"), english("."),
        ])
    }

    /// A dash between two Arabic phrases is not Arabic, so the two stay apart and keep
    /// their order: يُكْتَبُوا, then فِعْل مُضَارِع.
    @Test func aDashBetweenArabicPhrasesKeepsThemApart() {
        #expect(runs("يُكْتَبُوا — فِعْل مُضَارِع") == [
            arabic("يُكْتَبُوا"), english(" — "), arabic("فِعْل مُضَارِع"),
        ])
    }

    /// The Arabic comma is Arabic, so هِيَ، أَنْتَ is one run.
    @Test func theArabicCommaStaysInsideTheRun() {
        #expect(runs("serves هِيَ، أَنْتَ alike") == [english("serves "), arabic("هِيَ، أَنْتَ"), english(" alike")])
    }

    /// The spaces before and after a run belong to the English around it.
    @Test func theSpacesAroundARunStayWithTheEnglish() {
        #expect(runs("both هِيَ and أَنْتَ") == [english("both "), arabic("هِيَ"), english(" and "), arabic("أَنْتَ")])
    }

    /// A shadda and a ḥaraka are Arabic too: لِّ stays whole, and so does the tatweel in تـ.
    @Test func marksAndTheTatweelAreArabic() {
        #expect(runs("The تـ prefix of يُعَلِّمُ") == [
            english("The "), arabic("تـ"), english(" prefix of "), arabic("يُعَلِّمُ"),
        ])
    }

    @Test func arabicAloneIsOneRun() {
        #expect(runs("نَصَرَ يَنْصُرُ") == [arabic("نَصَرَ يَنْصُرُ")])
    }

    @Test func theRunsPutTheTextBackTogether() {
        let text = "تَنْصُرُ is فِعْل مُضَارِع مَعْلُوم مَرْفُوع, Form I, from نَصَرَ يَنْصُرُ — and it serves هِيَ and أَنْتَ alike."
        #expect(runs(text).map(\.text).joined() == text)
    }

    // MARK: The text as drawn

    @MainActor private func drawn(_ text: String) -> AttributedString {
        RunningText(text, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.sign).attributed
    }

    /// Each Arabic run is wrapped in FSI … PDI, so يُكْتَبُوا and فِعْل مُضَارِع keep their
    /// order with English between them; the English is left as written.
    @MainActor @Test func eachArabicRunIsIsolated() {
        #expect(String(drawn("both هِيَ and أَنْتَ alike").characters)
            == "both \u{2068}هِيَ\u{2069} and \u{2068}أَنْتَ\u{2069} alike")
        #expect(String(drawn("يُكْتَبُوا — فِعْل مُضَارِع").characters)
            == "\u{2068}يُكْتَبُوا\u{2069} — \u{2068}فِعْل مُضَارِع\u{2069}")
    }

    /// The Arabic takes `arabicInk`; the English, and the isolate marks around the
    /// Arabic, take the colour around it.
    @MainActor @Test func onlyTheArabicTakesTheArabicInk() {
        let text = drawn("The تـ prefix")
        let pieces = text.runs.map { String(text[$0.range].characters) }
        #expect(pieces == ["The \u{2068}", "تـ", "\u{2069} prefix"])
        #expect(text.runs.map { $0[AttributeScopes.SwiftUIAttributes.ForegroundColorAttribute.self] }
            == [nil, Midad.sign, nil])
    }

    /// The isolate marks stay out of the Arabic face, which measures them wider than it
    /// draws them: a last line that only just fits would be cut short with "…".
    @MainActor @Test func theIsolateMarksAreNotInTheArabicFace() {
        let text = drawn("from خَافَ يَخَافُ. It follows فَتَحَ يَفْتَحُ — fatḥa / fatḥa.")
        for run in text.runs where run[AttributeScopes.SwiftUIAttributes.FontAttribute.self] != nil {
            let piece = String(text[run.range].characters)
            #expect(!piece.contains("\u{2068}") && !piece.contains("\u{2069}"), "\(piece) carries an isolate mark")
        }
    }

    /// The Arabic takes the Arabic style's size, not the English one's: the same sentence
    /// stands taller with its Arabic at `arabicDisplay` than at `arabicLabel`.
    @MainActor @Test func theArabicTakesTheArabicStylesSize() throws {
        func height(_ arabicStyle: TypeStyle) throws -> CGFloat {
            try RenderedView(
                RunningText("from نَصَرَ", style: .caption, arabicStyle: arabicStyle, arabicInk: Midad.ink)
                    .frame(width: 340)
            ).size.height
        }
        #expect(try height(.arabicDisplay) > height(.arabicLabel) + 10)
    }
}
