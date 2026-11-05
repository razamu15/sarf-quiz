// The muḍāʿaf tables, read directly: the stems against the sālim ones they come
// from, the endings against the sālim rows they read, and the noun stems. The
// stem checks from the JS smoke test go through the conjugator and are in
// MudaafEngineTests.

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

private let charts: [StemChart] = [.madiMalum, .madiMajhul, .mudariMalum, .mudariMajhul]

private func stem(_ form: VerbForm, _ chart: StemChart) -> MudaafGrammar.Stem {
    MudaafGrammar.stems(for: form)[chart]
}

private func salimStem(_ form: VerbForm, _ chart: StemChart, bab: Bab? = nil) -> String? {
    SalimGrammar.stems(for: form)[chart].resolve(bab: bab)
}

/// A stem's two templates, merged and apart, or nil for a stem that has no
/// such split.
///
/// Used by: the merge and unfolding tests below.
private func split(_ stem: MudaafGrammar.Stem) -> (merged: String, apart: String)? {
    switch stem {
    case .madi(let stems):   return (stems.sakin, stems.mutaharrik)
    case .mudari(let stems): return (stems.murab, stems.mabni)
    case .template, .perBab, .noChart: return nil
    }
}

@Suite("Muḍāʿaf stems")
struct MudaafStemTests {
    /// A `[Bab: MudariStem]` can leave a bāb out and the compiler can't tell.
    @Test func everyBabHasAFormIPresentStem() throws {
        guard case .perBab(let stems) = stem(.i, .mudariMalum) else {
            Issue.record("Form I's maʿlūm present is not per bāb")
            return
        }
        #expect(Set(stems.keys) == Set(Bab.allCases))
    }

    /// The present keeps the bāb's vowel: on the fāʾ where the stem merges
    /// (يَمُدُّ), on the ʿayn where it comes apart (يَمْدُدْنَ). No lexicon root
    /// reaches the bābs ia, uu and ii, so this is what checks their rows.
    @Test func thePresentKeepsTheBabsVowel() {
        guard case .perBab(let stems) = stem(.i, .mudariMalum) else {
            Issue.record("Form I's maʿlūm present is not per bāb")
            return
        }
        for bab in Bab.allCases {
            let vowel = bab.mudariVowel.scalar.value
            #expect(scalars(stems[bab]?.murab)?[1] == vowel, "\(bab) murab")
            #expect(scalars(stems[bab]?.mabni)?[3] == vowel, "\(bab) mabni")
        }
    }

    /// Only Form I's maʿlūm present depends on the bāb, and only Forms II and V
    /// have one template for every slot.
    @Test func whichStemsAreSplitAndHow() {
        for form in VerbForm.allCases {
            for chart in charts {
                let isPerBab: Bool
                let isTemplate: Bool
                switch stem(form, chart) {
                case .perBab:   (isPerBab, isTemplate) = (true, false)
                case .template: (isPerBab, isTemplate) = (false, true)
                case .madi, .mudari, .noChart: (isPerBab, isTemplate) = (false, false)
                }
                #expect(isPerBab == (form == .i && chart == .mudariMalum), "\(form) \(chart)")
                #expect(isTemplate == (form == .ii || form == .v), "\(form) \(chart)")
            }
        }
    }

    /// A past chart is split by the past ending class, a present chart by the
    /// present one, so a past stem can't be read with a present slot's class.
    @Test func aPastChartIsSplitByThePastClass() {
        for form in VerbForm.allCases {
            for chart in charts {
                let isPast = chart == .madiMalum || chart == .madiMajhul
                switch stem(form, chart) {
                case .madi:            #expect(isPast, "\(form) \(chart)")
                case .mudari, .perBab: #expect(!isPast, "\(form) \(chart)")
                case .template, .noChart: break
                }
            }
        }
    }

    /// Forms II and V never merge, so every chart is the sālim one.
    @Test func formsIIAndVAreTheSalimStems() {
        for form in [VerbForm.ii, .v] {
            for chart in charts {
                guard case .template(let template) = stem(form, chart) else {
                    Issue.record("\(form) \(chart) is split")
                    continue
                }
                #expect(scalars(template) == scalars(salimStem(form, chart)), "\(form) \(chart)")
            }
        }
    }

    /// Where the lām comes apart, the stem is the form's sālim stem.
    @Test func theStemApartIsTheSalimStem() {
        for form in [VerbForm.iii, .iv, .vi, .vii, .viii, .x] {
            for chart in charts {
                if case .noChart = stem(form, chart) {
                    #expect(salimStem(form, chart) == nil, "\(form) \(chart)")
                    continue
                }
                let apart = split(stem(form, chart))?.apart
                #expect(apart != nil && scalars(apart) == scalars(salimStem(form, chart)), "\(form) \(chart)")
            }
        }
        // Form I: each bāb's present, and the passive.
        if case .perBab(let stems) = stem(.i, .mudariMalum) {
            for bab in Bab.allCases {
                #expect(scalars(stems[bab]?.mabni) == scalars(salimStem(.i, .mudariMalum, bab: bab)), "\(bab)")
            }
        }
        #expect(scalars(split(stem(.i, .madiMajhul))?.apart) == scalars(salimStem(.i, .madiMajhul)))
        #expect(scalars(split(stem(.i, .mudariMajhul))?.apart) == scalars(salimStem(.i, .mudariMajhul)))
    }

    /// Form I's past comes apart on a fatḥa whatever the bāb: مَدَدْتُ, ظَلَلْتُ.
    /// It pins the FUTURE FIX on Form I's past by bāb, so a change there is seen.
    @Test func formIsPastComesApartOnAFatha() {
        #expect(scalars(split(stem(.i, .madiMalum))?.apart) == [0x31, F, 0x32, F, 0x33])
    }

    /// A merged template ends on the shadda, with no third radical. Forms III and
    /// VI keep their passive past apart in the sākin slots too (رُودِدَ, تُرُودِدَ).
    @Test func aMergedStemEndsOnTheShadda() {
        let keptApart: Set<String> = ["III madiMajhul", "VI madiMajhul"]
        for form in VerbForm.allCases {
            for chart in charts {
                var merged: [String] = []
                switch stem(form, chart) {
                case .madi(let stems):    merged = [stems.sakin]
                case .mudari(let stems):  merged = [stems.murab]
                case .perBab(let stems):  merged = stems.values.map(\.murab)
                case .template, .noChart: break
                }
                for template in merged {
                    let endsOnShadda = scalars(template)?.suffix(2) == [0x32, SH] && !template.contains("3")
                    #expect(endsOnShadda != keptApart.contains("\(form.rawValue) \(chart)"), "\(form) \(chart)")
                }
            }
        }
        // Kept apart means the sākin slots take the mutaḥarrik template.
        for form in [VerbForm.iii, .vi] {
            let pair = split(stem(form, .madiMajhul))
            #expect(pair != nil && pair?.merged == pair?.apart, "\(form)")
        }
    }

    /// A form with no passive has no passive stem. Form IX has no stems at all.
    @Test func thePassiveStemsFollowTheFormsFacts() {
        for form in VerbForm.allCases {
            for chart in charts {
                let isPassive = chart == .madiMajhul || chart == .mudariMajhul
                let exists: Bool
                if case .noChart = stem(form, chart) { exists = false } else { exists = true }
                let expected = form.facts.isConjugable && (!isPassive || form.facts.hasMajhul)
                #expect(exists == expected, "\(form) \(chart)")
            }
        }
    }

    /// The marks, scalar by scalar. 1, 2 and 3 are the radicals.
    @Test func someStemsScalarByScalar() {
        // Form I past, sākin: 1 fatḥa 2 shadda
        #expect(scalars(split(stem(.i, .madiMalum))?.merged) == [0x31, F, 0x32, SH])
        // Form III passive past, sākin: 1 ḍamma و 2 kasra 3
        #expect(scalars(split(stem(.iii, .madiMajhul))?.merged) == [0x31, D, 0x648, 0x32, K, 0x33])
        // Form IV present, muʿrab: 1 kasra 2 shadda (يُمِدُّ)
        #expect(scalars(split(stem(.iv, .mudariMalum))?.merged) == [0x31, K, 0x32, SH])
        // Form X present, muʿrab: س sukūn ت fatḥa 1 kasra 2 shadda (يَسْتَمِدُّ)
        #expect(scalars(split(stem(.x, .mudariMalum))?.merged) == [0x633, S, 0x62A, F, 0x31, K, 0x32, SH])
    }
}

@Suite("Muḍāʿaf endings")
struct MudaafEndingTests {
    /// The majzūm is the manṣūb row in every slot: the idghām is kept.
    @Test func theMajzumIsTheMansubRow() {
        for slot in PronounSlot.allCases {
            #expect(MudaafGrammar.ending(.mudariJazm, slot) == SalimGrammar.ending(.mudariNasb, slot), "\(slot)")
        }
    }

    @Test func theOtherSetsAreTheSalimOnes() {
        for set in [EndingSet.madi, .mudariRaf, .mudariNasb] {
            for slot in PronounSlot.allCases {
                #expect(MudaafGrammar.ending(set, slot) == SalimGrammar.ending(set, slot), "\(set) \(slot)")
            }
        }
    }

    /// Only Forms II and V have an ending of their own, only in the majzūm, and
    /// it is the sālim majzūm.
    @Test func onlyFormsIIAndVHaveAMajzumOfTheirOwn() {
        for form in VerbForm.allCases {
            for set in [EndingSet.madi, .mudariRaf, .mudariNasb, .mudariJazm] {
                for slot in PronounSlot.allCases {
                    let own = MudaafGrammar.formEnding(form, set, slot)
                    if (form == .ii || form == .v) && set == .mudariJazm {
                        #expect(own == SalimGrammar.ending(.mudariJazm, slot), "\(form) \(slot)")
                    } else {
                        #expect(own == nil, "\(form) \(set) \(slot)")
                    }
                }
            }
        }
    }
}

@Suite("Muḍāʿaf noun stems")
struct MudaafNounStemTests {
    private func noun(_ form: VerbForm, _ type: DerivedNounType) -> String? {
        MudaafGrammar.nounStems(for: form)[type]
    }

    /// Form I's masdar is stored per root, Form VII has no ism mafʿūl, and Form
    /// IX has no nouns. Everything else has a template.
    @Test func theNounsAFormDoesNotBuild() {
        for form in VerbForm.allCases {
            for type in DerivedNounType.allCases {
                let missing = form == .ix
                    || (form == .i && type == .masdar)
                    || (form == .vii && type == .ismMaful)
                #expect((noun(form, type) == nil) == missing, "\(form) \(type)")
            }
        }
    }

    /// A form with no passive has no ism mafʿūl: the noun is the passive's.
    @Test func noPassiveMeansNoIsmMaful() {
        for form in VerbForm.allCases where !form.facts.hasMajhul {
            #expect(noun(form, .ismMaful) == nil, "\(form)")
        }
    }

    /// The nouns that keep the ʿayn and the lām apart, because the pattern puts
    /// a letter or a vowel between them (مَمْدُود, مُمَدِّد, إِمْدَاد). Every other
    /// noun merges and has no third radical.
    @Test func theNounsThatStayApart() {
        let apart: Set<String> = [
            "I ismMaful",
            "II ismFail", "II ismMaful", "II masdar",
            "IV masdar",
            "V ismFail", "V ismMaful", "V masdar",
            "VII masdar", "VIII masdar", "X masdar",
        ]
        for form in VerbForm.allCases {
            for type in DerivedNounType.allCases {
                guard let template = noun(form, type) else { continue }
                #expect(template.contains("3") == apart.contains("\(form.rawValue) \(type.rawValue)"), "\(form) \(type)")
            }
        }
    }

    @Test func someNounsScalarByScalar() {
        // Form I ism fāʿil: 1 fatḥa ا 2 shadda (مَادّ)
        #expect(scalars(noun(.i, .ismFail)) == [0x31, F, 0x627, 0x32, SH])
        // Form I ism mafʿūl: م fatḥa 1 sukūn 2 ḍamma و 3 (مَمْدُود)
        #expect(scalars(noun(.i, .ismMaful)) == [0x645, F, 0x31, S, 0x32, D, 0x648, 0x33])
        // Form III masdar ends on the shadda, a fatḥa and ة (مُمَادَّة)
        #expect(scalars(noun(.iii, .masdar))?.suffix(3) == [SH, F, 0x629])
    }
}
