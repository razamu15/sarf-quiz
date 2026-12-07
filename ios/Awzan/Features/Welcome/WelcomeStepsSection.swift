// The welcome screen's three numbered steps, each with its piece of the example.

import SwiftUI

/// How a question goes, in three numbered steps: the word, its facts as pills, and
/// the tip the quiz gives for it. A step whose example is missing shows its heading alone.
///
///     ① You see a word        يَكْتُبُونَ
///     ② You say what it is    (present) (marfūʿ) (they (m, 3+))
///     ③ You see why           💡 The nūn at the end means marfūʿ. …
///
/// Used by: the welcome screen.
struct WelcomeStepsSection: View {
    let example: WelcomeExample

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space5) {
            step(1, WelcomeWording.seeAWord) {
                if let word = example.word {
                    Text(word.bidiIsolated)
                        .typeStyle(.arabicDisplay)
                        .foregroundStyle(Midad.ink)
                }
            }
            step(2, WelcomeWording.sayWhatItIs) {
                FlowLayout(spacing: Midad.space2) {
                    ForEach(example.factLabels, id: \.self) { Pill($0) }
                }
            }
            step(3, WelcomeWording.seeWhy) {
                TipBox(tip: example.tip)
            }
        }
    }

    /// One step: its number in a circle, its heading, and its example under the heading.
    private func step<Example: View>(_ number: Int, _ heading: String,
                                     @ViewBuilder example: () -> Example) -> some View {
        HStack(alignment: .top, spacing: Midad.space3) {
            StepNumber(number: number)
            VStack(alignment: .leading, spacing: Midad.space2) {
                Text(heading)
                    .typeStyle(.headline)
                    .foregroundStyle(Midad.ink)
                    .accessibilityLabel("\(WelcomeWording.stepNumber(number)). \(heading)")
                example()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    /// A step's number in a tinted circle that grows with the text.
    ///
    /// Used by: step(_:_:example:).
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
    /// Used by: body, for the third step.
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
