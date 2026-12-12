// The mithāl tables, read directly: the charts and nouns that are sālim's, the
// wāwī Form I present, the rows that write the fāʾ's letter themselves, and the
// one lexicon fact a row reads. The scalar checks are typed from the rows of
// mithal-grammar.js.

import Testing
@testable import SarfCore

private let F = Mark.fatha.value
private let D = Mark.damma.value
private let K = Mark.kasra.value
private let S = Mark.sukun.value
private let SH = Mark.shadda.value

private func scalars(_ text: String?) -> [UInt32]? {
    text.map { $0.unicodeScalars.map(\.value) }
}

private let stemCharts: [StemChart] = [.madiMalum, .madiMajhul, .mudariMalum, .mudariMajhul]
private let babs: [Bab?] = Bab.allCases + [nil]

/// A form's stems are not in the shape the test asked for.
///
/// Used by: formI and mazid below.
private struct WrongShape: Error {
    let form: VerbForm
}

/// Form I's stems, or a thrown WrongShape.
///
/// Used by: the Form I tests below.
private func formI() throws -> MithalGrammar.FormIStems {
    guard case .formI(let stems) = MithalGrammar.stems(for: .i) else { throw WrongShape(form: .i) }
    return stems
}

/// A mazīd form's four charts, or a thrown WrongShape.
///
/// Used by: the mazīd tests below.
private func mazid(_ form: VerbForm) throws -> SalimGrammar.FormStems {
    guard case .mazid(let stems) = MithalGrammar.stems(for: form) else { throw WrongShape(form: form) }
    return stems
}

/// The wāwī Form I present maʿlūm rows, or a thrown WrongShape.
///
/// Used by: the wāwī tests below.
private func wawiRows() throws -> [Bab: MithalGrammar.WawiBabStem] {
    guard case .perBab(let rows) = try formI().mudari[.mithalWaw]?.mudariMalum else { throw WrongShape(form: .i) }
    return rows
}

/// A stem's template for each bāb and none, so two stems can be compared whole.
///
/// Used by: everyChartMithalSharesIsSalims.
private func everyBab(_ stem: SalimGrammar.Stem) -> [[UInt32]?] {
    babs.map { scalars(stem.resolve(bab: $0)) }
}

@Suite("Mithāl stems")
struct MithalStemTests {
    @Test func eachFormHasTheShapeItIsGivenIn() {
        for form in VerbForm.allCases {
            switch (form, MithalGrammar.stems(for: form)) {
            case (.i, .formI?): break
            case (.ix, nil): break
            case (.i, _), (.ix, _): Issue.record("\(form)")
            case (_, .mazid?): break
            case (_, _): Issue.record("\(form)")
            }
        }
    }

    /// Every chart the tables name from sālim's, for every bāb and none.
    @Test func everyChartMithalSharesIsSalims() throws {
        for form in [VerbForm.ii, .iii, .v, .vi, .vii] {
            let salim = SalimGrammar.stems(for: form)
            for chart in stemCharts {
                #expect(everyBab(try mazid(form)[chart]) == everyBab(salim[chart]), "\(form) \(chart)")
            }
        }
        let one = try formI()
        let salimI = SalimGrammar.stems(for: .i)
        #expect(everyBab(one.madiMalum) == everyBab(salimI.madiMalum))
        #expect(everyBab(one.madiMajhul) == everyBab(salimI.madiMajhul))
        #expect(everyBab(try #require(one.mudari[.mithalWaw]).mudariMajhul) == everyBab(salimI.mudariMajhul))
        guard case .sound(let yaiMalum) = try #require(one.mudari[.mithalYa]).mudariMalum else {
            Issue.record("the yāʾī present maʿlūm is not sālim's")
            return
        }
        #expect(everyBab(yaiMalum) == everyBab(salimI.mudariMalum))
        #expect(everyBab(try mazid(.iv).madiMalum) == everyBab(SalimGrammar.stems(for: .iv).madiMalum))
        let salimX = SalimGrammar.stems(for: .x)
        for chart in [StemChart.madiMalum, .mudariMalum, .mudariMajhul] {
            #expect(everyBab(try mazid(.x)[chart]) == everyBab(salimX[chart]), "X \(chart)")
        }
    }

    /// The rows written out are the ones that differ from sālim's.
    @Test func theChartsWrittenOutAreNotSalims() throws {
        let written: [(VerbForm, StemChart)] = [
            (.iv, .madiMajhul), (.iv, .mudariMalum), (.iv, .mudariMajhul),
            (.viii, .madiMalum), (.viii, .madiMajhul), (.viii, .mudariMalum), (.viii, .mudariMajhul),
            (.x, .madiMajhul),
        ]
        for (form, chart) in written {
            #expect(everyBab(try mazid(form)[chart]) != everyBab(SalimGrammar.stems(for: form)[chart]), "\(form) \(chart)")
        }
        let yaiMajhul = try #require(try formI().mudari[.mithalYa]).mudariMajhul
        #expect(everyBab(yaiMajhul) != everyBab(SalimGrammar.stems(for: .i).mudariMajhul))
    }

    /// The present is keyed by the two mithāl verb types and no other.
    @Test func formIHasAPresentForEachMithalTypeAndNoOther() throws {
        #expect(Set(try formI().mudari.keys) == Set(VerbTypeGroup.mithal.verbTypes))
    }

    /// The wāw stays where it is written as radical 1 with a sukūn, and drops where
    /// the row opens on radical 2.
    ///
    ///     au uu, ia kept     1 sukūn 2 …      ḍamma, or the bāb's own fatḥa
    ///     ai ii, aa, ia dropped    2 …        kasra, or an opened kasra
    @Test func theWawDropsForAKasraOrAnOpenedKasra() throws {
        let rows = try wawiRows()
        #expect(Set(rows.keys) == Set(Bab.allCases))
        var kept: Set<String> = []
        var dropped: Set<String> = []
        // Scalars, not `hasPrefix`: a `Character` is the radical with its mark.
        func sort(_ name: String, _ template: String) {
            let letters = Array(template.unicodeScalars)
            if letters.starts(with: ["1", Mark.sukun]) { kept.insert(name) }
            if letters.first == "2" { dropped.insert(name) }
        }
        for (bab, row) in rows {
            switch row {
            case .template(let template):
                sort(bab.rawValue, template)
            case .byFaaDrops(let keeps, let drops):
                sort("\(bab.rawValue) keeps", keeps)
                sort("\(bab.rawValue) drops", drops)
            }
        }
        #expect(kept == ["au", "uu", "ia keeps"])
        #expect(dropped == ["ai", "ii", "aa", "ia drops"])
    }

    /// Only bāb ia has two readings: its vowels are shared by وَجِلَ يَوْجَلُ and وَسِعَ يَسَعُ.
    @Test func onlyBabIaReadsTheRoot() throws {
        for (bab, row) in try wawiRows() {
            if case .byFaaDrops = row { #expect(bab == .ia) } else { #expect(bab != .ia) }
        }
    }

    /// The vowel on the ʿayn in every wāwī row is the bāb's present vowel, both of
    /// bāb ia's readings included.
    @Test func theWawiRowsKeepTheBabsVowel() throws {
        for (bab, row) in try wawiRows() {
            let templates: [String]
            switch row {
            case .template(let template): templates = [template]
            case .byFaaDrops(let keeps, let drops): templates = [keeps, drops]
            }
            for template in templates {
                let letters = Array(template.unicodeScalars)
                let ayn = try #require(letters.firstIndex(of: "2"))
                #expect(letters[ayn + 1] == bab.mudariVowel.scalar, "\(bab) \(template)")
            }
        }
    }

    /// A row that writes the fāʾ's letter itself writes the long vowel of the ḥaraka
    /// in front of it: و after a ḍamma, ي after a kasra. Where the row opens on the
    /// letter, that ḥaraka is the present prefix's.
    @Test func aWrittenFaaIsTheLongVowelOfTheHarakaInFront() throws {
        let yai = try #require(try formI().mudari[.mithalYa])
        let rows: [(String, String, Unicode.Scalar?)] = [
            ("I yāʾī mudariMajhul", try #require(yai.mudariMajhul.resolve(bab: nil)), VerbForm.i.mudariPrefixHaraka.majhul.scalar),
            ("IV madiMajhul", try #require(try mazid(.iv).madiMajhul.resolve(bab: nil)), nil),
            ("IV mudariMalum", try #require(try mazid(.iv).mudariMalum.resolve(bab: nil)), VerbForm.iv.mudariPrefixHaraka.malum.scalar),
            ("IV mudariMajhul", try #require(try mazid(.iv).mudariMajhul.resolve(bab: nil)), VerbForm.iv.mudariPrefixHaraka.majhul.scalar),
            ("X madiMajhul", try #require(try mazid(.x).madiMajhul.resolve(bab: nil)), nil),
            ("IV ismFail", try #require(MithalGrammar.nounStems(for: .iv).ismFail), nil),
            ("IV ismMaful", try #require(MithalGrammar.nounStems(for: .iv).ismMaful), nil),
            ("IV masdar", try #require(MithalGrammar.nounStems(for: .iv).masdar), nil),
            ("X masdar", try #require(MithalGrammar.nounStems(for: .x).masdar), nil),
        ]
        for (label, template, prefixHaraka) in rows {
            let letters = Array(template.unicodeScalars)
            #expect(!letters.contains("1"), "\(label)")
            // The fāʾ is the sākin و or ي just before radical 2.
            let ayn = try #require(letters.firstIndex(of: "2"), "\(label)")
            let faa = ayn - 2
            #expect(letters[faa + 1] == Mark.sukun, "\(label)")
            let inFront = faa == 0 ? prefixHaraka : letters[faa - 1]
            let expected: Unicode.Scalar? = inFront == Mark.damma ? "و" : inFront == Mark.kasra ? "ي" : nil
            #expect(expected != nil && letters[faa] == expected, "\(label)")
        }
    }

    /// Form VIII's fāʾ is gone into the tāʾ, doubled.
    @Test func formVIIIHasNoFaa() throws {
        func doublesTheTaa(_ template: String) -> Bool {
            let letters = Array(template.unicodeScalars)
            return letters.indices.dropLast().contains { letters[$0] == "ت" && letters[$0 + 1] == Mark.shadda }
        }
        for chart in stemCharts {
            let template = try #require(try mazid(.viii)[chart].resolve(bab: nil), "\(chart)")
            #expect(!template.unicodeScalars.contains("1"), "\(chart)")
            #expect(doublesTheTaa(template), "\(chart)")
        }
        let nouns = MithalGrammar.nounStems(for: .viii)
        for type in DerivedNounType.inTheWebEngines {
            let template = try #require(nouns[type], "\(type)")
            #expect(!template.unicodeScalars.contains("1"), "\(type)")
            #expect(doublesTheTaa(template), "\(type)")
        }
    }

    /// A form with no passive has no passive stems, and every other mazīd form has both.
    @Test func thePassiveStemsFollowTheFormsFacts() throws {
        for form in VerbForm.allCases where form != .i && form != .ix {
            let stems = try mazid(form)
            #expect((stems.madiMajhul.resolve(bab: nil) != nil) == form.facts.hasMajhul, "\(form)")
            #expect((stems.mudariMajhul.resolve(bab: nil) != nil) == form.facts.hasMajhul, "\(form)")
            #expect(stems.madiMalum.resolve(bab: nil) != nil, "\(form)")
            #expect(stems.mudariMalum.resolve(bab: nil) != nil, "\(form)")
        }
    }

    @Test func someStemsScalarByScalar() throws {
        let rows = try wawiRows()
        guard case .template(let ai) = rows[.ai], case .byFaaDrops(let keeps, let drops) = rows[.ia] else {
            Issue.record("the wāwī rows are not in their shapes")
            return
        }
        #expect(scalars(ai) == [0x32, K, 0x33])
        #expect(scalars(keeps) == [0x31, S, 0x32, F, 0x33])
        #expect(scalars(drops) == [0x32, F, 0x33])
        let yaiMajhul = try #require(try formI().mudari[.mithalYa]).mudariMajhul.resolve(bab: nil)
        #expect(scalars(yaiMajhul) == [0x648, S, 0x32, F, 0x33])
        #expect(scalars(try mazid(.iv).madiMajhul.resolve(bab: nil)) == [0x623, D, 0x648, S, 0x32, K, 0x33])
        #expect(scalars(try mazid(.viii).madiMalum.resolve(bab: nil)) == [0x627, K, 0x62A, SH, F, 0x32, F, 0x33])
        #expect(scalars(try mazid(.viii).mudariMalum.resolve(bab: nil)) == [0x62A, SH, F, 0x32, K, 0x33])
        #expect(scalars(try mazid(.x).madiMajhul.resolve(bab: nil)) == [0x627, D, 0x633, S, 0x62A, D, 0x648, S, 0x32, K, 0x33])
    }
}

@Suite("Mithāl endings")
struct MithalEndingTests {
    @Test func everyEndingIsTheSalimOne() {
        for set in [EndingSet.madi, .mudariRaf, .mudariNasb, .mudariJazm] {
            for slot in PronounSlot.allCases {
                #expect(MithalGrammar.ending(set, slot) == SalimGrammar.ending(set, slot), "\(set) \(slot)")
            }
        }
    }
}

@Suite("Mithāl noun stems")
struct MithalNounStemTests {
    /// Every noun the tables name from sālim's.
    @Test func theNounsMithalSharesAreSalims() {
        for form in [VerbForm.i, .ii, .iii, .v, .vi, .vii] {
            for type in DerivedNounType.inTheWebEngines {
                #expect(scalars(MithalGrammar.nounStems(for: form)[type]) == scalars(SalimGrammar.nounStems(for: form)[type]), "\(form) \(type)")
            }
        }
        for type in [DerivedNounType.ismFail, .ismMaful] {
            #expect(scalars(MithalGrammar.nounStems(for: .x)[type]) == scalars(SalimGrammar.nounStems(for: .x)[type]), "X \(type)")
        }
    }

    /// The nouns written out are the ones that differ from sālim's.
    @Test func theNounsWrittenOutAreNotSalims() {
        let written: [(VerbForm, DerivedNounType)] = [
            (.iv, .ismFail), (.iv, .ismMaful), (.iv, .masdar),
            (.viii, .ismFail), (.viii, .ismMaful), (.viii, .masdar),
            (.ix, .ismFail), (.ix, .masdar),
            (.x, .masdar),
        ]
        for (form, type) in written {
            #expect(scalars(MithalGrammar.nounStems(for: form)[type]) != scalars(SalimGrammar.nounStems(for: form)[type]), "\(form) \(type)")
        }
    }

    /// Form I's masdar is stored per root, VII has no object, and no mithāl root
    /// takes IX.
    @Test func theNounsAFormDoesNotBuild() {
        #expect(MithalGrammar.nounStems(for: .i).masdar == nil)
        #expect(MithalGrammar.nounStems(for: .vii).ismMaful == nil)
        for type in DerivedNounType.inTheWebEngines {
            #expect(MithalGrammar.nounStems(for: .ix)[type] == nil, "\(type)")
        }
        for form in VerbForm.allCases where form != .i && form != .vii && form != .ix {
            for type in DerivedNounType.inTheWebEngines {
                #expect(MithalGrammar.nounStems(for: form)[type] != nil, "\(form) \(type)")
            }
        }
    }

    @Test func someNounsScalarByScalar() {
        #expect(scalars(MithalGrammar.nounStems(for: .iv).ismFail) == [0x645, D, 0x648, S, 0x32, K, 0x33])
        #expect(scalars(MithalGrammar.nounStems(for: .iv).masdar) == [0x625, K, 0x64A, S, 0x32, F, 0x627, 0x33])
        #expect(scalars(MithalGrammar.nounStems(for: .viii).masdar) == [0x627, K, 0x62A, SH, K, 0x32, F, 0x627, 0x33])
        #expect(scalars(MithalGrammar.nounStems(for: .x).masdar) == [0x627, K, 0x633, S, 0x62A, K, 0x64A, S, 0x32, F, 0x627, 0x33])
    }
}

@Suite("Mithāl tables against the lexicon")
struct MithalLexiconTests {
    let lexicon: LexiconService

    init() throws { lexicon = try LexiconService.load() }

    /// Bāb ia's row reads `faaDrops`, so every wāwī bāb ia root must say it, and
    /// no other root-form does: anywhere else nothing would read it.
    @Test func exactlyTheWawiBabIaRootsSayWhetherTheWawDrops() {
        var saying: [String] = []
        for root in lexicon.roots {
            for form in root.recordedForms {
                let isWawiBabIa = root.verbType == .mithalWaw && form == .i && root.bab(for: .i) == .ia
                let says = root.forms[form]?.faaDrops != nil
                #expect(says == isWawiBabIa, "\(root.key) \(form)")
                if says { saying.append(root.key) }
            }
        }
        #expect(saying == ["وجل", "وجع", "وسع"])
    }
}
