// The answer sheet once a question is checked: the model's verdict, mistakes, typed diff, facts and tips, with Full table, Report an error, and the buttons at its foot.

import SarfQuiz
import SwiftUI

/// The answer sheet, as the model words it: the verdict and the line under it, the
/// pull bar's words (See why, or See the word), Full table when the word sits in a chart, a
/// parse card's mistakes, a typed miss's diff, the word's facts, the tips, and Report an error
/// after them; short or tall, as the student left it.
///
///     ✕ Not quite · 3 mistakes                       [Full table]
///     [ Mistakes (3) |  Details  ]
///     …
///     [ Quit ][ Continue ]
///
/// The gold button at its foot is the way to the mistakes until they have been looked at,
/// with a smaller Continue beside it, and Continue from then on:
///
///     wrong, not looked at    [ Continue ][ See 3 mistakes ]
///     open                    [ Quit ][ Continue ]
///     wrong, closed again     [ See mistakes ][ Continue ]
///     right                   [ Show details ][ Continue ]
///
/// Used by: the Quiz screen's bottom inset, once the question is checked.
struct QuizAnswerSheetSection: View {
    let sheet: QuizModel.AnswerSheetContent
    /// A parse card's missed rows; nil for a right answer or any other kind of question,
    /// whose sheet has the details alone.
    let mistakes: QuizModel.Mistakes?
    /// Whether the mistakes start with the whole word the picks make, from the settings.
    let showsWholeWord: Bool
    /// The missed rows with an Explain card to open.
    let explainedRows: Set<ParseAxis>
    /// Whether the student has looked at the mistakes: opened the sheet, or every row's card.
    let hasSeenTheMistakes: Bool
    /// Whether the student has opened the sheet to its tall height; a drag on the sheet,
    /// a tap on its pull bar and the buttons at its foot set it.
    @Binding var isTall: Bool
    /// How much of the screen the sheet may take, as the screen measures it.
    let room: AnswerSheetRoom
    /// What a tap on a mistake's line does: opens that row's Explain card.
    let openWhy: (ParseAxis) -> Void
    /// What Full table does with the sheet's chart: open the peek.
    let openFullTable: (QuizModel.FullTableChart) -> Void
    /// What Report an error, the details' last button, does: opens the report form.
    let report: () -> Void
    /// What Continue does: the next question, or Results.
    let continueOn: () -> Void
    /// What Quit, left of Continue, does: what the bar's ✕ does.
    let quit: () -> Void

    var body: some View {
        AnswerSheet(
            verdict: sheet.verdict,
            verdictWord: sheet.verdictWord,
            verdictNote: sheet.verdictNote,
            // The Mistakes tab names the rows and holds their tips.
            incorrectRows: mistakes == nil ? sheet.incorrectRows : nil,
            fullTable: sheet.fullTable.map { chart in
                AnswerSheetButton(QuizCopy.fullTable) { openFullTable(chart) }
            },
            diff: sheet.typedMiss.map { miss in
                AnswerDiff(typed: miss.typed, typedLabel: QuizCopy.typedLabel,
                           expected: miss.expected, expectedLabel: QuizCopy.expectedLabel,
                           marking: miss.differingClusters, note: miss.note)
            },
            facts: sheet.facts,
            tips: mistakes == nil ? sheet.tips : [],
            mistakes: mistakes.map(mistakesTab),
            endButton: IconAction(ReportWording.answerSheetButton, systemImage: ReportWording.questionIcon, action: report),
            foot: openFoot,
            closedFoot: closedFoot,
            height: isTall
                ? .tall(close: AnswerSheetButton(QuizCopy.hideTheExplanation) { isTall = false })
                : .short(open: AnswerSheetButton(sheet.seeMore) { isTall = true }),
            room: room)
    }

    // MARK: - The foot

    private var continueButton: AnswerSheetButton { AnswerSheetButton(sheet.continueLabel, action: continueOn) }

    /// The buttons while every block is in view. After a right answer the student opened,
    /// the button that showed the details hides them; ✕ at the top still quits.
    private var openFoot: AnswerSheetFoot {
        let hides = sheet.isCorrect && isTall
        return AnswerSheetFoot(side: hides ? opener(QuizCopy.hideDetails, opens: false)
                                           : AnswerSheetButton(QuizCopy.quit, action: quit),
                               main: continueButton)
    }

    /// The buttons of a closed sheet with more to show.
    private var closedFoot: AnswerSheetFoot {
        // A question with no rows is missed once.
        let count = mistakes?.count ?? 1
        if sheet.isCorrect {
            return AnswerSheetFoot(side: opener(QuizCopy.showDetails, opens: true), main: continueButton)
        } else if hasSeenTheMistakes {
            return AnswerSheetFoot(side: opener(QuizCopy.seeMistakesAgain(count), opens: true), main: continueButton)
        } else {
            return AnswerSheetFoot(side: continueButton, main: opener(QuizCopy.seeMistakes(count), opens: true))
        }
    }

    /// A button that opens or closes the sheet, with the spring its pull bar uses.
    private func opener(_ label: String, opens: Bool) -> AnswerSheetButton {
        AnswerSheetButton(label) {
            withAnimation(SheetDrag.settleMotion(reduceMotion: reduceMotion)) { isTall = opens }
        }
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - The Mistakes tab

    private func mistakesTab(_ mistakes: QuizModel.Mistakes) -> AnswerSheetMistakes {
        let content: AnswerSheetMistakes.Content = switch mistakes {
        case .one(let explanation):
            .one(rowName: explanation.rowName, contents: explanation.contents, tip: explanation.tip)
        case .several(let wholeWords, let lines):
            .several(
                wholeWords: showsWholeWord ? wholeWords.map {
                    AnswerSheetWholeWords(pickedHead: QuizCopy.yourAnswerMakes, rightHead: QuizCopy.theWordIs, words: $0)
                } : nil,
                lines: lines.map { line in
                    let axis = line.explanation.axis
                    return AnswerSheetMistakeLine(
                        name: line.explanation.rowName, found: line.found, words: line.words,
                        open: explainedRows.contains(axis) ? AnswerSheetButton(QuizCopy.why) { openWhy(axis) } : nil)
                })
        }
        return AnswerSheetMistakes(mistakesTab: QuizCopy.mistakesTab(mistakes.count), detailsTab: QuizCopy.detailsTab,
                                   content: content)
    }
}
