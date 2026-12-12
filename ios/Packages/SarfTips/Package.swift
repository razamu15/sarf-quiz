// swift-tools-version: 6.0
//
// SarfTips: everything about tips. The sentence a wrong answer gets, which
// mistake gets which sentence, and the page for reading and editing them. The
// README says how the book's files are written.

import PackageDescription

let package = Package(
    name: "SarfTips",
    // macOS 14 because SarfQuiz asks for it, so `swift test` runs on the Mac.
    platforms: [.iOS(.v18), .macOS(.v14)],
    products: [
        .library(name: "SarfTips", targets: ["SarfTips"]),
    ],
    dependencies: [
        .package(path: "../SarfCore"),
        .package(path: "../SarfQuiz"),
    ],
    targets: [
        .target(
            name: "SarfTips",
            dependencies: ["SarfCore", "SarfQuiz"],
            // The book, bundled exactly as written (so .copy, not .process).
            resources: [.copy("Resources/Book")],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "SarfTipsTests",
            dependencies: ["SarfTips", "SarfQuiz", "SarfCore"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
