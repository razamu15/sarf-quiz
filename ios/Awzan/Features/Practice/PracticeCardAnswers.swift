// Each Practice card's current answer, as the pills its closed card shows.

import SarfCore
import SarfQuiz

/// What each closed card says the draft has chosen, as pills. A row with nothing
/// ticked says so in words, so a card's answer is never empty.
///
///     quizType   Break down the word تَحْلِيل صَرْفِي
///     verbs      Sound سَالِم · Forms I, II, X
///     charts     māḍī · muḍāriʿ · maʿrūf · marfūʿ
///     derived    ism fāʿil · ism mafʿūl · maṣdar
///
/// Used by: the Practice screen's cards; PracticeCardAnswersTests.
enum PracticeCardAnswers {
    /// The draft's kind of question, with its Arabic.
    ///
    /// Used by: the What kind of question card.
    static func quizType(_ draft: PlanDraft) -> [PillLabel] {
        [PillLabel(draft.quizType.term.english, arabic: draft.quizType.term.arabic)]
    }

    // CHOICE: every offered group ticked is one pill, so a wide setup stays short.
    /// The ticked verb-type groups with their Arabic, in group order, then the ticked forms.
    ///
    ///     salim, forms I II X                  Sound سَالِم · Forms I, II, X
    ///     every offered group, every form      All five verb types · All forms
    ///     no group, no form                    No verb type ticked · No form ticked
    ///     covered the common verbs             Common verbs كَتَبَ نَصَرَ ضَرَبَ
    ///     covered sālim, muḍāʿaf and Form I    Sound سَالِم, with no pill for the one form
    ///
    /// Used by: the Which verbs card, the setup pop-up; PracticeCardAnswersTests.
    static func verbs(_ draft: PlanDraft, playableTypes: [VerbType],
                      partial: PracticePartialCoverage? = nil) -> [PillLabel] {
        if let partial, partial.coverage.verbs == .commonVerbs {
            let words = partial.examples.commonVerbs
            return [PillLabel(PracticeWording.commonVerbs, arabic: words.isEmpty ? nil : words.joined(separator: " "))]
        }
        let offered = PracticeVerbTypeSection.offeredGroups(playableTypes: playableTypes, partial: partial)
        let playableCount = PracticeVerbTypeSection.offeredGroups(playableTypes: playableTypes).count
        let picked = offered.filter { draft.isPicked($0) }
        let groups: [PillLabel]
        if picked.isEmpty {
            groups = [PillLabel(PracticeWording.noVerbTypeTicked)]
        } else if picked.count == playableCount, playableCount > 1 {
            groups = [PillLabel(PracticeWording.allVerbTypes(offered.count))]
        } else {
            groups = picked.map { PillLabel($0.term.english, arabic: $0.term.arabic) }
        }
        // A form with nothing to choose beside it goes without saying.
        if let partial, !partial.drawsForms { return groups }
        let offeredForms = Set(VerbForm.offeredForms)
        let forms: PillLabel
        if draft.forms.isDisjoint(with: offeredForms) {
            forms = PillLabel(PracticeWording.noFormTicked)
        } else if offeredForms.isSubset(of: draft.forms) {
            forms = PillLabel(PracticeWording.allForms)
        } else {
            forms = PillLabel(PracticeWording.forms(draft.forms.intersection(offeredForms)))
        }
        return groups + [forms]
    }

    // CHOICE: the Latin names alone, as the design writes the charts card's answer.
    /// The ticked tenses, then the voices while they apply, then the moods while the
    /// muḍāriʿ is ticked, each in its own order. A row that applies with nothing
    /// ticked says so.
    ///
    ///     first open      māḍī · muḍāriʿ · maʿrūf · marfūʿ
    ///     amr alone       amr
    ///     no tense        No tense ticked
    ///
    /// A voice or mood with nothing to choose beside it is left unsaid:
    ///
    ///     covered the past and present   māḍī · muḍāriʿ
    ///     covered the past alone         The past كَتَبَ كَتَبَا كَتَبُوا
    ///
    /// Used by: thirdCard(_:partial:); PracticeCardAnswersTests.
    static func charts(_ draft: PlanDraft, partial: PracticePartialCoverage? = nil) -> [PillLabel] {
        if let partial, let table = partial.onlyChartTable {
            let words = partial.examples.words(for: table)
            return [PillLabel(table.term.english, arabic: words.isEmpty ? nil : words.joined(separator: " "))]
        }
        let tenses = Tense.allCases.filter { draft.tenses.contains($0) }.map { PillLabel($0.term.english) }
        var answer = tenses.isEmpty ? [PillLabel(PracticeWording.noTenseTicked)] : tenses
        if draft.voiceApplies, partial?.drawsVoices ?? true {
            let voices = Voice.allCases.filter { draft.voices.contains($0) }.map { PillLabel($0.term.english) }
            answer += voices.isEmpty ? [PillLabel(PracticeWording.noVoiceTicked)] : voices
        }
        if draft.moodApplies, partial?.drawsMoods ?? true {
            let moods = Mood.allCases.filter { draft.moods.contains($0) }.map { PillLabel($0.term.english) }
            answer += moods.isEmpty ? [PillLabel(PracticeWording.noMoodTicked)] : moods
        }
        return answer
    }

    /// The third card's answer: the charts for a question kind whose words sit in
    /// charts, the derived noun kinds for derived nouns.
    ///
    /// Used by: the Practice screen's third card, the setup pop-up.
    static func thirdCard(_ draft: PlanDraft, partial: PracticePartialCoverage? = nil) -> [PillLabel] {
        draft.chartAxesApply ? charts(draft, partial: partial) : derivedNounTypes(draft)
    }

    // CHOICE: the Latin names alone, as the charts card's answer is written.
    /// The ticked derived noun kinds in case order. With none ticked, it says so.
    ///
    ///     all ticked     ism fāʿil · ism mafʿūl · maṣdar · ism ẓarf · ism āla
    ///     maṣdar alone   maṣdar
    ///     none           No derived noun ticked
    ///
    /// Used by: thirdCard(_:); PracticeCardAnswersTests.
    static func derivedNounTypes(_ draft: PlanDraft) -> [PillLabel] {
        let ticked = DerivedNounType.allCases.filter { draft.derivedNounTypes.contains($0) }
        guard !ticked.isEmpty else { return [PillLabel(PracticeWording.noDerivedNounTicked)] }
        return ticked.map { PillLabel($0.term.english) }
    }
}
