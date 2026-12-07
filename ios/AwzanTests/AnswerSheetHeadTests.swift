// The answer sheet's head: Full table beside the verdict, and under it at the accessibility text sizes, whole; and long readings scrolling there so Continue stays in the room.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct AnswerSheetHeadTests {
    @Test func fullTableStacksAtTheAccessibilitySizesOnly() {
        #expect(!AnswerSheetHead.stacksFullTable(at: .large))
        #expect(!AnswerSheetHead.stacksFullTable(at: .xxxLarge))
        #expect(AnswerSheetHead.stacksFullTable(at: .accessibility1))
        #expect(AnswerSheetHead.stacksFullTable(at: .accessibility5))
    }

    /// The head as a sheet 390pt wide lays it out, with ✓ Correct and Full table. ✓'s
    /// green is drawn nowhere else in the head, where ✕'s ink is close to Full table's.
    private func head(size: DynamicTypeSize) throws -> RenderedView {
        try RenderedView(
            AnswerSheetHead(
                verdict: .tick, verdictWord: "Correct", verdictNote: nil, openLine: nil, readingLine: nil,
                readingsOpacity: 1, readingsHiddenFromVoiceOver: false,
                fullTable: AnswerSheetButton("Full table") {}
            )
            .frame(width: 342)
            .environment(\.dynamicTypeSize, size)
        )
    }

    /// Where the verdict and Full table are drawn: the verdict in its colour, Full table
    /// by its border, the head's one `lineStrong`.
    private func bounds(size: DynamicTypeSize) throws -> (verdict: CGRect, fullTable: CGRect) {
        let drawn = try head(size: size)
        let verdict = try #require(drawn.bounds(of: VerdictMark.tick.color))
        let fullTable = try #require(drawn.bounds(of: Midad.lineStrong))
        return (verdict, fullTable)
    }

    @Test func atTheDefaultSizeFullTableIsBesideTheVerdict() throws {
        let drawn = try bounds(size: .large)
        #expect(drawn.fullTable.minX > drawn.verdict.maxX, "\(drawn)")
        #expect(drawn.fullTable.minY < drawn.verdict.maxY, "\(drawn)")
    }

    /// Side by side at the largest text, the verdict was squeezed to a few letters a
    /// line and Full table cut off at the sheet's edge.
    @Test func atTheLargestTextFullTableIsUnderTheVerdictAndWhole() throws {
        let drawn = try bounds(size: .accessibility5)
        #expect(drawn.fullTable.minY > drawn.verdict.maxY - 2, "\(drawn)")
        // Whole: as wide as the same button drawn on its own.
        let alone = try #require(RenderedView(
            Button {} label: { Label("Full table", systemImage: "square.grid.2x2") }
                .buttonStyle(.midadSmall)
                .fixedSize()
                .padding(Midad.space2)
                .environment(\.dynamicTypeSize, .accessibility5)
        ).bounds(of: Midad.lineStrong))
        #expect(abs(drawn.fullTable.width - alone.width) < 2, "\(drawn.fullTable) \(alone)")
    }

    /// At the largest text the open line holds whole, inside the sheet, and Full table
    /// stacks under it. The line is measured in a head with no Full table, where it is
    /// the one `inkMuted`, since Full table's ink edges come close to it.
    @Test func atTheLargestTextTheOpenLineHoldsAndFullTableIsUnderIt() throws {
        func head(fullTable: AnswerSheetButton?) throws -> RenderedView {
            try RenderedView(
                AnswerSheetHead(
                    verdict: .tick, verdictWord: "Correct", verdictNote: nil,
                    openLine: AnswerSheetButton("Drag up to see what went wrong") {}, readingLine: nil,
                    readingsOpacity: 1, readingsHiddenFromVoiceOver: false, fullTable: fullTable
                )
                .frame(width: 342)
                .environment(\.dynamicTypeSize, .accessibility5)
            )
        }
        let alone = try head(fullTable: nil)
        let line = try #require(alone.bounds(of: Midad.inkMuted))
        let verdict = try #require(alone.bounds(of: VerdictMark.tick.color))
        let fullTable = try #require(try head(fullTable: AnswerSheetButton("Full table") {}).bounds(of: Midad.lineStrong))
        #expect(line.minY > verdict.maxY - 2, "\(line) \(verdict)")
        #expect(fullTable.minY > line.maxY - 2, "\(fullTable) \(line)")
        #expect(line.maxX <= 342, "\(line)")
    }

    /// At the largest text the readings scroll with the details, so a tall sheet short of
    /// room keeps to its room and Continue stays in it, however long the readings run.
    @Test func atTheLargestTextLongReadingsLeaveContinueInTheRoom() throws {
        let readings = Array(repeating: "“they two (f) make (someone) write / will make (someone) write”", count: 3)
        let drawn = try RenderedView(
            AnswerSheet(
                verdict: .cross, verdictWord: "Not quite", verdictNote: nil, readings: readings,
                fullTable: AnswerSheetButton("Full table") {}, diff: nil,
                facts: AnswerSheetFacts(word: "تَنْصُرُ", source: "from نَصَرَ يَنْصُرُ · Form I", line: [], notes: []),
                tips: [], continueButton: AnswerSheetButton("") {},
                height: .tall(close: AnswerSheetButton("") {}), room: AnswerSheetRoom(short: nil, tall: 500)
            )
            .frame(width: 390)
            .environment(\.dynamicTypeSize, .accessibility5)
        )
        #expect(abs(drawn.size.height - 500) < 0.5, "\(drawn.size)")
        let continueFill = try #require(drawn.bounds(of: Midad.action))
        #expect(continueFill.maxY <= 500 && continueFill.minY > 250, "\(continueFill)")
    }
}
