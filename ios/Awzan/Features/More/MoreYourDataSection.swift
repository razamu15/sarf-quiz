// What the app keeps about the student: the one row that deletes it all.

import SwiftUI

/// "Your data", then Delete my history: what is stored, and a tap that asks
/// with the true count before deleting every session and answer. With nothing
/// stored, or no count to trust, the row can't be tapped.
///
/// Used by: the More screen.
struct MoreYourDataSection: View {
    let history: MoreHistoryModel

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(MoreCopy.yourDataSection)
            ListGroup {
                DeleteRow(storedHistory: history.storedHistory) { history.askToDelete() }
            }
        }
        .onAppear { history.refresh() }
        // The title is read only while a question is up; the empty one is never shown.
        .alert(history.deleteConfirmation?.title ?? "", isPresented: isAsking,
               presenting: history.deleteConfirmation) { _ in
            Button(MoreCopy.delete, role: .destructive) { history.confirmDelete() }
            Button(MoreCopy.cancel, role: .cancel) { history.cancelDelete() }
        } message: { _ in
            Text(MoreCopy.deleteCannotBeUndone)
        }
    }

    /// Up while the model asks; the alert going away unanswered is a cancel.
    private var isAsking: Binding<Bool> {
        Binding(get: { history.deleteConfirmation != nil }, set: { if !$0 { history.cancelDelete() } })
    }

    // CHOICE: the title is in ink while the row can delete, and faint when it can't.
    // Midād keeps red for the sign and `wrong` for graded answers, so the warning is
    // the alert's destructive Delete. No chevron: it opens no page.

    /// The title, and what is stored under it. A button only while there is
    /// something to delete.
    private struct DeleteRow: View {
        let storedHistory: MoreHistoryModel.StoredHistory
        let delete: () -> Void

        var body: some View {
            if storedHistory.canBeDeleted {
                Button(action: delete) { label }
                    .buttonStyle(.plain)
            } else {
                label
            }
        }

        private var label: some View {
            VStack(alignment: .leading, spacing: 2) {
                Text(MoreCopy.deleteHistoryRow)
                    .typeStyle(.headline)
                    .foregroundStyle(storedHistory.canBeDeleted ? Midad.ink : Midad.inkFaint)
                Text(storedHistory.subtitle)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
            }
            .padding(.horizontal, Midad.space4)
            .padding(.vertical, Midad.space3)
            .frame(maxWidth: .infinity, minHeight: Midad.tapTarget, alignment: .leading)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
    }
}

#if DEBUG
#Preview("MoreYourDataSection · stored, nothing stored", traits: .sizeThatFitsLayout) {
    VStack(spacing: Midad.space6) {
        MoreYourDataSection(history: MoreHistoryModel(countStoredAnswers: { 2341 }, deleteAllHistory: {}))
        MoreYourDataSection(history: MoreHistoryModel(countStoredAnswers: { 0 }, deleteAllHistory: {}))
    }
    .padding(Midad.space4)
    .background(Midad.ground)
}
#endif
