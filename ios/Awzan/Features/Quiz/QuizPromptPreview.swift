// The frame the Quiz prompt previews draw in, and the words they are about. Not part of the real app.

#if DEBUG
import SarfCore
import SarfQuiz
import SwiftUI

/// A prompt view at both sizes, full above compact, on the ground at a phone's width.
///
///     QuizPromptPreview { QuizWordPrompt(text: "تَنْصُرُ", gloss: "to help", size: $0) }
///
/// Used by: the previews of QuizPromptSection and the five prompt views.
struct QuizPromptPreview: View {
    // CHOICE: the frame keeps its card as AnyView, so it is one plain type that can also
    // hand out the previews' word specs.
    private let card: (PromptCardSize) -> AnyView

    init<Card: View>(@ViewBuilder _ card: @escaping (PromptCardSize) -> Card) {
        self.card = { AnyView(card($0)) }
    }

    var body: some View {
        VStack(spacing: Midad.space4) {
            ForEach(PromptCardSize.allCases, id: \.self) { size in
                card(size)
            }
        }
        .frame(width: 360)
        .padding(Midad.space4)
        .background(Midad.ground)
    }

    // FUTURE FIX, one test word-spec maker: QuizPromptWords and HistoryContainer make
    // the same word spec for the tests. This copy stays apart from theirs because a
    // preview has no test to fail, so it stops instead.

    /// A word of a root in the bundled lexicon. A root that isn't there stops the preview.
    ///
    ///     QuizPromptPreview.wordSpec("ظهر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3ms))
    ///
    /// Used by: the previews of QuizPromptSection, QuizSpecPrompt, QuizMeaningPrompt and
    /// QuizDerivedRequestPrompt.
    static func wordSpec(_ rootKey: String, _ form: VerbForm, _ position: WordPosition) -> WordSpec {
        do {
            guard let root = try LexiconService.load().root(forKey: rootKey) else {
                fatalError("preview word: no root \(rootKey) in the lexicon")
            }
            return WordSpec(root: root, form: form, position: position)
        } catch {
            fatalError("preview word: \(error)")
        }
    }
}
#endif
