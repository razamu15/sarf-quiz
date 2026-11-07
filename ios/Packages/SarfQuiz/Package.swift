// swift-tools-version: 6.0
//
// SarfQuiz: the quiz logic and the text that goes with it. It builds on
// SarfCore and has no UI and no app settings. So far it holds the names the
// screens label things with (Glossary), a quiz's setup and words (Models) and
// the English reading of each word (Meaning).

import PackageDescription

let package = Package(
    name: "SarfQuiz",
    // macOS 14 only so `swift test` can build the quiz run on the Mac: Observation needs it.
    platforms: [.iOS(.v18), .macOS(.v14)],
    products: [
        .library(name: "SarfQuiz", targets: ["SarfQuiz"]),
    ],
    dependencies: [
        .package(path: "../SarfCore"),
    ],
    targets: [
        .target(
            name: "SarfQuiz",
            dependencies: ["SarfCore"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "SarfQuizTests",
            dependencies: ["SarfQuiz", "SarfCore"],
            // JS dumps the Swift must match, bundled exactly as written (so .copy, not .process).
            // After changing this line, run `swift package clean`: what the old line laid out stays in .build.
            resources: [.copy("Fixtures")],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
