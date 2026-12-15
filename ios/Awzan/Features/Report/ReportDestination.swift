// Where a report is posted: a Google Form, by its response URL and its fields' entry ids.

import Foundation

/// A Google Form that takes reports, and which of its fields gets what.
///
///     https://docs.google.com/forms/d/e/<form id>/formResponse
///     entry.111 = category   entry.222 = details   entry.333 = note   entry.444 = version
///
/// Used by: ReportModel (posts to `current`), GoogleFormSender; ReportTests.
struct ReportDestination: Equatable {
    let formResponseURL: URL
    let categoryEntry: String
    let detailsEntry: String
    let noteEntry: String
    let versionEntry: String

    // FUTURE FIX, report form: nil until the owner creates the Google Form; then fill in
    // its formResponse URL and the four entry ids from the form's prefilled link.
    /// The form this build posts to, or nil when none is set up. Nil turns Send off.
    static let current: ReportDestination? = nil

    /// The report as the form's fields, in the order above.
    ///
    /// Used by: GoogleFormSender; ReportTests.
    func fields(for report: ProblemReport) -> [URLQueryItem] {
        [
            URLQueryItem(name: categoryEntry, value: ReportWording.sentName(of: report.category)),
            URLQueryItem(name: detailsEntry, value: ReportWording.details(of: report.subject).joined(separator: "\n")),
            URLQueryItem(name: noteEntry, value: report.note),
            URLQueryItem(name: versionEntry, value: MoreCopy.versionValue(report.appVersion)),
        ]
    }
}

/// Sends a report somewhere. The app's is GoogleFormSender; tests pass their own.
///
/// Used by: ReportModel.
protocol ReportSending: Sendable {
    func send(_ report: ProblemReport, to destination: ReportDestination) async throws
}

/// Posts a report to a Google Form as a filled-in response.
///
/// Used by: ReportModel, as its default sender.
struct GoogleFormSender: ReportSending {
    func send(_ report: ProblemReport, to destination: ReportDestination) async throws {
        var components = URLComponents()
        components.queryItems = destination.fields(for: report)
        var request = URLRequest(url: destination.formResponseURL)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = Data((components.percentEncodedQuery ?? "").utf8)
        let (_, response) = try await URLSession.shared.data(for: request)
        guard let status = (response as? HTTPURLResponse)?.statusCode, (200..<300).contains(status) else {
            throw URLError(.badServerResponse)
        }
    }
}
