// The field a student types a fully vowelled Arabic word into, and its verdict once checked.

import SwiftUI

/// A one-line Arabic field: right to left, centred, with autocorrect and spell
/// checking off, on the system's own keyboard. It looks idle, focused, or (once
/// checked) right or wrong, and once checked it shows the word and takes no more
/// typing. Return calls `onSubmit`, as Check does.
///
///     TypedAnswerField("Your answer", text: $typed, isRight: nil) { model.check() }
///
/// Used by: the gallery's AnswerBench, and TypedAnswerFieldTests. Built for the
/// quiz's Write the word question.
public struct TypedAnswerField: View {
    private let label: String
    @Binding private var text: String
    private let isRight: Bool?
    private let onSubmit: () -> Void

    @FocusState private var isFocused: Bool

    /// - Parameters:
    ///   - label: what VoiceOver calls the field. Nothing is shown in it while empty.
    ///   - isRight: nil until the answer is checked, then whether it was right.
    public init(_ label: String, text: Binding<String>, isRight: Bool?, onSubmit: @escaping () -> Void) {
        self.label = label
        self._text = text
        self.isRight = isRight
        self.onSubmit = onSubmit
    }

    public var body: some View {
        let look = TypedAnswerLook.current(isFocused: isFocused, isRight: isRight)
        if look.isChecked {
            // Drawn as text, not a disabled field, which would grey the word out.
            TypedAnswerBox(look: look) {
                Text(text)
                    .lineLimit(1)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(label)
            .accessibilityValue(text)
        } else {
            TypedAnswerBox(look: look) {
                TextField("", text: $text)
                    .focused($isFocused)
                    // Spell checking follows autocorrection, so this turns both off.
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .submitLabel(.done)
                    .onSubmit(onSubmit)
                    .accessibilityLabel(label)
            }
        }
    }
}

// MARK: - Previews

/// The field empty and with a word typed, the focused look drawn still, then right
/// and wrong. A real field shows the focused look when tapped.
@MainActor private func typedSamples(_ empty: Binding<String>, _ typed: Binding<String>) -> some View {
    VStack(spacing: Midad.space3) {
        TypedAnswerField("Your answer", text: empty, isRight: nil) {}
        TypedAnswerField("Your answer", text: typed, isRight: nil) {}
        TypedAnswerBox(look: .focused) { Text("يَظْهَرُ") }
        TypedAnswerField("Your answer", text: .constant("تَدْرُسُ"), isRight: true) {}
        TypedAnswerField("Your answer", text: .constant("تَدْرُسَ"), isRight: false) {}
    }
    .frame(width: 360)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("TypedAnswerField · every look", traits: .sizeThatFitsLayout) {
    @Previewable @State var empty = ""
    @Previewable @State var typed = "يَظْهَرُ"
    typedSamples($empty, $typed)
}

#Preview("TypedAnswerField · Night", traits: .sizeThatFitsLayout) {
    @Previewable @State var empty = ""
    @Previewable @State var typed = "يَظْهَرُ"
    typedSamples($empty, $typed).preferredColorScheme(.dark)
}

#Preview("TypedAnswerField · largest text", traits: .sizeThatFitsLayout) {
    @Previewable @State var empty = ""
    @Previewable @State var typed = "يَظْهَرُ"
    typedSamples($empty, $typed).environment(\.dynamicTypeSize, .accessibility5)
}
