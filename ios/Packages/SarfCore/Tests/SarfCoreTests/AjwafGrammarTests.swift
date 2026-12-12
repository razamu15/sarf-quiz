// The ajwaf tables, read directly: the shapes every contracting stem must have,
// the forms and endings that are sālim's, and the noun templates. The scalar
// checks are typed from the rows of ajwaf-grammar.js.

import Testing
@testable import SarfCore

private let F = Mark.fatha.value
private let D = Mark.damma.value
private let K = Mark.kasra.value
private let S = Mark.sukun.value

private func scalars(_ text: String?) -> [UInt32]? {
    text.map { $0.unicodeScalars.map(\.value) }
}

/// A form's stems are not in the shape the test asked for.
///
/// Used by: formI and mazid below.
private struct WrongShape: Error {
    let form: VerbForm
}

/// Form I's stems, or a thrown WrongShape.
///
/// Used by: everyStemPair and the Form I tests below.
private func formI() throws -> AjwafGrammar.FormIStems {
    guard case .formI(let stems) = AjwafGrammar.stems(for: .i) else { throw WrongShape(form: .i) }
    return stems
}

/// A contracting mazīd form's stems, or a thrown WrongShape.
///
/// Used by: everyStemPair and the mazīd tests below.
private func mazid(_ form: VerbForm) throws -> AjwafGrammar.ContractingMazidStems {
    guard case .contractingMazid(let stems) = AjwafGrammar.stems(for: form) else { throw WrongShape(form: form) }
    return stems
}

/// One contracting chart's two stems: the one that keeps the ʿayn as a long
/// vowel, and the one that drops it.
///
/// Used by: everyStemPair and the tests that read every pair.
private struct StemPair {
    let label: String
    let long: String
    let short: String
}

/// Every contracting chart of every form, both shapes.
///
/// Used by: theAynIsTheLongVowelOfTheHarakaBeforeIt, theShortStemIsTheLongOneWithoutTheAyn,
/// noContractingStemWritesTheAyn.
private func everyStemPair() throws -> [StemPair] {
    var pairs: [StemPair] = []
    func madi(_ label: String, _ stems: AjwafGrammar.MadiStems?) {
        if let stems { pairs.append(StemPair(label: label, long: stems.sakin, short: stems.mutaharrik)) }
    }
    func mudari(_ label: String, _ stems: AjwafGrammar.MudariStems?) {
        if let stems { pairs.append(StemPair(label: label, long: stems.withoutSukun, short: stems.withSukun)) }
    }
    let one = try formI()
    for bab in [Bab.au, .ai, .aa] {
        madi("I \(bab) madiMalum", one.madiMalum[bab])
        mudari("I \(bab) mudariMalum", one.mudariMalum[bab])
    }
    madi("I madiMajhul", one.madiMajhul)
    mudari("I mudariMajhul", one.mudariMajhul)
    for form in [VerbForm.iv, .vii, .viii, .x] {
        let stems = try mazid(form)
        madi("\(form) madiMalum", stems.madiMalum)
        madi("\(form) madiMajhul", stems.madiMajhul)
        mudari("\(form) mudariMalum", stems.mudariMalum)
        mudari("\(form) mudariMajhul", stems.mudariMajhul)
    }
    return pairs
}

@Suite("Ajwaf stems")
struct AjwafStemTests {
    /// Form I has its own shape, II III V VI are sālim's, the other mazīd forms
    /// contract, and Form IX has none.
    @Test func eachFormHasTheShapeItContractsIn() {
        for form in VerbForm.allCases {
            switch (form, AjwafGrammar.stems(for: form)) {
            case (.i, .formI?): continue
            case (.ii, .sound?), (.iii, .sound?), (.v, .sound?), (.vi, .sound?): continue
            case (.iv, .contractingMazid?), (.vii, .contractingMazid?), (.viii, .contractingMazid?), (.x, .contractingMazid?): continue
            case (.ix, nil): continue
            default: Issue.record("\(form) has the wrong shape")
            }
        }
    }

    /// The four sound forms are the sālim stems, chart for chart.
    @Test func theSoundFormsAreTheSalimStems() {
        for form in [VerbForm.ii, .iii, .v, .vi] {
            guard case .sound(let stems) = AjwafGrammar.stems(for: form) else {
                Issue.record("\(form) is not sound")
                continue
            }
            for chart in [StemChart.madiMalum, .madiMajhul, .mudariMalum, .mudariMajhul] {
                let salim = SalimGrammar.stems(for: form)[chart].resolve(bab: nil)
                #expect(stems[chart].resolve(bab: nil) == salim, "\(form) \(chart)")
                #expect(salim != nil, "\(form) \(chart)")
            }
        }
    }

    /// Form I's maʿlūm has stems for au, ai and aa, and for no other bāb.
    @Test func formIHasStemsForThreeAbwab() throws {
        let one = try formI()
        #expect(Set(one.madiMalum.keys) == [.au, .ai, .aa])
        #expect(Set(one.mudariMalum.keys) == [.au, .ai, .aa])
    }

    /// The ʿayn, the letter before radical 3, is written as the long vowel of the
    /// ḥaraka before it: fatḥa then ا, ḍamma then و, kasra then ي. قَال قُول قِيل اِخْتَار.
    @Test func theAynIsTheLongVowelOfTheHarakaBeforeIt() throws {
        let longVowel: [UInt32: UInt32] = [F: 0x627, D: 0x648, K: 0x64A]
        for pair in try everyStemPair() {
            let long = try #require(scalars(pair.long))
            let lam = try #require(long.firstIndex(of: 0x33), "\(pair.label)")
            #expect(long[lam - 1] == longVowel[long[lam - 2]], "\(pair.label)")
        }
    }

    /// Where the ʿayn drops, the short stem is the long one without it. The Form I
    /// maʿlūm past is the one exception: its fāʾ changes vowel too.
    @Test func theShortStemIsTheLongOneWithoutTheAyn() throws {
        for pair in try everyStemPair() where !(pair.label.hasPrefix("I ") && pair.label.hasSuffix("madiMalum")) {
            var long = try #require(scalars(pair.long))
            let lam = try #require(long.firstIndex(of: 0x33), "\(pair.label)")
            long.remove(at: lam - 1)
            #expect(scalars(pair.short) == long, "\(pair.label)")
        }
    }

    /// In the Form I maʿlūm past the fāʾ takes ḍamma in au and kasra in ai and aa
    /// where the ʿayn drops: قُلْتُ سِرْتُ خِفْتُ.
    @Test func theFormIPastFaaVowelWhereTheAynDrops() throws {
        let one = try formI()
        let expected: [Bab: UInt32] = [.au: D, .ai: K, .aa: K]
        for (bab, vowel) in expected {
            #expect(scalars(one.madiMalum[bab]?.mutaharrik) == [0x31, vowel, 0x33], "\(bab)")
            #expect(scalars(one.madiMalum[bab]?.sakin) == [0x31, F, 0x627, 0x33], "\(bab)")
        }
    }

    /// In the Form I present the fāʾ takes the bāb's muḍāriʿ vowel: يَقُولُ يَسِيرُ يَخَافُ.
    @Test func theFormIPresentFaaVowelIsTheBabs() throws {
        let one = try formI()
        for (bab, stems) in one.mudariMalum {
            #expect(scalars(stems.withSukun) == [0x31, bab.mudariVowel.scalar.value, 0x33], "\(bab)")
        }
    }

    /// Radical 2 appears in no contracting stem: the ʿayn is written as a vowel or dropped.
    @Test func noContractingStemWritesTheAyn() throws {
        for pair in try everyStemPair() {
            #expect(!pair.long.unicodeScalars.contains("2"), "\(pair.label)")
            #expect(!pair.short.unicodeScalars.contains("2"), "\(pair.label)")
        }
    }

    /// Form VII has no passive stems, and the other contracting forms have both.
    @Test func thePassiveStemsFollowTheFormsFacts() throws {
        for form in [VerbForm.iv, .vii, .viii, .x] {
            let stems = try mazid(form)
            #expect((stems.madiMajhul != nil) == form.facts.hasMajhul, "\(form)")
            #expect((stems.mudariMajhul != nil) == form.facts.hasMajhul, "\(form)")
        }
    }

    @Test func someStemsScalarByScalar() throws {
        let one = try formI()
        // Form I majhūl past: 1 kasra ي 3 (قِيلَ)
        #expect(scalars(one.madiMajhul.sakin) == [0x31, K, 0x64A, 0x33])
        // Form I majhūl present: 1 fatḥa ا 3 (يُقَالُ)
        #expect(scalars(one.mudariMajhul.withoutSukun) == [0x31, F, 0x627, 0x33])
        // Form IV past: أ fatḥa 1 fatḥa ا 3 (أَقَامَ)
        #expect(scalars(try mazid(.iv).madiMalum.sakin) == [0x623, F, 0x31, F, 0x627, 0x33])
        // Form VII present, the ʿayn dropped: ن sukūn 1 fatḥa 3 (يَنْقَدْنَ)
        #expect(scalars(try mazid(.vii).mudariMalum.withSukun) == [0x646, S, 0x31, F, 0x33])
        // Form VIII majhūl past: ا ḍamma 1 sukūn ت kasra ي 3 (اُخْتِيرَ)
        #expect(scalars(try mazid(.viii).madiMajhul?.sakin) == [0x627, D, 0x31, S, 0x62A, K, 0x64A, 0x33])
        // Form X present: س sukūn ت fatḥa 1 kasra ي 3 (يَسْتَقِيمُ)
        #expect(scalars(try mazid(.x).mudariMalum.withoutSukun) == [0x633, S, 0x62A, F, 0x31, K, 0x64A, 0x33])
    }
}

@Suite("Ajwaf endings")
struct AjwafEndingTests {
    /// Every set, every slot: the sālim ending.
    @Test func everyEndingIsTheSalimOne() {
        for set in [EndingSet.madi, .mudariRaf, .mudariNasb, .mudariJazm] {
            for slot in PronounSlot.allCases {
                #expect(AjwafGrammar.ending(set, slot) == SalimGrammar.ending(set, slot), "\(set) \(slot)")
            }
        }
    }
}

@Suite("Ajwaf noun stems")
struct AjwafNounStemTests {
    private func noun(_ form: VerbForm, _ type: DerivedNounType) -> AjwafGrammar.NounStem? {
        AjwafGrammar.nounStems(for: form)[type]
    }

    private func template(_ form: VerbForm, _ type: DerivedNounType) -> String? {
        guard case .template(let stem) = noun(form, type) else { return nil }
        return stem
    }

    /// Form I's ism mafʿūl is the one noun with a template per verb type, and it has
    /// one for each of the group's two.
    @Test func onlyFormIsIsmMafulIsPerVerbType() {
        for form in VerbForm.allCases {
            for type in DerivedNounType.inTheWebEngines {
                let perType: Bool
                if case .perVerbType? = noun(form, type) { perType = true } else { perType = false }
                #expect(perType == (form == .i && type == .ismMaful), "\(form) \(type)")
            }
        }
        guard case .perVerbType(let stems) = noun(.i, .ismMaful) else { return }
        #expect(Set(stems.keys) == Set(VerbTypeGroup.ajwaf.verbTypes))
    }

    /// Form I's masdar is stored per root, Form VII has no ism mafʿūl, Form IX has
    /// none of the three. Everything else is built.
    @Test func theNounsAFormDoesNotBuild() {
        let none: Set<String> = ["I masdar", "VII ismMaful", "IX ismFail", "IX ismMaful", "IX masdar"]
        for form in VerbForm.allCases {
            for type in DerivedNounType.inTheWebEngines {
                #expect((noun(form, type) == nil) == none.contains("\(form.rawValue) \(type.rawValue)"), "\(form) \(type)")
            }
        }
    }

    /// The four sound forms build the sālim nouns.
    @Test func theSoundFormsNounsAreTheSalimOnes() {
        for form in [VerbForm.ii, .iii, .v, .vi] {
            for type in DerivedNounType.inTheWebEngines {
                #expect(template(form, type) == SalimGrammar.nounStems(for: form)[type], "\(form) \(type)")
            }
        }
    }

    /// In Form VIII the fāʿil and the mafʿūl are one word: مُخْتَار.
    @Test func formVIIIsFailAndIsmMafulAreOneTemplate() {
        #expect(template(.viii, .ismFail) != nil)
        #expect(template(.viii, .ismFail) == template(.viii, .ismMaful))
    }

    /// The contracting forms' nouns never write radical 2.
    @Test func theContractedNounsNeverWriteTheAyn() {
        for form in [VerbForm.i, .iv, .vii, .viii, .x] {
            for type in DerivedNounType.inTheWebEngines {
                let stems: [String]
                switch noun(form, type) {
                case .template(let stem)?:     stems = [stem]
                case .perVerbType(let byType)?: stems = Array(byType.values)
                case nil:                      stems = []
                }
                for stem in stems { #expect(!stem.unicodeScalars.contains("2"), "\(form) \(type)") }
            }
        }
    }

    @Test func someNounsScalarByScalar() {
        // Form I ism fāʿil: 1 fatḥa ا ئ kasra 3 (قَائِل)
        #expect(scalars(template(.i, .ismFail)) == [0x31, F, 0x627, 0x626, K, 0x33])
        // Form I ism mafʿūl: ḍamma و for a wāw ʿayn (مَقُول), kasra ي for a yāʾ (مَبِيع)
        guard case .perVerbType(let maful)? = noun(.i, .ismMaful) else {
            Issue.record("Form I ism mafʿūl is not per verb type")
            return
        }
        #expect(scalars(maful[.ajwafWaw]) == [0x645, F, 0x31, D, 0x648, 0x33])
        #expect(scalars(maful[.ajwafYa]) == [0x645, F, 0x31, K, 0x64A, 0x33])
        // Form IV masdar: إ kasra 1 fatḥa ا 3 fatḥa ة (إِقَامَة)
        #expect(scalars(template(.iv, .masdar)) == [0x625, K, 0x31, F, 0x627, 0x33, F, 0x629])
        // Form VII masdar, the ʿayn a yāʾ: ا kasra ن sukūn 1 kasra ي fatḥa ا 3 (اِنْقِيَاد)
        #expect(scalars(template(.vii, .masdar)) == [0x627, K, 0x646, S, 0x31, K, 0x64A, F, 0x627, 0x33])
        // Form X ism fāʿil: م ḍamma س sukūn ت fatḥa 1 kasra ي 3 (مُسْتَقِيم)
        #expect(scalars(template(.x, .ismFail)) == [0x645, D, 0x633, S, 0x62A, F, 0x31, K, 0x64A, 0x33])
    }
}
