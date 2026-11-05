// The licence texts of the bundled fonts, opened from More's Licences row.

import SwiftUI

// CHOICE: one page with both texts, not a list of fonts with a page each.
// ACCEPTED TRADE-OFF: the text keeps its own line breaks, so on a phone its long
// lines wrap and the right edge is ragged. Joining them into paragraphs needs
// rules to tell a heading from a paragraph.

/// Each family's name, then its licence exactly as it ships, one after the
/// other on one page.
///
/// Used by: the About section's Licences row.
struct MoreLicencesPage: View {
    let model: MoreModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Midad.space6) {
                ForEach(model.licences) { licence in
                    VStack(alignment: .leading, spacing: Midad.space2) {
                        SectionLabel(licence.family)
                        if let text = model.text(of: licence) {
                            Text(text)
                                .typeStyle(.body)
                                .foregroundStyle(Midad.ink)
                                .textSelection(.enabled)
                        } else {
                            Text(MoreCopy.licenceMissing)
                                .typeStyle(.body)
                                .foregroundStyle(Midad.inkMuted)
                        }
                    }
                }
            }
            .padding(.horizontal, Midad.space4)
            .padding(.top, Midad.space4)
            .padding(.bottom, Midad.space10)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Midad.ground)
        .navigationTitle(MoreCopy.licencesRow)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Midad.raised, for: .navigationBar)
    }
}

#if DEBUG
#Preview("MoreLicencesPage") {
    NavigationStack {
        MoreLicencesPage(model: MoreModel(settings: Settings(), bundle: .main))
    }
}
#endif
