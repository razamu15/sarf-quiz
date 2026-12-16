// What was picked beside what it is: two columns, each with its chips' labels and its word, the letters that differ coloured, or a line saying why the pick makes no word.

import SwiftUI

/// Two columns side by side: what was picked, in the wrong colours, and what it is,
/// in the right ones. Each has its head, its chips' labels, and its word with the
/// letters that differ from the other word coloured.
///
///     ┌ You picked ────────┐ ┌ It is ─────────────┐
///     │ maʿrūf مَعْرُوف       │ │ majhūl مَجْهُول       │
///     │      يَكْتُبُ         │ │      يُكْتَبُ          │
///     └────────────────────┘ └────────────────────┘
///
/// A pick with no word has a short line in its place, saying why, beside the right word
/// uncoloured. A made-up word is in a dashed, unfilled box with its line under it:
///
///     ┌ You picked ────────┐     ┌ It would be ╌╌╌╌╌╌╌┐
///     │ command أَمْر        │     ╎ III فَاعَلَ          ╎
///     │ there is no        │     ╎      يُدَالَى         ╎
///     │ command for هُنَّ     │     ╎ not a form we list ╎
///     └────────────────────┘     └╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌┘
///
/// A label with a note has it in a small outlined tag under the label:
///
///     ┌ You picked ────────┐
///     │   mabnī مَبْنِيّ     │
///     │   ( no iʿrāb )     │
///     │ a present is mabnī │
///     │ only for هُنَّ and أَنْتُنَّ │
///     └────────────────────┘
///
/// The columns stack, the picked one first, when they don't fit side by side, as at
/// the accessibility text sizes. With no words, the columns hold the labels alone.
///
/// CHOICE: the picked word's letters are coloured `sign`, the letters that carry the
/// grammar, and the right word's `correct`. `wrong` is a neutral ink in Midād, too
/// close to the rest of the word to mark a letter.
///
/// Used by: WhyCard, under the row's name; the welcome screen's third step.
public struct WhySideBySide: View {
    private let pickedHead: String
    private let picked: [ChipLabel]
    private let rightHead: String
    private let right: [ChipLabel]
    private let words: WhyCardWords?

    /// The width a line under a label asks for: enough that the columns stack at the
    /// accessibility sizes rather than break it word by word.
    @ScaledMetric(relativeTo: .caption) private var noteWidth: CGFloat = 110

    /// - Parameters:
    ///   - pickedHead, picked: `You picked`, and the wrong chips picked.
    ///   - rightHead, right: `It is`, and the right chips.
    ///   - words: what the pick makes, or why it makes none, and the right word; nil draws none.
    public init(pickedHead: String, picked: [ChipLabel], rightHead: String, right: [ChipLabel],
                words: WhyCardWords?) {
        self.pickedHead = pickedHead
        self.picked = picked
        self.rightHead = rightHead
        self.right = right
        self.words = words
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: Midad.space3) { columns }
            VStack(spacing: Midad.space3) { columns }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    /// What was picked, then what it is.
    @ViewBuilder private var columns: some View {
        switch words?.picked {
        case .made(let word):
            column(head: pickedHead, labels: picked, box: .wrong) { wordText(word, letterInk: Midad.sign) }
        case .wouldBe(let word, note: let note):
            column(head: pickedHead, labels: picked, box: .madeUp) {
                wordText(word, letterInk: Midad.sign)
                noteText(note)
            }
        case .noWord(reason: let reason):
            column(head: pickedHead, labels: picked, box: .wrong) { noteText(reason) }
        case nil:
            column(head: pickedHead, labels: picked, box: .wrong) {}
        }
        column(head: rightHead, labels: right, box: .right) {
            if let word = words?.right { wordText(word, letterInk: Midad.correct) }
        }
    }

    /// The box of one column.
    ///
    /// Used by: column, which draws it.
    private enum Box {
        case wrong, right, madeUp

        var fill: Color {
            switch self {
            case .wrong:  Midad.wrongSoft
            case .right:  Midad.correctSoft
            case .madeUp: .clear
            }
        }

        var ink: Color {
            switch self {
            case .wrong:  Midad.wrong
            case .right:  Midad.correct
            case .madeUp: Midad.lineStrong
            }
        }

        var stroke: StrokeStyle {
            switch self {
            case .wrong, .right: StrokeStyle(lineWidth: 1.5)
            case .madeUp:        StrokeStyle(lineWidth: 1.5, dash: [6, 4])
            }
        }
    }

    private func column<UnderLabels: View>(head: String, labels: [ChipLabel], box: Box,
                                           @ViewBuilder underLabels: () -> UnderLabels) -> some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        return VStack(spacing: Midad.space1) {
            // CHOICE: `label` (13/600) in sentence case, as every group label is; the
            // design sets the head in spaced capitals, which Midād never uses.
            Text(head.bidiIsolated)
                .typeStyle(.label)
                .foregroundStyle(Midad.inkMuted)
            // Sendable, so not tied to the main actor: SwiftUI may build these items off the
            // main thread while measuring the stacked layout mid-animation, where a main-actor
            // closure traps.
            ForEach(Array(labels.enumerated()), id: \.offset) { @Sendable _, label in
                AnswerLabel(label: label)
            }
            underLabels()
        }
        .padding(.top, Midad.space3)
        .padding(.horizontal, Midad.space2)
        .padding(.bottom, Midad.space2)
        .frame(maxWidth: .infinity)
        .background(box.fill, in: shape)
        .overlay(shape.strokeBorder(box.ink, style: box.stroke))
        .accessibilityElement(children: .combine)
    }

    // CHOICE: a word with a particle asks for the width of the word alone and shrinks to
    // make room for the particle, so the columns stay side by side wherever the bare
    // words would be.
    /// A column's word on one line, its particle before it.
    @ViewBuilder private func wordText(_ word: WhyCardWord, letterInk: Color) -> some View {
        if word.particle == nil {
            oneLine(Self.marked(word, ink: letterInk), smallestScale: 0.5)
        } else {
            oneLine(AttributedString(word.word), smallestScale: 0.5)
                .frame(maxWidth: .infinity)
                .hidden()
                .overlay { oneLine(Self.marked(word, ink: letterInk), smallestScale: 0.35) }
        }
    }

    private func oneLine(_ text: AttributedString, smallestScale: CGFloat) -> some View {
        Text(text)
            .typeStyle(.arabicDisplay)
            .foregroundStyle(Midad.ink)
            // A long word at the largest sizes shrinks rather than break its letters apart.
            .lineLimit(1)
            .minimumScaleFactor(smallestScale)
    }

    // CHOICE: a line that doesn't fit on one breaks between its phrases, so a lone Arabic
    // word or "and أَنْتُنَّ" is never left on a line of its own.
    /// The line under a column's labels, or under its made-up word: on one line where it
    /// fits, else each phrase on its own.
    private func noteText(_ note: WhyCardNote) -> some View {
        ViewThatFits(in: .horizontal) {
            noteLines(note.phrases.joined(separator: " "))
            noteLines(note.phrases.joined(separator: "\n"))
        }
        .frame(idealWidth: noteWidth, maxWidth: .infinity)
        .padding(.bottom, Midad.space1)
    }

    private func noteLines(_ text: String) -> some View {
        RunningText(text, style: .caption, arabicStyle: .arabicLabel, arabicInk: Midad.ink)
            .foregroundStyle(Midad.inkMuted)
            .multilineTextAlignment(.center)
    }

    // FUTURE FIX, a label at the largest text: its two halves share one line, so at the
    // largest sizes a long word of either is broken ("manṣū" and "b"). They could stack.
    /// One chip's label: its numeral or English, then its Arabic, and its note in a tag
    /// under them.
    ///
    ///     mabnī مَبْنِيّ
    ///      ( no iʿrāb )
    ///
    /// Used by: column, for each of its labels.
    private struct AnswerLabel: View {
        let label: ChipLabel

        var body: some View {
            VStack(spacing: Midad.space1) {
                HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                    if let latin = label.numeral ?? label.english {
                        Text(latin.bidiIsolated)
                            .fontWeight(.semibold)
                            .typeStyle(.body)
                            .foregroundStyle(Midad.ink)
                    }
                    if let arabic = label.arabic {
                        Text(arabic.bidiIsolated)
                            .typeStyle(.arabicLabel)
                            .foregroundStyle(Midad.inkMuted)
                    }
                }
                if let note = label.note { NoteTag(note: note) }
            }
            .multilineTextAlignment(.center)
        }
    }

    // CHOICE: the note is a small outlined capsule in `caption` and muted ink, as the
    // setup block's chips of the kinds not asked are drawn, so it reads as a gloss on the
    // name, not a second answer.
    /// A label's note in a small outlined capsule: `no iʿrāb`.
    ///
    /// Used by: AnswerLabel, under a label that has a note.
    private struct NoteTag: View {
        let note: String

        var body: some View {
            Text(note.bidiIsolated)
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted)
                .padding(.horizontal, Midad.space2)
                .padding(.vertical, 2)
                .overlay { Capsule().strokeBorder(Midad.lineStrong, lineWidth: 1) }
        }
    }

    // CHOICE: the particle keeps the word's own ink. It is red elsewhere in the quiz, but
    // here a colour marks the letters that differ.
    /// A word with some of its letters in `ink` and the rest in the foreground, in one
    /// run of text, so the letters stay joined, with its particle and a space before it.
    ///
    ///     يُكْتَبُ, [0, 2]          →   يُ and تَ coloured
    ///     لَنْ يَكْتُبَ, [3]         →   بَ coloured
    ///
    /// Used by: wordText, for each word; WhySideBySideTests.
    static func marked(_ word: WhyCardWord, ink: Color) -> AttributedString {
        var whole = AttributedString()
        if let particle = word.particle { whole += AttributedString(particle + " ") }
        for run in SignText.runs(of: word.word, marking: word.differingLetters) {
            var piece = AttributedString(run.text)
            if run.isSign { piece.swiftUI.foregroundColor = ink }
            whole += piece
        }
        return whole
    }
}

// MARK: - Previews

@MainActor private func sideBySideSample(words: Bool) -> some View {
    WhySideBySide(
        pickedHead: "You picked", picked: [ChipLabel(english: "manṣūb", arabic: "مَنْصُوب")],
        rightHead: "It is", right: [ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع")],
        words: words ? WhyCardWords(
            picked: .made(WhyCardWord(particle: "لَنْ", word: "يَكْتُبُوا", differingLetters: [5])),
            right: WhyCardWord(particle: nil, word: "يَكْتُبُونَ", differingLetters: [5])) : nil)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("WhySideBySide · two words") { sideBySideSample(words: true) }

#Preview("WhySideBySide · no words, Night") { sideBySideSample(words: false).preferredColorScheme(.dark) }

#Preview("WhySideBySide · largest text") {
    sideBySideSample(words: true).environment(\.dynamicTypeSize, .accessibility5)
}
