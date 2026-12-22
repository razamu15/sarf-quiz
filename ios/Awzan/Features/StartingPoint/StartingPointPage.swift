// The page both coverage questions are drawn on: Back, content that scrolls, and one button at the foot.

import SwiftUI

/// A page with its one gold button held at the foot of the screen, and a short line over
/// the button.
///
/// Used by: StartingPointLevelQuestion, StartingPointCoverageList.
struct StartingPointPage<Content: View>: View {
    /// The line over the button; nil draws none.
    let note: String?
    let button: String
    let isButtonOn: Bool
    let press: () -> Void
    /// What Back does; nil draws no Back.
    let goBack: (() -> Void)?
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Midad.space4) {
                if let goBack {
                    Button(action: goBack) {
                        HStack(spacing: Midad.space1) {
                            Image(systemName: "chevron.left").imageScale(.small)
                            Text(StartingPointWording.back)
                        }
                        .typeStyle(.label)
                        .foregroundStyle(Midad.selectLine)
                        .frame(minHeight: Midad.tapTarget)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(StartingPointWording.back)
                }
                content
            }
            .padding(.horizontal, Midad.space4)
            .padding(.top, goBack == nil ? Midad.space6 : Midad.space2)
            .padding(.bottom, Midad.space6)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Midad.space2) {
                if let note {
                    Text(note)
                        .typeStyle(.label)
                        .foregroundStyle(Midad.inkMuted)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button(button, action: press)
                    .buttonStyle(.midadPrimary)
                    .disabled(!isButtonOn)
            }
            .padding(.horizontal, Midad.space4)
            .padding(.vertical, Midad.space3)
            .frame(maxWidth: .infinity)
            .background(Midad.ground)
        }
        .background(Midad.ground)
        .groundBehindTheStatusBar()
    }
}
