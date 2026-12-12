// The shipped book's files as they are in the package, for tests that read a changed copy of the book.

import Foundation

/// One of the book's files, by its name: `matrix-form.json`.
///
/// Used by: TipBookCheckTests, BookWithNamedGaps.
func shippedBookFile(named name: String) throws -> Data {
    let folder = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Sources/SarfTips/Resources/Book")
    return try Data(contentsOf: folder.appending(path: name))
}
