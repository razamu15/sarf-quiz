// What the block draws: the heading with the count after it, the Asked row with a tick per kind, the Not asked row only when a kind is not asked, the header alone when nothing is in scope, and the rows' labels in one column.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct SetupAsksBlockTests {
    private typealias Chip = SetupAsksBlock.NotAskedChip

    private static let firstOpenNotAsked = [Chip(label: "Iʿrāb", detail: "muḍāriʿ always marfūʿ"),
                                            Chip(label: "Voice", detail: "always maʿrūf")]

    private func block(heading: String = "This setup asks", figure: String = "≈ 1,400",
                       asked: [String] = ["Form", "Tense", "Who the doer can be"],
                       notAsked: [Chip] = SetupAsksBlockTests.firstOpenNotAsked,
                       askedLabel: String = "Asked", notAskedLabel: String = "Not asked",
                       nothing: Bool = false) throws -> RenderedView {
        try RenderedView(
            SetupAsksBlock(heading: heading, countFigure: figure, countUnit: "words", askedLabel: askedLabel,
                           notAskedLabel: notAskedLabel,
                           rows: nothing ? .nothing : .asking(asked: asked, notAsked: notAsked),
                           spokenSummary: "")
                .frame(width: 358)
                .background(Midad.ground))
    }

    /// Each kind asked has its own tick in `correct`.
    @Test func eachKindAskedIsTicked() throws {
        let one = try block(asked: ["Form"])
        let three = try block()
        let tick = one.area(of: Midad.correct, tolerance: 4)
        #expect(tick > 5, "\(tick)")
        #expect(abs(three.area(of: Midad.correct, tolerance: 4) - 3 * tick) < tick / 2,
                "\(tick) \(three.area(of: Midad.correct, tolerance: 4))")
    }

    /// Top to bottom: the header, the Asked row, the Not asked row; the count on the
    /// header's line, after the heading.
    @Test func itsPartsReadDownInOrder() throws {
        let drawn = try block()
        func part(_ changed: RenderedView) throws -> CGRect { try #require(drawn.difference(from: changed).bounds) }
        let heading = try part(block(heading: "What this setup asks"))
        let count = try part(block(figure: "≈ 1,500"))
        let asked = try part(block(asked: ["Forms", "Tense", "Who the doer can be"]))
        let notAsked = try part(block(notAsked: [Chip(label: "Mood", detail: "muḍāriʿ always marfūʿ"),
                                                 Self.firstOpenNotAsked[1]]))
        #expect(heading.maxX < count.minX && abs(heading.midY - count.midY) < 8, "\(heading) \(count)")
        #expect(heading.maxY < asked.minY && asked.maxY < notAsked.minY, "\(heading) \(asked) \(notAsked)")
    }

    /// The rows' labels share one column, and the chips start after it.
    @Test func theRowLabelsShareAColumn() throws {
        let drawn = try block()
        let askedLabel = try #require(drawn.difference(from: block(askedLabel: "Xsked")).bounds)
        let notAskedLabel = try #require(drawn.difference(from: block(notAskedLabel: "Xot asked")).bounds)
        let asked = try #require(drawn.difference(from: block(asked: ["Forms", "Tense", "Who the doer can be"])).bounds)
        #expect(abs(askedLabel.minX - notAskedLabel.minX) < 1, "\(askedLabel) \(notAskedLabel)")
        #expect(asked.minX > notAskedLabel.maxX, "\(notAskedLabel) \(asked)")
    }

    /// With every kind asked there is no Not asked row.
    @Test func withEveryKindAskedThereIsNoNotAskedRow() throws {
        let both = try block()
        let askedOnly = try block(notAsked: [])
        #expect(both.size.height > askedOnly.size.height + 15, "\(both.size) \(askedOnly.size)")
        #expect(try askedOnly.difference(from: block(notAsked: [], notAskedLabel: "Xot asked")).area == 0)
    }

    /// Nothing in scope: the header alone, with no tick.
    @Test func nothingInScopeIsTheHeaderAlone() throws {
        let empty = try block(figure: "Nothing", nothing: true)
        #expect(!empty.contains(Midad.correct, tolerance: 4))
        #expect(try block().size.height > empty.size.height + 40)
    }

    /// A long setup wraps its chips onto more lines rather than running past the edge.
    @Test func aLongSetupWraps() throws {
        let short = try block(notAsked: [Self.firstOpenNotAsked[1]])
        let long = try block(notAsked: [Chip(label: "Form", detail: "always I"), Chip(label: "Tense", detail: "always māḍī"),
                                        Chip(label: "Iʿrāb", detail: "iʿrāb needs the muḍāriʿ in more than one state"),
                                        Chip(label: "Voice", detail: "always maʿrūf")])
        #expect(long.size.width == short.size.width)
        #expect(long.size.height > short.size.height + 20, "\(short.size) \(long.size)")
    }
}
