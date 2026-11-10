// The pass that seats each hamza of a finished word on its carrier.

/// Puts every hamza of a finished word on the carrier its vowels ask for: أ, إ,
/// ؤ, ئ, or bare on the line as ء. A root writes its hamza bare, and only the
/// assembled word knows what stands on either side of it.
///
///     يَ + سْءَلُ  →  يَسْأَلُ        أَ + ءْخُذُ  →  آخُذُ
///
/// Everything here works on Unicode scalars, never on `Character`s or `String`
/// matching, which call أ and ا + hamza-above the same letter. It does not
/// normalise: each engine calls it in its own place beside `Templates.norm`.
///
/// Used by: MahmuzConjugator, MithalConjugator and NaqisConjugator, on every word
/// and derived noun they build.
enum HamzaSeating {
    /// Seats every hamza in a fully built word. The steps run in the order
    /// written, because each works on what the one before it left.
    ///
    ///     ءَخَذَ → أَخَذَ      سُءِلَ → سُئِلَ      قَرَءَا → قَرَآ
    ///
    /// CHOICE: it takes a word, never nil; an engine with no word has nothing to
    /// seat and does not call it.
    ///
    /// Used by: MahmuzConjugator, MithalConjugator and NaqisConjugator.
    static func seatHamzas(_ word: String) -> String {
        // Every hamza is read as bare, whatever carrier it came with.
        var parts = ArabicText.clusters(word).map { cluster -> [Unicode.Scalar] in
            let scalars = Array(cluster.unicodeScalars)
            return isHamza(scalars) ? [bare] + scalars.dropFirst() : scalars
        }

        // Two hamzas: a vowelled hamza then a sākin one can't be said as two, so
        // the second becomes the long vowel of the first's ḥaraka.
        //     أَ + ءْخُذُ → آخُذُ      أُ + ءْخَذُ → أُوخَذُ      إِ + ءْذَان → إِيذَان
        var merged: [[Unicode.Scalar]] = []
        for part in parts {
            if isHamza(part), haraka(of: part) == .sukun,
               let previous = merged.last, isHamza(previous), case .vowel(let vowel) = haraka(of: previous) {
                merged.append([lengthensTo(vowel)])
                continue
            }
            merged.append(part)
        }
        parts = merged

        // The seat: every hamza left takes the carrier of the stronger ḥaraka, its
        // own or the one on the letter in front of it.  يَسْأَلُ  رَأْس  سُئِلَ
        for index in parts.indices where isHamza(parts[index]) {
            let own = haraka(of: parts[index])
            var carrier: Unicode.Scalar
            if index == 0 {
                // First in the word: nothing to compare with, and always an alif.
                carrier = own == .vowel(.kasra) ? "إ" : "أ"
            } else {
                let previous = parts[index - 1]
                // A long vowel in front counts as its ḥaraka: ا is a long fatḥa.
                let before = longVowel(of: previous).map(Vocalization.vowel) ?? haraka(of: previous)
                let isLast = index == parts.count - 1
                let deciding: Vocalization
                if isLast {
                    // Last in the word, its own ḥaraka is the mood ending and gets
                    // no vote: يَقْرَأُ، يَقْرَأَ، يَقْرَأْ.
                    deciding = before
                } else {
                    deciding = strength(of: own) >= strength(of: before) ? own : before
                }
                carrier = seat(for: deciding)
                // A carrier that would repeat the long vowel in front is not
                // written: جَاءَ، مَقْرُوء، يَجِيءُ. A stronger own ḥaraka still wins: سَائِل.
                // CHOICE: after a long ī, a yāʾ seat inside the word is kept, whatever
                // the hamza's own vowel: اِيئَسْ، إِيئَاس، يَجِيئُونَ. Only the last one drops.
                let keepsYaSeat = carrier == "ئ" && !isLast
                if let shape = carrierShape[carrier], shape == longLetter(of: previous), !keepsYaSeat { carrier = bare }
            }
            parts[index] = [carrier] + parts[index].dropFirst()
        }

        // The madd: أ with a fatḥa, then an alif, is written آ.  قَرَآ  تَآمَرَ  آخِذ
        var seated = String.UnicodeScalarView()
        var rest = parts.flatMap { $0 }[...]
        while let scalar = rest.first {
            if rest.starts(with: hamzaFathaAlif) {
                seated.append(madd)
                rest = rest.dropFirst(hamzaFathaAlif.count)
            } else {
                seated.append(scalar)
                rest = rest.dropFirst()
            }
        }
        return String(seated)
    }

    // MARK: - The tables

    /// A hamza on no carrier, on the line.
    ///
    /// Used by: seatHamzas, `carriers`, `seat(for:)`.
    private static let bare: Unicode.Scalar = "ء"

    /// Every shape a hamza can already be wearing when the pass starts.
    ///
    /// Used by: isHamza.
    private static let carriers: Set<Unicode.Scalar> = [bare, "أ", "إ", "ؤ", "ئ"]

    /// The marks that are a ḥaraka here. A shadda is not one.
    ///
    /// Used by: haraka(of:).
    private static let harakaMarks: [Unicode.Scalar: Vocalization] = [
        Mark.fatha: .vowel(.fatha),
        Mark.damma: .vowel(.damma),
        Mark.kasra: .vowel(.kasra),
        Mark.sukun: .sukun,
    ]

    /// The carrier each ḥaraka asks for. With nothing written, the hamza stays bare.
    ///
    /// Used by: seatHamzas, for every hamza after the first letter.
    private static func seat(for vocalization: Vocalization) -> Unicode.Scalar {
        switch vocalization {
        case .vowel(.kasra): return "ئ"
        case .vowel(.damma): return "ؤ"
        case .vowel(.fatha): return "أ"
        case .sukun:         return bare
        case .unmarked:      return bare
        }
    }

    /// Who wins the seat: kasra, then ḍamma, then fatḥa. A sukūn never wins, and
    /// nothing written is as weak as a sukūn.
    ///
    /// Used by: seatHamzas, for a hamza inside the word.
    private static func strength(of vocalization: Vocalization) -> Int {
        switch vocalization {
        case .vowel(.kasra): return 3
        case .vowel(.damma): return 2
        case .vowel(.fatha): return 1
        case .sukun:         return 0
        case .unmarked:      return 0
        }
    }

    /// The ḥaraka a bare ا, و or ي is the long form of.
    ///
    /// Used by: longVowel(of:).
    private static let longVowels: [Unicode.Scalar: Haraka] = ["ا": .fatha, "و": .damma, "ي": .kasra]

    /// The letter each ḥaraka lengthens into: `longVowels` read back.
    ///
    /// Used by: seatHamzas, for two hamzas.
    private static func lengthensTo(_ haraka: Haraka) -> Unicode.Scalar {
        switch haraka {
        case .fatha: return "ا"
        case .damma: return "و"
        case .kasra: return "ي"
        }
    }

    /// The letter a carrier is drawn on, so a carrier can be compared with the long
    /// vowel in front of it: أ is an alif, ؤ a wāw, ئ a dotless yāʾ.
    ///
    /// Used by: seatHamzas, for the long vowel in front.
    private static let carrierShape: [Unicode.Scalar: Unicode.Scalar] = ["أ": "ا", "ؤ": "و", "ئ": "ي"]

    /// أ, fatḥa, ا: the three scalars written as one madd.
    ///
    /// Used by: seatHamzas, for the madd.
    private static let hamzaFathaAlif: [Unicode.Scalar] = ["أ", Mark.fatha, "ا"]

    /// آ, the madd they become.
    ///
    /// Used by: seatHamzas, for the madd.
    private static let madd: Unicode.Scalar = "آ"

    // MARK: - Reading a cluster

    /// Whether a letter with its marks is a hamza, on any carrier.
    ///
    /// Used by: seatHamzas.
    private static func isHamza(_ cluster: [Unicode.Scalar]) -> Bool {
        guard let letter = cluster.first else { return false }
        return carriers.contains(letter)
    }

    /// The ḥaraka on a letter, or `.unmarked` if it has none.
    ///
    /// The marks are searched, not read from the end, because their order varies:
    /// a template writes shadda then kasra, NFC writes kasra then shadda (تُرُئِّسَ).
    ///
    /// CHOICE: the ḥaraka is a `Vocalization`, so the seat and the strength are
    /// switches with a row for every case, nothing written included.
    ///
    /// Used by: seatHamzas.
    private static func haraka(of cluster: [Unicode.Scalar]) -> Vocalization {
        for mark in cluster.dropFirst() {
            if let vocalization = harakaMarks[mark] { return vocalization }
        }
        return .unmarked
    }

    /// The ḥaraka a bare ا, و or ي stands for, or nil. With nothing written on it,
    /// it is a long vowel; with a mark (يَيْأَسُ), a consonant.
    ///
    /// Used by: seatHamzas, longLetter(of:).
    private static func longVowel(of cluster: [Unicode.Scalar]) -> Haraka? {
        cluster.count == 1 ? longVowels[cluster[0]] : nil
    }

    /// The same long vowel as its letter, to compare with a carrier's shape.
    ///
    /// Used by: seatHamzas, for the long vowel in front.
    private static func longLetter(of cluster: [Unicode.Scalar]) -> Unicode.Scalar? {
        longVowel(of: cluster) == nil ? nil : cluster[0]
    }
}
