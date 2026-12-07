// The Write the word row's report, docs/tips/produce.md: which tip each word gets when its ending, its vowels or its letters are typed wrongly.

import SarfCore
@testable import SarfQuiz

/// The Write the word row's report. Each word is read three times: once for a
/// miss at the end, once for other vowels before it, once for other letters.
///
///     يَكْتُبُ, its ending missed   →   produceRafDamma, in cell "ending · muḍāriʿ marfūʿ · 3ms · salim"
///
/// Used by: ProduceTipGridTests.
enum ProduceTipReport {
    /// The row's tips, in the order the report lists them.
    static let tips: [Tip] = [
        .produceRafDamma, .produceRafNaqisBare, .produceNunKept, .produceNunAlNiswa, .produceNasbFatha,
        .produceNasbNaqis, .produceNunDropped, .produceJazmSukun, .produceJazmHollow, .produceJazmDoubled,
        .produceJazmNaqisDrops, .produceMadiTa, .produceMadiHuwaFatha, .produceMadiHiyaSukun,
        .produceMadiHumWawAlif, .doerMadiHuwaDefective, .doerMadiHuma, .doerMadiHumaDefective,
        .doerMadiHumaFeminine, .doerMadiHunna, .doerMadiAntuma, .doerMadiAntum, .doerMadiAntunna, .doerMadiNahnu,
        .produceAmrEndsAsMajzum,
        .produceMudariFormIVowels, .produceMudariFormsIIToIVVowels, .produceMudariFormsVAndVIVowels,
        .produceMudariFormsVIIToXVowels, .produceMudariMajhulVowels, .produceMudariPrefixVowel,
        .produceMadiFormIVowels, .produceMadiFormsIIToVIVowels, .produceMadiFormsVIIToXVowels,
        .produceMadiMajhulVowels, .produceMadiFirstVowel, .produceAmrFormIVowels, .produceAmrDropsThePrefix,
        .produceAmrFormIVVowels, .produceAmrFormsVIIToXVowels,
        .produceFormIILetters, .produceFormIIILetters, .produceFormIVLetters, .produceFormVLetters,
        .produceFormVILetters, .produceFormVIILetters, .produceFormVIIILetters, .produceFormXLetters,
    ]

    /// The whole report.
    ///
    /// Used by: ProduceTipGridTests.
    static func text(of words: [ChartWord]) -> String {
        let landings = landings(of: words)
        let reached = Set(landings.map(\.cellName))
        return TipGridReport.text(
            title: "Write the word: tips",
            about: [
                "The tip each word of the lexicon gets when it is typed wrongly, read from the grids in",
                "`Tips/Tables/ProduceTips*.swift` and the engine. Each word counts three times: once in the ending",
                "grid for its tense and mood, once in the vowel grid for its tense and voice, once in the letters",
                "grid. Written by `ProduceTipGridTests`; rewrite it with",
                "`AWZAN_WRITE_TIPS=1 swift test --filter ProduceTip`.",
            ],
            tips: tips,
            landings: landings,
            noneCellsNoWordReaches: noneCellNames().filter { !reached.contains($0) })
    }

    /// The three cells each word lands on, in the words' order.
    ///
    /// Used by: text(of:); ProduceTipGridTests.
    static func landings(of words: [ChartWord]) -> [TipLanding] {
        words.flatMap { word in
            let shown = "\(word.root.key) · \(word.form.name) · \(chart(word.shape)) · \(word.slot.rawValue): \(word.spelling)"
            let verbType = word.root.verbType
            let cells: [(String, TipCell?)] = [
                (endingCellName(word.shape, word.slot, verbType), ProduceTips.endingCell(on: word.wordSpec)),
                (vowelsCellName(word.shape.tense, word.shape.voice, word.form, verbType),
                 ProduceTips.vowelsCell(on: word.wordSpec)),
                (lettersCellName(word.form, verbType), ProduceTips.lettersByForm[word.form]?[verbType]),
            ]
            return cells.map { name, cell in
                TipLanding(word: word, cellName: cell == nil ? "not written: \(name)" : name,
                           tip: cell?.tip(for: word.slot), shown: shown)
            }
        }
    }

    /// "muḍāriʿ maʿrūf marfūʿ"; the amr has no voice to name.
    private static func chart(_ shape: ChartShape) -> String {
        guard shape.tense != .amr else { return shape.tense.term.english }
        let mood = shape.mood.map { " \($0.term.english)" } ?? ""
        return "\(shape.tense.term.english) \(shape.voice.term.english)\(mood)"
    }

    /// "ending · muḍāriʿ marfūʿ · 3ms · salim": the ending grids are by tense and mood.
    private static func endingCellName(_ shape: ChartShape, _ slot: PronounSlot, _ verbType: VerbType) -> String {
        let mood = shape.mood.map { " \($0.term.english)" } ?? ""
        return "ending · \(shape.tense.term.english)\(mood) · \(slot.rawValue) · \(verbType.rawValue)"
    }

    /// "vowels · muḍāriʿ maʿrūf · Form I · salim": the vowel grids are by tense and voice.
    private static func vowelsCellName(_ tense: Tense, _ voice: Voice, _ form: VerbForm, _ verbType: VerbType) -> String {
        let chart = tense == .amr ? tense.term.english : "\(tense.term.english) \(voice.term.english)"
        return "vowels · \(chart) · \(form.name) · \(verbType.rawValue)"
    }

    /// "letters · Form II · salim".
    private static func lettersCellName(_ form: VerbForm, _ verbType: VerbType) -> String {
        "letters · \(form.name) · \(verbType.rawValue)"
    }

    /// Every cell of every grid that gives no tip, named as the cell names above name it.
    private static func noneCellNames() -> [String] {
        var names: [String] = []
        // The maʿrūf chart of each tense and mood stands for the grid: the ending grids are the same in both voices.
        let endings: [(ChartShape?, [PronounSlot: [VerbType: TipCell]])] = [
            (ChartShape(tense: .madi, voice: .malum, mood: nil), ProduceTips.endingInMadi),
            (ChartShape(tense: .mudari, voice: .malum, mood: .raf), ProduceTips.endingInMarfu),
            (ChartShape(tense: .mudari, voice: .malum, mood: .nasb), ProduceTips.endingInMansub),
            (ChartShape(tense: .mudari, voice: .malum, mood: .jazm), ProduceTips.endingInMajzum),
            (ChartShape(tense: .amr, voice: .malum, mood: nil), ProduceTips.endingInAmr),
        ]
        for case let (shape?, grid) in endings {
            for slot in shape.tense.slots {
                for verbType in VerbType.allCases where grid[slot]?[verbType] == TipCell.noTip {
                    names.append(endingCellName(shape, slot, verbType))
                }
            }
        }
        let vowels: [(Tense, Voice, [VerbForm: [VerbType: TipCell]])] = [
            (.madi, .malum, ProduceTips.vowelsInMadiMaruf), (.madi, .majhul, ProduceTips.vowelsInMadiMajhul),
            (.mudari, .malum, ProduceTips.vowelsInMudariMaruf), (.mudari, .majhul, ProduceTips.vowelsInMudariMajhul),
            (.amr, .malum, ProduceTips.vowelsInAmr),
        ]
        for (tense, voice, grid) in vowels {
            for form in VerbForm.allCases {
                for verbType in VerbType.allCases where grid[form]?[verbType] == TipCell.noTip {
                    names.append(vowelsCellName(tense, voice, form, verbType))
                }
            }
        }
        for form in VerbForm.allCases {
            for verbType in VerbType.allCases where ProduceTips.lettersByForm[form]?[verbType] == TipCell.noTip {
                names.append(lettersCellName(form, verbType))
            }
        }
        return names
    }
}
