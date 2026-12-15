// What the report form holds while it is open, and its sending.

import Foundation
import Observation

/// The form's state: the picked category, the note, and how sending went.
///
///     open → pick "Typo" → type a note → Send → sending → sent
///
/// Used by: ReportForm; ReportTests.
@MainActor @Observable
final class ReportModel {
    let subject: ReportSubject
    let appVersion: MoreModel.AppVersion?
    /// Nil until the student picks one; Send waits for it.
    var category: ReportCategory?
    var note = ""
    private(set) var sending: Sending = .notYet

    private let destination: ReportDestination?
    private let sender: ReportSending

    /// Where sending stands.
    enum Sending: Equatable {
        case notYet, inFlight, sent, failed
    }

    init(subject: ReportSubject, appVersion: MoreModel.AppVersion?,
         destination: ReportDestination? = ReportDestination.current, sender: ReportSending = GoogleFormSender()) {
        self.subject = subject
        self.appVersion = appVersion
        self.destination = destination
        self.sender = sender
    }

    /// False in a build with no form to post to; the form says so instead of failing on Send.
    var canEverSend: Bool { destination != nil }

    var canSend: Bool {
        canEverSend && category != nil && (sending == .notYet || sending == .failed)
    }

    /// Posts the report. Does nothing until a category is picked.
    func send() async {
        guard let destination, let category, canSend else { return }
        let report = ProblemReport(subject: subject, category: category,
                                   note: note.trimmingCharacters(in: .whitespacesAndNewlines), appVersion: appVersion)
        sending = .inFlight
        do {
            try await sender.send(report, to: destination)
            sending = .sent
        } catch {
            sending = .failed
        }
    }
}
