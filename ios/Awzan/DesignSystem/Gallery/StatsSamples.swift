// The sample numbers the Stats components' gallery pages and previews draw.

/// Fixed sample data for the stats pages: the tiles, mistake cards, a map and a pronoun chart.
///
/// Used by: StatsComponentsBench, the previews of StatTileGrid, MistakeCard, AccuracyMap and PronounChart.
enum StatsSamples {
    static let overviewTiles = [
        StatTile("41", caption: "quizzes"),
        StatTile("2,341", caption: "questions"),
        StatTile("78%", caption: "accuracy"),
    ]

    /// Three tiles, the accuracy not yet known.
    static let newStudentTiles = [
        StatTile("3", caption: "quizzes"),
        StatTile("27", caption: "questions"),
        StatTile.absent("—", caption: "accuracy"),
    ]

    /// A picked mistake with its word and its tip.
    static let voiceMistake = MistakeCard.Content(
        category: "Voice", count: "14×", share: "of 38 voice mistakes",
        said: .terms("maʿrūf"), was: .terms("majhūl"),
        example: MistakeCard.Example(word: "يُنْصَرُ", whereFrom: "Form I · muḍāriʿ · هُوَ"),
        tip: "A majhūl muḍāriʿ opens on a ḍamma, يُـ, and has a fatḥa before its last letter.",
        spoken: "Voice: said maʿrūf, was majhūl. 14 times, of 38 voice mistakes.")

    /// A many-pick mistake, with its word and its tip.
    static let doerMistake = MistakeCard.Content(
        category: "Pronoun", count: "9×", share: "of 31 pronoun mistakes",
        said: .terms("she"), was: .terms("she and you (m)"),
        example: MistakeCard.Example(word: "تَنْصُرُ", whereFrom: "Form I · muḍāriʿ · هِيَ"),
        tip: "تَـ opens the muḍāriʿ of both هِيَ and أَنْتَ: tick both.",
        spoken: "Doer: said she, was she and you (m). 9 times, of 31 doer mistakes.")

    /// A written mistake: Arabic on both sides, no word shown, no tip.
    static let writeMistake = MistakeCard.Content(
        category: "Write", count: "4×", share: "of 12 write mistakes",
        said: .arabic("يَنْصُرُ"), was: .arabic("يَنْصُرَ"), example: nil, tip: nil,
        spoken: "Write: said يَنْصُرُ, was يَنْصُرَ. 4 times, of 12 write mistakes.")

    static let mapColumns = ["I", "II", "IV", "VII", "X"]

    /// Five kinds of question over five forms: strong, weak, too few and unanswered squares.
    static let mapRows = [
        AccuracyMap.Row(label: "Form", cells: [measured(94), measured(90), measured(71), .unanswered, measured(86)]),
        AccuracyMap.Row(label: "Tense", cells: [measured(96), measured(93), measured(89), measured(90), measured(92)]),
        AccuracyMap.Row(label: "Iʿrāb", cells: [measured(84), measured(79), measured(62), tooFew, measured(70)]),
        AccuracyMap.Row(label: "Voice", cells: [measured(58), measured(74), measured(69), measured(41), measured(72)]),
        AccuracyMap.Row(label: "Pronoun", cells: [measured(81), measured(76), measured(70), measured(66), tooFew]),
    ]

    /// A new student's map: every square answered too few times.
    static let newStudentMapRows = [
        AccuracyMap.Row(label: "Voice", cells: [tooFew, tooFew, .unanswered, .unanswered, .unanswered]),
    ]

    /// The pronoun chart, the second person's duals the weakest.
    static let pronounRows = [
        PronounChart.Row(label: "3rd m", squares: [square("هُوَ", 88), square("هُمَا", 71), square("هُمْ", 83)]),
        PronounChart.Row(label: "3rd f", squares: [square("هِيَ", 64), square("هُمَا", 70), square("هُنَّ", 79)]),
        PronounChart.Row(label: "2nd m", squares: [square("أَنْتَ", 61), square("أَنْتُمَا", 52), square("أَنْتُمْ", 77)]),
        PronounChart.Row(label: "2nd f", squares: [square("أَنْتِ", 74), square("أَنْتُمَا", nil), square("أَنْتُنَّ", 80)]),
        PronounChart.Row(label: "1st", squares: [square("أَنَا", 90), nil, square("نَحْنُ", 86)]),
    ]

    static let numberHeads = ["singular", "dual", "plural"]

    @MainActor static var key: AccuracyMapKey { AccuracyMapKey(weak: "weak", strong: "strong (90%+)", tooFew: "under 10 answers") }

    /// A measured square at `percent`.
    private static func measured(_ percent: Int) -> AccuracyCell {
        .measured(fraction: Double(percent) / 100, percentText: "\(percent)", spoken: "\(percent)% right")
    }

    private static let tooFew = AccuracyCell.tooFew(spoken: "only 4 answers")

    /// A pronoun at `percent`, or too few answers when nil.
    private static func square(_ arabic: String, _ percent: Int?) -> PronounChart.Square {
        guard let percent else { return PronounChart.Square(arabic: arabic, cell: tooFew) }
        return PronounChart.Square(arabic: arabic, cell: .measured(fraction: Double(percent) / 100,
                                                                   percentText: "\(percent)%",
                                                                   spoken: "\(percent)% right"))
    }
}
