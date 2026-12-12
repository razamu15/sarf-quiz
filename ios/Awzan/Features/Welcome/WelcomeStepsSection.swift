// The welcome screen's three numbered steps, each with its piece of the example.

import SwiftUI

/// How a question goes, in three numbered steps: the word, its facts as pills, and a
/// wrong pick beside the right one, as the Explain card sets them, with the tip's rule. With no
/// word, the first step shows its heading alone and the columns their labels alone.
///
///     ① Read an Arabic verb     يَكْتُبُونَ
///     ② Break it down           Pick its tense, iʿrāb and pronoun.
///                               (present) (marfūʿ) (they (m, 3+))
///     ③ Learn from every mistake   Compare words side by side to see exactly what’s wrong.
///                               [You picked manṣūb يَكْتُبُوا] [It is marfūʿ يَكْتُبُونَ]
///                               💡 The nūn at the end means marfūʿ. Manṣūb and majzūm both drop it. …
///
/// Used by: the welcome screen.
struct WelcomeStepsSection: View {
    let example: WelcomeExample

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space5) {
            step(1, WelcomeWording.readAVerb, line: nil) {
                if let word = example.word {
                    Text(word.bidiIsolated)
                        .typeStyle(.arabicDisplay)
                        .foregroundStyle(Midad.ink)
                }
            }
            step(2, WelcomeWording.breakItDown, line: WelcomeWording.breakItDownLine) {
                FlowLayout(spacing: Midad.space2) {
                    ForEach(example.factLabels, id: \.self) { Pill($0) }
                }
            }
            step(3, WelcomeWording.learnFromEveryMistake, line: WelcomeWording.learnFromEveryMistakeLine) {
                WhySideBySide(pickedHead: QuizCopy.whyYouPicked, picked: [example.pickedLabel],
                              rightHead: QuizCopy.whyItIs, right: [example.rightLabel], words: example.words)
                if let tip = example.tip { TipBox(tip: tip) }
            }
        }
    }

    /// One step: its number in a circle, its heading, the muted line under it if it has
    /// one, and its example.
    private func step<Example: View>(_ number: Int, _ heading: String, line: String?,
                                     @ViewBuilder example: () -> Example) -> some View {
        HStack(alignment: .top, spacing: Midad.space3) {
            StepNumber(number: number)
            VStack(alignment: .leading, spacing: Midad.space2) {
                Text(heading)
                    .typeStyle(.headline)
                    .foregroundStyle(Midad.ink)
                    .accessibilityLabel("\(WelcomeWording.stepNumber(number)). \(heading)")
                if let line {
                    Text(line)
                        .typeStyle(.body)
                        .foregroundStyle(Midad.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                example()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    /// A step's number in a tinted circle that grows with the text.
    ///
    /// Used by: step(_:_:line:example:).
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

    /// The tip in a tinted box with its light bulb, drawn as the answer sheet's tips are.
    ///
    /// Used by: body, for the third step, under the side-by-side.
    private struct TipBox: View {
        let tip: TipLine

        @ScaledMetric(relativeTo: .body) private var lightbulbSize: CGFloat = 15

        var body: some View {
            HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                Image(systemName: "lightbulb")
                    .font(.system(size: lightbulbSize))
                    .foregroundStyle(Midad.inkMuted)
                    .accessibilityHidden(true)
                TipLineText(tip)
            }
            .padding(.vertical, Midad.space2)
            .padding(.horizontal, Midad.space3)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Midad.fill, in: RoundedRectangle(cornerRadius: Midad.radiusSm, style: .continuous))
        }
    }
}
