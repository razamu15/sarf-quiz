// The debug section's Seed history row: one tap writes a batch of past sessions. Only in a debug build.

#if DEBUG
import Foundation
import SwiftUI

/// Where the row's batch is.
///
///     idle                   nothing run yet
///     running(12, of 40)     sessions done, sessions there are
///     finished(summary)      what the last batch wrote
///     failed(reason)         the batch stopped
///
/// Used by: the Seed history row, its wording.
enum SeedHistoryState: Equatable {
    case idle
    case running(done: Int, of: Int)
    case finished(SeedSummary)
    case failed(reason: String)

    /// Whether a batch is being written, so a second tap waits.
    ///
    /// Used by: the Seed history row.
    var isRunning: Bool {
        switch self {
        case .running: true
        case .idle, .finished, .failed: false
        }
    }
}

/// What the Seed history row needs: the seeder, and a way to tell More's stored
/// count that history changed.
///
/// Used by: MoreModel (holds it in a debug build), the Seed history row.
@MainActor
struct DebugHistorySeeding {
    let seeder: DebugHistorySeeder
    /// Counts the stored questions again, so Delete my history shows what was added.
    let storedHistoryChanged: () -> Void

    /// The seed of the first batch. Each later tap adds one, so a second batch differs.
    static let firstBatchSeed: UInt64 = 20_261_130

    /// Writes batch number `batch` as of now, then refreshes the stored count
    /// whether or not the batch finished.
    ///
    /// Used by: the Seed history row.
    func seed(batch: Int, progress: (_ done: Int, _ total: Int) -> Void) async throws -> SeedSummary {
        defer { storedHistoryChanged() }
        return try await seeder.seed(seed: Self.firstBatchSeed &+ UInt64(batch), now: Date.now, progress: progress)
    }
}

/// "Seed history" and what its last batch did. A tap starts a batch; the row
/// waits while it runs, and a tap after it adds another.
///
/// Used by: MoreDebugSection.
struct SeedHistoryRow: View {
    let seeding: DebugHistorySeeding

    @State private var state: SeedHistoryState = .idle
    /// Batches started since the screen appeared; each takes the next seed.
    @State private var batchesStarted = 0

    var body: some View {
        Button(action: startBatch) {
            VStack(alignment: .leading, spacing: 2) {
                Text(MoreDebugCopy.seedHistoryRow)
                    .typeStyle(.headline)
                    .foregroundStyle(state.isRunning ? Midad.inkFaint : Midad.ink)
                Text(state.subtitle)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
            }
            .padding(.horizontal, Midad.space4)
            .padding(.vertical, Midad.space3)
            .frame(maxWidth: .infinity, minHeight: Midad.tapTarget, alignment: .leading)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .disabled(state.isRunning)
    }

    /// Writes the next batch, showing how far it is as it goes.
    private func startBatch() {
        let batch = batchesStarted
        batchesStarted += 1
        state = .running(done: 0, of: SeedScript.sessionCount)
        Task {
            do {
                let summary = try await seeding.seed(batch: batch) { done, total in
                    state = .running(done: done, of: total)
                }
                state = .finished(summary)
            } catch {
                state = .failed(reason: error.localizedDescription)
            }
        }
    }
}
#endif
