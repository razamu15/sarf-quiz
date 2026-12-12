// The nāqiṣ tables, read directly: the stems against the shape each says it has, the endings
// against the sālim rows they keep, and the noun templates against the three endings the lām can
// take. The words from the JS smoke test go through the conjugator and are in NaqisEngineTests.

import Testing
@testable import SarfCore

private let F = Mark.fatha.value
private let D = Mark.damma.value
private let K = Mark.kasra.value
private let S = Mark.sukun.value
private let SH = Mark.shadda.value
private let ya: UInt32 = 0x64A
private let alifMaqsura: UInt32 = 0x649

private func scalars(_ text: String?) -> [UInt32]? {
    text.map { $0.unicodeScalars.map(\.value) }
}

private let mazidForms: [VerbForm] = [.ii, .iii, .iv, .v, .vi, .vii, .viii, .x]
private let duals: Set<PronounSlot> = [.p3md, .p3fd, .p2md, .p2fd]

/// Form I's stems, or a recorded issue.
///
/// Used by: the stem tests.
private func formI() throws -> NaqisGrammar.FormIStems {
    guard case .formI(let stems) = NaqisGrammar.stems(for: .i) else {
        Issue.record("Form I has no Form I stems")
        throw StemShapeError()
    }
    return stems
}

/// A mazīd form's stems, or a recorded issue.
///
/// Used by: the stem tests.
private func mazid(_ form: VerbForm) throws -> NaqisGrammar.MazidStems {
    guard case .mazid(let stems) = NaqisGrammar.stems(for: form) else {
        Issue.record("\(form) has no mazīd stems")
        throw StemShapeError()
    }
    return stems
}

/// Thrown after recording an issue, so a test stops at a table of the wrong shape.
///
/// Used by: formI(), mazid(_:).
private struct StemShapeError: Error {}

/// Every past chart's stems, labelled.
///
/// Used by: the past stem tests.
private func everyMadiStems() throws -> [(label: String, stems: NaqisGrammar.MadiStems)] {
    var all: [(String, NaqisGrammar.MadiStems)] = []
    let one = try formI()
    for bab in [Bab.au, .ai, .aa, .ia] {
        if let stems = one.madiMalum[bab] { all.append(("I \(bab) madiMalum", stems)) }
    }
    all.append(("I madiMajhul", one.madiMajhul))
    for form in mazidForms {
        let stems = try mazid(form)
        all.append(("\(form) madiMalum", stems.madiMalum))
        if let majhul = stems.madiMajhul { all.append(("\(form) madiMajhul", majhul)) }
    }
    return all
}

/// Every present chart's stems, labelled.
///
/// Used by: the present stem tests.
private func everyMudariStems() throws -> [(label: String, stems: NaqisGrammar.MudariStems)] {
    var all: [(String, NaqisGrammar.MudariStems)] = []
    let one = try formI()
    for bab in [Bab.au, .ai, .aa, .ia] {
        if let stems = one.mudariMalum[bab] { all.append(("I \(bab) mudariMalum", stems)) }
    }
    all.append(("I mudariMajhul", one.mudariMajhul))
    for form in mazidForms {
        let stems = try mazid(form)
        all.append(("\(form) mudariMalum", stems.mudariMalum))
        if let majhul = stems.mudariMajhul { all.append(("\(form) mudariMajhul", majhul)) }
    }
    return all
}

/// A past chart's regular stem, whichever shape it has.
///
/// Used by: the past stem tests.
private func regular(of stems: NaqisGrammar.MadiStems) -> String {
    switch stems {
    case .fathaAyn(let regular, _): return regular
    case .kasraAyn(let regular, _): return regular
    }
}

/// A stem without its last scalar, the lām or the 3 that stands for it.
///
/// Used by: the dropping-stem tests.
private func withoutTheLam(_ stem: String) -> [UInt32] {
    Array(scalars(stem)!.dropLast())
}

@Suite("Nāqiṣ stems")
struct NaqisStemTests {
    /// Form I has stems by bāb, every other form but IX one table, and Form IX none.
    @Test func eachFormHasItsShape() {
        for form in VerbForm.allCases {
            switch (form, NaqisGrammar.stems(for: form)) {
            case (.i, .formI?): continue
            case (.ix, nil): continue
            case (_, .mazid?) where form != .i && form != .ix: continue
            default: Issue.record("\(form) has the wrong shape")
            }
        }
    }

    /// Form I's maʿlūm has stems for au, ai, aa and ia, and for no other bāb.
    @Test func formIHasStemsForFourAbwab() throws {
        let one = try formI()
        #expect(Set(one.madiMalum.keys) == [.au, .ai, .aa, .ia])
        #expect(Set(one.mudariMalum.keys) == [.au, .ai, .aa, .ia])
    }

    /// Form I's regular maʿlūm stems put the bāb's own vowel on the ʿayn, in the past and in the
    /// present: دَعَا يَدْعُو (au), رَمَى يَرْمِي (ai), سَعَى يَسْعَى (aa), رَضِيَ يَرْضَى (ia).
    @Test func theFormIAynVowelIsTheBabs() throws {
        let one = try formI()
        for (bab, stems) in one.madiMalum {
            #expect(scalars(regular(of: stems)) == [0x31, F, 0x32, bab.madiVowel.scalar.value, 0x33], "\(bab) madiMalum")
        }
        for (bab, stems) in one.mudariMalum {
            #expect(scalars(stems.regular) == [0x31, S, 0x32, bab.mudariVowel.scalar.value, 0x33], "\(bab) mudariMalum")
        }
    }

    /// A past stem's shape is named for the vowel on its ʿayn: a fatḥa in au, ai, aa and every
    /// mazīd maʿlūm, a kasra in ia and every passive. The regular stem writes that vowel just before
    /// the lām.
    @Test func thePastShapeIsTheVowelOnTheAyn() throws {
        var kasra: Set<String> = ["I ia madiMalum", "I madiMajhul"]
        for form in mazidForms where form.facts.hasMajhul { kasra.insert("\(form) madiMajhul") }
        let all = try everyMadiStems()
        #expect(all.count == 4 + 1 + mazidForms.count + mazidForms.filter(\.facts.hasMajhul).count)
        for (label, stems) in all {
            let vowel = withoutTheLam(regular(of: stems)).last
            switch stems {
            case .fathaAyn:
                #expect(!kasra.contains(label), "\(label)")
                #expect(vowel == F, "\(label)")
            case .kasraAyn:
                #expect(kasra.contains(label), "\(label)")
                #expect(vowel == K, "\(label)")
            }
        }
    }

    /// Where a fatḥa-ʿayn lām drops, the stem is the regular one without it: رَمَي → رَمَ.
    @Test func aDroppingPastStemIsTheRegularOneWithoutTheLam() throws {
        for (label, stems) in try everyMadiStems() {
            guard case .fathaAyn(let regular, let dropping) = stems else { continue }
            #expect(scalars(dropping) == withoutTheLam(regular), "\(label)")
        }
    }

    /// Before the 3mp wāw a kasra ʿayn's lām drops and the kasra turns to a ḍamma: رَضِي → رَضُ.
    @Test func theThirdMascPluralTurnsTheKasraToADamma() throws {
        for (label, stems) in try everyMadiStems() {
            guard case .kasraAyn(let regular, let thirdMascPlural) = stems else { continue }
            #expect(scalars(thirdMascPlural) == withoutTheLam(regular).dropLast() + [D], "\(label)")
        }
    }

    /// A present stem's two dropping shapes are the regular one without the lām, with the ʿayn's
    /// vowel suiting the ending's letter: a kasra before its yāʾ, a ḍamma before its wāw. A fatḥa
    /// stays before both. تَدْعِينَ يَدْعُونَ، تَرْمِينَ يَرْمُونَ، تَرْضَيْنَ يَرْضَوْنَ.
    @Test func thePresentDroppingStemsSuitTheEndingsLetter() throws {
        for (label, stems) in try everyMudariStems() {
            let body = withoutTheLam(stems.regular)
            let vowel = try #require(body.last, "\(label)")
            let beforeYa = vowel == F ? F : K
            let beforeWaw = vowel == F ? F : D
            #expect(scalars(stems.femSingular) == body.dropLast() + [beforeYa], "\(label)")
            #expect(scalars(stems.mascPlural) == body.dropLast() + [beforeWaw], "\(label)")
        }
    }

    /// Form I's maʿlūm writes the root's own lām (radical 3). Its majhūl and every mazīd stem write a
    /// yāʾ: a lām on a kasra, or fourth or later after a fatḥa, is a yāʾ whatever the root has.
    @Test func onlyFormIsMalumWritesTheRootsLam() throws {
        let one = try formI()
        for bab in [Bab.au, .ai, .aa, .ia] {
            #expect(one.madiMalum[bab].map { scalars(regular(of: $0))?.last } == 0x33, "\(bab) madiMalum")
            #expect(scalars(one.mudariMalum[bab]?.regular)?.last == 0x33, "\(bab) mudariMalum")
        }
        #expect(scalars(regular(of: one.madiMajhul))?.last == ya)
        #expect(scalars(one.mudariMajhul.regular)?.last == ya)
        for form in mazidForms {
            let stems = try mazid(form)
            #expect(scalars(regular(of: stems.madiMalum))?.last == ya, "\(form) madiMalum")
            #expect(scalars(stems.mudariMalum.regular)?.last == ya, "\(form) mudariMalum")
            if let majhul = stems.madiMajhul { #expect(scalars(regular(of: majhul))?.last == ya, "\(form) madiMajhul") }
            if let majhul = stems.mudariMajhul { #expect(scalars(majhul.regular)?.last == ya, "\(form) mudariMajhul") }
        }
    }

    /// Form VII has no passive stems, and every other mazīd form has both.
    @Test func thePassiveStemsFollowTheFormsFacts() throws {
        for form in mazidForms {
            let stems = try mazid(form)
            #expect((stems.madiMajhul != nil) == form.facts.hasMajhul, "\(form)")
            #expect((stems.mudariMajhul != nil) == form.facts.hasMajhul, "\(form)")
        }
    }

    /// The ʿayn table says what each mazīd form's regular present stem writes before its yāʾ.
    /// Form I reads its bāb instead, and Form IX has no present.
    @Test func theMazidPresentAynIsTheStemsVowel() throws {
        #expect(NaqisGrammar.mazidMudariAyn(.i) == nil)
        #expect(NaqisGrammar.mazidMudariAyn(.ix) == nil)
        for form in mazidForms {
            let ayn = try #require(NaqisGrammar.mazidMudariAyn(form), "\(form)")
            #expect(withoutTheLam(try mazid(form).mudariMalum.regular).last == ayn.scalar.value, "\(form)")
        }
        #expect(mazidForms.filter { NaqisGrammar.mazidMudariAyn($0) == .fatha } == [.v, .vi])
    }

    @Test func theSlotsWhereTheLamDrops() {
        #expect(NaqisGrammar.droppingSlotsMadi == [.p3mp, .p3fs, .p3fd])
        #expect(NaqisGrammar.droppingSlotsMudari == [.p3mp, .p2mp, .p2fs])
    }

    @Test func someStemsScalarByScalar() throws {
        let one = try formI()
        // Form I bāb ia past: 1 fatḥa 2 kasra 3, and 1 fatḥa 2 ḍamma (رَضِيَ رَضُوا)
        guard case .kasraAyn(let regular, let thirdMascPlural)? = one.madiMalum[.ia] else {
            Issue.record("bāb ia's past is not on a kasra ʿayn")
            return
        }
        #expect(scalars(regular) == [0x31, F, 0x32, K, 0x33])
        #expect(scalars(thirdMascPlural) == [0x31, F, 0x32, D])
        // Form I majhūl present: 1 sukūn 2 fatḥa ي (يُرْمَى)
        #expect(scalars(one.mudariMajhul.regular) == [0x31, S, 0x32, F, ya])
        // Form II present: 1 fatḥa 2 shadda kasra ي (يُقَضِّي)
        #expect(scalars(try mazid(.ii).mudariMalum.regular) == [0x31, F, 0x32, SH, K, ya])
        // Form VIII past: ا kasra 1 sukūn ت fatḥa 2 fatḥa ي (اِقْتَضَى)
        guard case .fathaAyn(let viii, _) = try mazid(.viii).madiMalum else {
            Issue.record("Form VIII's past is not on a fatḥa ʿayn")
            return
        }
        #expect(scalars(viii) == [0x627, K, 0x31, S, 0x62A, F, 0x32, F, ya])
    }
}

@Suite("Nāqiṣ endings")
struct NaqisEndingTests {
    /// Used by: the ending tests.
    private func ending(_ set: EndingSet, _ slot: PronounSlot) -> Affix { NaqisGrammar.ending(set, slot) }

    /// The past is sālim's, but for a 3ms with no mark and no letters: رَمَى, not رَمَيَ.
    @Test func thePastIsSalimsButFor3ms() {
        #expect(ending(.madi, .p3ms) == Affix(.unmarked, ""))
        for slot in PronounSlot.allCases where slot != .p3ms {
            #expect(ending(.madi, slot) == SalimGrammar.ending(.madi, slot), "\(slot)")
        }
    }

    /// The four duals keep sālim's fatḥa in every present set: يَرْمِيَانِ، لَنْ يَرْمِيَا.
    @Test func theDualsAreSalims() {
        for set in [EndingSet.mudariRaf, .mudariNasb, .mudariJazm] {
            for slot in duals {
                #expect(ending(set, slot) == SalimGrammar.ending(set, slot), "\(set) \(slot)")
            }
        }
    }

    /// Every other present row is sālim's letters with the mark left off: the conjugator decides
    /// it from the ḥaraka in front of the lām.
    @Test func everyOtherPresentRowIsSalimsLettersWithNoMark() {
        for set in [EndingSet.mudariRaf, .mudariNasb, .mudariJazm] {
            for slot in PronounSlot.allCases where !duals.contains(slot) {
                #expect(ending(set, slot) == Affix(.unmarked, SalimGrammar.ending(set, slot).suffix), "\(set) \(slot)")
            }
        }
    }

    /// The manṣūb and the majzūm are one row: the conjugator does what tells them apart.
    @Test func theNasbAndTheJazmAreOneRow() {
        for slot in PronounSlot.allCases {
            #expect(ending(.mudariNasb, slot) == ending(.mudariJazm, slot), "\(slot)")
        }
    }
}

@Suite("Nāqiṣ noun stems")
struct NaqisNounStemTests {
    /// Used by: the noun tests.
    private func noun(_ form: VerbForm, _ type: DerivedNounType) -> NaqisGrammar.NounStem? {
        NaqisGrammar.nounStems(for: form)[type]
    }

    /// The one template a noun has, or nil for the per-verb-type one.
    ///
    /// Used by: the noun tests.
    private func template(_ form: VerbForm, _ type: DerivedNounType) -> String? {
        guard case .template(let template)? = noun(form, type) else { return nil }
        return template
    }

    /// Form I's masdar is stored per root, Form VII has no ism mafʿūl, and Form IX has no nouns.
    /// Everything else has a template.
    @Test func theNounsAFormDoesNotBuild() {
        for form in VerbForm.allCases {
            for type in DerivedNounType.inTheWebEngines {
                let missing = form == .ix
                    || (form == .i && type == .masdar)
                    || (form == .vii && type == .ismMaful)
                #expect((noun(form, type) == nil) == missing, "\(form) \(type)")
            }
        }
    }

    /// Only Form I's ism mafʿūl is per verb type, with a template for each nāqiṣ type.
    @Test func onlyFormIsIsmMafulIsPerVerbType() {
        for form in VerbForm.allCases {
            for type in DerivedNounType.inTheWebEngines {
                if case .perVerbType(let stems)? = noun(form, type) {
                    #expect(form == .i && type == .ismMaful, "\(form) \(type)")
                    #expect(Set(stems.keys) == Set(VerbTypeGroup.naqis.verbTypes))
                }
            }
        }
        var formIIsPerVerbType = false
        if case .perVerbType? = noun(.i, .ismMaful) { formIIsPerVerbType = true }
        #expect(formIIsPerVerbType)
    }

    /// No template writes radical 3: the noun's own ending is where the lām would go.
    @Test func noTemplateWritesTheLam() {
        for form in VerbForm.allCases {
            for type in DerivedNounType.inTheWebEngines {
                switch noun(form, type) {
                case .template(let template)?:
                    #expect(!template.unicodeScalars.contains("3"), "\(form) \(type)")
                case .perVerbType(let stems)?:
                    for (verbType, template) in stems { #expect(!template.unicodeScalars.contains("3"), "\(verbType)") }
                case nil:
                    continue
                }
            }
        }
    }

    /// The ḥaraka before the lām decides what stands there: kasra + ي on every ism fāʿil and on the
    /// masdar of V and VI, fatḥa + ى on every mazīd ism mafʿūl, and ـَاء on every masdar built on
    /// ـَال.
    @Test func theLamIsWhatTheHarakaBeforeItAsks() {
        for form in VerbForm.allCases where form != .ix {
            #expect(scalars(template(form, .ismFail))?.suffix(2) == [K, ya], "\(form) ismFail")
        }
        for form in mazidForms where form.facts.hasMajhul {
            #expect(scalars(template(form, .ismMaful))?.suffix(2) == [F, alifMaqsura], "\(form) ismMaful")
        }
        for form in [VerbForm.v, .vi] {
            #expect(scalars(template(form, .masdar))?.suffix(2) == [K, ya], "\(form) masdar")
        }
        for form in [VerbForm.iv, .vii, .viii, .x] {
            #expect(scalars(template(form, .masdar))?.suffix(3) == [F, 0x627, 0x621], "\(form) masdar")
        }
    }

    @Test func someNounsScalarByScalar() {
        // Form I ism fāʿil: 1 fatḥa ا 2 kasra ي (رَامِي)
        #expect(scalars(template(.i, .ismFail)) == [0x31, F, 0x627, 0x32, K, ya])
        // Form I ism mafʿūl of a wāw lām: م fatḥa 1 sukūn 2 ḍamma و shadda (مَدْعُوّ)
        guard case .perVerbType(let stems)? = noun(.i, .ismMaful) else {
            Issue.record("Form I's ism mafʿūl is one template")
            return
        }
        #expect(scalars(stems[.naqisWaw]) == [0x645, F, 0x31, S, 0x32, D, 0x648, SH])
        #expect(scalars(stems[.naqisYa]) == [0x645, F, 0x31, S, 0x32, K, ya, SH])
        // Form II masdar: ت fatḥa 1 sukūn 2 kasra ي fatḥa ة (تَقْضِيَة)
        #expect(scalars(template(.ii, .masdar)) == [0x62A, F, 0x31, S, 0x32, K, ya, F, 0x629])
        // Form III masdar: the lām is an alif before the tāʾ (مُقَاضَاة)
        #expect(scalars(template(.iii, .masdar))?.suffix(3) == [F, 0x627, 0x629])
    }
}
