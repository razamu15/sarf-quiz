// The Report a problem form: what is sent, a category, a note, Send.

import SwiftUI

/// The form a report is written in, shown as a sheet.
///
///     Report a problem                                   Cancel
///     ┌ Sent with your report ───────────────────────────┐
///     │ From More · version 0.1 (1)                      │
///     └──────────────────────────────────────────────────┘
///     WHAT IS WRONG?  [Wrong answer marked] [Wrong word] [Tip is wrong] [Typo] [Other]
///     Tell us more (optional)
///     Nothing else is sent: no name, no device id.
///     [ Send ]
///
/// Used by: MoreAboutSection (the Report a problem row), ChartTableSection (the line under a chart), QuizScreen
/// (the quiz bar's icon and the open sheet's button).
struct ReportForm: View {
    @State var model: ReportModel
    /// Takes the sheet down.
    let close: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Midad.space4) {
                header
                details
                VStack(alignment: .leading, spacing: Midad.space2) {
                    SectionLabel(ReportWording.categoryHeading)
                    FlowLayout {
                        ForEach(ReportCategory.allCases, id: \.self) { category in
                            Chip(ChipLabel(english: ReportWording.label(of: category)),
                                 isSelected: model.category == category,
                                 isEnabled: model.sending != .sent) {
                                model.category = category
                            }
                        }
                    }
                }
                TextField("", text: $model.note, prompt: Text(ReportWording.notePlaceholder).foregroundStyle(Midad.inkFaint),
                          axis: .vertical)
                    .lineLimit(3...6)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.ink)
                    .padding(Midad.space3)
                    .background(Midad.ground, in: RoundedRectangle(cornerRadius: Midad.radiusMd))
                    .overlay(RoundedRectangle(cornerRadius: Midad.radiusMd).stroke(Midad.line))
                    .disabled(model.sending == .sent)
                Text(ReportWording.privacyLine)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
                if let status {
                    Text(status)
                        .typeStyle(.body)
                        .foregroundStyle(Midad.ink)
                }
                sendButton
            }
            .padding(Midad.space5)
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDragIndicator(.visible)
        .presentationBackground(Midad.raised)
        .environment(\.layoutDirection, .leftToRight)
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
            Text(ReportWording.title)
                .typeStyle(.headline)
                .foregroundStyle(Midad.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Midad.space2)
            Button(model.sending == .sent ? ReportWording.close : ReportWording.cancel, action: close)
                .buttonStyle(.midadQuiet)
        }
    }

    /// Exactly what is sent besides the category and the note.
    private var details: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            Text(ReportWording.detailsHeading)
                .typeStyle(.label)
                .foregroundStyle(Midad.ink)
            ForEach(ReportWording.details(of: model.subject), id: \.self) { line in
                Text(line).typeStyle(.body).foregroundStyle(Midad.inkMuted)
            }
            Text("\(MoreCopy.versionRow) \(MoreCopy.versionValue(model.appVersion))")
                .typeStyle(.body)
                .foregroundStyle(Midad.inkMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Midad.space3)
        .background(Midad.fill, in: RoundedRectangle(cornerRadius: Midad.radiusMd))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var sendButton: some View {
        if model.sending == .sent {
            Button(ReportWording.close, action: close)
                .buttonStyle(.midadSecondary)
        } else {
            Button(model.sending == .inFlight ? ReportWording.sending : ReportWording.send) {
                Task { await model.send() }
            }
            .buttonStyle(.midadPrimary)
            .disabled(!model.canSend)
        }
    }

    /// The line above the button: why Send is off in this build, or how sending went.
    private var status: String? {
        guard model.canEverSend else { return ReportWording.notSetUp }
        switch model.sending {
        case .notYet, .inFlight: return nil
        case .sent: return ReportWording.sent
        case .failed: return ReportWording.failed
        }
    }
}

#if DEBUG
#Preview("ReportForm · from More") {
    Color.clear.sheet(isPresented: .constant(true)) {
        ReportForm(model: ReportModel(subject: .app, appVersion: .init(marketingVersion: "0.1", buildNumber: "1")),
                   close: {})
    }
}
#endif
