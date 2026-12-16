// What the rows draw: the Asked row with a tick per kind, the Not asked row only when a kind is not asked, why and the picks when the setup can't start, and the rows' labels in one column.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct SetupAsksBlockTests {
    private typealias Chip = SetupAsksBlock.NotAskedChip

    private static let firstOpenNotAsked = [Chip(label: "Iʿrāb", detail: "muḍāriʿ always marfūʿ"),
                                            Chip(label: "Voice", detail: "always maʿrūf")]

    private func block(asked: [String] = ["Form", "Tense", "Pronoun"],
                       notAsked: [Chip] = SetupAsksBlockTests.firstOpenNotAsked,
                       askedLabel: String = "Asked", notAskedLabel: String = "Not asked",
                       cannotStart why: String? = nil) throws -> RenderedView {
        try RenderedView(
            SetupAsksBlock(askedLabel: askedLabel, notAskedLabel: notAskedLabel,
                           rows: why.map { .cannotStart(why: $0, picks: Self.picks) }
                               ?? .asking(asked: asked, notAsked: notAsked))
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

    /// Top to bottom: the Asked row, then the Not asked row.
    @Test func itsRowsReadDownInOrder() throws {
        let drawn = try block()
        func part(_ changed: RenderedView) throws -> CGRect { try #require(drawn.difference(from: changed).bounds) }
        let asked = try part(block(asked: ["Forms", "Tense", "Pronoun"]))
        let notAsked = try part(block(notAsked: [Chip(label: "Mood", detail: "muḍāriʿ always marfūʿ"),
                                                 Self.firstOpenNotAsked[1]]))
        #expect(asked.maxY < notAsked.minY, "\(asked) \(notAsked)")
    }

    /// The rows' labels share one column, and the chips start after it.
    @Test func theRowLabelsShareAColumn() throws {
        let drawn = try block()
        let askedLabel = try #require(drawn.difference(from: block(askedLabel: "Xsked")).bounds)
        let notAskedLabel = try #require(drawn.difference(from: block(notAskedLabel: "Xot asked")).bounds)
        let asked = try #require(drawn.difference(from: block(asked: ["Forms", "Tense", "Pronoun"])).bounds)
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

    private static let picks = [SetupAsksBlock.PicksRow(label: "Question", pills: [PillLabel("Break down the word")]),
                                SetupAsksBlock.PicksRow(label: "Charts", pills: [PillLabel("No tense ticked")])]

    /// A setup that can't start: its sentence, then a row per card, with no tick and no
    /// Asked or Not asked row.
    @Test func aSetupThatCantStartShowsWhyAndThePicks() throws {
        let why = "You can't start this quiz yet: no tense is selected."
        let empty = try block(cannotStart: why)
        #expect(!empty.contains(Midad.correct, tolerance: 4))
        #expect(try empty.difference(from: block(askedLabel: "Xsked", notAskedLabel: "Xot asked", cannotStart: why)).area == 0)
        #expect(try empty.difference(from: block(cannotStart: "Xou can't start this quiz yet: no tense is selected.")).area > 0)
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
