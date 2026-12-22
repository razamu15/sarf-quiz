// What the student has covered, and the level they started from, kept on this device.

import Foundation
import Observation
import SarfQuiz

/// The one owner of the student's coverage. Nil means they were never asked, and then every
/// screen shows what it shows with no coverage; it never means everything is covered.
///
///     store.coverage                            nil
///     store.set(.startingPoint(for: .beginner), startingLevel: .beginner)
///     store.update { $0.cover(.present) }       past and present, saved
///     store.forget()                            nil again
///
/// Used by: AppModel (holds the one), the level question and the coverage lists (set it),
/// the sheet of what is not covered yet (updates it), Home and Practice (read it), the debug
/// row that forgets it; CoverageStoreTests.
@MainActor @Observable
final class CoverageStore {
    /// The name the coverage is kept under, as JSON. A stored name: never rename it.
    static let coverageKey = "coverage"
    /// The name the level is kept under, as its raw value. A stored name: never rename it.
    static let startingLevelKey = "coverage.startingLevel"

    /// What the student has covered; nil when they were never asked.
    private(set) var coverage: Coverage?
    /// The level they picked when they were asked; nil when they were not.
    private(set) var startingLevel: StudentLevel?

    @ObservationIgnored private let storage: any CoverageStorage

    // CHOICE: a stored coverage or level that can't be read is nil, so the student is asked
    // again rather than given a guess at what they covered.
    init(storage: any CoverageStorage) {
        self.storage = storage
        coverage = storage.storedText(forKey: Self.coverageKey)
            .flatMap { try? JSONDecoder().decode(Coverage.self, from: Data($0.utf8)) }
        startingLevel = storage.storedText(forKey: Self.startingLevelKey).flatMap(StudentLevel.init(rawValue:))
    }

    /// Saves the answer to the level question and the list after it.
    ///
    /// Used by: the coverage list's Start, the first time.
    func set(_ coverage: Coverage, startingLevel: StudentLevel) {
        self.startingLevel = startingLevel
        storage.setStoredText(startingLevel.rawValue, forKey: Self.startingLevelKey)
        set(coverage)
    }

    /// Saves a coverage and leaves the starting level as it was.
    ///
    /// Used by: the coverage list opened again from the app; set(_:startingLevel:), update(_:).
    func set(_ coverage: Coverage) {
        self.coverage = coverage
        storage.setStoredText(Self.json(coverage), forKey: Self.coverageKey)
    }

    /// Changes the coverage and saves it. Stops the app when there is none to change: only a
    /// student who has a coverage is shown a way to add to it.
    ///
    ///     update { $0.cover(.command) }
    ///
    /// Used by: the Add buttons of the sheet of what is not covered yet.
    func update(_ change: (inout Coverage) -> Void) {
        guard var changed = coverage else {
            preconditionFailure("there is no coverage to change; the student was never asked")
        }
        change(&changed)
        set(changed)
    }

    /// Forgets both, so the student counts as never asked.
    ///
    /// Used by: More's debug row.
    func forget() {
        coverage = nil
        startingLevel = nil
        storage.setStoredText(nil, forKey: Self.coverageKey)
        storage.setStoredText(nil, forKey: Self.startingLevelKey)
    }

    /// The coverage as JSON, its keys in order.
    ///
    /// Used by: set(_:).
    private static func json(_ coverage: Coverage) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        do {
            return String(decoding: try encoder.encode(coverage), as: UTF8.self)
        } catch {
            preconditionFailure("a coverage is lists of names, which always encode: \(error)")
        }
    }
}
