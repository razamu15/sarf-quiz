// The raised card at the top of a question: the subject being asked about, in one of five layouts.

import SwiftUI

/// One read-only pill on a prompt card: English first, then an optional Arabic half.
/// `Form I`, `present مُضَارِع`.
///
/// CHOICE: it lives beside PromptCard, the one view that takes it, as ChipLabel lives
/// beside Chip.
///
/// Used by: PromptCardContent's `derivedRequest`, which PromptCard draws as Pills;
/// QuizDerivedRequestPrompt.pills, which makes them; PromptCardTests,
/// QuizDerivedRequestPromptTests and QuizPromptSectionTests; and the gallery's
/// QuizComponentsBench.
public struct PromptPill: Equatable, Sendable {
    public let english: String
    public let arabic: String?

    public init(_ english: String, arabic: String?) {
        self.english = english
        self.arabic = arabic
    }
}

/// What a prompt card shows, one case per layout. Every letter on the card is `ink`:
/// marking the sign before the answer would give it away.
///
///     word            تَنْصُرُ  “to help”
///     spec            ظ ه ر tiles, “to appear”, a label, then Form I / Tense present مُضَارِع / … / Pronoun he هُوَ
///     meaning         “they two (m) did not teach”, ع ل م tiles
///     derivedRequest  اِسْتَمَدَّ  “to seek help”, Form X · doer noun اسْم فَاعِل
///     derivedWord     اِسْتِظْلَال  “to seek shade”
///
/// CHOICE: the card's own enum of its five layouts, holding strings, radicals, facts and pills,
/// so the quiz maps each question's prompt onto it and the card knows no quiz type.
///
/// CHOICE: the texts come as shown, a gloss or a reading with its quotation marks, as
/// Tables' wording quotes a gloss before the word bar draws it.
///
/// CHOICE: it lives beside PromptCard, the one view that takes it, as ChipLabel lives
/// beside Chip.
///
/// Used by: PromptCard, which switches over every case; the five Quiz prompt views
/// (QuizWordPrompt, QuizSpecPrompt, QuizMeaningPrompt, QuizDerivedRequestPrompt,
/// QuizDerivedWordPrompt), each making its own case in `content`; PromptCardTests and
/// QuizPromptSectionTests; and the gallery's QuizComponentsBench.
public enum PromptCardContent: Equatable, Sendable {
    /// A conjugated word to parse, and its gloss.
    case word(text: String, gloss: String)
    /// A word to write, described: the root's letters, its gloss, a label saying the
    /// facts are the word, and the facts one per row in reading order (form, tense,
    /// voice, iʿrāb, doer).
    case spec(radicals: [String], gloss: String, factsLabel: String, facts: [PromptFact])
    /// The English reading alone, with the root beneath. No Arabic word: any would be
    /// the answer.
    case meaning(reading: String, radicals: [String])
    /// A verb, its gloss, and the derived noun asked for as pills.
    case derivedRequest(verb: String, gloss: String, pills: [PromptPill])
    /// A derived noun to name, and its gloss.
    case derivedWord(text: String, gloss: String)
}

/// The card's two sizes: full while the question is asked, compact once it is graded, so
/// the answers and the sheet fit under it.
///
/// CHOICE: two named sizes, not an `isGraded` flag, so the card is told how to draw,
/// not why.
///
/// CHOICE: it lives beside PromptCard, the view that reads it, as RootTileSize does.
///
/// Used by: PromptCard, and PromptFactList inside it; QuizModel.promptCardSize, which picks it; QuizPromptSection and
/// the five Quiz prompt views, which pass it on; QuizPromptPreview, which draws every size;
/// PromptCardTests and QuizPromptSectionTests; and the gallery's QuizComponentsBench.
public enum PromptCardSize: CaseIterable, Sendable {
    case full
    case compact

    /// The style of the word under study, on a word or derived-word card.
    ///
    /// Used by: PromptCard's word and derived-word layouts, and PromptCardTests.
    var wordStyle: TypeStyle {
        switch self {
        case .full: .arabicHero
        // CHOICE: the compact word is `arabicDisplay` (40/70). The design's 42/74 has no style.
        case .compact: .arabicDisplay
        }
    }

    /// The style of the English reading on a meaning card.
    ///
    /// Used by: PromptCard's meaning layout, and PromptCardTests.
    var meaningStyle: TypeStyle {
        switch self {
        case .full: .meaningDisplay
        // CHOICE: the compact reading is `reading` (19/26). The design's 21/28 has no style.
        case .compact: .reading
        }
    }

    /// The least a row of the spec card's fact list is high.
    ///
    /// CHOICE: the design's 40pt row while the question is asked; 32pt once graded, so the
    /// pinned card leaves the answer and the sheet room under it.
    ///
    /// Used by: PromptFactList, and PromptCardTests.
    var factRowMinHeight: CGFloat {
        switch self {
        case .full: 40
        case .compact: 32
        }
    }

    /// The space inside the card's edge.
    ///
    /// Used by: PromptCard, around every layout, and PromptCardTests.
    var padding: EdgeInsets {
        switch self {
        case .full: EdgeInsets(top: Midad.space5, leading: Midad.space5, bottom: Midad.space6, trailing: Midad.space5)
        case .compact: EdgeInsets(top: Midad.space3, leading: Midad.space4, bottom: Midad.space4, trailing: Midad.space4)
        }
    }
}

/// The card the question is about: the word is the page. A raised card, centred, with
/// one of five layouts inside it.
///
///     PromptCard(.word(text: "تَنْصُرُ", gloss: "“to help”"), size: .full)
///
/// The ask under the card is not part of it.
///
/// Used by: the five Quiz prompt views (QuizWordPrompt, QuizSpecPrompt, QuizMeaningPrompt,
/// QuizDerivedRequestPrompt, QuizDerivedWordPrompt), which QuizPromptSection picks
/// between; PromptCardTests and QuizPromptSectionTests; and the gallery's QuizComponentsBench.
public struct PromptCard: View {
    private let content: PromptCardContent
    private let size: PromptCardSize

    // CHOICE: a meaning is at most the design's 16 characters wide, about 240pt at 28pt,
    // so a long reading breaks into a block rather than one wide line.
    @ScaledMetric(relativeTo: .title2) private var meaningMeasure: CGFloat = 240

    public init(_ content: PromptCardContent, size: PromptCardSize) {
        self.content = content
        self.size = size
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusLg, style: .continuous)
        VStack(spacing: Midad.space2) {
            switch content {
            case .word(let text, let gloss), .derivedWord(let text, let gloss):
                arabic(text, style: size.wordStyle)
                glossLine(gloss)
            case .spec(let radicals, let gloss, let factsLabel, let facts):
                RootTiles(radicals, size: .large)
                    .padding(.vertical, Midad.space2)
                glossLine(gloss)
                // CHOICE: the label says how to read the list, as the hint says how to
                // answer, so it goes once the question is graded, as the hint does.
                if size == .full {
                    SectionLabel(factsLabel)
                        .padding(.top, Midad.space2)
                }
                PromptFactList(facts, size: size)
            case .meaning(let reading, let radicals):
                Text(reading)
                    .typeStyle(size.meaningStyle)
                    .foregroundStyle(Midad.ink)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: meaningMeasure)
                    .padding(.top, Midad.space2)
                RootTiles(radicals, size: .small)
                    .padding(.vertical, Midad.space2)
            case .derivedRequest(let verb, let gloss, let pills):
                arabic(verb, style: .arabicDisplay)
                glossLine(gloss)
                recipe(pills)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(size.padding)
        .background(Midad.raised, in: shape)
        .overlay(shape.strokeBorder(Midad.line, lineWidth: 1))
        .midadShadow(.raised, in: shape)
        .accessibilityElement(children: .combine)
    }

    private func arabic(_ text: String, style: TypeStyle) -> some View {
        Text(text)
            .typeStyle(style)
            .foregroundStyle(Midad.ink)
            .multilineTextAlignment(.center)
    }

    private func glossLine(_ gloss: String) -> some View {
        Text(gloss)
            .typeStyle(.gloss)
            .foregroundStyle(Midad.inkMuted)
            .multilineTextAlignment(.center)
    }

    private func recipe(_ pills: [PromptPill]) -> some View {
        // FUTURE FIX, centred pills: FlowLayout is always left-aligned, so a second line
        // of pills starts under the first line's start rather than centred, as the design
        // centres it. FlowLayout wants an alignment.
        FlowLayout(spacing: 6, lineSpacing: 6) {
            ForEach(Array(pills.enumerated()), id: \.offset) { _, pill in
                Pill(pill.english, arabic: pill.arabic)
            }
        }
        .padding(.top, Midad.space2)
    }
}

// MARK: - Previews

/// The design's sample of each layout.
@MainActor private enum PromptSamples {
    static let word = PromptCardContent.word(text: "تَنْصُرُ", gloss: "“to help”")
    static let spec = PromptCardContent.spec(
        radicals: ["ظ", "ه", "ر"], gloss: "“to appear”", factsLabel: "Write the word that is all of these",
        facts: [
            PromptFact("Form", english: "I", arabic: nil),
            PromptFact("Tense", english: "present", arabic: "مُضَارِع"),
            PromptFact("Voice", english: "maʿrūf", arabic: "مَعْرُوف"),
            PromptFact("Iʿrāb", english: "marfūʿ", arabic: "مَرْفُوع"),
            PromptFact("Pronoun", english: "he", arabic: "هُوَ"),
        ]
    )
    static let meaning = PromptCardContent.meaning(reading: "“they two (m) did not teach”", radicals: ["ع", "ل", "م"])
    static let derivedRequest = PromptCardContent.derivedRequest(
        verb: "اِسْتَمَدَّ", gloss: "“to seek help / draw from”",
        pills: [PromptPill("Form X", arabic: nil), PromptPill("doer noun", arabic: "اسْم فَاعِل")]
    )
    static let derivedWord = PromptCardContent.derivedWord(text: "اِسْتِظْلَال", gloss: "“to seek shade”")

    static let every = [word, spec, meaning, derivedRequest, derivedWord]

    static func column(_ size: PromptCardSize) -> some View {
        VStack(spacing: Midad.space4) {
            ForEach(Array(every.enumerated()), id: \.offset) { _, content in
                PromptCard(content, size: size)
            }
        }
        .frame(width: 360)
        .padding(Midad.space4)
        .background(Midad.ground)
    }
}

#Preview("PromptCard · every layout, full", traits: .sizeThatFitsLayout) { PromptSamples.column(.full) }

#Preview("PromptCard · every layout, compact", traits: .sizeThatFitsLayout) { PromptSamples.column(.compact) }

#Preview("PromptCard · Night", traits: .sizeThatFitsLayout) {
    PromptSamples.column(.full).preferredColorScheme(.dark)
}

#Preview("PromptCard · largest text", traits: .sizeThatFitsLayout) {
    PromptSamples.column(.full).environment(\.dynamicTypeSize, .accessibility5)
}
