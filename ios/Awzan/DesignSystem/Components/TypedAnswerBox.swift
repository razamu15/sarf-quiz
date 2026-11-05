// The typed answer's box: the Arabic centred, right to left, in one of the field's four looks.

import SwiftUI

/// The box the typed answer sits in: at least 64pt tall, full width, the Arabic
/// centred at the answer size and read right to left, in one look. The field puts
/// its text input in it; the gallery puts a word in it to show a look without a
/// keyboard.
///
///     TypedAnswerBox(look: .wrong) { Text("يَظْهَرَ") }
///
/// CHOICE: public, so the gallery draws the focused look with no keyboard over the
/// page.
///
/// Used by: TypedAnswerField, the gallery's AnswerBench, and TypedAnswerFieldTests.
public struct TypedAnswerBox<Content: View>: View {
    private let look: TypedAnswerLook
    private let content: Content

    public init(look: TypedAnswerLook, @ViewBuilder content: () -> Content) {
        self.look = look
        self.content = content()
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        content
            // CHOICE: `arabicTitle` (28/50), the style for the typed answer; the design
            // sets the field at 30/60, which no type style holds.
            .typeStyle(.arabicTitle)
            .foregroundStyle(Midad.ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Midad.space4)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(look.fill, in: shape)
            .overlay(shape.strokeBorder(look.borderColor, lineWidth: 1.5))
            .midadShadow(look.shadow, in: shape)
            // The answer is Arabic: the caret starts on the right and moves left.
            .environment(\.layoutDirection, .rightToLeft)
    }
}
