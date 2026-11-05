// The packages the app's tests import are linked into the tests as well as the
// app, so each one is a framework of its own that both load.

import Foundation
import Testing

struct PackageLinkTests {
    /// Linked into the app and its tests, a package is built as its own framework
    /// inside the app. Linked into the app alone, it is folded into the app's binary.
    ///
    /// ACCEPTED TRADE-OFF: this checks how Xcode builds the link, not a fact about
    /// the quiz. Nothing else fails when the link goes, because the tests also reach
    /// the packages through the app they run in.
    @Test(arguments: ["SarfCore", "SarfQuiz"])
    func eachPackageTheTestsImportIsItsOwnFramework(package: String) {
        let loaded = Bundle.allFrameworks.map(\.bundleURL.lastPathComponent)
        #expect(
            loaded.contains { $0.hasPrefix("\(package)_") && $0.hasSuffix("_PackageProduct.framework") },
            "\(package) is not a framework of its own. Loaded: \(loaded)")
    }
}
