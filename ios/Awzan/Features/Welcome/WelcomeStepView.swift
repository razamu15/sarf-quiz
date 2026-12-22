// One of the welcome screen's numbered steps, with its piece of the example.

import SwiftUI

/// One step of a question, drawn with its number, heading, the line under it and its
/// piece of the example: the word, its facts as pills, or a wrong pick beside the right
/// one as the Explain card sets them. With no word, the first step shows its heading
/// alone and the columns their labels alone.
///
///     ① Read an Arabic verb     كَتَبُوا
///     ② Break it down           Pick its tense, gender, person and number.
///                               (past) (masculine) (3rd) (plural)
///     ③ Learn from every mistake   Compare side by side to see what’s wrong.
///                               [You picked feminine كَتَبْنَ] [It is masculine كَتَبُوا]
///
/// Used by: the welcome screen, each in its place, rising in during its intro.
struct WelcomeStepView: View {
    let step: WelcomeStep
    let example: WelcomeExample

    var body: some View {
        HStack(alignment: .top, spacing: Midad.space3) {
            StepNumber(number: step.number)
            VStack(alignment: .leading, spacing: Midad.space2) {
                Text(step.heading)
                    .typeStyle(.headline)
                    .foregroundStyle(Midad.ink)
                    .accessibilityLabel("\(WelcomeWording.stepNumber(step.number)). \(step.heading)")
                if let line = step.line {
                    Text(line)
                        .typeStyle(.body)
                        .foregroundStyle(Midad.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                stepExample
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    /// The step's piece of the example.
    @ViewBuilder private var stepExample: some View {
        switch step {
        case .readAVerb:
            if let word = example.word {
                Text(word.bidiIsolated)
                    .typeStyle(.arabicDisplay)
                    .foregroundStyle(Midad.ink)
            }
        case .breakItDown:
            FlowLayout(spacing: Midad.space2) {
                ForEach(example.factLabels, id: \.self) { Pill($0) }
            }
        case .learnFromEveryMistake:
            WhySideBySide(pickedHead: QuizCopy.whyYouPicked, picked: [example.pickedLabel],
                          rightHead: QuizCopy.whyItIs, right: [example.rightLabel], words: example.words)
        }
    }

    /// A step's number in a tinted circle that grows with the text.
    ///
    /// Used by: WelcomeStepView's body.
    private struct StepNumber: View {
        let number: Int

        // CHOICE: the design's 28pt circle, grown with the headline beside it.
        @ScaledMetric(relativeTo: .headline) private var diameter: CGFloat = 28

        var body: some View {
            Text("\(number)")
                .typeStyle(.label)
                .foregroundStyle(Midad.selectLine)
                .frame(width: diameter, height: diameter)
                .background(Midad.selectSoft, in: Circle())
                .accessibilityHidden(true)
        }
    }
}
