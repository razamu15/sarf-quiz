// The sālim tables, read directly. The stem checks are the ones in the JS
// smoke test (test/smoke.mjs, "The two seams every future conjugator will lean
// on"), ported one for one.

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

@Suite("Sālim stems")
struct SalimStemTests {
    private func stem(_ form: VerbForm, _ chart: StemChart, bab: Bab? = nil) -> String? {
        SalimGrammar.stems(for: form)[chart].resolve(bab: bab)
    }

    @Test func iaAndIiShareAMadiStem() {
        #expect(stem(.i, .madiMalum, bab: .ia) == stem(.i, .madiMalum, bab: .ii))
    }

    @Test func uuAndAuDifferInTheMadi() {
        #expect(stem(.i, .madiMalum, bab: .uu) != stem(.i, .madiMalum, bab: .au))
    }

    @Test func auAndAiDifferInTheMudari() {
        #expect(stem(.i, .mudariMalum, bab: .au) != stem(.i, .mudariMalum, bab: .ai))
    }

    /// Form I maʿlūm is refused without a bāb, never defaulted.
    @Test func formIWithoutABabHasNoActiveStem() {
        #expect(stem(.i, .madiMalum) == nil)
        #expect(stem(.i, .mudariMalum) == nil)
    }

    @Test func theFormIMajhulNeedsNoBab() {
        #expect(stem(.i, .madiMajhul) != nil)
        #expect(stem(.i, .mudariMajhul) != nil)
    }

    @Test func aMazeedFormIgnoresTheBab() {
        for form in VerbForm.allCases where form != .i {
            for chart in [StemChart.madiMalum, .mudariMalum] {
                #expect(stem(form, chart) == stem(form, chart, bab: .uu), "\(form) \(chart)")
            }
        }
    }

    /// The command has no stems of its own, so asking for them is asking for the
    /// muḍāriʿ maʿlūm ones.
    @Test func theCommandReadsTheMudariMalumStem() {
        let amr = ChartShape.all.first { $0.tense == .amr }!
        for form in VerbForm.allCases {
            #expect(stem(form, amr.stemChart, bab: .au) == stem(form, .mudariMalum, bab: .au), "\(form)")
        }
    }

    @Test func everyBabHasBothFormIStems() {
        for bab in Bab.allCases {
            #expect(stem(.i, .madiMalum, bab: bab) != nil, "\(bab)")
            #expect(stem(.i, .mudariMalum, bab: bab) != nil, "\(bab)")
        }
    }

    /// The ʿayn's vowel, per bāb, in the past and in the present: the same two
    /// vowels `Bab` records, read off the stem.
    @Test func theBabIsTheVowelOnTheAyn() {
        for bab in Bab.allCases {
            let madi = scalars(stem(.i, .madiMalum, bab: bab))
            let mudari = scalars(stem(.i, .mudariMalum, bab: bab))
            #expect(madi?[3] == bab.madiVowel.scalar.value, "\(bab) madi")
            #expect(mudari?[3] == bab.mudariVowel.scalar.value, "\(bab) mudari")
        }
    }

    /// A form with no passive has no passive stem, and a form with one has both.
    /// Two tables that say the same thing, so one can't drift from the other.
    @Test func thePassiveStemsFollowTheFormsFacts() {
        for form in VerbForm.allCases {
            let has = form.facts.hasMajhul
            #expect((stem(form, .madiMajhul) != nil) == has, "\(form) madi")
            #expect((stem(form, .mudariMajhul) != nil) == has, "\(form) mudari")
        }
    }

    /// Every form has its active stems, Form IX included: they are what its name
    /// is built from.
    @Test func everyFormHasItsActiveStems() {
        for form in VerbForm.allCases {
            #expect(stem(form, .madiMalum, bab: .au) != nil, "\(form)")
            #expect(stem(form, .mudariMalum, bab: .au) != nil, "\(form)")
        }
    }

    /// The marks, scalar by scalar. 1, 2 and 3 are the radicals.
    @Test func someStemsScalarByScalar() {
        // Form II past: 1 fatḥa 2 shadda fatḥa 3
        #expect(scalars(stem(.ii, .madiMalum)) == [0x31, F, 0x32, SH, F, 0x33])
        // Form VII past: ا kasra ن sukūn 1 fatḥa 2 fatḥa 3
        #expect(scalars(stem(.vii, .madiMalum)) == [0x627, K, 0x646, S, 0x31, F, 0x32, F, 0x33])
        // Form IX past ends on the shadda, which the ending then follows.
        #expect(scalars(stem(.ix, .madiMalum)) == [0x627, K, 0x31, S, 0x32, F, 0x33, SH])
        // Form I passive: 1 ḍamma 2 kasra 3
        #expect(scalars(stem(.i, .madiMajhul)) == [0x31, D, 0x32, K, 0x33])
    }
}

@Suite("Sālim endings")
struct SalimEndingTests {
    private func ending(_ set: EndingSet, _ slot: PronounSlot) -> Affix { SalimGrammar.ending(set, slot) }

    /// The JS comment says the manṣūb and the majzūm differ only in "the 4 forms
    /// (he, she, I, we)". The table has five: you (m) differs too, and it is the
    /// five rows with nothing after the last radical.
    @Test func theNasbAndTheJazmDifferOnlyWhereNothingFollows() {
        let differ = PronounSlot.allCases.filter { ending(.mudariNasb, $0) != ending(.mudariJazm, $0) }
        #expect(Set(differ) == [.p3ms, .p3fs, .p2ms, .p1s, .p1p])
        for slot in differ {
            #expect(ending(.mudariNasb, slot).suffix == "", "\(slot)")
            #expect(ending(.mudariJazm, slot).suffix == "", "\(slot)")
            #expect(ending(.mudariNasb, slot).mark == .vowel(.fatha), "\(slot)")
            #expect(ending(.mudariJazm, slot).mark == .sukun, "\(slot)")
        }
    }

    /// The raf, the nasb and the jazm are one table with three sets of changes.
    @Test func theRafKeepsTheNunWhereTheOthersDropIt() {
        #expect(scalars(ending(.mudariRaf, .p3mp).suffix) == [0x648, 0x646, F])
        #expect(scalars(ending(.mudariNasb, .p3mp).suffix) == [0x648, 0x627])
        #expect(scalars(ending(.mudariJazm, .p3mp).suffix) == [0x648, 0x627])
    }

    /// 2mp's mīm is bare on purpose: كَتَبْتُم, with no sukūn.
    @Test func theSecondPersonMasculinePluralEndsOnABareMim() {
        #expect(scalars(ending(.madi, .p2mp).suffix) == [0x62A, D, 0x645])
    }

    /// The doubled nūn of the feminine plural carries its shadda and fatḥa:
    /// كَتَبْتُنَّ.
    @Test func theFeminineSecondPluralDoublesItsNun() {
        #expect(scalars(ending(.madi, .p2fp).suffix) == [0x62A, D, 0x646, SH, F])
    }

    /// In the past the last radical is vowelled only in the third person (fatḥa,
    /// or ḍamma for 3mp). Everywhere else it is sākin, so the ending can merge.
    @Test func thePastMarksTheLastRadicalByPerson() {
        for slot in PronounSlot.allCases {
            let mark = ending(.madi, slot).mark
            switch slot {
            case .p3ms, .p3md, .p3fs, .p3fd: #expect(mark == .vowel(.fatha), "\(slot)")
            case .p3mp:                      #expect(mark == .vowel(.damma), "\(slot)")
            default:                         #expect(mark == .sukun, "\(slot)")
            }
        }
    }
}

@Suite("Sālim noun stems")
struct SalimNounStemTests {
    private func noun(_ form: VerbForm, _ type: DerivedNounType) -> String? {
        SalimGrammar.nounStems(for: form)[type]
    }

    /// Form I's masdar is stored per root; Form VII and IX have no ism mafʿūl.
    @Test func theNounsAFormDoesNotBuild() {
        #expect(noun(.i, .masdar) == nil)
        #expect(noun(.vii, .ismMaful) == nil)
        #expect(noun(.ix, .ismMaful) == nil)
    }

    /// Everything else a form has is built.
    @Test func everyOtherNounHasATemplate() {
        let none: Set<String> = ["I masdar", "VII ismMaful", "IX ismMaful"]
        for form in VerbForm.allCases {
            for type in DerivedNounType.inTheWebEngines {
                let missing = noun(form, type) == nil
                #expect(missing == none.contains("\(form.rawValue) \(type.rawValue)"), "\(form) \(type)")
            }
        }
    }

    /// A form with no passive has no ism mafʿūl: the noun is the passive's.
    @Test func noPassiveMeansNoIsmMaful() {
        for form in VerbForm.allCases where !form.facts.hasMajhul {
            #expect(noun(form, .ismMaful) == nil, "\(form)")
        }
    }

    @Test func someNounsScalarByScalar() {
        // Form I ism fāʿil: 1 fatḥa ا 2 kasra 3
        #expect(scalars(noun(.i, .ismFail)) == [0x31, F, 0x627, 0x32, K, 0x33])
        // Form III masdar ends on ة after a fatḥa
        #expect(scalars(noun(.iii, .masdar))?.suffix(2) == [F, 0x629])
        // Form IX masdar repeats the third radical
        #expect(scalars(noun(.ix, .masdar))?.suffix(3) == [F, 0x627, 0x33])
    }
}
