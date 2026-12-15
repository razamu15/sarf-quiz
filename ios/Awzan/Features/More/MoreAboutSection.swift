// About the app: how it works, reporting a problem, the fonts' licences and the version.

import SwiftUI

/// "About", then How it works, which opens the welcome screen again, Report a problem,
/// which opens the report form, a Licences row that opens the licence texts, and the version.
///
/// Used by: the More screen.
struct MoreAboutSection: View {
    let model: MoreModel
    /// Whether the licences page is pushed. Set by the Licences row's tap, and
    /// held by the app's tab stacks.
    @Binding var showsLicences: Bool
    /// What How it works does: puts the welcome screen up.
    let openWelcome: () -> Void
    /// Whether the report form is up. Its own, since the form is a sheet, not a pushed page.
    @State private var showsReport = false

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(MoreCopy.aboutSection)
            ListGroup {
                ListRow(WelcomeWording.howItWorksRow, subtitle: WelcomeWording.howItWorksSubtitle, action: openWelcome)
                ListRow(ReportWording.moreRow, subtitle: ReportWording.moreRowSubtitle) {
                    showsReport = true
                }
                ListRow(MoreCopy.licencesRow, subtitle: MoreCopy.licencesSubtitle(model.licences)) {
                    showsLicences = true
                }
                VersionRow(value: MoreCopy.versionValue(model.version))
            }
        }
        .navigationDestination(isPresented: $showsLicences) {
            MoreLicencesPage(model: model)
        }
        .sheet(isPresented: $showsReport) {
            ReportForm(model: ReportModel(subject: .app, appVersion: model.version)) { showsReport = false }
        }
    }

    /// The title on the left and the value on the right. Not a button.
    private struct VersionRow: View {
        let value: String

        var body: some View {
            HStack(spacing: Midad.space3) {
                Text(MoreCopy.versionRow)
                    .typeStyle(.headline)
                    .foregroundStyle(Midad.ink)
                Spacer(minLength: 0)
                Text(value)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.inkMuted)
            }
            .padding(.horizontal, Midad.space4)
            .padding(.vertical, Midad.space3)
            .frame(minHeight: Midad.tapTarget)
            .accessibilityElement(children: .combine)
        }
    }
}

#if DEBUG
#Preview("MoreAboutSection", traits: .sizeThatFitsLayout) {
    NavigationStack {
        MoreAboutSection(model: MoreModel(settings: Settings(), bundle: .main), showsLicences: .constant(false),
                          openWelcome: {})
            .padding(Midad.space4)
            .background(Midad.ground)
    }
}
#endif
