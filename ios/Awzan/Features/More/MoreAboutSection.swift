// About the app: the fonts' licences and the version.

import SwiftUI

/// "About", then a Licences row that opens the licence texts, and the version.
///
/// Used by: the More screen.
struct MoreAboutSection: View {
    let model: MoreModel

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(MoreCopy.aboutSection)
            MoreGroup {
                NavigationLink {
                    MoreLicencesPage(model: model)
                } label: {
                    LicencesRow(subtitle: MoreCopy.licencesSubtitle(model.licences))
                }
                .buttonStyle(.plain)
                Divider().overlay(Midad.line)
                VersionRow(value: MoreCopy.versionValue(model.version))
            }
        }
    }

    /// Title and subtitle on the left, a chevron on the right, as Home's rows are.
    private struct LicencesRow: View {
        let subtitle: String

        var body: some View {
            HStack(spacing: Midad.space3) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(MoreCopy.licencesRow)
                        .typeStyle(.headline)
                        .foregroundStyle(Midad.ink)
                    Text(subtitle)
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkMuted)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Midad.inkFaint)
            }
            .padding(.horizontal, Midad.space4)
            .padding(.vertical, Midad.space3)
            .frame(minHeight: Midad.tapTarget)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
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
        MoreAboutSection(model: MoreModel(settings: Settings(), bundle: .main))
            .padding(Midad.space4)
            .background(Midad.ground)
    }
}
#endif
