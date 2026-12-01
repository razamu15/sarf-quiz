// One sentence saying what a miss gave beside what was right: muted English, each answer it names set apart in ink, an Arabic answer in the Arabic face.

import SwiftUI

// CHOICE: `body`, with `arabicBody` for an Arabic answer, as the sheet's tips are set;
// the design's 13pt sentence has no type style. A term is made semibold with
// `fontWeight` inside the one Text, as SetupBar's kinds are.
/// One sentence of a miss, from its phrases: the sentence's own words
/// muted; an answer named in English in ink and semibold; an Arabic answer in
/// ink, isolated and in the Arabic face, never bold.
///
///     You said **ism fāʿil** — it is **ism mafʿūl**.
///     You said لَنْ يَنْصُرَ — it is لَمْ يَنْصُرْ.
///
/// Used by: ResultsMissCard, for each sentence; the History session's question
/// rows, under a miss's word.
struct SaidSentence: View {
    let phrases: [SaidPhrase]

    var body: some View {
        phrases.reduce(Text(verbatim: "")) { sentence, phrase in
            Text("\(sentence)\(Self.text(of: phrase))")
        }
        .typeStyle(.body)
        .foregroundStyle(Midad.inkMuted)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// One phrase, drawn as its kind is.
    ///
    /// Used by: the body.
    private static func text(of phrase: SaidPhrase) -> Text {
        switch phrase {
        case .plain(let text):
            return Text(verbatim: text)
        case .term(let text):
            return Text(verbatim: text).fontWeight(.semibold).foregroundStyle(Midad.ink)
        case .word(let word):
            // RunningText isolates the word and sets it in the Arabic face.
            return Text(RunningText(word, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink).attributed)
        }
    }
}
