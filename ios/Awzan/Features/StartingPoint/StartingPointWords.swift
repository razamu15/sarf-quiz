// The Arabic the coverage questions show: a word for each level, each table's first words, and each form's pattern.

import SarfCore
import SarfQuiz

/// The example words of the level question and the list, made once by the conjugation
/// service. A word that can't be made is nil and is not drawn.
///
///     word(for: .intermediate)   يُنْصَرُ
///     pattern(of: .i)            فَعَلَ
///     tables.words(for: .past)   كَتَبَ كَتَبَا كَتَبُوا
///
/// Used by: StartingPointModel (holds the one), the level cards, the list's rows;
/// StartingPointWordingTests.
struct StartingPointWords: Equatable {
    /// Each table's first words, and three common verbs.
    let tables: CoverageExamples
    /// نصر in the present passive, he: يُنْصَرُ.
    let presentPassive: String?
    /// The pattern of Form I with كَتَبَ's vowels: فَعَلَ.
    let formOnePattern: String?

    /// Used by: AppModel.makeStartingPointModel(for:); StartingPointWordingTests.
    static func make(tables: CoverageExamples, lexicon: LexiconService,
                     conjugation: ConjugationService) -> StartingPointWords {
        let presentPassiveChart = ChartShape(tense: .mudari, voice: .majhul, mood: .raf)
        let presentPassive = lexicon.root(forKey: "نصر").flatMap { root in
            presentPassiveChart.flatMap {
                conjugation.conjugate(ConjugationSpec(root: root, form: .i, shape: $0), slot: .p3ms)
            }
        }
        // CHOICE: Form I has no one pattern, so it is shown by كَتَبَ's, whose words fill the list.
        let katabaBab = lexicon.root(forKey: "كتب")?.forms[.i]?.bab
        return StartingPointWords(tables: tables, presentPassive: presentPassive,
                                  formOnePattern: conjugation.waznName(form: .i, bab: katabaBab))
    }

    /// The word on a level's card: one the level's student can read.
    ///
    /// Used by: the level question.
    func word(for level: StudentLevel) -> String? {
        switch level {
        case .beginner:     tables.words(for: .past).first
        case .intermediate: presentPassive
        case .advanced:     VerbForm.x.term.arabic
        }
    }

    /// The pattern beside a form: the glossary's, and فَعَلَ for Form I, which the glossary
    /// names مُجَرَّد.
    ///
    /// Used by: the list's Forms section.
    func pattern(of form: VerbForm) -> String? {
        form == .i ? formOnePattern : form.term.arabic
    }
}
