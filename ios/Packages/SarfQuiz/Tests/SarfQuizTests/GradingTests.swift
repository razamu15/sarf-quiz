// grade() on picks: one pick takes any right option, many picks exactly the right set, for a choice and a parse row alike; picks are saved in the order shown.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private typealias Samples = QuestionSamples

private let answeredAt = Date(timeIntervalSince1970: 1_793_784_600)   // 2026-11-04 09:30 UTC

/// Every set of keys the screen can send from these options: each one alone
/// where one pick is asked, every set but the empty one where many are. Four
/// options give 4 and 15.
///
/// Used by: the tests below, to grade every pick there is.
private func everyPick(of options: [AnswerOption], by rule: SelectionRule) -> [Set<OptionKey>] {
    switch rule {
    case .one:
        return options.map { [$0.key] }
    case .many:
        let everySet = options.reduce(into: [Set<OptionKey>()]) { picks, option in
            picks += picks.map { $0.union([option.key]) }
        }
        return everySet.filter { !$0.isEmpty }
    }
}

/// The three sample questions answered by picking from options.
///
/// Used by: the choice tests below.
private func choiceSamples() throws -> [Question] {
    [try Samples.fromMeaning(), try Samples.derivedPick(), try Samples.derivedKind()]
}

/// A question's options, or nil if it isn't a choice.
///
/// Used by: the choice tests below.
private func choiceOptions(of question: Question) -> [AnswerOption]? {
    guard case .choice(_, let options) = question.response else { return nil }
    return options
}

// CHOICE: a choice's exact set match and shown order are tested on several
// picks too, which a one-pick question can't be sent.
/// The same question asked with tick boxes. No kind is asked that way today,
/// but the screen and grade() both take it.
///
/// Used by: the choice tests below, for picks of more than one option.
private func withTickBoxes(_ question: Question) throws -> Question {
    Question(category: question.category, wordSpec: question.wordSpec, prompt: question.prompt,
             response: .choice(selectionRule: .many, options: try #require(choiceOptions(of: question))),
             feedback: question.feedback)
}

// CHOICE: a real word with two right answers, so picking one of them is tested
// both ways. Every other choice sample has one right option.
/// مُشْتَقّ, from اِشْتَقَّ "to derive", asked with one pick or with tick boxes:
/// it is both the ism fāʿil and the ism mafʿūl, so two options are right.
///
/// Used by: the choice tests below.
private func bothParticiples(by selectionRule: SelectionRule) throws -> Question {
    let root = try #require(try LexiconService.load().root(forKey: "شقق"), "شقق is not in the lexicon")
    return Question(
        category: .derivedKind,
        // Drawn as the ism fāʿil; the ism mafʿūl is spelled the same.
        wordSpec: WordSpec(root: root, form: .viii, position: .derivedNoun(type: .ismFail)),
        prompt: .derivedWord(text: "مُشْتَقّ", gloss: "to derive"),
        response: .choice(selectionRule: selectionRule, options: [
            AnswerOption(key: .derivedNounType(.masdar), wordSpec: nil, isCorrect: false, governingParticle: nil),
            AnswerOption(key: .derivedNounType(.ismFail), wordSpec: nil, isCorrect: true, governingParticle: nil),
            AnswerOption(key: .derivedNounType(.ismMaful), wordSpec: nil, isCorrect: true, governingParticle: nil),
        ]),
        feedback: Feedback(readings: ["one who derives", "that which is derived"], word: "مُشْتَقّ",
                           citation: "اِشْتَقَّ يَشْتَقُّ", facts: [.formVIII, .ismFail, .ismMaful], notes: []))
}

/// يُكْتَبُ, which Form I and Form IV spell alike, so its one-pick Form row
/// marks both; and its Voice row, which many picks answer.
///
/// Used by: the one-pick row test below.
private func yuktabuCard() throws -> Question {
    let root = try #require(try LexiconService.load().root(forKey: "كتب"), "كتب is not in the lexicon")
    let shape = try #require(ChartShape(tense: .mudari, voice: .majhul, mood: .raf))
    return Question(
        category: .parse,
        wordSpec: WordSpec(root: root, form: .i, position: .chartCell(shape: shape, slot: .p3ms)),
        prompt: .word(text: "يُكْتَبُ", gloss: "to write"),
        response: .parse(rows: [
            AxisRow(axis: .form, selectionRule: .one, options: [
                AnswerOption(key: .form(.i), wordSpec: nil, isCorrect: true, governingParticle: nil),
                AnswerOption(key: .form(.ii), wordSpec: nil, isCorrect: false, governingParticle: nil),
                AnswerOption(key: .form(.iv), wordSpec: nil, isCorrect: true, governingParticle: nil),
            ]),
            AxisRow(axis: .voice, selectionRule: .many, options: [
                AnswerOption(key: .voice(.malum), wordSpec: nil, isCorrect: false, governingParticle: nil),
                AnswerOption(key: .voice(.majhul), wordSpec: nil, isCorrect: true, governingParticle: nil),
            ]),
        ]),
        feedback: Feedback(readings: ["he is being written / will be written",
                                      "he is being dictated to / will be dictated to"],
                           word: "يُكْتَبُ", citation: "كَتَبَ يَكْتُبُ",
                           facts: [.formI, .present, .majhul, .marfu, .doer("هُوَ", "he")], notes: []))
}

@Suite("Grading picks")
struct GradingTests {
    // MARK: A choice

    /// Every pick the screen can send from every sample's options, one at a time
    /// and with tick boxes, and from مُشْتَقّ's both ways: one pick is right when
    /// it is a right option, tick boxes only for exactly the right set, and each
    /// is saved in the order the options were shown.
    @Test func aChoiceIsRightByItsSelectionRule() throws {
        let questions = try choiceSamples().flatMap { [$0, try withTickBoxes($0)] }
            + [try bothParticiples(by: .one), try bothParticiples(by: .many)]
        for question in questions {
            guard case .choice(let rule, let options) = question.response else {
                Issue.record("a choice sample is a choice"); continue
            }
            let right = Set(options.filter(\.isCorrect).map(\.key))
            for pick in everyPick(of: options, by: rule) {
                let answer = grade(question, .choice(picked: pick), answeredAt: answeredAt)
                let isRight = switch rule {
                case .one:  right.isSuperset(of: pick)
                case .many: pick == right
                }
                #expect(answer.isCorrect == isRight, "\(question.category) \(rule) \(pick)")
                #expect(answer.given == .choice(picked: options.map(\.key).filter(pick.contains)))
                #expect(answer.question == question)
                #expect(answer.answeredAt == answeredAt)
            }
        }
    }

    /// مُشْتَقّ is both participles. With tick boxes, either one alone is wrong;
    /// both are right.
    @Test func oneOfTwoRightOptionsIsWrongWithTickBoxes() throws {
        let question = try bothParticiples(by: .many)
        #expect(!grade(question, .choice(picked: [.derivedNounType(.ismFail)]), answeredAt: answeredAt).isCorrect)
        #expect(!grade(question, .choice(picked: [.derivedNounType(.ismMaful)]), answeredAt: answeredAt).isCorrect)
        let both: Set<OptionKey> = [.derivedNounType(.ismFail), .derivedNounType(.ismMaful)]
        #expect(grade(question, .choice(picked: both), answeredAt: answeredAt).isCorrect)
    }

    /// مُشْتَقّ is both participles. Asked with one pick, either one is right and
    /// the maṣdar is wrong.
    @Test func eitherOfTwoRightOptionsIsRightInOnePick() throws {
        let question = try bothParticiples(by: .one)
        #expect(grade(question, .choice(picked: [.derivedNounType(.ismFail)]), answeredAt: answeredAt).isCorrect)
        #expect(grade(question, .choice(picked: [.derivedNounType(.ismMaful)]), answeredAt: answeredAt).isCorrect)
        #expect(!grade(question, .choice(picked: [.derivedNounType(.masdar)]), answeredAt: answeredAt).isCorrect)
    }

    /// The meaning sample, with tick boxes, shows تَنْصُرْ, نُصِرَتْ, تُنْصَرَ,
    /// تُنْصَرُ. Picked in any order, two of them are saved as shown.
    @Test func aChoiceSavesItsPicksInTheOrderShown() throws {
        let answer = grade(try withTickBoxes(try Samples.fromMeaning()),
                           .choice(picked: [.word("تُنْصَرُ"), .word("نُصِرَتْ")]), answeredAt: answeredAt)
        #expect(answer.given == .choice(picked: [.word("نُصِرَتْ"), .word("تُنْصَرُ")]))
        #expect(!answer.isCorrect)
    }

    /// With tick boxes, the right option with a wrong one is wrong. One at a
    /// time, a wrong option is wrong and the right one is right.
    @Test func aRightOptionWithAWrongOneIsWrong() throws {
        let question = try Samples.derivedKind()
        let rightAndWrong: Set<OptionKey> = [.derivedNounType(.ismFail), .derivedNounType(.masdar)]
        #expect(!grade(try withTickBoxes(question), .choice(picked: rightAndWrong), answeredAt: answeredAt).isCorrect)
        #expect(!grade(question, .choice(picked: [.derivedNounType(.masdar)]), answeredAt: answeredAt).isCorrect)
        #expect(grade(question, .choice(picked: [.derivedNounType(.ismFail)]), answeredAt: answeredAt).isCorrect)
    }

    // MARK: A parse card

    /// Every pick the screen can send in each row, the other rows right: the row
    /// is right for exactly its right chips, the others stay right, and the card
    /// goes with the row. Each answer keeps the card and the time it was given.
    @Test func eachParseRowIsRightForExactlyItsRightChips() throws {
        let card = try Samples.parseCard()
        let rows = try #require(parseRows(of: card))
        for row in rows {
            for pick in everyPick(of: row.options, by: row.selectionRule) {
                var picked = rightPicks(for: rows)
                picked[row.axis] = pick
                let answer = grade(card, .parse(picked: picked), answeredAt: answeredAt)
                let judged = try #require(rowJudgements(of: answer))
                let rowIsRight = pick == Set(row.correctKeys)
                #expect(judged.map(\.axis) == rows.map(\.axis))
                for judgement in judged {
                    #expect(judgement.isCorrect == (judgement.axis == row.axis ? rowIsRight : true),
                            "\(row.axis) \(pick)")
                }
                #expect(answer.isCorrect == rowIsRight)
                #expect(answer.question == card && answer.answeredAt == answeredAt)
            }
        }
    }

    /// Every pick the screen can send in every row at once, 6,075 cards: one
    /// judgement per row in card order, each right for exactly its chips and
    /// saved as shown, and the card right only when every row is.
    @Test func aParseCardIsRightOnlyWhenEveryRowIs() throws {
        let card = try Samples.parseCard()
        let rows = try #require(parseRows(of: card))
        // One pick per row, in card order, for every way of answering the card.
        let cards = rows.reduce(into: [[Set<OptionKey>]]([[]])) { cards, row in
            cards = cards.flatMap { picks in everyPick(of: row.options, by: row.selectionRule).map { picks + [$0] } }
        }
        // form 3 · tense 3 · mood 15 · voice 3 · doer 15
        #expect(cards.count == 6_075)
        var wrongVerdicts = 0
        for picks in cards {
            let picked = Dictionary(uniqueKeysWithValues: zip(rows.map(\.axis), picks))
            let answer = grade(card, .parse(picked: picked), answeredAt: answeredAt)
            let expected = zip(rows, picks).map { row, pick in
                AxisJudgement(axis: row.axis, picked: row.options.map(\.key).filter(pick.contains),
                              isCorrect: pick == Set(row.correctKeys))
            }
            if rowJudgements(of: answer) != expected || answer.isCorrect != expected.allSatisfy(\.isCorrect) {
                wrongVerdicts += 1
            }
        }
        #expect(wrongVerdicts == 0)
    }

    /// يُكْتَبُ's Form row takes one pick and marks I and IV: either alone is
    /// right, saved as picked; a wrong form is wrong.
    @Test func eitherRightChipAnswersAOnePickRow() throws {
        let card = try yuktabuCard()
        for form in [VerbForm.i, .iv] {
            let answer = grade(card, .parse(picked: [.form: [.form(form)], .voice: [.voice(.majhul)]]),
                               answeredAt: answeredAt)
            #expect(rowJudgements(of: answer)?.first == AxisJudgement(axis: .form, picked: [.form(form)], isCorrect: true))
            #expect(answer.isCorrect, "\(form.name)")
        }
        let formII = grade(card, .parse(picked: [.form: [.form(.ii)], .voice: [.voice(.majhul)]]), answeredAt: answeredAt)
        #expect(rowJudgements(of: formII)?.first == AxisJudgement(axis: .form, picked: [.form(.ii)], isCorrect: false))
        #expect(!formII.isCorrect)
    }

    /// تَنْصُرُ's doer row wants هِيَ and أَنْتَ. One of them alone is wrong; both,
    /// picked أَنْتَ first, are right and saved هِيَ first, as shown.
    @Test func theDoerRowWantsEveryReading() throws {
        let card = try Samples.parseCard()
        var picked = rightPicks(for: try #require(parseRows(of: card)))
        picked[.doer] = [.pronounSlot(.p3fs)]
        let half = grade(card, .parse(picked: picked), answeredAt: answeredAt)
        #expect(rowJudgements(of: half)?.last == AxisJudgement(axis: .doer, picked: [.pronounSlot(.p3fs)], isCorrect: false))
        picked[.doer] = [.pronounSlot(.p2ms), .pronounSlot(.p3fs)]
        let both = grade(card, .parse(picked: picked), answeredAt: answeredAt)
        #expect(rowJudgements(of: both)?.last
            == AxisJudgement(axis: .doer, picked: [.pronounSlot(.p3fs), .pronounSlot(.p2ms)], isCorrect: true))
        #expect(both.isCorrect)
    }
}
