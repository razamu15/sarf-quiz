// One answer to a choice question, full width and at least 60pt tall: English leading, Arabic trailing.

import SwiftUI

/// One answer option. English leads and Arabic trails, each in its own slot; an
/// option with no English (where the English would give the answer away) is Arabic
/// alone, on the right. A `many` set draws a tick box before any tap. Once graded
/// the option takes no taps, and its governing particle turns `sign`.
///
///     AnswerOptionButton(english: "she", arabic: "هِيَ", governingParticle: nil,
///                        state: .picked, picking: .many) { … }
///     AnswerOptionButton(english: nil, arabic: "يُعَلِّمَا", governingParticle: "لَمْ",
///                        state: .correct, picking: .one) {}      // ✓  لَمْ in red
///
/// CHOICE: named AnswerOptionButton, not AnswerOption, because SarfQuiz's
/// AnswerOption is the option it draws, and a test that imports both could not
/// say either name.
///
/// FUTURE FIX, Arabic line height: an option is 65pt tall, not the design's
/// 60, because an Arabic style is laid out at the font's own line (57pt at 28pt),
/// not at `arabicTitle`'s 50pt line.
///
/// FUTURE FIX, spelled Arabic for VoiceOver: the spec wants an Arabic answer
/// readable letter by letter; VoiceOver reads it only as a word.
///
/// Used by: the gallery's AnswerBench, and AnswerOptionButtonTests. Built for the
/// quiz's choice questions.
public struct AnswerOptionButton: View {
    private let english: String?
    private let arabic: String
    private let governingParticle: String?
    private let state: AnswerState
    private let picking: AnswerPicking
    private let action: () -> Void

    // CHOICE: the mark is 17pt, sized by eye to the design's 22pt icon box; a
    // chip's is 13pt, as in its smaller box.
    @ScaledMetric(relativeTo: .title3) private var markSize: CGFloat = 17

    /// - Parameters:
    ///   - english: the English half, or nil for an Arabic-only option.
    ///   - arabic: the word, without its particle: `يُعَلِّمَا`.
    ///   - governingParticle: the particle printed before the word, لَمْ or لَنْ, or
    ///     nil where nothing governs it.
    // CHOICE: `governingParticle` has no default, so a caller says nil, and a meaning
    // option can't lose its particle by leaving it out.
    public init(
        english: String?,
        arabic: String,
        governingParticle: String?,
        state: AnswerState,
        picking: AnswerPicking,
        action: @escaping () -> Void
    ) {
        self.english = english
        self.arabic = arabic
        self.governingParticle = governingParticle
        self.state = state
        self.picking = picking
        self.action = action
    }

    public var body: some View {
        Group {
            if state.isGraded {
                // CHOICE: graded, the option is drawn without a button; a disabled
                // button would dim its verdict colours.
                face.accessibilityElement(children: .combine)
            } else {
                Button(action: action) { face }
                    .buttonStyle(.plain)
            }
        }
        .accessibilityAddTraits(picking.accessibilityTraits(in: state))
        .answerCrossFade(state)
    }

    private var face: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        // CHOICE: an Arabic-only option prints the word too, alone, so a missed answer
        // is never marked by its border and tick alone. The design's previews print it
        // only after English, and only on a `many` set.
        let verdict = state.verdictText(followsLabel: english != nil)
        return HStack(spacing: Midad.space3) {
            if picking.showsTickBox(in: state) {
                TickBox(isTicked: TickBox.isTicked(for: state), surface: .option)
            }
            if let mark = state.mark {
                mark.image(size: markSize)
            }
            if english != nil || verdict != nil {
                HStack(alignment: .firstTextBaseline, spacing: Midad.space1) {
                    if let english {
                        // CHOICE: `label` (13/600), the style the token names for an
                        // option's English; the design sets it at 14/500, which no style holds.
                        Text(english.bidiIsolated)
                            .typeStyle(.label)
                            .strikethrough(state.strikesEnglish)
                            .foregroundStyle(state.englishInk(on: .option))
                    }
                    if let verdict, let mark = state.mark {
                        // CHOICE: `caption` (12/500), the nearest style; the design sets the
                        // word at 12/600, which no type style holds.
                        Text(verdict.bidiIsolated)
                            .typeStyle(.caption)
                            .foregroundStyle(mark.color)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            SignText(
                Self.arabicLine(word: arabic, governingParticle: governingParticle),
                marking: Self.signClusters(governingParticle: governingParticle, state: state),
                style: .arabicTitle
            )
            .foregroundStyle(state.arabicInk(on: .option))
            .multilineTextAlignment(.trailing)
            .fixedSize(horizontal: false, vertical: true)
            // Alone, the Arabic takes the row and sits on the right.
            .frame(maxWidth: english == nil && verdict == nil ? .infinity : nil, alignment: .trailing)
            // The Arabic keeps its width; the English wraps first.
            .layoutPriority(1)
        }
        .padding(.vertical, Midad.space1)
        .padding(.horizontal, Midad.space4)
        .frame(maxWidth: .infinity, minHeight: Midad.optionHeight)
        .background(state.fill(on: .option), in: shape)
        .overlay(shape.strokeBorder(state.borderColor, style: state.borderStyle))
        .midadShadow(state.shadow(on: .option), in: shape)
        .contentShape(shape)
        // English leads and Arabic trails, whatever the system's direction.
        .environment(\.layoutDirection, .leftToRight)
    }

    // MARK: - What it prints

    /// The Arabic as printed: the governing particle, a space, then the word.
    ///
    ///     arabicLine(word: "يُعَلِّمَا", governingParticle: "لَمْ")   // "لَمْ يُعَلِّمَا"
    ///
    /// Used by: the body, and AnswerOptionButtonTests.
    static func arabicLine(word: String, governingParticle: String?) -> String {
        guard let governingParticle else { return word }
        return "\(governingParticle) \(word)"
    }

    /// The clusters drawn in `sign`: the particle's, counted from the start of the
    /// line, once the option is graded. None before the answer, because the particle
    /// is part of what is being asked; none where nothing governs the word.
    ///
    ///     signClusters(governingParticle: "لَمْ", state: .rest)   // [0, 1]: لَ and مْ
    ///
    /// CHOICE: red in every graded option, not only the right one, as the design's
    /// graded preview reveals them all.
    ///
    /// Used by: the body, and AnswerOptionButtonTests.
    static func signClusters(governingParticle: String?, state: AnswerState) -> Set<Int> {
        guard let governingParticle, state.isGraded else { return [] }
        return Set(0..<governingParticle.count)
    }
}

// MARK: - Previews

/// شَرِبَتْ's tense with a wrong pick, then تَنْصُرُ's doer before and after Check.
@MainActor private func optionSamples() -> some View {
    VStack(spacing: Midad.space2) {
        AnswerOptionButton(english: "past (māḍī)", arabic: "فِعْل مَاضٍ", governingParticle: nil,
                           state: .untouched, picking: .one) {}
        AnswerOptionButton(english: "he", arabic: "هُوَ", governingParticle: nil,
                           state: .untouched, picking: .many) {}
        AnswerOptionButton(english: "she", arabic: "هِيَ", governingParticle: nil,
                           state: .picked, picking: .many) {}
        AnswerOptionButton(english: "she", arabic: "هِيَ", governingParticle: nil,
                           state: .correct, picking: .many) {}
        AnswerOptionButton(english: "you (m)", arabic: "أَنْتَ", governingParticle: nil,
                           state: .missed, picking: .many) {}
        AnswerOptionButton(english: "command (amr)", arabic: "فِعْل أَمْر", governingParticle: nil,
                           state: .wrong, picking: .one) {}
        AnswerOptionButton(english: "you (f)", arabic: "أَنْتِ", governingParticle: nil,
                           state: .rest, picking: .many) {}
    }
    .frame(width: 360)
    .padding(Midad.space4)
    .background(Midad.ground)
}

/// A meaning question, "they two (m) did not teach": the particle is ink before the
/// answer and `sign` in every option after it.
@MainActor private func arabicOnlySamples() -> some View {
    VStack(spacing: Midad.space2) {
        AnswerOptionButton(english: nil, arabic: "يُعَلِّمَا", governingParticle: "لَمْ",
                           state: .untouched, picking: .one) {}
        AnswerOptionButton(english: nil, arabic: "يُعَلِّمَا", governingParticle: "لَمْ",
                           state: .correct, picking: .one) {}
        AnswerOptionButton(english: nil, arabic: "تَعْلَمْنَ", governingParticle: "لَنْ",
                           state: .rest, picking: .one) {}
        AnswerOptionButton(english: nil, arabic: "يَتَعَلَّمْنَ", governingParticle: "لَمْ",
                           state: .missed, picking: .one) {}
        AnswerOptionButton(english: nil, arabic: "أَسْتَعْلِمْ", governingParticle: "لَمْ",
                           state: .wrong, picking: .one) {}
    }
    .frame(width: 360)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("AnswerOptionButton · every state", traits: .sizeThatFitsLayout) { optionSamples() }

#Preview("AnswerOptionButton · Arabic only, with a particle", traits: .sizeThatFitsLayout) {
    arabicOnlySamples()
}

#Preview("AnswerOptionButton · Night", traits: .sizeThatFitsLayout) {
    VStack(spacing: 0) {
        optionSamples()
        arabicOnlySamples()
    }
    .preferredColorScheme(.dark)
}

#Preview("AnswerOptionButton · largest text", traits: .sizeThatFitsLayout) {
    VStack(spacing: 0) {
        optionSamples()
        arabicOnlySamples()
    }
    .environment(\.dynamicTypeSize, .accessibility5)
}
