// What the comparison's editor offers for each axis, and the search for the right verb.

import SarfCore

extension TablesModel {
    /// Every row of the editor, with the chip that is on in each. Nil when no
    /// comparison is open, or while searching.
    ///
    /// Each row starts with "Same", then every value other than the left's. The
    /// Form row offers the forms the right verb has; the pattern has them all.
    ///
    /// Used by: the comparison's editor.
    var comparisonEditorRows: ComparisonEditorRows? {
        guard let comparison, let base = shownSpec else { return nil }
        let delta = comparison.delta.normalised(against: base)
        let right = delta.axes(over: base)

        var verbs: [ComparisonVerb] = [.wazn]
        if case .lexicon(let other)? = delta.verb { verbs.append(.lexicon(other)) }
        let verbChoices = [ComparisonAxisChoice<ComparedVerbChoice>(value: nil, named: nil, isSelected: delta.verb == nil)]
            + verbs.map { verb in
                let shown = ComparedVerbChoice(verb: verb, pastWord: pastWordForChip(of: verb, in: right.form, over: base))
                return ComparisonAxisChoice(value: shown, named: shown, isSelected: delta.verb == verb)
            }

        let rightRoot = root(of: right.verb, in: right.form, over: base)
        let rightForms = right.verb == .wazn ? VerbForm.allCases.filter(conjugation.conjugates) : rightRoot.recordedForms
        let formChoices = [ComparisonAxisChoice<FormOption>(value: nil, named: nil, isSelected: delta.form == nil)]
            + rightForms.filter { $0 != base.form }.map { form in
                let bab = right.verb == .wazn ? base.root.bab(for: form) : rightRoot.bab(for: form)
                let option = FormOption(form: form, wazn: conjugation.waznName(form: form, bab: bab))
                return ComparisonAxisChoice(value: option, named: option, isSelected: delta.form == form)
            }

        return ComparisonEditorRows(
            verbs: verbChoices,
            forms: formChoices,
            tenses: Self.choices(Tense.allCases, left: base.tense, set: delta.tense),
            // The command has no voice, so the row goes, unless the delta sets one.
            voices: right.tense != .amr || delta.voice != nil
                ? Self.choices(Voice.allCases, left: base.voice, set: delta.voice) : nil,
            moods: right.tense == .mudari || delta.mood != nil ? moodChoices(left: base, right: right, set: delta.mood) : nil)
    }

    /// "Same", then every value but the left's.
    private static func choices<Value: Hashable>(_ all: [Value], left: Value, set: Value?) -> [ComparisonAxisChoice<Value>] {
        [ComparisonAxisChoice(value: nil, named: nil, isSelected: set == nil)]
            + all.filter { $0 != left }.map { ComparisonAxisChoice(value: $0, named: $0, isSelected: set == $0) }
    }

    /// The Iʿrāb row. When the left has no mood and the right is the present, nil
    /// is the marfūʿ (see ChartDelta.axes), so its chip names marfūʿ.
    private func moodChoices(left base: ConjugationSpec, right: ChartAxes, set: Mood?) -> [ComparisonAxisChoice<Mood>] {
        guard base.mood == nil && right.tense == .mudari else {
            return [ComparisonAxisChoice(value: nil, named: nil, isSelected: set == nil)]
                + Mood.allCases.filter { $0 != base.mood }.map { ComparisonAxisChoice(value: $0, named: $0, isSelected: set == $0) }
        }
        return Mood.allCases.map { mood in
            let writes: Mood? = mood == .raf ? nil : mood
            return ComparisonAxisChoice(value: writes, named: mood, isSelected: set == writes)
        }
    }

    /// The word a Verb chip shows: the verb's past in the right side's form, or
    /// in its first form when it hasn't that one.
    private func pastWordForChip(of verb: ComparisonVerb, in form: VerbForm, over base: ConjugationSpec) -> String? {
        if case .lexicon(let root) = verb, root.forms[form] == nil, let first = root.recordedForms.first {
            return pastWord(of: verb, in: first, over: base)
        }
        return pastWord(of: verb, in: form, over: base)
    }

    // MARK: The right verb's search

    /// The list the right verb's search shows, made as the Tables search makes it.
    /// Nil unless that search is open.
    ///
    /// Used by: the comparison's editor.
    var rightVerbListing: TablesSearchListing? {
        guard let query = comparison?.rightVerbQuery else { return nil }
        return searchListing(matching: query)
    }

    /// Puts a verb from the search on the right. Its form stays as the editor
    /// had it; if the verb hasn't that form, the right chart says so.
    func chooseRightVerb(_ result: SearchResult) {
        comparison?.setRight(verb: .lexicon(result.root))
    }
}
