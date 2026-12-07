// Arabic with the letters that carry the grammar coloured `sign`, after the answer.

import SwiftUI

/// How the marked letters are shown.
///
/// CHOICE: the tint is a style SignText draws, so the typed-answer diff does not
/// draw its own highlight. It lives beside SignText, the one view that reads it.
///
/// Used by: SignText, and AnswerDiff and ResultsMissCard, which ask for `lettersOnTint`.
public enum SignStyle: CaseIterable, Sendable {
    /// The letters turn `sign`: the governing particle in a meaning option, لَمْ.
    case letters
    /// The letters turn `sign` on a `signSoft` tint, so a cluster stands out in a
    /// whole word: the differing clusters in a typed-answer diff.
    case lettersOnTint
}

/// One stretch of the text, marked or not.
///
/// CHOICE: it lives beside SignText, which builds it.
///
/// Used by: SignText, which builds them and draws them, and SignTextTests.
public struct SignRun: Equatable, Sendable {
    public let text: String
    public let isSign: Bool
}

/// Arabic text with some of its grapheme clusters coloured `sign`. A cluster is a
/// letter with all its marks (رُ, لِّ), so a ḥaraka is never coloured apart from its
/// letter. Only the colour changes: Arabic is never bolded or resized, which would
/// break the joins between letters.
///
///     SignText("لَمْ يُعَلِّمَا", marking: [0, 1], style: .arabicTitle)   // لَمْ in red
///
/// The rest of the text takes the foreground style around it.
///
/// Used by: AnswerOptionButton, for a meaning option's particle; AnswerDiff, for the
/// typed-answer diff; and the gallery's SharedPiecesBench.
public struct SignText: View {
    private let text: String
    private let signClusters: Set<Int>
    private let style: TypeStyle
    private let signStyle: SignStyle

    /// CHOICE: the clusters to mark are a set of offsets, not ranges, so a diff passes
    /// each differing letter, however far apart, and a particle passes its two.
    ///
    /// - Parameters:
    ///   - marking: the clusters to mark, counted from 0 at the start of the text:
    ///     يَظْهَرُ is يَ ظْ هَ رُ, so `[3]` marks رُ.
    ///   - style: an Arabic type style.
    public init(_ text: String, marking signClusters: Set<Int>, style: TypeStyle, signStyle: SignStyle = .letters) {
        precondition(style.face == .arabic, "SignText marks Arabic; \(style) is not an Arabic style")
        self.text = text
        self.signClusters = signClusters
        self.style = style
        self.signStyle = signStyle
    }

    public var body: some View {
        Text(attributed)
            .typeStyle(style)
    }

    private var attributed: AttributedString {
        var whole = AttributedString()
        for run in Self.runs(of: text, marking: signClusters) {
            var piece = AttributedString(run.text)
            if run.isSign {
                piece.swiftUI.foregroundColor = Midad.sign
                if signStyle == .lettersOnTint { piece.swiftUI.backgroundColor = Midad.signSoft }
            }
            whole += piece
        }
        return whole
    }

    /// The text cut into runs, joining neighbouring clusters that are both marked or
    /// both not. A Swift `Character` is one grapheme cluster.
    ///
    /// CHOICE: a cluster past the end of the text marks nothing, so a diff can pass
    /// one set to both lines and the shorter word, which has no letter there, is
    /// left plain.
    ///
    /// Used by: the body, and SignTextTests.
    nonisolated static func runs(of text: String, marking signClusters: Set<Int>) -> [SignRun] {
        var runs: [SignRun] = []
        for (offset, cluster) in text.enumerated() {
            let isSign = signClusters.contains(offset)
            if let last = runs.last, last.isSign == isSign {
                runs[runs.count - 1] = SignRun(text: last.text + String(cluster), isSign: isSign)
            } else {
                runs.append(SignRun(text: String(cluster), isSign: isSign))
            }
        }
        return runs
    }
}

// MARK: - Previews

@MainActor private func signSamples() -> some View {
    VStack(alignment: .trailing, spacing: Midad.space2) {
        // The governing particle, marked once a meaning question is graded.
        SignText("لَمْ يُعَلِّمَا", marking: [0, 1], style: .arabicTitle)
        // A typed answer one ḥaraka off: the fourth cluster, both lines.
        SignText("يَظْهَرَ", marking: [3], style: .arabicTitle, signStyle: .lettersOnTint)
        SignText("يَظْهَرُ", marking: [3], style: .arabicTitle, signStyle: .lettersOnTint)
        // The affixes, once the engine returns them: تَ and رُ of تَنْصُرُ.
        SignText("تَنْصُرُ", marking: [0, 3], style: .arabicDisplay)
        // Before the answer nothing is marked.
        SignText("تَنْصُرُ", marking: [], style: .arabicDisplay)
    }
    .foregroundStyle(Midad.ink)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("SignText · every use", traits: .sizeThatFitsLayout) { signSamples() }

#Preview("SignText · Night", traits: .sizeThatFitsLayout) {
    signSamples().preferredColorScheme(.dark)
}

#Preview("SignText · largest text", traits: .sizeThatFitsLayout) {
    signSamples().environment(\.dynamicTypeSize, .accessibility5)
}
